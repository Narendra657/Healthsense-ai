import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../widgets/custom_widgets.dart' as custom_widgets;

class ResultsScreen extends StatefulWidget {
  final HealthData healthData;

  const ResultsScreen({super.key, required this.healthData});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HealthProvider>().predictAndExplain();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.results),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: Consumer<HealthProvider>(
        builder: (context, healthProvider, child) {
          if (healthProvider.isLoading) {
            return const custom_widgets.LoadingWidget(
                message: 'Analyzing your health data...');
          }
          if (healthProvider.error != null) {
            return custom_widgets.ErrorWidget(
              message: healthProvider.error!,
              onRetry: () => healthProvider.predictAndExplain(),
            );
          }
          if (healthProvider.lastPrediction == null) {
            return custom_widgets.ErrorWidget(
              message: 'Failed to get prediction',
              onRetry: () => healthProvider.predictAndExplain(),
            );
          }

          final prediction = healthProvider.lastPrediction!;
          final explanation = healthProvider.lastExplanation;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                custom_widgets.RiskIndicatorCard(
                  riskLevel: prediction.riskLevel,
                  riskPercentage: prediction.riskPercentage,
                ),
                const SizedBox(height: AppSpacing.lg),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Risk Assessment', style: AppTextStyles.heading3),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _getRiskDescription(prediction.riskLevel),
                          style: AppTextStyles.body1,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                if (explanation != null && explanation.topFactors.isNotEmpty) ...[
                  const Text('Key Risk Factors', style: AppTextStyles.heading3),
                  const SizedBox(height: AppSpacing.md),
                  ...explanation.topFactors.map((factor) {
                    final isNegative = factor.direction.toLowerCase() == 'increasing';
                    return Card(
                      elevation: 1,
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            Icon(
                              isNegative ? Icons.trending_up : Icons.trending_down,
                              color: isNegative ? AppColors.error : AppColors.success,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    factor.name,
                                    style: AppTextStyles.label.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'Impact: ${(factor.impact * 100).toStringAsFixed(1)}%',
                                    style: AppTextStyles.body2,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              factor.direction,
                              style: AppTextStyles.label.copyWith(
                                color: isNegative ? AppColors.error : AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: AppSpacing.lg),
                ],

                if (explanation != null) ...[
                  ExpansionTile(
                    title: const Text('Detailed Explanation'),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Text(explanation.explanation, style: AppTextStyles.body1),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],

                custom_widgets.CustomButton(
                  label: 'Analyze Image',
                  onPressed: () => Navigator.pushNamed(context, '/image'),
                  icon: Icons.image,
                ),
                const SizedBox(height: AppSpacing.md),
                custom_widgets.CustomButton(
                  label: 'Chat with Assistant',
                  onPressed: () => Navigator.pushNamed(context, '/chat'),
                  icon: Icons.chat_bubble,
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back Home'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _getRiskDescription(String riskLevel) {
    switch (riskLevel.toUpperCase()) {
      case 'LOW':
        return 'Your current health metrics indicate a low risk level. '
            'Continue with healthy lifestyle habits and regular checkups.';
      case 'MEDIUM':
        return 'Your health metrics show a moderate risk level. '
            'Consider consulting with a healthcare provider for personalized advice.';
      case 'HIGH':
        return 'Your health metrics indicate a higher risk level. '
            'Please schedule an appointment with your doctor for evaluation.';
      case 'CRITICAL':
        return 'Your health metrics show critical risk level. '
            'Seek immediate medical attention from a healthcare provider.';
      default:
        return 'Unable to determine risk level. Please try again.';
    }
  }
}
