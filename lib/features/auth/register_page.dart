import 'package:flutter/material.dart';

import '../../core/utils/validators.dart';
import '../../core/widgets/components.dart';
import '../../state/app_scope.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState!.validate()) {
      // Berhasil daftar: app.dart otomatis menutup halaman ini.
      AppScope.of(context)
          .auth
          .register(_name.text, _email.text, _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context).auth;
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar sebagai warga')),
      body: ListenableBuilder(
        listenable: auth,
        builder: (context, _) => Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const NoticeBox(
                    'Cukup nama panggilan. Jangan isi NIK, nomor telepon, atau alamat rumah.'),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Nama tampilan'),
                  validator: Validators.name,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: Validators.email,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Kata sandi'),
                  validator: Validators.password,
                ),
                const SizedBox(height: 16),
                if (auth.error != null) ...[
                  NoticeBox(auth.error!, warning: true),
                  const SizedBox(height: 12),
                ],
                PrimaryButton(
                    label: 'Daftar', busy: auth.busy, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
