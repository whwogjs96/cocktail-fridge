import { createRemoteJWKSet, jwtVerify, type JWTPayload } from 'jose';

export type AuthProvider = 'google' | 'apple';

export interface UserAuthEnv {
  USER_DB?: D1Database;
  GOOGLE_CLIENT_IDS?: string;
  APPLE_CLIENT_IDS?: string;
}

export interface AuthenticatedUser {
  id: string;
  email: string | null;
  provider: AuthProvider;
  tokenHash: string;
}

export type AuthResult =
  | { ok: true; user: AuthenticatedUser }
  | { ok: false; status: 401 | 503; error: string };

export interface SocialCredentialInput {
  provider?: unknown;
  idToken?: unknown;
  nonce?: unknown;
  consentVersion?: unknown;
}

const googleJwks = createRemoteJWKSet(
  new URL('https://www.googleapis.com/oauth2/v3/certs'),
);
const appleJwks = createRemoteJWKSet(
  new URL('https://appleid.apple.com/auth/keys'),
);

const sessionLifetimeMs = 30 * 24 * 60 * 60 * 1000;

function configuredAudiences(value: string | undefined): string[] {
  return (value ?? '')
    .split(',')
    .map((item) => item.trim())
    .filter((item) => item.length > 0);
}

async function verifySocialToken(
  input: SocialCredentialInput,
  env: UserAuthEnv,
): Promise<{ provider: AuthProvider; subject: string; email: string | null }> {
  const provider = input.provider;
  const idToken = input.idToken;
  if ((provider !== 'google' && provider !== 'apple') || typeof idToken !== 'string') {
    throw new Error('invalid_credential');
  }

  let payload: JWTPayload;
  if (provider === 'google') {
    const audience = configuredAudiences(env.GOOGLE_CLIENT_IDS);
    if (audience.length === 0) throw new Error('auth_not_configured');
    ({ payload } = await jwtVerify(idToken, googleJwks, {
      issuer: ['https://accounts.google.com', 'accounts.google.com'],
      audience,
    }));
  } else {
    const audience = configuredAudiences(env.APPLE_CLIENT_IDS);
    if (audience.length === 0) throw new Error('auth_not_configured');
    ({ payload } = await jwtVerify(idToken, appleJwks, {
      issuer: 'https://appleid.apple.com',
      audience,
    }));
    if (typeof input.nonce !== 'string' || payload.nonce !== input.nonce) {
      throw new Error('invalid_credential');
    }
  }

  if (typeof payload.sub !== 'string' || payload.sub.length === 0) {
    throw new Error('invalid_credential');
  }
  return {
    provider,
    subject: payload.sub,
    email: typeof payload.email === 'string' ? payload.email : null,
  };
}

function randomToken(): string {
  const bytes = crypto.getRandomValues(new Uint8Array(32));
  return btoa(String.fromCharCode(...bytes))
    .replaceAll('+', '-')
    .replaceAll('/', '_')
    .replaceAll('=', '');
}

async function sha256(value: string): Promise<string> {
  const digest = await crypto.subtle.digest(
    'SHA-256',
    new TextEncoder().encode(value),
  );
  return Array.from(new Uint8Array(digest))
    .map((byte) => byte.toString(16).padStart(2, '0'))
    .join('');
}

