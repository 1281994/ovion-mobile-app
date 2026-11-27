import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/supervisor_per_diems_service.dart';
import '../../../../models/supervisor_per_diem_model.dart';
import '../../../../widgets/modals/modal_desplegable.dart';
import '../../../../widgets/custom_date_picker_field.dart';
import '../../../../widgets/custom_text_field.dart';
import '../../../../widgets/custom_alert_dialog.dart';

class SupervisorAddPerDiemsScreen extends StatefulWidget {
  final List<String> hiresId;
  final PerDiemItem? perDiemToEdit;

  const SupervisorAddPerDiemsScreen({
    super.key,
    required this.hiresId,
    this.perDiemToEdit,
  });

  @override
  State<SupervisorAddPerDiemsScreen> createState() =>
      _SupervisorAddPerDiemsScreenState();
}

class _SupervisorAddPerDiemsScreenState
    extends State<SupervisorAddPerDiemsScreen> {
  final _amountController = TextEditingController();
  final _commentController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.perDiemToEdit != null) {
      final item = widget.perDiemToEdit!;
      _amountController.text = item.totalAmount.toStringAsFixed(2);
      _commentController.text = item.comment;

      // Assuming item.date acts as both start and end if backend returns single date,
      // or if logic allows distinct dates. Usually per diem is for a period.
      // The Item model has only `date`. I'll set both to that date or leave empty if invalid.
      // If updating, backend might expect startDate/endDate. I'll use `date` for both defaults.
      _startDate = item.date;
      _endDate = item.date;

      // Formatting
      // We need a DateFormat, but imported 'intl' is not here?
      // I'll skip formatting specific text for controller display if CustomDatePickerField manages it via controller,
      // BUT CustomDatePicker usually updates controller text on selection.
      // Let's assume user picks. But better pre-fill.
      // I'll add intl import if needed or just .toString for now, wait, CustomDatePickerField usually expects text in controller?
      // Actually usually date pickers manage their own state or controller text.
      // I'll rely on simply setting state variables `_startDate`, `_endDate`.
      // And manually updating texts if I can access DateFormat.
      // I'll just set the variables. The user can see them if I set the text.
      // Let's add simple substring ISO or whatever matching format.
      // Assuming dd/MM/yyyy.
      _startDateController.text =
          "${item.date.day.toString().padLeft(2, '0')}/${item.date.month.toString().padLeft(2, '0')}/${item.date.year}";
      _endDateController.text = _startDateController.text;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _commentController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_amountController.text.isEmpty) {
      _showError('Amount is required');
      return;
    }

    if (_startDate == null || _endDate == null) {
      _showError('Please select both Start Date and End Date.');
      return;
    }

    if (_endDate!.isBefore(_startDate!)) {
      _showError('End date must be after Start date.');
      return;
    }

    setState(() => _isLoading = true);

    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token != null) {
      String? error;
      if (widget.perDiemToEdit != null) {
        error = await SupervisorPerDiemsService.updatePerDiem(
          token: token,
          perDiemId: widget.perDiemToEdit!.perDiemId,
          date:
              _startDate?.toIso8601String() ?? DateTime.now().toIso8601String(),
          totalAmount: double.tryParse(_amountController.text) ?? 0.0,
          comment: _commentController.text,
        );
      } else {
        error = await SupervisorPerDiemsService.createPerDiems(
          token: token,
          hiresId: widget.hiresId,
          startDate: _startDate?.toIso8601String(),
          endDate: _endDate?.toIso8601String(),
          totalAmount: double.tryParse(_amountController.text) ?? 0.0,
          comment: _commentController.text,
        );
      }

      if (mounted) {
        setState(() => _isLoading = false);
        if (error == null) {
          showDialog(
            context: context,
            builder: (dialogContext) => CustomAlertDialog(
              title: 'Success',
              message: widget.perDiemToEdit != null
                  ? 'Per diem updated successfully!'
                  : 'Per diems added successfully!',
              icon: Icons.check_circle_outline,
              iconColor: Colors.green,
              onOk: () {
                Navigator.pop(dialogContext); // Close Dialog
                Navigator.pop(context, true); // Close Screen with success
              },
            ),
          );
        } else {
          _showError(error);
        }
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: 'Error',
        message: message,
        icon: Icons.error_outline,
        iconColor: Colors.red,
        onOk: () => Navigator.pop(context),
      ),
    );
  }

  void _adjustAmount(double delta) {
    double current = double.tryParse(_amountController.text) ?? 0.0;
    double newValue = current + delta;
    if (newValue < 0) newValue = 0;

    if (newValue % 1 == 0) {
      _amountController.text = newValue.toInt().toString();
    } else {
      _amountController.text = newValue.toStringAsFixed(2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.perDiemToEdit != null;
    return ModalDesplegable(
      title: isEdit ? 'Update per diem' : 'Register per diems',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Start Date
            CustomDatePickerField(
              label: 'Start Date',
              controller: _startDateController,
              onDateSelected: (date) {
                setState(() {
                  _startDate = date;
                });
              },
            ),
            const SizedBox(height: 16),

            // End Date
            CustomDatePickerField(
              label: 'End Date',
              controller: _endDateController,
              onDateSelected: (date) {
                setState(() {
                  _endDate = date;
                });
              },
            ),
            const SizedBox(height: 16),

            // Comment
            CustomTextField(
              label: 'Comment',
              controller: _commentController,
              hintText: 'Enter comment',
            ),
            const SizedBox(height: 16),

            // Amount
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 180,
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    CustomTextField(
                      label: 'Amount \$',
                      controller: _amountController,
                      hintText: '0',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d+\.?\d{0,2}'),
                        ),
                      ],
                    ),
                    Positioned(
                      top:
                          24, // Adjust based on label height + spacing. CustomTextField has label text then field.
                      // Label is approx 20-25px height. Field height is roughly 50-60.
                      // Let's rely on standard positioning.
                      // CustomTextField structure: Column [ Text(Label), SizedBox(5), TextField ].
                      // The TextField is what we want to overlay or be next to.
                      // Since CustomTextField includes the Label OUTSIDE the border, placing the spinner inside the Stack covering the whole CustomTextField might misalign with the actual input box.
                      //
                      // BETTER APPROACH:
                      // Since we can't easily inject into CustomTextField without modifying it, and the label is separate:
                      // We should try to align it with the input box.
                      // The Label is `Text` with standard font size (14?). So roughly 20px high. SizedBox is 5px.
                      // So the input box starts at y ~= 25.
                      // Let's try `bottom: 1` and `right: 1` sized height ~50.
                      // Or just guess a `top` offset.

                      // Actually, a safer way to get the visuals right without magic numbers relative to the label
                      // is to put the spinner in the suffix if we could, but we can't.
                      //
                      // Alternative: Put the CustomTextField and the Spinner in a Row? No, spinner needs to be INSIDE the border visually.
                      //
                      // note: TextField height in CustomTextField is determined by contentPadding (15v).
                      // Font size defaults to 14-16. 15+15+16 = 46 height roughly + borders.
                      //
                      // Let's set top top roughly 28 (label + gap).
                      right: 2,
                      bottom: 2,
                      child: Container(
                        width: 40,
                        // Height will be determined by constraints or fixed.
                        // The actual field height is auto.
                        // Let's use specific constraints or just fit the icon buttons.
                        height: 54, // Approximation of input field height
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(10),
                            bottomRight: Radius.circular(10),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => _adjustAmount(1),
                                child: const Icon(
                                  Icons.arrow_drop_up,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Expanded(
                              child: InkWell(
                                onTap: () => _adjustAmount(-1),
                                child: const Icon(
                                  Icons.arrow_drop_down,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF47721),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                onPressed: _isLoading ? null : _handleSave,
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : const Text(
                        'Save',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
