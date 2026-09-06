import 'package:flutter/material.dart';

class OnboardingProgressBar extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const OnboardingProgressBar({
    super.key,
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    const Color glowColor = Color(0xFFD4E6A3); // Bright yellowish-green for glow

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Step $currentStep of $totalSteps',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8A827B),
                ),
              ),
              Text(
                '${((currentStep / totalSteps) * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8A827B),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(totalSteps, (index) {
            final bool isCompleted = index < currentStep - 1;
            final bool isCurrent = index == currentStep - 1;

            return Expanded(
              child: Container(
                height: 8,
                margin: EdgeInsets.only(right: index < totalSteps - 1 ? 4.0 : 0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: isCompleted
                      ? primaryColor
                      : (isCurrent ? null : Colors.grey.withOpacity(0.3)),
                  gradient: isCurrent
                      ? LinearGradient(
                          colors: [primaryColor, glowColor],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        )
                      : null,
                  boxShadow: isCurrent
                      ? [
                          BoxShadow(
                            color: glowColor.withOpacity(0.8),
                            blurRadius: 8,
                            spreadRadius: 1,
                            offset: const Offset(0, 0),
                          )
                        ]
                      : null,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
