/// 관리자 문의 목록 페이지.
///
/// 문의 본문과 이메일은 사용자가 보낸 값이므로 반드시 escapeHtml 을 거쳐야
/// 한다. 이 파일에서 사용자 값을 템플릿에 직접 넣는 곳이 없어야 한다.

import { escapeHtml, type FeedbackRow } from './feedback';
import type { RecipeTipRow } from './recipe_tips';

const STYLE = `
  :root { color-scheme: light dark; --bg: #faf8f5; --fg: #1c1b1a;
          --muted: #6b6560; --card: #fff; --line: #e6e0d8; --accent: #b5542a; }
  @media (prefers-color-scheme: dark) {
    :root { --bg: #1a1816; --fg: #f0ebe5; --muted: #9a938c;
            --card: #252220; --line: #38332e; --accent: #e08a5c; }
  }
  * { box-sizing: border-box; }
  body { margin: 0; padding: 24px 16px 64px; background: var(--bg);
         color: var(--fg); font: 15px/1.6 -apple-system, BlinkMacSystemFont,
         'Segoe UI', 'Noto Sans KR', sans-serif; }
  .wrap { max-width: 760px; margin: 0 auto; }
  h1 { font-size: 20px; margin: 0 0 4px; }
  .count { color: var(--muted); font-size: 14px; margin-bottom: 20px; }
  .item { background: var(--card); border: 1px solid var(--line);
          border-radius: 10px; padding: 14px 16px; margin-bottom: 12px; }
  .meta { display: flex; flex-wrap: wrap; gap: 10px; align-items: center;
          color: var(--muted); font-size: 13px; margin-bottom: 8px; }
  .msg { white-space: pre-wrap; word-break: break-word; }
  .email { color: var(--accent); word-break: break-all; }
  .tag { border: 1px solid var(--line); border-radius: 99px;
         padding: 1px 8px; font-size: 12px; }
  .recipe { font-weight: 600; color: var(--fg); }
  .newreq { color: var(--accent); font-weight: 600; }
  .credit { color: var(--muted); font-size: 13px; margin-top: 8px; }
  .nav { display: flex; gap: 8px; margin-bottom: 20px; }
  .nav a { text-decoration: none; color: var(--muted); font-size: 14px;
           border: 1px solid var(--line); border-radius: 99px;
           padding: 4px 12px; }
  .nav a.on { color: var(--fg); border-color: var(--fg); }
  .empty { color: var(--muted); text-align: center; padding: 48px 0; }
`;


/// 문의함과 훈수함을 오가는 링크.
function navBar(current: 'feedback' | 'tips'): string {
  const feedback = current === 'feedback' ? ' class="on"' : '';
  const tips = current === 'tips' ? ' class="on"' : '';
  return `<div class="nav"><a href="/admin/feedback"${feedback}>문의</a>`
    + `<a href="/admin/tips"${tips}>훈수</a></div>`;
}

export function renderFeedbackPage(rows: FeedbackRow[]): string {
  const items = rows
    .map((row) => {
      const meta = [
        `<span>#${row.id}</span>`,
        `<span>${escapeHtml(row.created_at)}</span>`,
        row.platform ? `<span class="tag">${escapeHtml(row.platform)}</span>` : '',
        row.app_version
          ? `<span class="tag">v${escapeHtml(row.app_version)}</span>`
          : '',
        row.email
          ? `<span class="email">${escapeHtml(row.email)}</span>`
          : '<span>연락처 없음</span>',
      ]
        .filter(Boolean)
        .join('');
      return `<div class="item"><div class="meta">${meta}</div>`
        + `<div class="msg">${escapeHtml(row.message)}</div></div>`;
    })
    .join('');

  const body = rows.length
    ? items
    : '<div class="empty">아직 들어온 문의가 없어요.</div>';

  return `<!doctype html><html lang="ko"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex, nofollow">
<title>술장고 문의</title><style>${STYLE}</style></head>
<body><div class="wrap"><h1>문의함</h1>
<div class="count">최근 ${rows.length}건</div>
${navBar('feedback')}${body}</div></body></html>`;
}

/// 레시피 훈수 목록. 레시피 이름과 제보자 이름도 사용자가 보낸 값이므로
/// 본문과 똑같이 이스케이프를 거쳐야 한다.
export function renderRecipeTipsPage(rows: RecipeTipRow[]): string {
  const items = rows
    .map((row) => {
      // 레시피를 지목하지 않았으면 새 레시피 요청이다.
      const target = row.recipe_name
        ? `<span class="recipe">${escapeHtml(row.recipe_name)}</span>`
        : '<span class="newreq">새 레시피 요청</span>';

      const meta = [
        `<span>#${row.id}</span>`,
        `<span>${escapeHtml(row.created_at)}</span>`,
        target,
        row.platform ? `<span class="tag">${escapeHtml(row.platform)}</span>` : '',
        row.app_version
          ? `<span class="tag">v${escapeHtml(row.app_version)}</span>`
          : '',
      ]
        .filter(Boolean)
        .join('');

      const credit = row.credit_name
        ? `<div class="credit">반영 시 이름: ${escapeHtml(row.credit_name)}</div>`
        : '';

      return `<div class="item"><div class="meta">${meta}</div>`
        + `<div class="msg">${escapeHtml(row.message)}</div>${credit}</div>`;
    })
    .join('');

  const body = rows.length
    ? items
    : '<div class="empty">아직 들어온 훈수가 없어요.</div>';

  return `<!doctype html><html lang="ko"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex, nofollow">
<title>술장고 훈수</title><style>${STYLE}</style></head>
<body><div class="wrap"><h1>훈수함</h1>
<div class="count">최근 ${rows.length}건</div>
${navBar('tips')}${body}</div></body></html>`;
}
