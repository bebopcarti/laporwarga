import '../models/report_attachment.dart';

enum PhotoSource { camera, gallery }

/// Nanti diisi dengan image_picker + kompresi (sisi panjang 1280 px, JPEG 75-85).
abstract interface class PhotoService {
  Future<ReportAttachment?> pick(PhotoSource source);
}

class DemoPhotoService implements PhotoService {
  var _count = 0;

  @override
  Future<ReportAttachment?> pick(PhotoSource source) async {
    _count++;
    final from = source == PhotoSource.camera ? 'kamera' : 'galeri';
    return ReportAttachment(
        id: 'photo-$_count', name: 'Foto contoh $_count ($from)');
  }
}