export async function createUserSession(
  env: UserAuthEnv,
  input: SocialCredentialInput,
): Promise<{
  accessToken: string;
  expiresAt: string;
  user: { id: string; email: string | null; provider: AuthProvider };
}> {
  const db = env.USER_DB;
  if (!db) throw new Error('auth_unavailable');
  if (input.consentVersion !== 1) throw new Error('consent_required');

  const identity = await verifySocialToken(input, env);
  const now = new Date().toISOString();
  let row = await db
    .prepare(
      `SELECT u.id, u.email
       FROM user_identities i
       JOIN users u ON u.id = i.user_id
       WHERE i.provider = ? AND i.provider_subject = ?`,
    )
    .bind(identity.provider, identity.subject)
    .first<{ id: string; email: string | null }>();

  if (!row) {
    const userId = crypto.randomUUID();
    try {
      await db.batch([
        db.prepare(
          `INSERT INTO users (
             id, email, created_at, last_login_at,
             privacy_consent_version, privacy_consented_at
           ) VALUES (?, ?, ?, ?, 1, ?)`,
        ).bind(userId, identity.email, now, now, now),
        db.prepare(
          `INSERT INTO user_identities (
             provider, provider_subject, user_id, email, created_at
           ) VALUES (?, ?, ?, ?, ?)`,
        ).bind(identity.provider, identity.subject, userId, identity.email, now),
      ]);
      row = { id: userId, email: identity.email };
    } catch {
      // Another request may have created the same provider identity first.
      row = await db
        .prepare(
          `SELECT u.id, u.email
           FROM user_identities i
           JOIN users u ON u.id = i.user_id
           WHERE i.provider = ? AND i.provider_subject = ?`,
        )
        .bind(identity.provider, identity.subject)
        .first<{ id: string; email: string | null }>();
      if (!row) throw new Error('session_creation_failed');
    }
  } else {
    await db.batch([
      db.prepare(
        `UPDATE users
         SET email = COALESCE(?, email), last_login_at = ?,
             privacy_consent_version = 1, privacy_consented_at = ?
         WHERE id = ?`,
      ).bind(identity.email, now, now, row.id),
      db.prepare(
        `UPDATE user_identities SET email = COALESCE(?, email)
         WHERE provider = ? AND provider_subject = ?`,
      ).bind(identity.email, identity.provider, identity.subject),
    ]);
  }

  const accessToken = randomToken();
  const tokenHash = await sha256(accessToken);
  const expiresAt = new Date(Date.now() + sessionLifetimeMs).toISOString();
  await db.prepare(
    `INSERT INTO user_sessions (
       token_hash, user_id, provider, created_at, expires_at
     ) VALUES (?, ?, ?, ?, ?)`,
  ).bind(tokenHash, row.id, identity.provider, now, expiresAt).run();

  return {
    accessToken,
    expiresAt,
    user: { id: row.id, email: identity.email ?? row.email, provider: identity.provider },
  };
}

export async function authenticateUser(
  authorization: string | null | undefined,
  env: UserAuthEnv,
): Promise<AuthResult> {
  const db = env.USER_DB;
  if (!db) return { ok: false, status: 503, error: 'auth_unavailable' };
  if (!authorization?.startsWith('Bearer ')) {
    return { ok: false, status: 401, error: 'unauthorized' };
  }
  const rawToken = authorization.slice('Bearer '.length).trim();
  if (!rawToken) return { ok: false, status: 401, error: 'unauthorized' };

  const tokenHash = await sha256(rawToken);
  const row = await db.prepare(
    `SELECT u.id, u.email, s.provider
     FROM user_sessions s
     JOIN users u ON u.id = s.user_id
     WHERE s.token_hash = ? AND s.expires_at > ?`,
  ).bind(tokenHash, new Date().toISOString()).first<{
    id: string;
    email: string | null;
    provider: AuthProvider;
  }>();
  if (!row) return { ok: false, status: 401, error: 'unauthorized' };

  return {
    ok: true,
    user: { id: row.id, email: row.email, provider: row.provider, tokenHash },
  };
}

export async function revokeSession(db: D1Database, tokenHash: string): Promise<void> {
  await db.prepare('DELETE FROM user_sessions WHERE token_hash = ?').bind(tokenHash).run();
}

export async function deleteExpiredSessions(db: D1Database): Promise<void> {
  await db.prepare('DELETE FROM user_sessions WHERE expires_at <= ?')
    .bind(new Date().toISOString())
    .run();
}
