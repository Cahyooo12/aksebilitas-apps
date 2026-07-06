import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart' show launchUrl, LaunchMode;

import '../../core/audio/tts_service.dart';
import '../../core/constants/app_dimens.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../shared/widgets/gempavox_scaffold.dart';

/// Informasi darurat BNPB.
class _EmergencyContact {
  const _EmergencyContact({
    required this.name,
    required this.number,
    required this.description,
  });
  final String name;
  final String number;
  final String description;
}

const _emergencyContacts = [
  _EmergencyContact(
    name: 'BNPB Pusat',
    number: '117',
    description: 'Badan Nasional Penanggulangan Bencana',
  ),
  _EmergencyContact(
    name: 'Basarnas',
    number: '115',
    description: 'Badan Pencarian dan Pertolongan Nasional',
  ),
  _EmergencyContact(
    name: 'PMI',
    number: '021-7992325',
    description: 'Palang Merah Indonesia',
  ),
  _EmergencyContact(
    name: 'Pemadam Kebakaran',
    number: '113',
    description: 'Dinas Pemadam Kebakaran',
  ),
  _EmergencyContact(
    name: 'Polisi',
    number: '110',
    description: 'Kepolisian Republik Indonesia',
  ),
  _EmergencyContact(
    name: 'Ambulans',
    number: '118 / 119',
    description: 'Layanan Medis Darurat',
  ),
];

/// InfoCenterScreen — Pusat Informasi Gempa.
class InfoCenterScreen extends ConsumerWidget {
  const InfoCenterScreen({super.key});

