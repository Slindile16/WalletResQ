import { createHash, randomBytes, createCipheriv } from 'node:crypto';
import { Account, Client, ID, Query, TablesDB } from 'node-appwrite';

const DATABASE_ID = '6b3267bd002c3de55bc8';
const CONNECTIONS_TABLE_ID = 'gmail_connections';
const STATES_TABLE_ID = 'gmail_oauth_states';
const GOOGLE_REDIRECT_URI =
  'https://walletresq-gmail-oauth.fra.appwrite.run/oauth/callback';
const GMAIL_READONLY_SCOPE =
  'https://www.googleapis.com/auth/gmail.readonly';
const OAUTH_SCOPES = [
  'openid',
  'email',
  GMAIL_READONLY_SCOPE,
];
const STATE_TTL_MS = 10 * 60 * 1000;

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store',
      'pragma': 'no-cache',
    },
  });
}

function html(message, status = 200) {
  const safeMessage = String(message)
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');

  return new Response(
    `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>WalletResQ Gmail</title></head><body style="font-family:Arial,sans-serif;max-width:560px;margin:12vh auto;padding:24px;line-height:1.6;color:#173b30"><h2>WalletResQ</h2><p>${safeMessage}</p><p>You can close this page and return to WalletResQ.</p></body></html>`,
    {
      status,
      headers: {
        'content-type': 'text/html; charset=utf-8',
        'cache-control': 'no-store',
      },
    },
  );
}

function header(req, name) {
  const headers = req.headers ?? {};
  const key = Object.keys(headers).find(
    (candidate) => candidate.toLowerCase() === name.toLowerCase(),
  );
  return key ? headers[key] : undefined;
}

function createAdminClient(req) {
  const endpoint = process.env.APPWRITE_FUNCTION_API_ENDPOINT;
  const projectId = process.env.APPWRITE_FUNCTION_PROJECT_ID;
  // The callback is opened by Google's browser redirect on the function
  // domain, not by an authenticated Appwrite SDK call. Use a dedicated,
  // least-privilege server key for database access on that public callback.
  const apiKey =
    process.env.APPWRITE_SERVER_API_KEY ??
    header(req, 'x-appwrite-key');

  if (!endpoint || !projectId || !apiKey) {
    throw new Error('Function server credentials are unavailable.');
  }

  return new Client()
    .setEndpoint(endpoint)
    .setProject(projectId)
    .setKey(apiKey);
}

async function requireUser(req) {
  const jwt = header(req, 'x-appwrite-user-jwt');
  if (!jwt) {
    const error = new Error('Authentication is required.');
    error.status = 401;
    throw error;
  }

  const endpoint = process.env.APPWRITE_FUNCTION_API_ENDPOINT;
  const projectId = process.env.APPWRITE_FUNCTION_PROJECT_ID;
  if (!endpoint || !projectId) {
    throw new Error('Appwrite function configuration is incomplete.');
  }

  const client = new Client()
    .setEndpoint(endpoint)
    .setProject(projectId)
    .setJWT(jwt);
  const user = await new Account(client).get();
  return user;
}

function getTables(req) {
  return new TablesDB(createAdminClient(req));
}

async function findRowByField(tables, tableId, field, value) {
  const result = await tables.listRows({
    databaseId: DATABASE_ID,
    tableId,
    queries: [
      Query.equal(field, [value]),
      Query.limit(1),
    ],
  });
  return result.rows[0] ?? null;
}

function encryptRefreshToken(refreshToken) {
  const encodedKey = process.env.TOKEN_ENCRYPTION_KEY;
  if (!encodedKey) {
    throw new Error('Token encryption is not configured.');
  }

  const key = Buffer.from(encodedKey, 'base64');
  if (key.length !== 32) {
    throw new Error('Token encryption key must decode to 32 bytes.');
  }

  const iv = randomBytes(12);
  const cipher = createCipheriv('aes-256-gcm', key, iv);
  const ciphertext = Buffer.concat([
    cipher.update(refreshToken, 'utf8'),
    cipher.final(),
  ]);
  const tag = cipher.getAuthTag();

  return [
    'v1',
    iv.toString('base64url'),
    tag.toString('base64url'),
    ciphertext.toString('base64url'),
  ].join('.');
}

