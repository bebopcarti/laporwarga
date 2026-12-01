abstract final class Validators {
  static const maxDescription = 1000;

  static String? email(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Email wajib diisi';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s))
      return 'Format email belum benar';
    return null;
  }

  static String? password(String? v) =>
      (v ?? '').length < 6 ? 'Kata sandi minimal 6 karakter' : null;

  static String? name(String? v) =>
      (v ?? '').trim().length < 2 ? 'Nama minimal 2 huruf' : null;

  static String? description(String? v) {
    final s = (v ?? '').trim();
    if (s.length < 10) return 'Ceritakan masalahnya minimal 10 karakter';
    if (s.length > maxDescription) return 'Maksimal $maxDescription karakter';
    return null;
  }
}
