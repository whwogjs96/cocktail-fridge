import 'package:flutter/material.dart';

/// 시스템 내비게이션 바(홈 버튼 / 제스처 바)가 차지하는 화면 하단 높이.
///
/// 시스템 바가 없는 환경에서는 0이므로, 이 값을 스크롤 영역의 하단 패딩에
/// 더하면 바가 있는 기기에서만 그만큼 더 띄워준다.
///
/// `MediaQuery.viewInsets`(키보드)가 아니라 `viewPadding`을 쓴다. 키보드가
/// 올라오면 `padding`은 0으로 줄어들지만 `viewPadding`은 시스템 바 높이를
/// 그대로 유지하므로, 키보드 유무와 관계없이 일정한 여백을 얻는다.
double systemBottomInset(BuildContext context) {
  return MediaQuery.viewPaddingOf(context).bottom;
}

/// 스크롤 영역용 하단 패딩. 디자인상 필요한 [base] 여백에 시스템 바 높이를
/// 더한다.
EdgeInsets bottomSafePadding(BuildContext context, {required EdgeInsets base}) {
  return base.copyWith(bottom: base.bottom + systemBottomInset(context));
}