async function startOAuth(req) {
  const user = await requireUser(req);
  const tables = getTables(req);
  const state = randomBytes(32).toString('base64url');
  const stateHash = createHash('sha256').update(state).digest('hex');
  const now = Date.now();

  await tables.createRow({
    databaseId: DATABASE_ID,
    tableId: STATES_TABLE_ID,
    rowId: ID.unique(),
    data: {
      userId: user.$id,
      stateHash,
      createdAt: new Date(now).toISOString(),
      expiresAt: new Date(now + STATE_TTL_MS).toISOString(),
    },
  });

  const params = new URLSearchParams({
    client_id: process.env.GOOGLE_CLIENT_ID ?? '',
    redirect_uri: GOOGLE_REDIRECT_URI,
    response_type: 'code',
    scope: OAUTH_SCOPES.join(' '),
    access_type: 'offline',
    include_granted_scopes: 'true',
    prompt: 'consent select_account',
    state,
  });

  if (!process.env.GOOGLE_CLIENT_ID || !process.env.GOOGLE_CLIENT_SECRET) {
    throw new Error('Google OAuth credentials are not configured.');
  }

  return json({
    success: true,
    authorizationUrl:
      `https://accounts.google.com/o/oauth2/v2/auth?${params.toString()}`,
  });
}

async function getConnection(req, userId) {
  const tables = getTables(req);
  const row = await findRowByField(
    tables,
    CONNECTIONS_TABLE_ID,
    'userId',
    userId,
  );

  if (!row) {
    return json({ success: true, connected: false });
  }

  return json({
    success: true,
    connected: true,
    email: row.email,
    connectedAt: row.connectedAt,
  });
}

async function disconnectGmail(req, userId) {
  const tables = getTables(req);
  const row = await findRowByField(
    tables,
    CONNECTIONS_TABLE_ID,
    'userId',
    userId,
  );

  if (row) {
    await tables.deleteRow({
      databaseId: DATABASE_ID,
      tableId: CONNECTIONS_TABLE_ID,
      rowId: row.$id,
    });
  }

  return json({ success: true, connected: false });
}

async function consumeState(req, state) {
  if (!state || state.length > 256) return null;

  const tables = getTables(req);
  const stateHash = createHash('sha256').update(state).digest('hex');
  const row = await findRowByField(
    tables,
    STATES_TABLE_ID,
    'stateHash',
    stateHash,
  );

  if (!row) return null;

  // Delete before exchanging the code so the state cannot be replayed.
  await tables.deleteRow({
    databaseId: DATABASE_ID,
    tableId: STATES_TABLE_ID,
    rowId: row.$id,
  });

  const expiresAt = Date.parse(row.expiresAt);
  if (!Number.isFinite(expiresAt) || expiresAt < Date.now()) {
    return null;
  }

  return row;
}

