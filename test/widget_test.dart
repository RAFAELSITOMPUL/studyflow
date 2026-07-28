import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyflow/ui/screens/splash_screen.dart';
import 'package:studyflow/ui/widgets/stat_card.dart';
import 'package:studyflow/core/app_colors.dart';

void main() {
  group('StudyFlow UI Component Tests', () {
    
    testWidgets('SplashScreen harus menampilkan nama aplikasi dan slogan', (WidgetTester tester) async {
      // Build SplashScreen widget
      await tester.pumpWidget(
        const MaterialApp(
          home: SplashScreen(),
        ),
      );

      // Verifikasi teks branding
      expect(find.text('StudyFlow'), findsOneWidget);
      expect(find.text('Manage your study efficiently'), findsOneWidget);
      
      // Verifikasi icon utama
      expect(find.byIcon(Icons.auto_stories), findsOneWidget);
    });

    testWidgets('StatCard harus menampilkan data statistik dengan benar', (WidgetTester tester) async {
      const String testTitle = 'Tugas Aktif';
      const String testValue = '5';
      const IconData testIcon = Icons.assignment;
      const Color testColor = AppColors.secondary;

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatCard(
              title: testTitle,
              value: testValue,
              icon: testIcon,
              color: testColor,
            ),
          ),
        ),
      );

      // Verifikasi teks judul dan nilai
      expect(find.text(testTitle), findsOneWidget);
      expect(find.text(testValue), findsOneWidget);
      
      // Verifikasi icon dan warnanya
      final iconFinder = find.byIcon(testIcon);
      expect(iconFinder, findsOneWidget);
      
      final Icon iconWidget = tester.widget(iconFinder);
      expect(iconWidget.color, testColor);
    });

    testWidgets('Verify SplashScreen background color matches branding', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SplashScreen(),
        ),
      );

      final scaffoldFinder = find.byType(Scaffold);
      final Scaffold scaffold = tester.widget(scaffoldFinder);
      
      // Pastikan warna background sesuai dengan primary color aplikasi
      expect(scaffold.backgroundColor, AppColors.primary);
    });
  });
}
