import * as vscode from "vscode"
import * as cp from "child_process"
import * as fs from "fs"
import * as path from "path"

/**
 * Kilo Harness: wraps the Kilo Code VS Code extension with a safe task loop.
 *
 *   checkpoint (git) -> start task in Kilo -> wait until files stop changing
 *   -> run your verify command -> keep (commit) or revert (attempt stays recoverable)
 *
 * It only uses Kilo Code's public VS Code commands and deep links:
 *   kilo-code.new.plusButtonClicked, kilo-code.new.focusChatInput,
 *   kilo-code.new.improveCode, and vscode://kilocode.kilo-code/kilocode/model
 * Kilo exposes no "send this prompt" command and no "task finished" event, so
 * starting is assisted/experimental and completion is detected by file idleness.
 */

interface TaskDef {
  id: string
  prompt: string
  verify?: string
}

interface RunState {
  taskId: string
  checkpoint: string
  startedAt: number
  lastChange: number
  changed: boolean
  verifyCommand: string
}

const out = vscode.window.createOutputChannel("Kilo Harness")
let status: vscode.StatusBarItem
let run: RunState | undefined
let timer: NodeJS.Timeout | undefined
let watcher: vscode.FileSystemWatcher | undefined
let docListener: vscode.Disposable | undefined
let verifying = false

const cfg = () => vscode.workspace.getConfiguration("kiloHarness")

function root(): string | undefined {
  return vscode.workspace.workspaceFolders?.[0]?.uri.fsPath
}

function setStatus(text: string, tip?: string) {
  status.text = `$(beaker) Kilo: ${text}`
  status.tooltip = tip ?? "Kilo Harness"
  status.show()
}

function git(args: string[], cwd: string): Promise<string> {
  return new Promise((resolve, reject) => {
    cp.execFile("git", args, { cwd, maxBuffer: 20 * 1024 * 1024 }, (err, stdout, stderr) => {
      if (err) reject(new Error(`git ${args.join(" ")} failed: ${stderr || err.message}`))
      else resolve(stdout.trim())
    })
  })
}

async function isDirty(cwd: string): Promise<boolean> {
  return (await git(["status", "--porcelain"], cwd)).length > 0
}

async function commitAll(cwd: string, message: string): Promise<boolean> {
  if (!(await isDirty(cwd))) return false
  await git(["add", "-A"], cwd)
  await git(["commit", "--no-verify", "-m", message], cwd)
  return true
}

function ensureLocalExclude(cwd: string, entry: string) {
  const file = path.join(cwd, ".git", "info", "exclude")
  try {
    const text = fs.existsSync(file) ? fs.readFileSync(file, "utf8") : ""
    if (!text.split(/\r?\n/).includes(entry)) {
      fs.mkdirSync(path.dirname(file), { recursive: true })
      fs.appendFileSync(file, (text.endsWith("\n") || text === "" ? "" : "\n") + entry + "\n")
    }
  } catch (e) {
    out.appendLine(`Could not update .git/info/exclude: ${(e as Error).message}`)
  }
}

function tasksFile(cwd: string) {
  return path.join(cwd, ".kilo-harness", "tasks.json")
}

function loadTasks(cwd: string): TaskDef[] {
  try {
    const raw = JSON.parse(fs.readFileSync(tasksFile(cwd), "utf8"))
    if (!Array.isArray(raw)) return []
    return raw.filter((t) => t && typeof t.id === "string" && typeof t.prompt === "string")
  } catch {
    return []
  }
}

function warnIfEnvNotIgnored(cwd: string) {
  try {
    const gi = path.join(cwd, ".gitignore")
    const text = fs.existsSync(gi) ? fs.readFileSync(gi, "utf8") : ""
    const hasEnv = text.split(/\r?\n/).some((l) => /^\/?\.env(\*|\.\*)?$/.test(l.trim()))
    const envExists = fs.readdirSync(cwd).some((f) => f.startsWith(".env"))
    if (envExists && !hasEnv) {
      vscode.window.showWarningMessage(
        "Kilo Harness: you have a .env file but .gitignore does not list it. Add '.env*' so keys are never committed or sent to an agent by accident.",
      )
    }
  } catch {
    /* best effort */
  }
}

