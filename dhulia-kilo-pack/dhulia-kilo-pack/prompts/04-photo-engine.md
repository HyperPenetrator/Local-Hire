# Prompt 04: Photo engine

**Goal:** safe, small, free photo handling, ready for the profile editor to use.

## Before you start (human steps)
None.

## Paste into Kilo
```text
Read AGENTS.md, docs/05-photos.md, docs/03-data-model-rules.md and docs/04-offline.md (3.1.3). Add image_picker and flutter_image_compress (exact pinned versions). Do ONLY this step.

1. PhotoRepository (abstract, domain) with a Firestore implementation and a fake. Operations: addPhoto, deletePhoto, reorderPhotos, watchPhotos(artistId), setCover. Photos live at artists/{uid}/photos/{photoId} with fields order, thumb (bytes), full (bytes), createdAt. The cover's thumbnail is also copied to coverThumb on the artist document in the same batched write. Photo ids are client-generated UUIDs.
2. PhotoCompressor: from a picked image produce (a) full-size at most 1024 px on the longest side and at most 120 KB (WebP, start around quality 70 and step down), and (b) a thumbnail at most 320 px and 15 KB. EXIF must be stripped (re-encode with EXIF kept off). If the full-size image cannot get under 150 KB, fail with a localised message before any write.
3. PhotoPicker wrapper around image_picker using the Android photo picker, gallery only. Do NOT request camera or storage permissions.
4. A reusable PhotoGridEditor widget (4 slots, Add tile, drag to reorder, delete, per-photo save state using SyncChip). Do not wire it into a full screen yet; give it a small demo route used only in debug builds.
5. Firestore rules for the photos subcollection: only the owning artist can write; at most 4 photo documents per artist; full must be 150 KB or less; anyone signed in can read. Add rules tests for each of these.
6. Tests: A3, A4, A5, A13 (docs/04-offline.md) and P1, P2, P3, P4, P5 (docs/05-photos.md).

Run flutter analyze, flutter test and the rules tests until clean. Summarise.
```

## Check yourself
- On a real phone, add 4 photos from the gallery: each is small, the 5th is blocked.
- Airplane mode: add a photo, turn data back on, it appears as synced.
- Firestore console: one photo document is about 135 KB or less.

## Commit message
`feat: photo engine (compress, PhotoRepository, rules)`
