import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/motion.dart';
import '../../data/services/mock_ai_service.dart';
import '../../state/app_scope.dart';
import '../shared/tab_shell.dart';
import 'privacy_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Hanya tersimpan selama halaman hidup; push notification adalah fitur P1.
  bool _notify = true;

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final user = deps.auth.user;
    if (user == null) return const SizedBox.shrink();
    final ai = deps.ai;
    return PageList(
      children: [
        LivingGradient(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  const CircleAvatar(
                      radius: 34, child: Icon(Icons.person_rounded, size: 36)),
                  const SizedBox(height: 10),
                  Text(user.displayName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                  Text(
                      '${user.isAdmin ? 'Pengurus' : 'Warga'} · ${user.communityName}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white)),
                ],
              ),
            ),
          ),
        ),
        const SectionTitle('Preferensi'),
        AppCard(
          padding: 4,
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Notifikasi status'),
                subtitle: const Text('Segera hadir, belum mengirim notifikasi'),
                value: _notify,
                onChanged: (v) => setState(() => _notify = v),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: deps.motion,
                builder: (context, on, _) => SwitchListTile(
                  title: const Text('Latar bergerak'),
                  subtitle: const Text('Matikan untuk menghemat baterai'),
                  value: on,
                  onChanged: (v) => deps.motion.value = v,
                ),
              ),
              if (ai is MockAiService)
                SwitchListTile(
                  title: const Text('Simulasikan AI gagal'),
                  subtitle: const Text('Khusus demo'),
                  value: ai.simulateFailure,
                  onChanged: (v) => setState(() => ai.simulateFailure = v),
                ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Informasi privasi'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) => const PrivacyPage())),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: deps.auth.signOut,
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Keluar'),
        ),
      ],
    );
  }
}