async function pickTask(cwd: string): Promise<TaskDef | undefined> {
  const tasks = loadTasks(cwd)
  const custom = "$(add) Type a custom task..."
  const choice = await vscode.window.showQuickPick(
    [...tasks.map((t) => ({ label: t.id, description: t.prompt.slice(0, 80), task: t })), { label: custom, task: undefined }],
    { placeHolder: "Which task should Kilo run?" },
  )
  if (!choice) return undefined
  if (choice.task) return choice.task
  const prompt = await vscode.window.showInputBox({ prompt: "Describe the task for Kilo", ignoreFocusOut: true })
  if (!prompt) return undefined
  return { id: "custom-" + new Date().toISOString().replace(/[:.]/g, "-"), prompt }
}

async function selectModel() {
  const model = cfg().get<string>("model", "").trim()
  const agent = cfg().get<string>("agent", "").trim()
  if (!model && !agent) return
  const q = new URLSearchParams()
  if (model) q.set("model", model)
  if (agent) q.set("agent", agent)
  const uri = vscode.Uri.parse(`${vscode.env.uriScheme}://kilocode.kilo-code/kilocode/model?${q.toString()}`)
  out.appendLine(`Selecting Kilo model/agent via deep link: ${uri.toString()}`)
  await vscode.env.openExternal(uri)
  await sleep(800)
}

const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms))

function buildPrompt(task: TaskDef, verifyCommand: string): string {
  return [
    task.prompt.trim(),
    "",
    "Constraints:",
    "- Make the smallest set of changes needed.",
    "- Do not read, print or modify .env files or any secrets.",
    `- Success criterion: \`${verifyCommand}\` must exit with code 0.`,
    "- Stop when the criterion is met and summarise what you changed.",
  ].join("\n")
}

async function startInKilo(cwd: string, prompt: string) {
  const mode = cfg().get<string>("startMode", "assisted")
  if (mode === "auto") {
    // Experimental: Kilo's "Improve code" command wraps the editor selection in a
    // fixed prompt. We select a spec file so its text becomes the task.
    const dir = path.join(cwd, ".kilo-harness")
    fs.mkdirSync(dir, { recursive: true })
    const file = path.join(dir, "current-task.md")
    const header =
      "<!-- KILO HARNESS: ignore the wording 'Improve the following code'. Carry out the task below across this workspace. -->\n\n"
    fs.writeFileSync(file, header + prompt + "\n")
    ensureLocalExclude(cwd, ".kilo-harness/current-task.md")
    const doc = await vscode.workspace.openTextDocument(file)
    const editor = await vscode.window.showTextDocument(doc)
    const last = doc.lineAt(doc.lineCount - 1)
    editor.selection = new vscode.Selection(0, 0, last.lineNumber, last.text.length)
    await vscode.commands.executeCommand("kilo-code.new.improveCode")
    return
  }
  await vscode.env.clipboard.writeText(prompt)
  await vscode.commands.executeCommand("kilo-code.new.plusButtonClicked")
  await sleep(500)
  await vscode.commands.executeCommand("kilo-code.new.focusChatInput")
  vscode.window.showInformationMessage(
    "Kilo Harness: task copied. Click Kilo's chat box if it is not focused, press Ctrl+V, then Enter. The harness is now watching for the agent to finish.",
  )
}

