// 替换脚手架自带的 counter smoke test。

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:reading_app/features/auth/view/login_page.dart';

void main() {
  testWidgets('LoginPage renders username & password fields',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoginPage()),
    );
    expect(find.text('用户名'), findsOneWidget);
    expect(find.text('密码'), findsOneWidget);
  });
}
