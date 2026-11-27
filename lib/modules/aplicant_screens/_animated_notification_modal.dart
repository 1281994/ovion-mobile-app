import 'package:flutter/material.dart';
import '../../../widgets/modals/notifications_vacancies.dart';

class AnimatedNotificationModal extends StatefulWidget {
  final VoidCallback onClose;
  const AnimatedNotificationModal({super.key, required this.onClose});

  @override
  State<AnimatedNotificationModal> createState() =>
      _AnimatedNotificationModalState();
}

class _AnimatedNotificationModalState extends State<AnimatedNotificationModal>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
      reverseDuration: const Duration(milliseconds: 350),
    );
    _scaleAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInBack,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close() async {
    await _controller.reverse();
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black38,
      child: Center(
        child: ScaleTransition(
          scale: _scaleAnim,
          child: NotificationsVacanciesModal(onClose: _close),
        ),
      ),
    );
  }
}
