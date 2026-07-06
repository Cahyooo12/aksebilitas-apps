import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/stt_service.dart';
import '../../core/audio/tts_service.dart';
import '../../core/audio/voice_command_parser.dart';
import '../../core/constants/app_dimens.dart';
import '../../core/constants/app_strings.dart';
import '../../core/di/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../home/home_provider.dart';
import '../shared/widgets/voice_command_listener.dart';

/// OnboardingScreen — 4 langkah inisialisasi interaktif bagi tunanetra.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _currentStep = 0;

  // State local pengaturan
  double _ttsRate = 0.5;
  String _userName = '';
  bool _isListening = false;
  String _recognizedText = '';

  final _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _playStepNarration();
  }

  Future<void> _playStepNarration() async {
    final tts = ref.read(ttsServiceProvider);
    await tts.stop();

    final String text = switch (_currentStep) {
      0 => AppStrings.onboardingWelcome,
      1 => AppStrings.onboardingAudioSetup,
      2 => AppStrings.onboardingVoiceTest,
      3 => AppStrings.onboardingProfile,
      _ => '',
    };

    await tts.speak(text);
  }

  void _nextStep() {
    HapticFeedback.lightImpact();
    if (_currentStep < 3) {
      setState(() {
        _currentStep++;
      });
      _playStepNarration();
    } else {
      _finishOnboarding();
    }
  }

  Future<void> _finishOnboarding() async {
    HapticFeedback.heavyImpact();
    final tts = ref.read(ttsServiceProvider);
    await tts.speak(AppStrings.onboardingComplete);

    // Simpan data profil baru ke Hive
    final userRepo = ref.read(userRepositoryProvider);
    final currentProfileResult = await userRepo.getProfile();

    await currentProfileResult.flatMapAsync((profile) async {
      final updated = (profile ?? UserProfileEntity(id: 'local_user')).copyWith(
        name: _userName,
        ttsRate: _ttsRate,
        onboardingDone: true,
        updatedAt: DateTime.now(),
      );
      return userRepo.saveProfile(updated);
    });

    // Refresh state global
    ref.invalidate(userProfileProvider);

    if (mounted) {
      context.go(AppRoutes.home);
    }
  }

  // ── STEP 2: TES SUARA ──────────────────────────────────────
  Future<void> _startVoiceTest() async {
    final tts = ref.read(ttsServiceProvider);
    final stt = ref.read(sttServiceProvider);

    await tts.stop();

    setState(() {
      _isListening = true;
      _recognizedText = '';
    });

    await stt.startListening(
      onResult: (text) {
        if (!mounted) return;
        setState(() {
          _recognizedText = text;
        });

        // Pencocokan Instan: deteksi kata "mulai" secara real-time sebelum timeout 5 detik
        final parsed = VoiceCommandParser.parse(text);
        if (parsed.command == VoiceCommand.affirm) {
          ref.read(sttServiceProvider).cancelListening();
          setState(() {
            _isListening = false;
          });
          ref.read(ttsServiceProvider).speak(AppStrings.onboardingVoiceSuccess);
          _nextStep();
        }
      },
      onFinal: (text) {
        _handleVoiceTestResult(text);
      },
      listenFor: const Duration(seconds: 5),
    );
  }

  void _handleVoiceTestResult(String text) {
    final parsed = VoiceCommandParser.parse(text);
    _cleanupStt();

    final tts = ref.read(ttsServiceProvider);

    if (parsed.command == VoiceCommand.affirm) {
      tts.speak(AppStrings.onboardingVoiceSuccess);
      _nextStep();
    } else {
      tts.speak('Ucapan tidak dikenali. Silakan coba tekan tombol uji lagi.');
    }
  }

  void _cleanupStt() {
    ref.read(sttServiceProvider).stopListening();
    if (mounted) {
      setState(() {
        _isListening = false;
      });
    }
  }

  @override
  void dispose() {
    _cleanupStt();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        title: const Text('GEMPAVOX'),
        centerTitle: true,
        backgroundColor: AppColors.primaryDark,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up_rounded),
            color: AppColors.secondary,
            onPressed: _playStepNarration,
          ),
        ],
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppDimens.screenPadH),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Step Indicator
                  LinearProgressIndicator(
                    value: (_currentStep + 1) / 4,
                    backgroundColor: AppColors.surface,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
                    minHeight: 6,
                  ),
                  const SizedBox(height: AppDimens.spaceLg),

                  // Konten Langkah
                  Expanded(
                    child: _buildStepContent(),
                  ),

                  // Tombol Aksi Bawah (88dp)
                  SizedBox(
                    height: AppDimens.touchTarget,
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _nextStep,
                      child: Text(
                        _currentStep == 3 ? 'Selesai' : 'Lanjutkan',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          VoiceCommandListener(
            isListening: _isListening,
            recognizedText: _recognizedText,
            onCancel: _cleanupStt,
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    return switch (_currentStep) {
      0 => _buildWelcomeStep(),
      1 => _buildAudioStep(),
      2 => _buildVoiceTestStep(),
      3 => _buildProfileStep(),
      _ => const SizedBox.shrink(),
    };
  }

  Widget _buildWelcomeStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.accessibility_new_rounded, size: 72, color: AppColors.secondary),
        const SizedBox(height: AppDimens.spaceLg),
        Text(
          'Selamat Datang',
          style: AppTextStyles.displayMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDimens.spaceMd),
        Text(
          'GEMPAVOX dirancang penuh dengan navigasi suara untuk tunanetra.',
          style: AppTextStyles.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildAudioStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Atur Kecepatan Suara',
          style: AppTextStyles.headlineLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDimens.spaceXl),
        Container(
          padding: const EdgeInsets.all(AppDimens.spaceMd),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          ),
          child: Column(
            children: [
              Slider(
                value: _ttsRate,
                min: 0.1,
                max: 1.0,
                divisions: 9,
                activeColor: AppColors.secondary,
                onChanged: (val) {
                  setState(() {
                    _ttsRate = val;
                  });
                  ref.read(ttsServiceProvider).setRate(val);
                },
              ),
              Text(
                'Kecepatan: ${(_ttsRate * 100).round()}%',
                style: AppTextStyles.labelLarge,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimens.spaceLg),
        SizedBox(
          height: AppDimens.touchTarget,
          child: OutlinedButton(
            onPressed: () {
              ref.read(ttsServiceProvider).speak('Ini adalah uji coba kecepatan suara Anda.');
            },
            child: const Text('Uji Suara'),
          ),
        ),
      ],
    );
  }

  Widget _buildVoiceTestStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Uji Perintah Suara',
          style: AppTextStyles.headlineLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDimens.spaceMd),
        Text(
          'Ucapkan "mulai" setelah menekan tombol di bawah.',
          style: AppTextStyles.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDimens.spaceXxl),
        SizedBox(
          height: AppDimens.touchTarget,
          child: ElevatedButton.icon(
            onPressed: _startVoiceTest,
            icon: const Icon(Icons.mic_rounded),
            label: const Text('Mulai Tes Suara'),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Nama Panggilan Anda',
          style: AppTextStyles.headlineLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDimens.spaceLg),
        TextField(
          controller: _textController,
          style: AppTextStyles.bodyLarge,
          decoration: InputDecoration(
            hintText: 'Tulis nama Anda (opsional)',
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
          onChanged: (val) {
            _userName = val;
          },
        ),
        const SizedBox(height: AppDimens.spaceMd),
        Text(
          'Kosongkan jika Anda tidak ingin menggunakan nama panggilan.',
          style: AppTextStyles.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
