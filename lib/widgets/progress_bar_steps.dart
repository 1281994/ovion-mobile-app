import 'package:flutter/material.dart';

class ProgressBarSteps extends StatelessWidget {
  final int currentStep; // 1-based index
  final int totalSteps;
  const ProgressBarSteps({
    super.key,
    required this.currentStep,
    this.totalSteps = 4,
  });

  @override
  Widget build(BuildContext context) {
    const Color activeColor = Color.fromARGB(255, 218, 108, 33);
    const Color inactiveColor = Colors.white;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalSteps * 2 - 1, (i) {
        if (i % 2 == 0) {
          int step = i ~/ 2 + 1;
          return Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: step <= currentStep ? activeColor : inactiveColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: activeColor,
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                '$step',
                style: TextStyle(
                  color: step <= currentStep ? Colors.white : activeColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          );
        } else {
          int barIndex = (i - 1) ~/ 2 + 1;
          return Container(
            width: 40,
            height: 6,
            decoration: BoxDecoration(
              color: barIndex < currentStep ? activeColor : inactiveColor,
              borderRadius: BorderRadius.circular(3),
            ),
          );
        }
      }),
    );
  }
}