async function handleOAuthCallback(req) {
  const stateRow = await consumeState(req, req.query?.state);
  if (!stateRow) {
    return html('This connection request has expired or is invalid. Please try connecting Gmail again.', 400);
  }

  if (req.query?.error) {
    return html('Gmail access was not granted. No Gmail connection was saved.', 400);
  }

  const code = req.query?.code;
  if (!code || typeof code !== 'string' || code.length > 4096) {
    return html('Google did not return a valid authorization code. Please try again.', 400);
  }

  const tokenResponse = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'content-type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      code,
      client_id: process.env.GOOGLE_CLIENT_ID ?? '',
      client_secret: process.env.GOOGLE_CLIENT_SECRET ?? '',
      redirect_uri: GOOGLE_REDIRECT_URI,
      grant_type: 'authorization_code',
    }),
  });

  const tokens = await tokenResponse.json();
  if (!tokenResponse.ok || !tokens.access_token) {
    return html('Google could not complete the connection. Please try again.', 400);
  }

  // Google may omit scope when the granted scopes exactly match the request.
  // Verify the access token directly in that case.
  let grantedScopeValue = tokens.scope;
  if (!grantedScopeValue) {
    const tokenInfoResponse = await fetch(
      `https://oauth2.googleapis.com/tokeninfo?access_token=${encodeURIComponent(tokens.access_token)}`,
    );
    const tokenInfo = await tokenInfoResponse.json();
    if (
      !tokenInfoResponse.ok ||
      tokenInfo.aud !== process.env.GOOGLE_CLIENT_ID
    ) {
      return html('Google could not verify the granted permissions. Please try again.', 400);
    }
    grantedScopeValue = tokenInfo.scope;
  }

  const grantedScopes = String(grantedScopeValue ?? '').split(/\\s+/);
  if (!grantedScopes.includes(GMAIL_READONLY_SCOPE)) {
    return html('Gmail read-only permission was not granted. No connection was saved.', 403);
  }

  const profileResponse = await fetch(
    'https://openidconnect.googleapis.com/v1/userinfo',
    { headers: { authorization: `Bearer ${tokens.access_token}` } },
  );
  const profile = await profileResponse.json();

  if (
    !profileResponse.ok ||
    !profile.email ||
    profile.email_verified !== true
  ) {
    return html('Google did not provide a verified email address. No connection was saved.', 400);
  }

  const tables = getTables(req);
  const existing = await findRowByField(
    tables,
    CONNECTIONS_TABLE_ID,
    'userId',
    stateRow.userId,
  );

  let encryptedRefreshToken;
  if (tokens.refresh_token) {
    encryptedRefreshToken = encryptRefreshToken(tokens.refresh_token);
  } else if (
    existing &&
    String(existing.email).toLowerCase() === String(profile.email).toLowerCase()
  ) {
    // Google may omit a refresh token on subsequent grants. Keep the existing
    // token only when the authorized Google account is the same account.
    encryptedRefreshToken = existing.encryptedRefreshToken;
  } else {
    return html('Google did not issue an offline refresh token. Please try connecting again and approve offline access.', 400);
  }

  const data = {
    userId: stateRow.userId,
    email: profile.email,
    encryptedRefreshToken,
    connectedAt: new Date().toISOString(),
  };

  if (existing) {
    await tables.updateRow({
      databaseId: DATABASE_ID,
      tableId: CONNECTIONS_TABLE_ID,
      rowId: existing.$id,
      data,
    });
  } else {
    await tables.createRow({
      databaseId: DATABASE_ID,
      tableId: CONNECTIONS_TABLE_ID,
      rowId: ID.unique(),
      data,
    });
  }

  return html('Your Gmail account has been connected successfully.');
}

export default async ({ req }) => {
  const path = String(req.path ?? '/').replace(/\/+$/, '') || '/';
  const method = String(req.method ?? 'GET').toUpperCase();

  try {
    if (method === 'GET' && path === '/') {
      return json({
        success: true,
        service: 'WalletResQ Gmail OAuth',
        status: 'configured',
      });
    }

    if (method === 'POST' && path === '/oauth/start') {
      return await startOAuth(req);
    }

    if (method === 'GET' && path === '/oauth/callback') {
      return await handleOAuthCallback(req);
    }

    if (method === 'GET' && path === '/oauth/status') {
      const user = await requireUser(req);
      return await getConnection(req, user.$id);
    }

    if (method === 'POST' && path === '/oauth/disconnect') {
      const user = await requireUser(req);
      return await disconnectGmail(req, user.$id);
    }

    return json({ success: false, message: 'Route not found.' }, 404);
  } catch (error) {
    const status = Number.isInteger(error?.status) ? error.status : 500;
    return json({
      success: false,
      message: status === 401
        ? 'Authentication is required. Please sign in again.'
        : 'The Gmail connection could not be completed. Please try again.',
    }, status);
  }
};
