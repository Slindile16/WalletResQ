# WalletResQ Gmail OAuth setup

This function implements the Gmail account-linking backend. It does not yet import messages or save subscription records.

## Existing resources

- Function ID: `walletresq-gmail-oauth`
- Function domain: `https://walletresq-gmail-oauth.fra.appwrite.run`
- Database ID: `6b3267bd002c3de55bc8`
- Connections table ID: `gmail_connections`

## Create the OAuth state table

In Appwrite Console → Databases → WalletResQ database, create a table:

- Table name: `gmail_oauth_states`
- Table ID: `gmail_oauth_states`

Add these columns (all required, Array off):

| Column | Type | Size |
|---|---|---:|
| `userId` | String | 36 |
| `stateHash` | String | 64 |
| `createdAt` | DateTime | — |
| `expiresAt` | DateTime | — |

Add a **unique ascending index** named `stateHash_unique` on `stateHash`.

Do not grant row access to All users or All guests. The function uses its scoped ephemeral Appwrite API key for server-side row access.

## Confirm the existing gmail_connections table

The function expects these existing required columns:

- `userId` — String (36), unique ascending index on `userId`
- `email` — String (255)
- `encryptedRefreshToken` — String (2048)
- `connectedAt` — DateTime

Do not expose this table to guest or all-user reads. The encrypted token must only be handled by the function.

## Function settings

- Runtime: Node.js 22
- Entrypoint: `index.js`
- Build command: `npm install`
- Execute access: Any (the function checks the authenticated Appwrite user JWT itself)
- Scopes: `rows.read`, `rows.write`
- Function environment variables required in Appwrite:
  - `GOOGLE_CLIENT_ID`
  - `GOOGLE_CLIENT_SECRET` (Secret)
  - `TOKEN_ENCRYPTION_KEY` (Secret; Base64-encoded 32-byte key)
  - `APPWRITE_SERVER_API_KEY` (Secret; dedicated API key with only `rows.read` and `rows.write` scopes)

The server API key is used by the public Google callback because that browser redirect does not carry an Appwrite function execution key. Never put any of these secrets in Flutter, Git, logs, or support messages.

After changing function environment variables, create a new deployment so the updated values are available to the running function.

## Google OAuth client

The Google Web OAuth client must include this exact authorized redirect URI:

`https://walletresq-gmail-oauth.fra.appwrite.run/oauth/callback`

The consent screen must include the Gmail read-only scope:
`https://www.googleapis.com/auth/gmail.readonly`

Testing-mode Google accounts must be listed as test users.

## HTTP routes

All app-originated routes require an authenticated Appwrite session. The Flutter Appwrite SDK automatically forwards the caller's JWT when it invokes the function.

- `POST /oauth/start` — creates a random, hashed, ten-minute one-time state and returns the Google authorization URL.
- `GET /oauth/callback` — consumes the state, exchanges the authorization code, verifies the Google email, and encrypts/stores the refresh token using AES-256-GCM.
- `GET /oauth/status` — returns connection status and email only.
- `POST /oauth/disconnect` — deletes the stored connection and encrypted refresh token.

The callback never returns OAuth tokens. A reconnect without a new refresh token retains the existing token only when the Google account is unchanged.

## Important privacy boundary

This is account linking only. The current code does not fetch Gmail message bodies. When message import is added, it must fetch only relevant messages, avoid persisting original message bodies, parse locally where practical, and keep the existing user review-before-save step.
