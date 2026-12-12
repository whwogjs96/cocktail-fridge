const EFFECTIVE_DATE = '2026년 12월 12일';

/// 앱과 스토어에서 함께 사용하는 공개 개인정보처리방침 페이지.
/// 실제 수집 항목이나 인프라가 바뀌면 이 문서도 같은 배포에서 갱신한다.
export function renderPrivacyPolicyPage(): string {
  return `<!doctype html>
<html lang="ko">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="description" content="술장고 개인정보처리방침">
  <link rel="canonical" href="https://cocktail-fridge-api.whwogjs96.workers.dev/privacy">
  <title>술장고 개인정보처리방침</title>
  <style>
    :root {
      color-scheme: light dark;
      --background: #f7f8f7;
      --surface: #ffffff;
      --text: #1d2521;
      --muted: #59645e;
      --line: #dce3df;
      --accent: #087f5b;
      --accent-soft: #e8f5ef;
      --notice: #fff8dc;
      --notice-line: #ead78c;
    }
    * { box-sizing: border-box; }
    html { scroll-behavior: smooth; }
    body {
      margin: 0;
      background: var(--background);
      color: var(--text);
      font-family: -apple-system, BlinkMacSystemFont, "Apple SD Gothic Neo",
        "Noto Sans KR", "Malgun Gothic", sans-serif;
      font-size: 16px;
      line-height: 1.75;
      letter-spacing: 0;
      word-break: keep-all;
      overflow-wrap: anywhere;
    }
    a { color: var(--accent); text-underline-offset: 3px; }
    header {
      background: #12372b;
      color: #ffffff;
      padding: 52px 20px 44px;
    }
    header > div, main { width: min(100%, 880px); margin: 0 auto; }
    h1 { margin: 0 0 12px; font-size: clamp(28px, 5vw, 40px); line-height: 1.3; }
    header p { margin: 0; color: #dcebe5; }
    main { padding: 32px 20px 72px; }
    .summary, .notice {
      padding: 20px;
      border: 1px solid var(--line);
      border-radius: 8px;
      background: var(--surface);
    }
    .summary { border-left: 4px solid var(--accent); }
    .summary strong { display: block; margin-bottom: 6px; }
    nav {
      margin: 24px 0 40px;
      padding: 20px;
      border-bottom: 1px solid var(--line);
    }
    nav strong { display: block; margin-bottom: 8px; }
    nav ol { margin: 0; padding-left: 22px; columns: 2; column-gap: 36px; }
    nav li { break-inside: avoid; margin: 3px 0; }
    section { padding: 28px 0; border-top: 1px solid var(--line); }
    section:first-of-type { border-top: 0; }
    h2 { margin: 0 0 14px; font-size: 22px; line-height: 1.45; }
    h3 { margin: 22px 0 8px; font-size: 17px; }
    p { margin: 10px 0; }
    ul, ol { padding-left: 24px; }
    li + li { margin-top: 6px; }
    .table-wrap { overflow-x: auto; margin: 16px 0; }
    table { width: 100%; min-width: 680px; border-collapse: collapse; background: var(--surface); }
    th, td { padding: 12px 14px; border: 1px solid var(--line); text-align: left; vertical-align: top; }
    th { background: var(--accent-soft); font-weight: 700; }
    .notice { margin-top: 16px; background: var(--notice); border-color: var(--notice-line); }
    .contact { padding: 18px 20px; border-left: 4px solid var(--accent); background: var(--surface); }
    .effective { margin-top: 32px; font-weight: 700; }
    footer { border-top: 1px solid var(--line); padding: 24px 20px 40px; color: var(--muted); text-align: center; }
    @media (max-width: 640px) {
      header { padding-top: 38px; }
      nav ol { columns: 1; }
      body { word-break: normal; }
    }
    @media (prefers-color-scheme: dark) {
      :root {
        --background: #111714;
        --surface: #18201c;
        --text: #eef4f0;
        --muted: #b4c0b9;
        --line: #35423b;
        --accent: #70d6ad;
        --accent-soft: #203b30;
        --notice: #332f1f;
        --notice-line: #665a2e;
      }
      header { background: #0b2b20; }
    }
    @media print {
      body { background: #fff; color: #000; font-size: 12px; }
      header { background: none; color: #000; padding: 20px 0; }
      header p { color: #333; }
      nav { display: none; }
      main { width: 100%; padding: 0; }
      section { break-inside: avoid; }
    }
  </style>
</head>
<body>
  <header>
    <div>
      <h1>술장고 개인정보처리방침</h1>
      <p>시행일 ${EFFECTIVE_DATE} · 운영자 조재헌</p>
    </div>
  </header>
  <main>
    <div class="summary">
      <strong>먼저 알려드립니다</strong>
      술장고는 로그인 없이 사용할 수 있으며, 이 경우 내 술장과 좋아요, 사진은 사용자의 기기에만 저장합니다.
      사용자가 선택적으로 소셜 로그인하고 ‘지금 백업’을 누른 경우에만 해당 데이터와 사진을 서버에 저장합니다.
      서버 백업과 계정은 앱에서 언제든 삭제할 수 있습니다.
    </div>

    <p>술장고 운영자 조재헌(이하 “운영자”)은 정보주체의 자유와 권리 보호를 위해
      「개인정보 보호법」과 관계 법령을 준수하여 개인정보를 적법하게 처리하고 안전하게 관리합니다.
      운영자는 같은 법 제30조에 따라 개인정보 처리 기준과 정보주체의 권리 행사 방법을 안내하고,
      관련 고충을 신속하고 원활하게 처리하기 위해 다음과 같이 개인정보처리방침을 수립·공개합니다.</p>

    <nav aria-label="목차">
      <strong>목차</strong>
      <ol>
        <li><a href="#purpose">처리 목적·항목·보유기간</a></li>
        <li><a href="#collection">수집 방법</a></li>
        <li><a href="#children">만 14세 미만 아동</a></li>
        <li><a href="#destruction">파기 절차와 방법</a></li>
        <li><a href="#third-party">제3자 제공</a></li>
        <li><a href="#outsourcing">처리위탁과 국외 이전</a></li>
        <li><a href="#automatic">자동 수집 장치</a></li>
        <li><a href="#safety">안전성 확보조치</a></li>
        <li><a href="#rights">정보주체의 권리</a></li>
        <li><a href="#officer">보호책임자와 문의처</a></li>
        <li><a href="#remedy">권익침해 구제방법</a></li>
        <li><a href="#changes">방침 변경</a></li>
      </ol>
    </nav>

    <section id="purpose">
      <h2>1. 개인정보의 처리 목적, 처리 항목 및 보유기간</h2>
      <p>운영자는 아래 목적에 필요한 범위에서만 개인정보를 처리합니다. 처리 목적이 변경되는 경우에는
        관계 법령에 따라 필요한 조치를 하고 이 방침에 반영합니다.</p>
      <div class="table-wrap">
        <table>
          <thead><tr><th>구분</th><th>처리 목적</th><th>처리 항목</th><th>보유·이용기간</th></tr></thead>
          <tbody>
            <tr>
              <td>문의하기</td>
              <td>문의 확인, 답변, 서비스 개선, 반복 전송 방지</td>
              <td><strong>필수:</strong> 문의 내용, 앱이 생성한 임의의 기기 식별자, 플랫폼<br>
                <strong>선택:</strong> 이메일 주소<br><strong>자동 포함 가능:</strong> 앱 버전</td>
              <td>접수일로부터 1년</td>
            </tr>
            <tr>
              <td>훈수두기</td>
              <td>레시피 오류 검토, 레시피 추가 요청 처리, 반복 전송 방지</td>
              <td><strong>필수:</strong> 요청 종류, 레시피 식별자·이름 또는 추가 요청 항목, 작성 내용,
                앱이 생성한 임의의 기기 식별자, 플랫폼<br><strong>선택:</strong> 이메일 주소<br>
                <strong>자동 포함 가능:</strong> 앱 버전</td>
              <td>접수일로부터 1년</td>
            </tr>
            <tr>
              <td>소셜 로그인</td>
              <td>사용자 식별, 로그인 세션 유지, 서버 백업 소유자 확인</td>
              <td><strong>필수:</strong> 로그인 제공자, 제공자가 발급한 사용자 식별값, 내부 사용자 ID,
                로그인·동의 시각<br><strong>제공되는 경우:</strong> 이메일 주소<br>
                <strong>보안 정보:</strong> 해시 처리된 세션 토큰</td>
              <td>계정 삭제 시까지. 로그인 세션은 발급일로부터 30일 또는 로그아웃 시까지</td>
            </tr>
            <tr>
              <td>클라우드 백업</td>
              <td>내 술장과 좋아요 백업, 다른 기기에서 복원</td>
              <td>보유 재료·술의 식별자, 제품명, 도수, 메모, 추가일, 좋아요한 레시피 식별자,
                사용자가 직접 등록한 사진, 백업 생성·수정 시각</td>
              <td>사용자가 서버 백업 또는 계정을 삭제할 때까지. 새 백업 시 기존 백업을 교체</td>
            </tr>
          </tbody>
        </table>
      </div>
      <h3>로그인하지 않거나 백업하지 않은 데이터</h3>
      <p>내 술장에 등록한 재료와 술, 도수·메모, 사용자가 촬영하거나 선택한 사진, 좋아요 정보는
        기본적으로 사용자의 기기에 저장됩니다. 소셜 로그인은 선택 사항이며, 로그인한 뒤 사용자가
        ‘지금 백업’을 실행하기 전에는 운영자 서버로 전송하지 않습니다. 기기에서 항목을 삭제하거나
        앱을 제거하면 함께 삭제될 수 있으며, 운영체제의 기기 백업에는 해당 사업자의 정책이 적용됩니다.</p>
      <h3>서비스 접속 과정에서 처리될 수 있는 정보</h3>
      <p>앱이 레시피 카탈로그를 동기화하거나 문의·훈수를 전송할 때 IP 주소, 접속 시각, 통신 환경 정보가
        Cloudflare의 네트워크 보안과 서비스 제공을 위해 일시적으로 처리될 수 있습니다. 운영자는 이를
        광고나 사용자 행동 분석에 이용하지 않으며 별도 데이터베이스에 저장하지 않습니다.</p>
    </section>

    <section id="collection">
      <h2>2. 개인정보의 수집 방법</h2>
      <ul>
        <li>사용자가 앱의 ‘문의하기’ 또는 ‘훈수두기’ 화면에서 내용을 작성하고 전송할 때 수집합니다.</li>
        <li>사용자가 개인정보 처리와 국외 이전에 동의한 뒤 Google 또는 Apple로 로그인할 때 계정 정보를 수집합니다.</li>
        <li>로그인한 사용자가 ‘지금 백업’을 누를 때 내 술장, 좋아요와 등록 사진을 수집합니다. 자동으로 백업하지 않습니다.</li>
        <li>기기 식별자는 로그인 없이 반복 전송을 제한하기 위해 앱이 무작위로 생성합니다. 광고 식별자나
          전화번호 같은 기기 고유정보를 사용하지 않으며, 앱 데이터 삭제 또는 재설치 시 바뀔 수 있습니다.</li>
        <li>이메일 주소는 답변을 원하는 사용자가 선택하여 입력할 때만 수집합니다.</li>
      </ul>
    </section>

    <section id="children">
      <h2>3. 만 14세 미만 아동의 개인정보</h2>
      <p>술장고는 주류 관련 정보를 다루는 서비스로 만 14세 미만 아동을 대상으로 하지 않으며,
        만 14세 미만 아동의 개인정보를 의도적으로 수집하지 않습니다. 해당 정보가 수집된 사실을 알게 되면
        확인 후 지체 없이 삭제합니다.</p>
    </section>

    <section id="destruction">
      <h2>4. 개인정보의 파기 절차 및 방법</h2>
      <p>보유기간이 끝나거나 처리 목적이 달성되어 개인정보가 불필요해지면 지체 없이 파기합니다.
        문의와 훈수 데이터는 매일 실행되는 자동 삭제 작업을 통해 접수일로부터 1년이 지난 기록을
        데이터베이스에서 복구하기 어려운 방식으로 삭제합니다. 법령에 따라 별도 보존이 필요한 경우에는
        해당 정보만 분리하여 법정 기간 동안 보관한 뒤 파기합니다. 사용자는 앱의 ‘클라우드 백업’ 화면에서
        서버 백업만 삭제하거나 계정과 서버 데이터를 함께 삭제할 수 있습니다. 삭제 요청이 완료되면
        구조화된 백업은 데이터베이스에서, 사진은 객체 저장소에서 삭제합니다.</p>
    </section>

    <section id="third-party">
      <h2>5. 개인정보의 제3자 제공</h2>
      <p>운영자는 정보주체의 개인정보를 제1조에 적은 목적 범위에서만 처리하며, 원칙적으로 제3자에게
        제공하거나 판매하지 않습니다. 법률에 특별한 규정이 있거나 정보주체가 별도로 동의한 경우에만
        관계 법령이 허용하는 범위에서 제공합니다.</p>
    </section>

    <section id="outsourcing">
      <h2>6. 개인정보 처리업무의 위탁 및 국외 이전</h2>
      <p>운영자는 안정적인 서버 운영을 위해 아래와 같이 개인정보 처리업무를 위탁합니다. Cloudflare는
        미국에 본사를 둔 글로벌 사업자로, 서비스 제공 과정에서 개인정보가 국외로 이전·보관될 수 있습니다.</p>
      <div class="table-wrap">
        <table>
          <tbody>
            <tr><th>수탁자·이전받는 자</th><td>Cloudflare, Inc. 및 Cloudflare가 공개한 재수탁자</td></tr>
            <tr><th>연락처</th><td><a href="mailto:privacyquestions@cloudflare.com">privacyquestions@cloudflare.com</a></td></tr>
            <tr><th>위탁 업무·이전 목적</th><td>Cloudflare Workers, D1과 R2를 이용한 API 제공, 문의·훈수 저장, 계정·백업·사진 보관, 네트워크 보안 및 장애 대응</td></tr>
            <tr><th>이전 항목</th><td>제1조의 문의하기·훈수두기·소셜 로그인·클라우드 백업 처리 항목 및 통신 과정에서 생성되는 접속 정보</td></tr>
            <tr><th>이전 국가</th><td>미국, 대한민국, 싱가포르, 일본, 호주, 캐나다, 영국, 유럽경제지역,
              인도, 아랍에미리트, 멕시코, 말레이시아, 스웨덴, 스위스 및 아시아·태평양 지역의
              Cloudflare 서비스 처리 거점</td></tr>
            <tr><th>이전 시기·방법</th><td>앱에서 서버 기능을 이용할 때 암호화된 통신망(HTTPS)을 통해 전송</td></tr>
            <tr><th>보유·이용기간</th><td>문의·훈수 데이터는 접수일로부터 1년. 계정과 백업은 제1조에 적은 기간까지.
              그 밖의 일시적 처리 정보는 위탁 목적 달성 또는 관련 법령·Cloudflare의 계약상 보유기간 종료 시까지</td></tr>
            <tr><th>이전 근거</th><td>서비스 제공에 필요한 개인정보 처리위탁·보관 및 「개인정보 보호법」 제28조의8</td></tr>
          </tbody>
        </table>
      </div>
      <div class="notice">
        국외 이전을 원하지 않는 경우 문의·훈수를 전송하지 않고 소셜 로그인과 클라우드 백업을 이용하지 않을 수 있습니다.
        이 경우 해당 접수·답변과 서버 백업은 이용할 수 없지만, 레시피 열람, 내 술장, 좋아요 등 앱의 핵심 기능은 계속 이용할 수 있습니다.
        자세한 처리 지역과 재수탁자는
        <a href="https://www.cloudflare.com/gdpr/subprocessors/cloudflare-services/" target="_blank" rel="noopener noreferrer">Cloudflare 재수탁자 목록</a>에서 확인할 수 있습니다.
      </div>
    </section>

    <section id="automatic">
      <h2>7. 개인정보 자동 수집 장치의 설치·운영 및 거부</h2>
      <p>술장고 앱은 광고 식별자, 맞춤형 광고 SDK, 사용자 행동 분석 SDK 또는 쿠키를 사용하지 않습니다.
        반복 전송 방지용 임의 기기 식별자는 앱 내부에서 생성되며, 사용자가 문의나 훈수를 전송할 때에만
        해당 내용과 함께 서버로 전달됩니다. 이를 원하지 않으면 해당 전송 기능을 이용하지 않을 수 있습니다.</p>
    </section>

    <section id="safety">
      <h2>8. 개인정보의 안전성 확보조치</h2>
      <ul>
        <li>전송 구간을 HTTPS로 암호화합니다.</li>
        <li>문의와 훈수를 서로 다른 데이터베이스에 분리하여 저장합니다.</li>
        <li>계정과 사용자 백업은 공개 카탈로그·문의 데이터베이스와 분리하고, 사진은 비공개 객체 저장소에 저장합니다.</li>
        <li>서버에는 원본 세션 토큰을 저장하지 않고 SHA-256 해시만 저장하며, 모든 백업 요청에서 사용자 세션을 확인합니다.</li>
        <li>관리자 조회 화면은 Cloudflare Access 인증과 서버 측 토큰 검증으로 제한합니다.</li>
        <li>기기별 일일 전송 횟수를 제한하고, 관리자 화면에는 반복 전송 방지용 기기 식별자를 표시하지 않습니다.</li>
        <li>처리 목적에 필요한 최소한의 항목만 수집하고 보유기간이 지난 기록을 자동 삭제합니다.</li>
      </ul>
    </section>

    <section id="rights">
      <h2>9. 정보주체와 법정대리인의 권리·의무 및 행사방법</h2>
      <p>정보주체는 운영자에게 개인정보 열람, 정정·삭제, 처리정지 또는 동의 철회를 요구할 수 있습니다.
        로그인한 사용자는 앱의 ‘클라우드 백업’ 화면에서 서버 백업 삭제, 로그아웃, 계정 및 서버 데이터 삭제를 직접 실행할 수 있습니다.
        아래 이메일로 요청하면 관계 법령이 정한 기간과 절차에 따라 조치하고 결과를 안내합니다.
        운영자는 요청한 사람과 대상 기록을 확인하기 위해 접수 시각, 작성 내용, 이메일 등 필요한 범위의
        정보를 요청할 수 있습니다. 법정대리인이나 위임을 받은 사람이 권리를 행사할 때에는 대리 관계를
        확인할 수 있는 자료가 필요할 수 있습니다.</p>
    </section>

    <section id="officer">
      <h2>10. 개인정보 보호책임자 및 고충처리 문의처</h2>
      <div class="contact">
        <strong>개인정보 보호책임자: 조재헌</strong><br>
        이메일: <a href="mailto:niakaCho96@gmail.com">niakaCho96@gmail.com</a>
      </div>
      <p>개인정보 처리에 관한 문의, 불만, 피해구제 요청은 위 연락처로 보내주시기 바랍니다.
        운영자는 정보주체의 문의를 확인하고 답변할 수 있도록 노력합니다.</p>
    </section>

    <section id="remedy">
      <h2>11. 정보주체의 권익침해에 대한 구제방법</h2>
      <p>개인정보 침해에 대한 상담이나 구제가 필요한 경우 다음 기관에 문의할 수 있습니다.</p>
      <ul>
        <li>개인정보분쟁조정위원회: 국번 없이 1833-6972 · <a href="https://www.kopico.go.kr" target="_blank" rel="noopener noreferrer">kopico.go.kr</a></li>
        <li>개인정보침해신고센터: 국번 없이 118 · <a href="https://privacy.kisa.or.kr" target="_blank" rel="noopener noreferrer">privacy.kisa.or.kr</a></li>
        <li>대검찰청: 국번 없이 1301 · <a href="https://www.spo.go.kr" target="_blank" rel="noopener noreferrer">spo.go.kr</a></li>
        <li>경찰청: 국번 없이 182 · <a href="https://ecrm.police.go.kr" target="_blank" rel="noopener noreferrer">ecrm.police.go.kr</a></li>
      </ul>
    </section>

    <section id="changes">
      <h2>12. 개인정보처리방침의 변경</h2>
      <p>이 방침의 내용이 추가·삭제·수정되는 경우 시행 전에 이 페이지를 통해 알립니다.
        수집 항목이나 이용 목적처럼 정보주체의 권리에 중요한 변경이 있는 경우에는 앱 안에서도
        알아보기 쉬운 방법으로 안내합니다.</p>
      <p class="effective">이 개인정보처리방침은 ${EFFECTIVE_DATE}부터 시행합니다.</p>
    </section>
  </main>
  <footer>술장고 · 운영자 조재헌 · <a href="mailto:niakaCho96@gmail.com">niakaCho96@gmail.com</a></footer>
</body>
</html>`;
}
