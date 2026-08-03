import 'package:flutter_test/flutter_test.dart';
import 'package:habbit/core/constants/app_constants.dart';
import 'package:habbit/core/widgets/rabbit_avatar.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('RabbitAvatar paints without throwing', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: RabbitAvatar(size: 120)),
        ),
      ),
    );
    expect(find.byType(RabbitAvatar), findsOneWidget);
    expect(AppConstants.appName, 'Habbit');
  });
}
