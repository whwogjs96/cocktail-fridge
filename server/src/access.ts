/// Cloudflare Access 로 들어온 요청인지 확인한다.
///
/// Access 를 켜면 Cloudflare 가 로그인한 사용자의 신원을 서명된 토큰으로 만들어
/// `cf-access-jwt-assertion` 헤더에 담아 보낸다.
///
/// 중요한 점은 헤더가 "있는지"만 보면 안 된다는 것이다. Worker 의
/// workers.dev 주소로 직접 요청하면 Access 를 거치지 않으므로, 아무나 헤더를
/// 지어내 붙일 수 있다. 그래서 서명·발급자·대상을 모두 검증한다.

import { createRemoteJWKSet, jwtVerify } from 'jose';

export interface AccessConfig {
  /// 예: https://<팀이름>.cloudflareaccess.com
  teamDomain?: string;
  /// Access 애플리케이션의 AUD 태그.
  policyAud?: string;
}

export type AccessResult =
  | { ok: true; email: string | null }
  | { ok: false; reason: 'not_configured' | 'no_token' | 'invalid_token' };

/// JWKS 는 매 요청 새로 받지 않고 팀 도메인별로 재사용한다. jose 가 키를
/// 캐시하므로 같은 객체를 써야 의미가 있다.
const jwksCache = new Map<string, ReturnType<typeof createRemoteJWKSet>>();

function jwksFor(teamDomain: string) {
  const cached = jwksCache.get(teamDomain);
  if (cached) return cached;
  const jwks = createRemoteJWKSet(
    new URL('/cdn-cgi/access/certs', teamDomain),
  );
  jwksCache.set(teamDomain, jwks);
  return jwks;
}

/// 설정이 빠졌으면 통과시키지 않는다. 설정을 잊은 채 배포했을 때 문의함이
/// 열린 상태로 있는 것이 가장 위험하다.
export async function verifyAccess(
  token: string | null | undefined,
  config: AccessConfig,
): Promise<AccessResult> {
  const { teamDomain, policyAud } = config;
  if (!teamDomain || !policyAud) {
    return { ok: false, reason: 'not_configured' };
  }
  if (!token) {
    return { ok: false, reason: 'no_token' };
  }

  try {
    const { payload } = await jwtVerify(token, jwksFor(teamDomain), {
      issuer: teamDomain,
      audience: policyAud,
    });
    // 신원은 검증된 토큰 안에서만 읽는다. Cf-Access-Authenticated-User-Email
    // 헤더는 서명이 보호하지 않으므로 믿을 수 없다.
    const email = typeof payload.email === 'string' ? payload.email : null;
    return { ok: true, email };
  } catch {
    // 토큰 내용이나 실패 사유를 밖으로 내보내지 않는다.
    return { ok: false, reason: 'invalid_token' };
  }
}
