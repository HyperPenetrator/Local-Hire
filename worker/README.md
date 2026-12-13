# Dhulia Push Worker

This Cloudflare Worker sends free push notifications via Firebase Cloud Messaging (FCM).
The Worker runs on Cloudflare's free plan, which requires no card.

## Deploy Steps

1. Install Wrangler (Cloudflare CLI):
   ```bash
   npm install -g wrangler
   ```

2. Login to Cloudflare:
   ```bash
   wrangler login
   ```

3. Deploy the worker:
   ```bash
   wrangler publish
   ```

## Required Secrets

Set these secrets in your Cloudflare dashboard or via Wrangler:

```bash
# Service account JSON for Firestore REST API and FCM token generation
wrangler secret put SERVICE_ACCOUNT_JSON

# Firebase project ID (plain variable, not a secret)
wrangler secret put PROJECT_ID
```

The `SERVICE_ACCOUNT_JSON` must be a valid Firebase service account JSON with the following scopes:
- Firestore REST API access
- OAuth2 token exchange for FCM

## Development

```bash
# Run tests
npm test

# Start local development server
wrangler dev
```

## Configuration

The worker expects the following environment variables:
- `PROJECT_ID`: Your Firebase project ID
- `SERVICE_ACCOUNT_JSON`: Firebase service account JSON key

These should NOT be committed to the repository. Add `worker/.dev.vars` to `.gitignore`.

## Worker API

### POST /notify

**Request body:**
```json
{
  "bookingId": "string",
  "event": "new_request|accepted|declined|counter_offer|cancelled|completed"
}

**Authorization header:**
`Authorization: Bearer <firebase_id_token>`

**Response:**
- `200`: `{ success: true }`
- `401`: Missing or invalid ID token
- `403`: Caller is not a party to the booking
- `400`: Event not valid for booking's current status
- `429`: Rate limit exceeded (30 calls per user per hour)
- `502`: FCM error