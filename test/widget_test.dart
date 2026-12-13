import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdmc_app/main.dart';

void main() {
  testWidgets('简介页能渲染出服务器名和地址', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: IntroPage())));
    expect(find.text('土豆MC'), findsOneWidget);
    expect(find.text('p.td-mc.cn'), findsOneWidget);
  });
}
