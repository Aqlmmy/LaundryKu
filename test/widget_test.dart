import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

import 'package:laundryku/app/routes/app_pages.dart';
import 'package:laundryku/app/routes/app_routes.dart';
import 'package:laundryku/app/theme/app_theme.dart';

void main() {
  testWidgets('LaundryKu splash screen renders', (tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        getPages: AppPages.pages,
      ),
    );

    expect(find.text('LaundryKu'), findsOneWidget);
    expect(find.text('Mulai Sekarang'), findsOneWidget);
  });
}
