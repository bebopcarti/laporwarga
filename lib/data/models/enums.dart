/// `code` sama persis dengan nilai kolom di database (blueprint 3.3 dan 4.3).
enum ReportCategory {
  drainage('drainage', 'Drainase / Saluran air'),
  waste('waste', 'Sampah'),
  road('road', 'Jalan / Akses'),
  streetLighting('street_lighting', 'Penerangan jalan'),
  publicFacility('public_facility', 'Fasilitas umum'),
  other('other', 'Lainnya');

  const ReportCategory(this.code, this.label);
  final String code;
  final String label;
}

enum ReportStatus {
  draft('draft', 'Draft'),
  submitted('submitted', 'Baru'),
  reviewing('reviewing', 'Ditinjau'),
  inProgress('in_progress', 'Diproses'),
  resolved('resolved', 'Selesai'),
  rejected('rejected', 'Ditolak / Duplikat');

  const ReportStatus(this.code, this.label);
  final String code;
  final String label;

  List<ReportStatus> get nextAllowed => switch (this) {
        submitted => const [reviewing, rejected],
        reviewing => const [inProgress, rejected],
        inProgress => const [resolved],
        draft || resolved || rejected => const [],
      };
}

enum ReportPriority {
  low('low', 'Rendah'),
  normal('normal', 'Normal'),
  urgent('urgent', 'Mendesak');

  const ReportPriority(this.code, this.label);
  final String code;
  final String label;
}

enum UserRole { resident, admin }
