import '../models/enums.dart';
import '../models/report.dart';
import '../models/report_update.dart';
import 'mock_auth_repository.dart';

/// Seluruh data fiktif.
List<Report> seedReports(DateTime now) {
  Report make(int n, String title, String description, ReportCategory category,
      ReportStatus status, String location, int daysAgo,
      {String owner = 'user-warga',
      ReportPriority priority = ReportPriority.normal}) {
    final created = now.subtract(Duration(days: daysAgo, minutes: n));
    const flow = [
      (ReportStatus.submitted, 'Laporan dikirim.'),
      (ReportStatus.reviewing, 'Pengurus akan mengecek lokasi.'),
      (ReportStatus.inProgress, 'Sudah diteruskan ke petugas lingkungan.'),
      (ReportStatus.resolved, 'Pengurus menandai masalah sudah ditangani.'),
    ];
    final steps = status == ReportStatus.rejected
        ? [
            flow[0],
            (ReportStatus.rejected, 'Duplikat dengan laporan sebelumnya.')
          ]
        : flow.take(flow.indexWhere((f) => f.$1 == status) + 1).toList();
    return Report(
      id: 'seed-$n',
      communityId: demoCommunityId,
      createdBy: owner,
      code: 'LW-${(0x7A31C4F2 + n * 7919).toRadixString(16).toUpperCase()}',
      title: title,
      description: description,
      category: category,
      status: status,
      priority: priority,
      location: location,
      createdAt: created,
      updatedAt: created,
      updates: [
        for (var i = 0; i < steps.length; i++)
          ReportUpdate(
              status: steps[i].$1,
              note: steps[i].$2,
              changedBy: i == 0 ? 'Warga' : 'Ketua RT',
              at: created.add(Duration(minutes: i * 30))),
      ],
    );
  }

  return [
    make(
        1,
        'Saluran air tersumbat',
        'Selokan depan gang penuh daun dan plastik.',
        ReportCategory.drainage,
        ReportStatus.reviewing,
        'Gang 3 dekat pos ronda',
        0,
        priority: ReportPriority.urgent),
    make(
        2,
        'Lampu jalan mati',
        'Lampu di tikungan sudah tiga malam tidak menyala.',
        ReportCategory.streetLighting,
        ReportStatus.resolved,
        'Gang 2',
        1),
    make(
        3,
        'Sampah menumpuk',
        'Tumpukan sampah di samping lapangan belum diangkut.',
        ReportCategory.waste,
        ReportStatus.submitted,
        'Samping lapangan',
        1,
        owner: 'user-lain'),
    make(
        4,
        'Paving rusak',
        'Beberapa paving lepas dan membuat anak tersandung.',
        ReportCategory.road,
        ReportStatus.inProgress,
        'Depan taman',
        3),
    make(5, 'Bangku taman patah', 'Sandaran bangku taman patah.',
        ReportCategory.publicFacility, ReportStatus.resolved, 'Taman warga', 6,
        owner: 'user-lain', priority: ReportPriority.low),
    make(6, 'Genangan di jalan', 'Air tergenang setelah hujan.',
        ReportCategory.drainage, ReportStatus.rejected, 'Gang 3', 8,
        owner: 'user-lain'),
  ];
}
