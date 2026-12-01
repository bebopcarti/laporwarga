import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/motion.dart';
import '../../data/repositories/mock_auth_repository.dart';
import '../../state/app_scope.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState!.validate()) {
      AppScope.of(context).auth.signIn(_email.text, _password.text);
    }
  }

  void _useDemo(String email) {
    _email.text = email;
    _password.text = demoPassword;
    _submit();
  }

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context).auth;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: ListenableBuilder(
                listenable: auth,
                builder: (context, _) => Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const LivingGradient(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.home_work_rounded,
                                  size: 40, color: Colors.white),
                              SizedBox(height: 12),
                              Text('LaporWarga',
                                  style: TextStyle(
                                      fontFamily: AppFonts.display,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white)),
                              Text(
                                  'Lingkungan nyaman dimulai dari kabar yang jelas.',
                                  style: TextStyle(color: Colors.white)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.mail_outline_rounded)),
                        validator: Validators.email,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password,
                        obscureText: _hidden,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: 'Kata sandi',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            tooltip: _hidden
                                ? 'Tampilkan sandi'
                                : 'Sembunyikan sandi',
                            onPressed: () => setState(() => _hidden = !_hidden),
                            icon: Icon(_hidden
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined),
                          ),
                        ),
                        validator: Validators.password,
                      ),
                      const SizedBox(height: 16),
                      if (auth.error != null) ...[
                        NoticeBox(auth.error!, warning: true),
                        const SizedBox(height: 12),
                      ],
                      PrimaryButton(
                          label: 'Masuk', busy: auth.busy, onPressed: _submit),
                      TextButton(
                        onPressed: () {
                          auth.clearError();
                          Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                  builder: (_) => const RegisterPage()));
                        },
                        child: const Text('Belum punya akun? Daftar'),
                      ),
                      const SizedBox(height: 8),
                      Text('Coba dengan akun demo',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: auth.busy
                                ? null
                                : () => _useDemo(demoResidentEmail),
                            icon: const Icon(Icons.person_rounded),
                            label: const Text('Demo Warga'),
                          ),
                          OutlinedButton.icon(
                            onPressed: auth.busy
                                ? null
                                : () => _useDemo(demoAdminEmail),
                            icon: const Icon(Icons.shield_rounded),
                            label: const Text('Demo Pengurus'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
