import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StatusCards extends StatelessWidget {
  const StatusCards({
    super.key,
    required this.active,
    required this.completed,
    required this.total,
  });

  final int active;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          _StatItem(value: active.toString(), label: 'Aktif'),
          const SizedBox(width: 8),
          _StatItem(value: completed.toString(), label: 'Selesai'),
          const SizedBox(width: 8),
          _StatItem(value: total.toString(), label: 'Total'),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.spaceGrotesk(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w400,
                height: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 11,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
