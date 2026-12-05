import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:health_flutter/main.dart';
import 'package:health_flutter/models/workout_models.dart';
import 'package:health_flutter/screens/main_shell.dart';
import 'package:health_flutter/state/workout_store.dart';

void main() {
  test('Supports legacy and detailed JSON serialization round-trips', () {
    final legacyItem = ExerciseItem.fromJson({
      'name': '풀업',
      'sets': 3,
      'isCompleted': true,
    });
    expect(legacyItem.sets, 3);
    expect(legacyItem.isCompleted, isTrue);
    expect(legacyItem.entries.length, 3);

    final detailedItem = ExerciseItem(
      name: '벤치프레스',
      sets: 2,
      memo: '견갑 고정',
      restSeconds: 120,
      setEntries: const [
        WorkoutSet(weight: 60, reps: 10, isCompleted: true),
        WorkoutSet(weight: 70, reps: 8, isCompleted: false),
      ],
    );
    final decoded = ExerciseItem.fromJson(detailedItem.toJson());
    expect(decoded.name, '벤치프레스');
    expect(decoded.sets, 2);
    expect(decoded.completedSets, 1);
    expect(decoded.totalVolume, 60 * 10 + 70 * 8);
    expect(decoded.memo, '견갑 고정');
    expect(decoded.restSeconds, 120);
  });

  testWidgets(
    'Supports live set tracking, rest timer, detailed add, calendar, and stats',
    (WidgetTester tester) async {
      final store = WorkoutStore(initialDate: DateTime(2026, 11, 3));
      await tester.pumpWidget(HealthFlutterApp(store: store));

      // Verify iPhone 17 Pro logical dimensions
      expect(tester.getSize(find.byType(MainShell)), const Size(402, 874));

      // Tab 1: Today's workout starts collapsed cleanly; tap 풀업 to expand sets
      expect(find.text('화요일 운동 루틴'), findsOneWidget);
      expect(find.text('상체 (등)'), findsOneWidget);

      await tester.tap(find.text('풀업'));
      await tester.pumpAndSettle();
      expect(find.text('1세트'), findsOneWidget);

      // Tap first set checkmark icon -> starts rest timer & updates progress
      await tester.tap(find.byIcon(Icons.check).first);
      await tester.pump();
      expect(find.text('1/4'), findsOneWidget);
      expect(find.text('휴식 중 · 풀업'), findsOneWidget);

      // Dismiss rest timer cleanly
      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pump();
      expect(find.text('휴식 중 · 풀업'), findsNothing);

      // Switch weekday via quick strip to 월요일 and back to 화요일
      await tester.tap(find.text('월').first);
      await tester.pumpAndSettle();
      expect(find.text('월요일 운동 루틴'), findsOneWidget);
      await tester.tap(find.text('화').first);
      await tester.pumpAndSettle();
      expect(find.text('화요일 운동 루틴'), findsOneWidget);

      // Load Monday routine into Tuesday
      await tester.tap(find.text('루틴 불러오기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('월요일 · 상체 (가슴)'));
      await tester.pumpAndSettle();
      expect(find.text('상체 (가슴)'), findsOneWidget);
      expect(find.text('벤치프레스'), findsOneWidget);

      // Tab 2: Add detailed workout log
      await tester.tap(find.text('운동 기록').last);
      await tester.pumpAndSettle();
      expect(find.text('운동 기록 추가'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, '운동 종목 입력'),
        '데드리프트',
      );
      await tester.tap(find.text('메모 추가'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, '메모 입력 (예: 마지막 세트 드롭)'),
        '허리 중립',
      );
      await tester.tap(find.textContaining('기록 저장'));
      await tester.pumpAndSettle();

      // Automatically navigates to Tab 3 (기록 목록) and shows the saved entry
      expect(find.text('날짜별 기록'), findsOneWidget);
      expect(find.text('데드리프트'), findsOneWidget);
      expect(find.text('허리 중립'), findsOneWidget);

      // Switch to 캘린더 view
      await tester.tap(find.text('캘린더'));
      await tester.pumpAndSettle();
      expect(find.text('2026년 11월'), findsOneWidget);

      // Open stats sheet
      await tester.tap(find.byIcon(Icons.bar_chart_rounded));
      await tester.pumpAndSettle();
      expect(find.text('운동 통계'), findsOneWidget);
      expect(find.text('누적 볼륨'), findsOneWidget);
      expect(find.text('최근 7일 세트 추이'), findsOneWidget);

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
      await tester.ensureVisible(find.text('루틴 관리'));
      await tester.pumpAndSettle();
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
