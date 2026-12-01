import 'package:flutter/widgets.dart';

import '../data/repositories/auth_repository.dart';
import '../data/repositories/mock_auth_repository.dart';
import '../data/repositories/mock_report_repository.dart';
import '../data/repositories/report_repository.dart';
import '../data/services/ai_service.dart';
import '../data/services/mock_ai_service.dart';
import '../data/services/photo_service.dart';
import 'auth_controller.dart';
import 'reports_controller.dart';

/// SATU-SATUNYA tempat memilih implementasi. Ganti Mock* di sini saat backend siap.
class AppDependencies {
  AppDependencies({
    AuthRepository? authRepository,
    ReportRepository? reportRepository,
    AiService? aiService,
    PhotoService? photoService,
  })  : auth = AuthController(authRepository ?? MockAuthRepository()),
        reports = ReportsController(reportRepository ?? MockReportRepository()),
        ai = aiService ?? MockAiService(),
        photos = photoService ?? DemoPhotoService();

  final AuthController auth;
  final ReportsController reports;
  final AiService ai;
  final PhotoService photos;

  /// false = gradasi latar diam (hemat baterai).
  final ValueNotifier<bool> motion = ValueNotifier(true);

  void dispose() {
    auth.dispose();
    reports.dispose();
    motion.dispose();
  }
}

class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.deps, required super.child});

  final AppDependencies deps;

  static AppDependencies of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.deps;

  @override
  bool updateShouldNotify(AppScope oldWidget) => deps != oldWidget.deps;
}