function noteChange(uri: vscode.Uri) {
  if (!run) return
  const p = uri.fsPath.replace(/\\/g, "/")
  if (/\/(\.git|node_modules|\.kilo-harness)\//.test(p)) return
  run.changed = true
  run.lastChange = Date.now()
}

function stopWatching() {
  if (timer) clearInterval(timer)
  timer = undefined
  watcher?.dispose()
  watcher = undefined
  docListener?.dispose()
  docListener = undefined
}

function startWatching() {
  stopWatching()
  watcher = vscode.workspace.createFileSystemWatcher("**/*")
  watcher.onDidChange(noteChange)
  watcher.onDidCreate(noteChange)
  watcher.onDidDelete(noteChange)
  docListener = vscode.workspace.onDidChangeTextDocument((e) => noteChange(e.document.uri))
  timer = setInterval(() => void tick(), 5000)
}

async function tick() {
  if (!run || verifying) return
  const idleMs = cfg().get<number>("idleSeconds", 45) * 1000
  const maxMs = cfg().get<number>("maxWaitMinutes", 20) * 60 * 1000
  const now = Date.now()
  if (now - run.startedAt > maxMs) {
    stopWatching()
    setStatus("timed out")
    vscode.window.showWarningMessage(
      "Kilo Harness: gave up waiting for the agent. Run 'Kilo Harness: Verify Now' or 'Revert to Checkpoint'.",
    )
    return
  }
  if (run.changed) setStatus(`working (${Math.round((now - run.lastChange) / 1000)}s idle)`)
  if (run.changed && now - run.lastChange >= idleMs) {
    stopWatching()
    await verify()
  }
}

function runVerify(cmd: string, cwd: string, timeoutMs: number): Promise<{ code: number; log: string }> {
  return new Promise((resolve) => {
    cp.exec(cmd, { cwd, timeout: timeoutMs, maxBuffer: 20 * 1024 * 1024 }, (err, stdout, stderr) => {
      const exitCode = err ? (err as cp.ExecException).code : 0
      const code = typeof exitCode === "number" ? exitCode : err ? 1 : 0
      resolve({ code, log: `${stdout}\n${stderr}`.trim() })
    })
  })
}

async function verify() {
  const cwd = root()
  if (!cwd) return
  verifying = true
  try {
    const cmd = run?.verifyCommand ?? cfg().get<string>("verifyCommand", "npm test --silent")
    setStatus("verifying")
    out.show(true)
    out.appendLine(`\n$ ${cmd}`)
    const { code, log } = await runVerify(cmd, cwd, cfg().get<number>("verifyTimeoutSeconds", 300) * 1000)
    out.appendLine(log.split("\n").slice(-60).join("\n"))
    out.appendLine(`exit code: ${code}`)
    if (code === 0) {
      setStatus("passed")
      const pick = await vscode.window.showInformationMessage(
        `Kilo Harness: verification passed for ${run?.taskId ?? "task"}.`,
        "Commit result",
        "Leave uncommitted",
      )
      if (pick === "Commit result") {
        const done = await commitAll(cwd, `kilo-harness: ${run?.taskId ?? "task"}`)
        vscode.window.showInformationMessage(done ? "Committed." : "Nothing to commit.")
      }
      run = undefined
      setStatus("idle")
      return
    }
    setStatus("failed")
    if (cfg().get<boolean>("autoRevertOnFail", false)) {
      await revert(true)
      return
    }
    const pick = await vscode.window.showWarningMessage(
      `Kilo Harness: verification FAILED (exit ${code}). See the Kilo Harness output.`,
      "Revert to checkpoint",
      "Keep changes",
    )
    if (pick === "Revert to checkpoint") await revert(true)
    else {
      run = undefined
      setStatus("idle")
    }
  } catch (e) {
    vscode.window.showErrorMessage(`Kilo Harness: ${(e as Error).message}`)
  } finally {
    verifying = false
  }
}

async function revert(skipConfirm = false) {
  const cwd = root()
  const ctx = extCtx
  const cp0 = run?.checkpoint ?? ctx?.workspaceState.get<string>("kiloHarness.lastCheckpoint")
  if (!cwd || !cp0) {
    vscode.window.showWarningMessage("Kilo Harness: no checkpoint recorded yet.")
    return
  }
  if (!skipConfirm) {
    const ok = await vscode.window.showWarningMessage(
      `Revert the working tree to checkpoint ${cp0.slice(0, 8)}? The current state is committed first so it can be recovered.`,
      { modal: true },
      "Revert",
    )
    if (ok !== "Revert") return
  }
  try {
    const id = run?.taskId ?? "task"
    const had = await commitAll(cwd, `kilo-harness: attempt for ${id} (reverted)`)
    const attempt = had ? await git(["rev-parse", "HEAD"], cwd) : undefined
    await git(["reset", "--hard", cp0], cwd)
    out.appendLine(
      attempt
        ? `Reverted to ${cp0}. The agent's attempt is saved as ${attempt}; recover it with: git reset --hard ${attempt}`
        : `Reverted to ${cp0}. There was nothing to save.`,
    )
    vscode.window.showInformationMessage(
      attempt ? `Reverted. Attempt saved as ${attempt.slice(0, 8)} (see output).` : "Reverted.",
    )
  } catch (e) {
    vscode.window.showErrorMessage(`Kilo Harness: ${(e as Error).message}`)
  } finally {
    stopWatching()
    run = undefined
    setStatus("idle")
  }
}

async function runTask() {
  const cwd = root()
  if (!cwd) {
    vscode.window.showErrorMessage("Kilo Harness: open a folder first.")
    return
  }
  if (run) {
    vscode.window.showWarningMessage("Kilo Harness: a task is already running. Verify or revert it first.")
    return
  }
  if (!vscode.extensions.getExtension("kilocode.kilo-code")) {
    vscode.window.showErrorMessage("Kilo Harness: the Kilo Code extension (kilocode.kilo-code) is not installed.")
    return
  }
  try {
    await git(["rev-parse", "--is-inside-work-tree"], cwd)
  } catch {
    const pick = await vscode.window.showWarningMessage(
      "Kilo Harness needs a git repository for checkpoints. Run 'git init' here?",
      "git init",
    )
    if (pick !== "git init") return
    await git(["init"], cwd)
  }
  warnIfEnvNotIgnored(cwd)
  const task = await pickTask(cwd)
  if (!task) return
  const verifyCommand = task.verify ?? cfg().get<string>("verifyCommand", "npm test --silent")
  try {
    await commitAll(cwd, `kilo-harness: checkpoint before ${task.id}`)
    const checkpoint = await git(["rev-parse", "HEAD"], cwd)
    await extCtx?.workspaceState.update("kiloHarness.lastCheckpoint", checkpoint)
    run = { taskId: task.id, checkpoint, startedAt: Date.now(), lastChange: Date.now(), changed: false, verifyCommand }
    out.appendLine(`\n=== ${task.id} === checkpoint ${checkpoint}`)
    await selectModel()
    await startInKilo(cwd, buildPrompt(task, verifyCommand))
    setStatus("waiting for agent")
    startWatching()
  } catch (e) {
    run = undefined
    setStatus("idle")
    vscode.window.showErrorMessage(`Kilo Harness: ${(e as Error).message}`)
  }
}

async function openTasksFile() {
  const cwd = root()
  if (!cwd) return
  const file = tasksFile(cwd)
  if (!fs.existsSync(file)) {
    fs.mkdirSync(path.dirname(file), { recursive: true })
    fs.writeFileSync(
      file,
      JSON.stringify(
        [
          {
            id: "add-validation",
            prompt: "Add input validation to the signup route and write tests for it.",
            verify: "npm test --silent",
          },
        ],
        null,
        2,
      ) + "\n",
    )
  }
  await vscode.window.showTextDocument(await vscode.workspace.openTextDocument(file))
}

let extCtx: vscode.ExtensionContext | undefined

export function activate(context: vscode.ExtensionContext) {
  extCtx = context
  status = vscode.window.createStatusBarItem(vscode.StatusBarAlignment.Left, 50)
  status.command = "kiloHarness.runTask"
  setStatus("idle", "Click to run a Kilo task")
  context.subscriptions.push(
    out,
    status,
    vscode.commands.registerCommand("kiloHarness.runTask", runTask),
    vscode.commands.registerCommand("kiloHarness.verify", async () => {
      stopWatching()
      await verify()
    }),
    vscode.commands.registerCommand("kiloHarness.revert", () => revert(false)),
    vscode.commands.registerCommand("kiloHarness.setModel", selectModel),
    vscode.commands.registerCommand("kiloHarness.openTasksFile", openTasksFile),
    { dispose: stopWatching },
  )
}

export function deactivate() {
  stopWatching()
}
