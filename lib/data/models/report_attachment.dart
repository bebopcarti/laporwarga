import 'dart:typed_data';

class ReportAttachment {
  const ReportAttachment(
      {required this.id, required this.name, this.bytes, this.storagePath});

  final String id;
  final String name;

  /// Isi foto sebelum diunggah. Null pada foto contoh.
  final Uint8List? bytes;

  /// Path di bucket privat, diisi backend nanti.
  final String? storagePath;
}
