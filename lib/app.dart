import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/admin/admin_shell.dart';
import 'features/auth/login_page.dart';
import 'features/auth/splash_page.dart';
import 'features/resident/resident_shell.dart';
import 'state/app_scope.dart';

class LaporWargaApp extends StatefulWidget {
  const LaporWargaApp({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<LaporWargaApp> createState() => _LaporWargaAppState();
}

class _LaporWargaAppState extends State<LaporWargaApp> {
  final _navigator = GlobalKey<NavigatorState>();
  String? _userId;
  bool _splash = true;

  @override
  void initState() {
    super.initState();
    widget.deps.auth.addListener(_onAuthChanged);
    Future<void>.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _splash = false);
    });
  }

  void _onAuthChanged() {
    final user = widget.deps.auth.user;
    if (user?.id == _userId) return;
    _userId = user?.id;
    // Buang halaman milik sesi sebelumnya, lalu muat data sesi baru.
    _navigator.currentState?.popUntil((route) => route.isFirst);
    widget.deps.reports.setViewer(user);
  }

  @override
  void dispose() {
    widget.deps.auth.removeListener(_onAuthChanged);
    widget.deps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppScope(
        deps: widget.deps,
        child: MaterialApp(
          title: 'LaporWarga',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          navigatorKey: _navigator,
          home: _splash
              ? const SplashPage()
              // Gerbang role: warga tidak pernah mendapat layar admin.
              : ListenableBuilder(
                  listenable: widget.deps.auth,
                  builder: (context, _) {
                    final user = widget.deps.auth.user;
                    if (user == null) return const LoginPage();
                    return user.isAdmin
                        ? const AdminShell()
                        : const ResidentShell();
                  },
                ),
        ),
      );
}
