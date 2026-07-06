import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/stt_service.dart';
import '../../core/audio/tts_service.dart';
import '../../core/audio/voice_command_parser.dart';
import '../../core/constants/app_dimens.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/simulation_session_entity.dart';
import '../shared/widgets/gempavox_scaffold.dart';
import '../shared/widgets/voice_command_listener.dart';
import 'simulation_provider.dart';

class _ScenarioNode {
  const _ScenarioNode({
    required this.id,
    required this.situation,
    required this.optionA,
    required this.optionB,
    required this.isCorrectA,
    required this.feedbackA,
    required this.feedbackB,
    this.nextNodeA,
    this.nextNodeB,
    this.isTerminal = false,
  });

  final String id;
  final String situation;
  final String optionA;
  final String optionB;
  final bool isCorrectA;
  final String feedbackA;
  final String feedbackB;
  final String? nextNodeA;
  final String? nextNodeB;
  final bool isTerminal;
}

// Skenario dummy minimal untuk Level 1 (Dalam Ruangan)
const _level1Nodes = [
  _ScenarioNode(
    id: 'l1_n1',
    situation: 'Guncangan keras gempa dimulai. Anda sedang di ruang tamu. Lemari kaca bergoyang.',
    optionA: 'Berlindung di bawah meja kayu terdekat',
    optionB: 'Berlari kencang keluar pintu utama',
    isCorrectA: true,
    feedbackA: 'Tepat! Berlindung di bawah meja melindungi kepala dari serpihan kaca lemari.',
    feedbackB: 'Kurang aman. Puing lemari atau atap berisiko runtuh saat Anda berlari.',
    nextNodeA: 'l1_n2',
    nextNodeB: 'l1_n2',
  ),
  _ScenarioNode(
    id: 'l1_n2',
    situation: 'Guncangan utama berhenti. Tercium bau gas bocor menyengat di dapur.',
    optionA: 'Nyalakan lampu untuk memeriksa dapur',
    optionB: 'Buka jendela dapur lebar-lebar & cabut regulator gas',
    isCorrectA: false,
    feedbackA: 'Berbahaya! Percikan listrik dari saklar lampu bisa memicu ledakan gas.',
    feedbackB: 'Tepat! Membuka ventilasi mencegah akumulasi gas berbahaya.',
    nextNodeA: 'l1_n3',
    nextNodeB: 'l1_n3',
  ),
  _ScenarioNode(
    id: 'l1_n3',
    situation: 'Kondisi mulai tenang. Anda bersiap evakuasi ke titik kumpul aman.',
    optionA: 'Bawa tas siaga bencana & gunakan tangga biasa',
    optionB: 'Gunakan lift apartemen agar cepat sampai bawah',
    isCorrectA: true,
    feedbackA: 'Tepat! Selalu gunakan tangga darurat karena gempa susulan bisa memutus listrik lift.',
    feedbackB: 'Berbahaya! Anda bisa terjebak di dalam lift jika ada gempa susulan.',
    isTerminal: true,
  ),
];

// Skenario dummy minimal untuk Level 2 (Luar Ruangan)
const _level2Nodes = [
  _ScenarioNode(
    id: 'l2_n1',
    situation: 'Gempa mengguncang saat Anda berada di jalan trotoar dekat tiang listrik besar.',
    optionA: 'Menjauh ke area lapangan terbuka terdekat',
    optionB: 'Berlindung di bawah halte bus beratap kaca',
    isCorrectA: true,
    feedbackA: 'Tepat! Menghindari objek tinggi mencegah tertimpa tiang roboh.',
    feedbackB: 'Sangat berbahaya! Atap halte kaca bisa pecah menimpa Anda.',
    nextNodeA: 'l2_n2',
    nextNodeB: 'l2_n2',
  ),
  _ScenarioNode(
    id: 'l2_n2',
    situation: 'Guncangan mereda. Anda melihat kabel listrik terkelupas jatuh di genangan air dekat Anda.',
    optionA: 'Lompati kabel dengan hati-hati',
    optionB: 'Putar balik mencari jalur memutar yang kering',
    isCorrectA: false,
    feedbackA: 'Berbahaya! Air menghantarkan listrik bertegangan tinggi.',
    feedbackB: 'Tepat! Menjauhi area basah berlistrik adalah keputusan paling aman.',
    isTerminal: true,
  ),
];

