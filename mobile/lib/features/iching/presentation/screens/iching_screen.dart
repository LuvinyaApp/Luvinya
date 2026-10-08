// Dosya: lib/features/iching/presentation/screens/iching_screen.dart
// Amaç: Soru yazıp sikke atarak kehanet sonucunu gösteren ekran.
// Backend bağı: ichingControllerProvider üzerinden POST /api/iching/cast (contract Bölüm 4)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/widgets/minimal_button.dart';
import '../../../auth/presentation/widgets/minimal_text_field.dart';
import '../controllers/iching_provider.dart';

/// I Ching ekranı.
///
/// [userId] login sonrası alınan kendi kullanıcı kimliğidir.
// TODO(BACKEND): Backend endpoint'i canlanınca gerçek hexagram akacak.
class IchingScreen extends ConsumerStatefulWidget {
  final String userId;

  const IchingScreen({super.key, required this.userId});

  @override
  ConsumerState<IchingScreen> createState() => _IchingScreenState();
}

class _IchingScreenState extends ConsumerState<IchingScreen> {
  final _questionController = TextEditingController();
  String? _formError;

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncResult = ref.watch(ichingControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.linenBackground,
      appBar: AppBar(
        title: Text(AppStrings.ichingTitle, style: AppTypography.displayMedium),
        backgroundColor: AppColors.linenBackground,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MinimalTextField(
                controller: _questionController,
                label: AppStrings.ichingTitle,
                hint: AppStrings.ichingHint,
              ),
              if (_formError != null) ...[
                const SizedBox(height: 6),
                Text(_formError!, style: AppTypography.bodySmall),
              ],
              const SizedBox(height: 12),
              MinimalButton(
                text: AppStrings.ichingCast,
                onPressed: () {
                  // NEDEN: Event içinde read kullanılır, gereksiz rebuild önlenir.
                  final question = _questionController.text.trim();
                  if (question.isEmpty) {
                    setState(() {
                      _formError = AppStrings.ichingQuestionRequired;
                    });
                    return;
                  }
                  setState(() => _formError = null);
                  ref.read(ichingControllerProvider.notifier).cast(
                        userId: widget.userId,
                        question: question,
                      );
                },
              ),
              const SizedBox(height: 24),
              Expanded(
                child: asyncResult.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(AppStrings.genericError),
                        const SizedBox(height: 12),
                        MinimalButton(
                          text: AppStrings.retry,
                          onPressed: () {
                            final question =
                                _questionController.text.trim();
                            if (question.isEmpty) return;
                            ref
                                .read(ichingControllerProvider.notifier)
                                .cast(
                                  userId: widget.userId,
                                  question: question,
                                );
                          },
                        ),
                      ],
                    ),
                  ),
                  data: (result) {
                    if (result == null) {
                      return const Center(
                        child: Text(AppStrings.ichingEmpty),
                      );
                    }
                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${result.number} - ${result.name}',
                            style: AppTypography.displayMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(result.summary,
                              style: AppTypography.bodySmall),
                          const SizedBox(height: 8),
                          Text(result.advice,
                              style: AppTypography.bodySmall),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
