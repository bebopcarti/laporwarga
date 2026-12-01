import 'package:flutter/material.dart';

import '../../core/widgets/components.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  static const _points = [
    (
      'Data seperlunya',
      'Aplikasi tidak meminta NIK, nomor telepon, atau alamat rumah.'
    ),
    ('Identitas di feed', 'Pelapor ditampilkan sebagai "Warga".'),
    (
      'Foto',
      'Potret objek masalah saja. Hindari wajah, plat nomor, dan nomor rumah.'
    ),
    (
      'Lokasi',
      'Gunakan label umum seperti "Gang 3". Aplikasi tidak mengambil GPS.'
    ),
    (
      'Bantuan AI',
      'AI hanya memberi saran. Warga mengonfirmasi, pengurus memutuskan.'
    ),
    (
      'Bukan layanan darurat',
      'Untuk keadaan darurat, hubungi layanan darurat resmi.'
    ),
    ('Versi demo', 'Data masih tiruan dan hilang saat aplikasi ditutup.'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Informasi Privasi')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            for (final p in _points)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(p.$1,
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(p.$2),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
}
