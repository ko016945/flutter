import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:health_flutter/main.dart';
import 'package:health_flutter/screens/main_shell.dart';
import 'package:health_flutter/state/workout_store.dart';

void main() {
  testWidgets(
    'Supports full workout flows inside iPhone 17 Pro frame',
    (WidgetTester tester) async {
      final store = WorkoutStore(initialDate: DateTime(2026, 11, 3));
      await tester.pumpWidget(HealthFlutterApp(store: store));

      // Verify iPhone 17 Pro logical dimensions
      expect(tester.getSize(find.byType(MainShell)), const Size(402, 874));

      // Tab 1: Today's workout & completion toggle
      expect(find.text('화요일 운동 루틴'), findsOneWidget);
      expect(find.text('상체 (등)'), findsOneWidget);

      await tester.tap(find.text('풀업'));
      await tester.pump();
      expect(find.text('오늘 운동 1 / 4 종목 완료!'), findsOneWidget);

      // Load Monday routine into Tuesday
      await tester.tap(find.text('루틴 불러오기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('월요일 · 상체 (가슴)'));
      await tester.pumpAndSettle();
      expect(find.text('상체 (가슴)'), findsOneWidget);
      expect(find.text('벤치프레스'), findsOneWidget);

      // Tab 2: Add workout log
      await tester.tap(find.text('운동 기록').last);
      await tester.pumpAndSettle();
      expect(find.text('운동 기록 추가'), findsOneWidget);

      // Increment sets from 4 to 5 and enter new exercise
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      expect(find.text('5'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '데드리프트');
      await tester.tap(find.text('기록 저장'));
      await tester.pumpAndSettle();

      // Automatically navigates to Tab 3 (기록 목록) and shows the saved entry
      expect(find.text('날짜별 기록'), findsOneWidget);
      expect(find.text('데드리프트'), findsOneWidget);
      expect(find.text('5세트'), findsOneWidget);

      // Open stats sheet
      await tester.tap(find.byIcon(Icons.bar_chart_rounded));
      await tester.pumpAndSettle();
      expect(find.text('운동 통계'), findsOneWidget);
      expect(find.text('부위별 세트 비중'), findsOneWidget);

      // Close stats sheet and switch to 전체 기록
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      await tester.tap(find.text('전체 기록'));
      await tester.pumpAndSettle();
      expect(find.text('인클라인 프레스'), findsOneWidget);

      // Filter by 가슴
      await tester.tap(find.widgetWithText(ChoiceChip, '가슴'));
      await tester.pumpAndSettle();
      expect(find.text('인클라인 프레스'), findsOneWidget);
      expect(find.text('데드리프트'), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'Supports routine management and record edit/delete',
    (WidgetTester tester) async {
      final store = WorkoutStore(initialDate: DateTime(2026, 11, 3));
      await tester.pumpWidget(HealthFlutterApp(store: store));

      // Open 루틴 관리 and add an exercise to Tuesday routine
      await tester.tap(find.text('루틴 관리'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, '새 운동 종목 입력'),
        '페이스풀',
      );
      await tester.tap(find.byIcon(Icons.add).last);
      await tester.pump();
      await tester.tap(find.text('루틴 저장'));
      await tester.pumpAndSettle();

      expect(find.text('페이스풀'), findsOneWidget);

      // Navigate to Tab 3 (기록 목록) and edit then delete a record
      await tester.tap(find.text('기록 목록'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.edit_outlined).first);
      await tester.pumpAndSettle();
      expect(find.text('운동 기록 수정'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, '종목 추가'),
        '케이블 로우',
      );
      await tester.tap(find.byIcon(Icons.add).last);
      await tester.pump();
      await tester.tap(find.text('수정 완료'));
      await tester.pumpAndSettle();
      expect(find.text('케이블 로우'), findsOneWidget);

      // Delete first record
      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();
      expect(find.text('기록 삭제'), findsOneWidget);
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();
      expect(find.text('2026.11.03 (화)'), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );
}
