import 'package:flutter_test/flutter_test.dart';

import 'package:card_expand_route_example/main.dart';

void main() {
  testWidgets('首页渲染出卡片列表', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await tester.pumpAndSettle();

    expect(find.text('Card expand demo'), findsOneWidget);
    expect(find.text('Card 1'), findsOneWidget);
  });
}