class SimulationActiveScreen extends ConsumerStatefulWidget {
  const SimulationActiveScreen({super.key, required this.levelName});

  final String levelName;

  @override
  ConsumerState<SimulationActiveScreen> createState() => _SimulationActiveScreenState();
}

class _SimulationActiveScreenState extends ConsumerState<SimulationActiveScreen> {
  bool _isListening = false;
  String _recognizedText = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _narrateNode();
    });
  }

  SimulationLevel get _level {
    return widget.levelName == SimulationLevel.level2.name
        ? SimulationLevel.level2
        : SimulationLevel.level1;
  }

  List<_ScenarioNode> get _currentNodes {
    return _level == SimulationLevel.level2 ? _level2Nodes : _level1Nodes;
  }

  _ScenarioNode? _getNodeAt(int index) {
    final nodes = _currentNodes;
    if (index >= 0 && index < nodes.length) {
      return nodes[index];
    }
    return null;
  }

  Future<void> _narrateNode() async {
    final state = ref.read(simulationNotifierProvider);
    if (state is! SimulationInProgress) return;

    final node = _getNodeAt(state.currentNodeIndex);
    if (node == null) return;

    final tts = ref.read(ttsServiceProvider);
    final narration = AppStrings.simulationNode(
      node.situation,
      [node.optionA, node.optionB],
    );

    await tts.speak(narration);
  }

  Future<void> _startVoiceListening() async {
    final tts = ref.read(ttsServiceProvider);
    final stt = ref.read(sttServiceProvider);

    await tts.stop();

    setState(() {
      _isListening = true;
      _recognizedText = '';
    });

    await stt.startListening(
      onResult: (text) {
        setState(() {
          _recognizedText = text;
        });
      },
      onFinal: (text) {
        _handleDecisionVoice(text);
      },
      listenFor: const Duration(seconds: 5),
    );
  }

  void _handleDecisionVoice(String text) {
    _cleanupStt();

    final parsed = VoiceCommandParser.parse(text);

    // Parsing fuzzy simple untuk voice choice
    final normalized = text.toLowerCase();
    if (normalized.contains('a') || normalized.contains('satu') || normalized.contains('pertama')) {
      _selectOption(true);
    } else if (normalized.contains('b') || normalized.contains('dua') || normalized.contains('kedua')) {
      _selectOption(false);
    } else if (parsed.command == VoiceCommand.repeat) {
      _narrateNode();
    } else {
      ref.read(ttsServiceProvider).speak('Pilihan tidak dikenali. Katakan pilihan A atau pilihan B.');
    }
  }

  Future<void> _selectOption(bool isOptionA) async {
    final state = ref.read(simulationNotifierProvider);
    if (state is! SimulationInProgress) return;

    final node = _getNodeAt(state.currentNodeIndex);
    if (node == null) return;

    final tts = ref.read(ttsServiceProvider);
    final notifier = ref.read(simulationNotifierProvider.notifier);

    // 1. Tentukan kebenaran & feedback
    final bool isCorrect = isOptionA ? node.isCorrectA : !node.isCorrectA;
    final feedback = isOptionA
        ? (node.isCorrectA ? node.feedbackA : node.feedbackA)
        : (node.isCorrectA ? node.feedbackB : node.feedbackB);

    final completeFeedback = isCorrect
        ? AppStrings.simulationFeedbackCorrect(isOptionA ? 'A' : 'B') + ' ' + feedback
        : AppStrings.simulationFeedbackWrong(isOptionA ? 'A' : 'B', feedback);

    // 2. Play feedback
    HapticFeedback.lightImpact();
    await tts.speak(completeFeedback);

    // 3. Jeda untuk membiarkan feedback selesai dibaca
    await Future<void>.delayed(const Duration(milliseconds: 6000));

    if (!mounted) return;

    // 4. Catat keputusan di state machine
    final choiceId = '${node.id}_${isOptionA ? "A" : "B"}';
    notifier.recordDecision(choiceId, isCorrect);

    // Cek apakah node berikutnya adalah akhir skenario
    if (node.isTerminal || state.currentNodeIndex + 1 >= _currentNodes.length) {
      // Selesai simulasi
      await notifier.completeSimulation(
        isCorrect ? SimulationOutcome.success : SimulationOutcome.failed,
      );
      if (mounted) {
        // Pindah ke result screen
        context.go('${AppRoutes.simulation}/result');
      }
    } else {
      // Lanjut ke node berikutnya
      _narrateNode();
    }
  }

  void _cleanupStt() {
    ref.read(sttServiceProvider).stopListening();
    if (mounted) {
      setState(() {
        _isListening = false;
        _recognizedText = '';
      });
    }
  }

  void _confirmQuit() {
    HapticFeedback.heavyImpact();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Keluar Simulasi?'),
        content: const Text('Progres simulasi aktif Anda akan hilang.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _cleanupStt();
              ref.read(simulationNotifierProvider.notifier).reset();
              context.go(AppRoutes.simulation);
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final simState = ref.watch(simulationNotifierProvider);

    if (simState is! SimulationInProgress) {
      return const Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final node = _getNodeAt(simState.currentNodeIndex);
    if (node == null) {
      return const Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Stack(
      children: [
        GempavoxScaffold(
          title: widget.levelName == SimulationLevel.level2.name
              ? 'Simulasi Level 2'
              : 'Simulasi Level 1',
          screenNarration: '', // di-handle manual oleh didChangeDependencies di sub class
          showBackButton: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.exit_to_app_rounded),
              onPressed: _confirmQuit,
              tooltip: 'Keluar Simulasi',
            ),
          ],
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.screenPadH),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Step Indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pilihan ${simState.currentNodeIndex + 1} dari ${_currentNodes.length}',
                      style: AppTextStyles.bodySmall,
                    ),
                    const Icon(Icons.warning_amber_rounded, color: AppColors.error),
                  ],
                ),
                const SizedBox(height: AppDimens.spaceSm),
                LinearProgressIndicator(
                  value: (simState.currentNodeIndex + 1) / _currentNodes.length,
                  backgroundColor: AppColors.surface,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.error),
                ),
                const SizedBox(height: AppDimens.spaceLg),

                // Narasi Situasi
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(AppDimens.spaceMd),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Center(
                      child: SingleChildScrollView(
                        child: Text(
                          node.situation,
                          style: AppTextStyles.headlineMedium,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppDimens.spaceLg),

                // Pilihan A (88dp)
                SizedBox(
                  height: AppDimens.touchTarget,
                  child: OutlinedButton(
                    onPressed: () => _selectOption(true),
                    child: Text(
                      'A: ${node.optionA}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: AppDimens.spaceSm),

                // Pilihan B (88dp)
                SizedBox(
                  height: AppDimens.touchTarget,
                  child: OutlinedButton(
                    onPressed: () => _selectOption(false),
                    child: Text(
                      'B: ${node.optionB}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: AppDimens.spaceLg),

                // Voice control trigger (88dp)
                SizedBox(
                  height: AppDimens.touchTarget,
                  child: ElevatedButton.icon(
                    onPressed: _startVoiceListening,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.tertiary,
                    ),
                    icon: const Icon(Icons.mic_rounded),
                    label: const Text('Gunakan Suara Anda'),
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
    );
  }
}
