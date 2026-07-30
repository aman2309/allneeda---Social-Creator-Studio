import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/shimmer_list_loader.dart';

void main() {
  testWidgets('message shimmer renders rows instead of replacing the screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 500,
              child: ShimmerMessageListLoader(itemCount: 4),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(ShimmerMessageListLoader), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
