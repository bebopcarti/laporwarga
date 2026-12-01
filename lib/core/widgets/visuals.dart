import 'package:flutter/material.dart';

import '../../data/models/enums.dart';

/// Ikon dan warna per kategori/status. Teks gelap di atas isian pucat.
extension CategoryVisual on ReportCategory {
  IconData get icon => switch (this) {
        ReportCategory.drainage => Icons.water_drop_rounded,
        ReportCategory.waste => Icons.delete_rounded,
        ReportCategory.road => Icons.add_road_rounded,
        ReportCategory.streetLighting => Icons.lightbulb_rounded,
        ReportCategory.publicFacility => Icons.park_rounded,
        ReportCategory.other => Icons.more_horiz_rounded,
      };

  ({Color fill, Color ink}) get tone => switch (this) {
        ReportCategory.drainage => (
            fill: const Color(0xFFDDF0F2),
            ink: const Color(0xFF215B66)
          ),
        ReportCategory.waste => (
            fill: const Color(0xFFE5F2DE),
            ink: const Color(0xFF3E6330)
          ),
        ReportCategory.road => (
            fill: const Color(0xFFF6EADF),
            ink: const Color(0xFF7A5130)
          ),
        ReportCategory.streetLighting => (
            fill: const Color(0xFFFFF0CC),
            ink: const Color(0xFF76560F)
          ),
        ReportCategory.publicFacility => (
            fill: const Color(0xFFFBE5E0),
            ink: const Color(0xFF8E4639)
          ),
        ReportCategory.other => (
            fill: const Color(0xFFEAE7F3),
            ink: const Color(0xFF54497A)
          ),
      };
}

extension StatusVisual on ReportStatus {
  IconData get icon => switch (this) {
        ReportStatus.draft => Icons.edit_note_rounded,
        ReportStatus.submitted => Icons.fiber_new_rounded,
        ReportStatus.reviewing => Icons.visibility_rounded,
        ReportStatus.inProgress => Icons.schedule_rounded,
        ReportStatus.resolved => Icons.check_circle_rounded,
        ReportStatus.rejected => Icons.block_rounded,
      };

  ({Color fill, Color ink}) get tone => switch (this) {
        ReportStatus.draft => (
            fill: const Color(0xFFEDE8DF),
            ink: const Color(0xFF5C5346)
          ),
        ReportStatus.submitted => (
            fill: const Color(0xFFF3E5E8),
            ink: const Color(0xFF6E2635)
          ),
        ReportStatus.reviewing => (
            fill: const Color(0xFFFAEDE9),
            ink: const Color(0xFF9E4758)
          ),
        ReportStatus.inProgress => (
            fill: const Color(0xFFFAEDE9),
            ink: const Color(0xFF9E4758)
          ),
        ReportStatus.resolved => (
            fill: const Color(0xFFE6EDF2),
            ink: const Color(0xFF3F5668)
          ),
        ReportStatus.rejected => (
            fill: const Color(0xFFEBE4E6),
            ink: const Color(0xFF42141E)
          ),
      };
}
