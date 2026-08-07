import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

/// Bagian "Tentang" yang diletakkan di bagian atas halaman.
///
/// Berisi deskripsi aplikasi Pengingat Sederhana, spesifikasi fitur,
/// dan biodata pembuat (nama + tautan GitHub).
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  static const String _creatorName = 'Fabio Christanto';
  static const String _githubUrl = 'https://github.com/Fabio-5letters';
  static const String _githubHandle = 'Fabio-5letters';

  Future<void> _openGitHub(BuildContext context) async {
    final uri = Uri.parse(_githubUrl);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membuka tautan. Coba lagi nanti.'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _copyGitHub(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: _githubUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tautan GitHub disalin ke clipboard'),
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF142A20), Color(0xFF1A3326)]
              : const [Color(0xFFEAF4EE), Color(0xFFDCEBDF)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Tentang Aplikasi
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.info_outline_rounded,
                  color: colors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TENTANG',
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 10,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Pengingat Sederhana',
                    style: GoogleFonts.spaceGrotesk(
                      color: colors.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Deskripsi aplikasi
          Text(
            'Aplikasi pengingat harian yang membantu kamu mengelola jadwal '
            'dan tugas penting. Buat pengingat, atur waktu dan tingkat '
            'prioritas, lalu biarkan notifikasi alarm mengingatkanmu tepat '
            'pada waktunya — sederhana, cepat, dan selalu siap sedia.',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 13,
              height: 1.5,
            ),
          ),

          // Spesifikasi aplikasi
          const SizedBox(height: 18),
          Text(
            'SPESIFIKASI APLIKASI',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          _SpecItem(
            icon: Icons.notifications_active_outlined,
            text: 'Notifikasi & alarm dengan suara dan getaran',
          ),
          _SpecItem(
            icon: Icons.flag_outlined,
            text: 'Prioritas pengingat: Tinggi, Sedang, Rendah',
          ),
          _SpecItem(
            icon: Icons.repeat_outlined,
            text: 'Status Aktif / Selesai dengan filter daftar',
          ),
          _SpecItem(
            icon: Icons.dark_mode_outlined,
            text: 'Mode gelap & terang yang bisa diubah',
          ),
          _SpecItem(
            icon: Icons.autorenew_rounded,
            text: 'Pengingat lewat waktu ditandai selesai otomatis',
          ),

          // Divider
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: colors.outlineVariant),
          ),

          // Biodata pembuat
          Text(
            'BIODATA PEMBUAT',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // Avatar inisial
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? const [Color(0xFF2D6A4F), Color(0xFF1B4332)]
                        : const [Color(0xFF40916C), Color(0xFF1B4332)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  'FC',
                  style: GoogleFonts.spaceGrotesk(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Nama + GitHub
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _creatorName,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Pembuat aplikasi ini',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Chip GitHub: ketuk untuk membuka, tahan untuk menyalin
              Material(
                color: colors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: () => _openGitHub(context),
                  onLongPress: () => _copyGitHub(context),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.link,
                          color: colors.primary,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _githubHandle,
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.open_in_new,
                          color: colors.primary.withValues(alpha: 0.7),
                          size: 10,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Paragraf perkenalan panjang
          Text(
            'Halo, saya $_creatorName, seorang pelajar yang berfokus pada '
            'pengembangan aplikasi web dan mobile. Saya menyukai dunia '
            'pemrograman full-stack serta desain antarmuka pengembang yang '
            'intuitif. Aplikasi ini saya buat sebagai wujud latihan dan '
            'dedikasi saya dalam menciptakan solusi digital yang bermanfaat. '
            'Terima kasih telah menggunakan aplikasi ini dan kamu bisa '
            'terhubung dengan saya melalui GitHub.',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ketuk tautan GitHub untuk membuka • Tahan untuk menyalin',
            style: TextStyle(
              color: colors.onSurfaceVariant.withValues(alpha: 0.7),
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecItem extends StatelessWidget {
  const _SpecItem({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: colors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12.5,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
