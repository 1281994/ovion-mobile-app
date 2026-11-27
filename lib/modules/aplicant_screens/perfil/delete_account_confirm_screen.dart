import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../providers/usuario_provider.dart';
import '../../../../services/auth_service.dart';
import '../../../../widgets/custom_alert_dialog.dart';
import '../../../../widgets/custom_navigation_drawer.dart';

/// Pantalla 2: confirmación con palabra DELETE (estilo GitHub).
class DeleteAccountConfirmScreen extends StatefulWidget {
  const DeleteAccountConfirmScreen({super.key});

  @override
  State<DeleteAccountConfirmScreen> createState() =>
      _DeleteAccountConfirmScreenState();
}

class _DeleteAccountConfirmScreenState
    extends State<DeleteAccountConfirmScreen> {
  static const Color _orange = Color.fromARGB(255, 218, 108, 33);

  final TextEditingController _controller = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSubmit => _controller.text == 'DELETE';

  /// Llama a [AuthService.deleteAccount]: solo envía el **Bearer token** al
  /// endpoint; escribir `DELETE` en el campo es solo validación de UI para el botón.
  Future<void> _deleteAccount() async {
    final token = context.read<UsuarioProvider>().usuario?.token;
    if (token == null || token.isEmpty) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => CustomAlertDialog(
          title: 'Could not delete account',
          message:
              'No session token. Please log out and log in again, then retry.',
          icon: Icons.error_outline,
          iconColor: Colors.redAccent,
          buttonColor: _orange,
          okText: 'OK',
          showCancel: false,
          onOk: () => Navigator.of(dialogContext).pop(),
        ),
      );
      return;
    }

    setState(() => _busy = true);
    final result = await AuthService.deleteAccount(token);
    if (!mounted) return;
    setState(() => _busy = false);

    if (!result.success) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => CustomAlertDialog(
          title: 'Could not delete account',
          message: result.message ?? 'Unknown error.',
          icon: Icons.error_outline,
          iconColor: Colors.redAccent,
          buttonColor: _orange,
          okText: 'OK',
          showCancel: false,
          messageScrollable: true,
          onOk: () => Navigator.of(dialogContext).pop(),
        ),
      );
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => CustomAlertDialog(
        title: 'Account deletion',
        message:
            'Your account deletion has been confirmed. You will be signed out.',
        icon: Icons.check_circle_outline,
        iconColor: Colors.greenAccent,
        buttonColor: _orange,
        okText: 'OK',
        showCancel: false,
        onOk: () {
          Navigator.of(dialogContext).pop();
        },
      ),
    );

    if (!mounted) return;

    await context.read<UsuarioProvider>().clearUsuario();
    CustomNavigationDrawer.clearApplicantProfileCache();

    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
      '/login',
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Confirm Account Deletion',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Are you sure you want to permanently delete your account?',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                          height: 1.4,
                        ),
                        children: [
                          TextSpan(text: 'This action is '),
                          TextSpan(
                            text: 'irreversible',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          TextSpan(
                            text:
                                '. Once confirmed, all your data will be scheduled for permanent deletion within 30 days. You will lose access to:',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _bulletList(const [
                      'Your profile and employment history',
                      'Your document library (CV, certifications, licenses)',
                      'Your job applications and alerts',
                      'Your signed tax forms (W-4, W-9)',
                    ]),
                    const SizedBox(height: 24),
                    const Text(
                      'To confirm, please type: DELETE',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _controller,
                      enabled: !_busy,
                      style: const TextStyle(color: Colors.white),
                      cursorColor: _orange,
                      decoration: InputDecoration(
                        hintText: 'DELETE',
                        hintStyle: TextStyle(
                          color: Colors.white.withValues(alpha: 0.35),
                        ),
                        filled: true,
                        fillColor: const Color(0xFF231F20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Colors.white24),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Colors.white24),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: _orange,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OutlinedButton(
                    onPressed: _busy ? null : () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Back'),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: (!_canSubmit || _busy) ? null : _deleteAccount,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade800,
                      disabledBackgroundColor: Colors.grey.shade800,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _busy
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Permanently Delete My Account',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bulletList(List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((t) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('• ', style: TextStyle(color: _orange, fontSize: 16)),
              Expanded(
                child: Text(
                  t,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
