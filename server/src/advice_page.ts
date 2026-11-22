/// 관리자 훈수 목록 페이지. 모든 사용자 입력은 escapeHtml 을 거친다.

import { type AdviceRow } from './advice';
import { escapeHtml } from './feedback';

const STYLE = `
  :root { color-scheme: light dark; --bg: #f6f8f7; --fg: #17211c;
          --muted: #66736c; --card: #fff; --line: #dce5e0; --accent: #256a4b; }
  @media (prefers-color-scheme: dark) {
    :root { --bg: #141916; --fg: #eef4f0; --muted: #98a59e;
            --card: #202722; --line: #354039; --accent: #72c99c; }
  }
  * { box-sizing: border-box; }
  body { margin: 0; padding: 24px 16px 64px; background: var(--bg);
         color: var(--fg); font: 15px/1.6 -apple-system, BlinkMacSystemFont,
         'Segoe UI', 'Noto Sans KR', sans-serif; }
  .wrap { max-width: 820px; margin: 0 auto; }
  h1 { font-size: 20px; margin: 0; }
  nav { display: flex; gap: 14px; margin: 6px 0 18px; font-size: 14px; }
  nav a { color: var(--accent); }
  .count { color: var(--muted); font-size: 14px; margin-bottom: 20px; }
  .item { background: var(--card); border: 1px solid var(--line);
          border-radius: 8px; padding: 14px 16px; margin-bottom: 12px; }
  .target { font-weight: 750; margin-bottom: 8px; }
  .meta { display: flex; flex-wrap: wrap; gap: 10px; align-items: center;
          color: var(--muted); font-size: 13px; margin-bottom: 8px; }
  .msg { white-space: pre-wrap; word-break: break-word; }
  .email { color: var(--accent); word-break: break-all; }
  .tag { border: 1px solid var(--line); border-radius: 99px;
         padding: 1px 8px; font-size: 12px; }
  .request { color: var(--accent); border-color: var(--accent); }
  .empty { color: var(--muted); text-align: center; padding: 48px 0; }
`;

export function renderAdvicePage(rows: AdviceRow[]): string {
  const items = rows
    .map((row) => {
      const meta = [
        `<span>#${row.id}</span>`,
        `<span>${escapeHtml(row.created_at)}</span>`,
        row.kind === 'recipe_request'
          ? '<span class="tag request">추가 요청</span>'
          : '<span class="tag">레시피 수정</span>',
        row.platform ? `<span class="tag">${escapeHtml(row.platform)}</span>` : '',
        row.app_version
          ? `<span class="tag">v${escapeHtml(row.app_version)}</span>`
          : '',
        row.email
          ? `<span class="email">${escapeHtml(row.email)}</span>`
          : '<span>연락처 없음</span>',
      ].filter(Boolean).join('');
      const recipeId = row.recipe_id
        ? ` <span class="tag">${escapeHtml(row.recipe_id)}</span>`
        : '';
      return `<div class="item"><div class="target">${escapeHtml(row.recipe_name)}`
        + `${recipeId}</div><div class="meta">${meta}</div>`
        + `<div class="msg">${escapeHtml(row.message)}</div></div>`;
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
<nav><a href="/admin/feedback">문의함</a><strong>훈수함</strong></nav>
<div class="count">최근 ${rows.length}건</div>${body}</div></body></html>`;
}