  static const _safetyTips = [
    ('Berlindung di Bawah Meja',
        'Segera berlindung di bawah meja kuat atau tutupi kepala dan leher dengan tangan. Jauhi jendela dan benda yang bisa jatuh.'),
    ('Jangan Berlari Keluar',
        'Saat gempa berlangsung, JANGAN berlari keluar gedung. Bahaya terbesar adalah puing yang jatuh di pintu keluar.'),
    ('Matikan Gas dan Listrik',
        'Setelah gempa berhenti, segera matikan gas dan listrik untuk mencegah kebakaran atau ledakan.'),
    ('Siapkan Tas Siaga',
        'Selalu siapkan tas siaga berisi: air minum, makanan kering, senter, obat-obatan, dokumen penting, dan uang tunai.'),
    ('Kenali Jalur Evakuasi',
        'Pelajari jalur evakuasi di rumah, sekolah, dan tempat kerja Anda. Tandai titik kumpul keluarga.'),
    ('Jauh dari Pantai Saat Gempa Kuat',
        'Jika merasakan gempa kuat di dekat pantai, segera naik ke dataran tinggi tanpa menunggu peringatan tsunami resmi.'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GempavoxScaffold(
      title: 'Pusat Informasi',
      screenNarration: AppStrings.infoCenterNarration,
      child: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.screenPadH,
          vertical: AppDimens.screenPadV,
        ),
        children: [
          // ── Tips Keselamatan ─────────────────────────────────
          Text('Tips Keselamatan Gempa', style: AppTextStyles.headlineMedium),
          const SizedBox(height: AppDimens.spaceMd),
          ..._safetyTips.asMap().entries.map(
                (e) => _SafetyTipTile(
                  index: e.key + 1,
                  title: e.value.$1,
                  body: e.value.$2,
                ),
              ),
          const SizedBox(height: AppDimens.spaceLg),

          // ── Kontak Darurat ───────────────────────────────────
          Text('Kontak Darurat', style: AppTextStyles.headlineMedium),
          const SizedBox(height: AppDimens.spaceXs),
          Text(
            'Ketuk nomor untuk menelepon langsung.',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: AppDimens.spaceMd),
          ..._emergencyContacts.map((c) => _EmergencyContactTile(contact: c)),
          const SizedBox(height: AppDimens.spaceXl),

          // ── BMKG Link ────────────────────────────────────────
          _buildBmkgLink(context, ref),
          const SizedBox(height: AppDimens.spaceXxl),
        ],
      ),
    );
  }

  Widget _buildBmkgLink(BuildContext context, WidgetRef ref) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openBmkgMap(ref),
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        child: Ink(
          padding: const EdgeInsets.all(AppDimens.spaceMd),
          decoration: BoxDecoration(
            color: AppColors.tertiary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            border: Border.all(color: AppColors.tertiary.withValues(alpha: 0.4)),
          ),
          child: const Row(
            children: [
              Icon(Icons.map_rounded, color: AppColors.tertiaryLight, size: 32),
              SizedBox(width: AppDimens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Peta Risiko Gempa BMKG', style: AppTextStyles.titleMedium),
                    Text('Lihat peta seismik Indonesia terkini', style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              Icon(Icons.open_in_new_rounded, color: AppColors.tertiaryLight),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openBmkgMap(WidgetRef ref) async {
    final tts = ref.read(ttsServiceProvider);
    final uri = Uri.parse('https://www.bmkg.go.id/gempabumi/gempabumi-terkini.bmkg');
    tts.speak('Membuka Peta Risiko Gempa BMKG di browser.');
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      HapticFeedback.lightImpact();
    } else {
      tts.speak('Gagal membuka browser.');
    }
  }
}

class _SafetyTipTile extends ConsumerStatefulWidget {
  const _SafetyTipTile({
    required this.index,
    required this.title,
    required this.body,
  });
  final int index;
  final String title;
  final String body;

  @override
  ConsumerState<_SafetyTipTile> createState() => _SafetyTipTileState();
}

class _SafetyTipTileState extends ConsumerState<_SafetyTipTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.spaceSm),
      child: Semantics(
        button: true,
        label: 'Tips ${widget.index}: ${widget.title}. '
            '${_expanded ? widget.body : "Ketuk dua kali untuk membaca selengkapnya"}.',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              setState(() => _expanded = !_expanded);
              HapticFeedback.lightImpact();
              // Narasikan tip ketika di-expand secara aktif
              if (_expanded) {
                ref.read(ttsServiceProvider).speak('${widget.title}. ${widget.body}');
              }
            },
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            child: Ink(
              padding: const EdgeInsets.all(AppDimens.spaceMd),
              decoration: BoxDecoration(
                color: _expanded ? AppColors.surfaceVariant : AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                border: Border.all(
                  color: _expanded ? AppColors.secondary.withValues(alpha: 0.5) : AppColors.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${widget.index}',
                            style: AppTextStyles.labelMedium.copyWith(color: AppColors.secondary),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppDimens.spaceSm),
                      Expanded(
                        child: Text(widget.title, style: AppTextStyles.titleMedium),
                      ),
                      ExcludeSemantics(
                        child: Icon(
                          _expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  if (_expanded) ...[
                    const SizedBox(height: AppDimens.spaceMd),
                    Text(widget.body, style: AppTextStyles.bodyLarge),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmergencyContactTile extends ConsumerWidget {
  const _EmergencyContactTile({required this.contact});
  final _EmergencyContact contact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.spaceXs),
      child: Semantics(
        button: true,
        label: '${contact.name}: ${contact.number}. ${contact.description}. Ketuk dua kali untuk menelepon.',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _callNumber(ref, contact.number),
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            child: Ink(
              height: AppDimens.touchTarget,
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.spaceMd),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                border: Border.all(color: AppColors.error.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.phone_rounded, color: AppColors.error, size: AppDimens.iconMd),
                  const SizedBox(width: AppDimens.spaceMd),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(contact.name, style: AppTextStyles.titleSmall),
                        Text(contact.description, style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                  Text(
                    contact.number,
                    style: AppTextStyles.headlineSmall.copyWith(color: AppColors.error),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _callNumber(WidgetRef ref, String number) async {
    final tts = ref.read(ttsServiceProvider);
    // Bersihkan spasi atau tanda slash
    final cleanNumber = number.replaceAll(' ', '').replaceAll('/', ',');
    final uri = Uri(scheme: 'tel', path: cleanNumber);

    await tts.stop();

    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      HapticFeedback.lightImpact();
    } else {
      await tts.speak(
        'Tidak dapat melakukan panggilan telepon secara otomatis. '
        'Silakan hubungi nomor $number secara manual.',
      );
    }
  }
}
