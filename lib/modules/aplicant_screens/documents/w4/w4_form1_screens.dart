import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../../../../providers/usuario_provider.dart';
import '../../../../../widgets/custom_alert_dialog.dart';
import '../../../../../widgets/custom_main_button.dart';
import '../../../../../widgets/signature_pad.dart';

class SSNInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digitsOnly.length > 9 ? digitsOnly.substring(0, 9) : digitsOnly;

    String formatted = limited;
    if (limited.length >= 6) {
      formatted = '${limited.substring(0, 3)}-${limited.substring(3, 5)}-${limited.substring(5)}';
    } else if (limited.length >= 4) {
      formatted = '${limited.substring(0, 3)}-${limited.substring(3)}';
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class W4Form1Screen extends StatefulWidget {
  final void Function(Map<String, dynamic> formData) onNext;
  final String? userId;

  const W4Form1Screen({super.key, required this.onNext, this.userId});

  @override
  State<W4Form1Screen> createState() => _W4Form1ScreenState();
}

class _W4Form1ScreenState extends State<W4Form1Screen> {
  final _employeeSignatureController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _locationController = TextEditingController();
  final _socialSecurityNumberController = TextEditingController();
  final _numberOfQualifyingChildrenController = TextEditingController();
  final _numberOfOtherDependentsController = TextEditingController();
  final _otherIncomeController = TextEditingController();
  final _deductionsController = TextEditingController();

  bool _isSingleOrMarriedSeparately = false;
  bool _isMarriedOrQualifyingSurvivingSpouse = false;
  bool _isHeadOfHousehold = false;
  bool _isMultipleJobsOrSpouseWorks = false;
  bool _showOptionalFields = false;
  bool _submitting = false;

  @override
  void dispose() {
    _employeeSignatureController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _addressController.dispose();
    _locationController.dispose();
    _socialSecurityNumberController.dispose();
    _numberOfQualifyingChildrenController.dispose();
    _numberOfOtherDependentsController.dispose();
    _otherIncomeController.dispose();
    _deductionsController.dispose();
    super.dispose();
  }

  bool _validateRequiredFields() {
    final missing = <String>[];
    if (_firstNameController.text.trim().length < 2) missing.add('First Name');
    if (_lastNameController.text.trim().length < 2) missing.add('Last Name');
    if (_addressController.text.trim().isEmpty) missing.add('Address');
    if (_locationController.text.trim().isEmpty) missing.add('City/State/ZIP');
    if (_socialSecurityNumberController.text.trim().length < 11) missing.add('Social Security Number');
    if (_employeeSignatureController.text.trim().isEmpty) missing.add('Employee Signature');

    if (!(_isSingleOrMarriedSeparately ||
        _isMarriedOrQualifyingSurvivingSpouse ||
        _isHeadOfHousehold ||
        _isMultipleJobsOrSpouseWorks)) {
      missing.add('Filing Status (at least one)');
    }

    if (missing.isNotEmpty) {
      final msg = 'Required fields are missing: ${missing.join(', ')}';
      _showResultDialog(false, 'Required Fields', msg);
      return false;
    }
    return true;
  }

  Future<void> _showResultDialog(bool success, String title, String message) {
    final icon = success ? Icons.check_circle : Icons.cancel;
    final iconColor = success ? Colors.green : Colors.red;

    return showDialog<void>(
      context: context,
      builder: (_) => CustomAlertDialog(
        title: title,
        message: message,
        icon: icon,
        iconColor: iconColor,
        okText: 'Accept',
        showCancel: false,
      ),
    );
  }

  void _clearForm() {
    setState(() {
      _employeeSignatureController.clear();
      _firstNameController.clear();
      _lastNameController.clear();
      _addressController.clear();
      _locationController.clear();
      _socialSecurityNumberController.clear();
      _numberOfQualifyingChildrenController.clear();
      _numberOfOtherDependentsController.clear();
      _otherIncomeController.clear();
      _deductionsController.clear();

      _isSingleOrMarriedSeparately = false;
      _isMarriedOrQualifyingSurvivingSpouse = false;
      _isHeadOfHousehold = false;
      _isMultipleJobsOrSpouseWorks = false;
      _showOptionalFields = false;
      _submitting = false;
    });
  }

  Future<void> _submitForm() async {
    if (_submitting) return;
    if (!_validateRequiredFields()) return;

    setState(() => _submitting = true);

    final usuario = Provider.of<UsuarioProvider>(context, listen: false).usuario;
    final userId = (widget.userId != null && widget.userId!.trim().isNotEmpty)
        ? widget.userId!.trim()
        : (usuario?.id ?? '').trim();
    final token = usuario?.token ?? '';

    if (userId.isEmpty) {
      await _showResultDialog(false, 'Missing user id', 'The user id could not be retrieved..');
      setState(() => _submitting = false);
      return;
    }

    final payload = {
      "firstName": _firstNameController.text,
      "lastName": _lastNameController.text,
      "address": _addressController.text,
      "location": _locationController.text,
      "socialSecurityNumber": _socialSecurityNumberController.text,
      "isSingleOrMarriedSeparately": _isSingleOrMarriedSeparately,
      "isMarriedOrQualifyingSurvivingSpouse": _isMarriedOrQualifyingSurvivingSpouse,
      "isHeadOfHousehold": _isHeadOfHousehold,
      "multipleJobsOrSpouseWorks": _isMultipleJobsOrSpouseWorks,
      "numberOfQualifyingChildren": int.tryParse(_numberOfQualifyingChildrenController.text) ?? 0,
      "numberOfOtherDependents": int.tryParse(_numberOfOtherDependentsController.text) ?? 0,
      "otherIncome": int.tryParse(_otherIncomeController.text) ?? 0,
      "deductions": int.tryParse(_deductionsController.text) ?? 0,
      "extraWithholding": 0,
      "employeeSignature": _employeeSignatureController.text,
      "twoJobsAdjustment": 0,
      "line2AAmount": 0,
      "line2BAmount": 0,
      "payPeriodsPerYear": 0,
      "estimatedItemizedDeductions": 0,
      "standardDeduction": 0,
      "estimatedAdjustments": 0,
    };

    final url = Uri.parse('https://ovion-documents-service.livelymoss-5dbc2da5.centralus.azurecontainerapps.io/documents/users/$userId/register/fw4');
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token.isNotEmpty) headers['Authorization'] = 'Bearer $token';

    try {
      final body = jsonEncode(payload);
      final response = await http.post(url, headers: headers, body: body).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _showResultDialog(true, 'Successful Submission', 'The data was submitted successfully.');
        // limpiar formulario después de que el usuario cierre la alerta
        _clearForm();
      } else {
        String detail = response.body;
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map && decoded.containsKey('errors')) {
            detail = (decoded['errors'] as List).map((e) => e['description']).join('\n');
          } else if (decoded is Map && decoded.containsKey('description')) {
            detail = decoded['description'].toString();
          }
        } catch (_) {}
        await _showResultDialog(false, 'Error Sending (code ${response.statusCode})', detail);
      }
    } on TimeoutException {
      await _showResultDialog(false, 'Timeout', 'The request took too long. Check your connection and try again.');
    } catch (e) {
      await _showResultDialog(false, 'Error', e.toString());
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 0, 0, 0),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        margin: const EdgeInsets.only(left: 8.0, right: 8.0, bottom: 8.0, top: 8.0),
                        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 16.0),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 43, 38, 45),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                          ],
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.arrow_back, color: Colors.white, size: 20),
                            SizedBox(width: 8),
                            Expanded(
                              child: Center(
                                child: Text(
                                  'W4 Form',
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF201E1F),
                  borderRadius: BorderRadius.circular(18),
                  border: const Border(top: BorderSide(color: Colors.orange, width: 3)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      _buildTextField("First Name", controller: _firstNameController),
                      const SizedBox(height: 15),
                      _buildTextField("Last Name", controller: _lastNameController),
                      const SizedBox(height: 15),
                      _buildTextField("Address", controller: _addressController),
                      const SizedBox(height: 15),
                      _buildTextField("City or town, state, and ZIP Code",
                          controller: _locationController, keyboardType: TextInputType.text),
                      const SizedBox(height: 15),
                      _buildTextField("Social Security Number",
                          controller: _socialSecurityNumberController, keyboardType: TextInputType.number),
                      const SizedBox(height: 15),
                      CheckboxListTile(
                        value: _showOptionalFields,
                        onChanged: (v) => setState(() {
                          _showOptionalFields = v ?? false;
                          if (_showOptionalFields) {
                            if (_numberOfQualifyingChildrenController.text.trim().isEmpty) {
                              _numberOfQualifyingChildrenController.text = '0';
                            }
                            if (_numberOfOtherDependentsController.text.trim().isEmpty) {
                              _numberOfOtherDependentsController.text = '0';
                            }
                            if (_otherIncomeController.text.trim().isEmpty) {
                              _otherIncomeController.text = '0';
                            }
                            if (_deductionsController.text.trim().isEmpty) {
                              _deductionsController.text = '0';
                            }
                          }
                        }),
                        title: const Text('You want to fill in optional fields', style: TextStyle(color: Colors.white)),
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: Colors.orange,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                      const SizedBox(height: 10),
                      if (_showOptionalFields) ...[
                        _buildTextField("Number of Qualifying Children",
                            controller: _numberOfQualifyingChildrenController, keyboardType: TextInputType.number),
                        const SizedBox(height: 15),
                        _buildTextField("Number of Other Dependents",
                            controller: _numberOfOtherDependentsController, keyboardType: TextInputType.number),
                        const SizedBox(height: 15),
                        _buildTextField("Other Income",
                            controller: _otherIncomeController, keyboardType: TextInputType.number),
                        const SizedBox(height: 15),
                        _buildTextField("Deductions",
                            controller: _deductionsController, keyboardType: TextInputType.number),
                        const SizedBox(height: 15),
                      ],
                      const SizedBox(height: 8),
                      const Text('Filing Status',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        value: _isSingleOrMarriedSeparately,
                        onChanged: (v) => setState(() {
                          _isSingleOrMarriedSeparately = v ?? false;
                          if (v == true) {
                            _isMarriedOrQualifyingSurvivingSpouse = false;
                            _isHeadOfHousehold = false;
                          }
                        }),
                        title: const Text('Single or Married Separately', style: TextStyle(color: Colors.white)),
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: Colors.orange,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                      CheckboxListTile(
                        value: _isMarriedOrQualifyingSurvivingSpouse,
                        onChanged: (v) => setState(() {
                          _isMarriedOrQualifyingSurvivingSpouse = v ?? false;
                          if (v == true) {
                            _isSingleOrMarriedSeparately = false;
                            _isHeadOfHousehold = false;
                          }
                        }),
                        title: const Text('Married or Qualifying Surviving Spouse',
                            style: TextStyle(color: Colors.white)),
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: Colors.orange,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                      CheckboxListTile(
                        value: _isHeadOfHousehold,
                        onChanged: (v) => setState(() {
                          _isHeadOfHousehold = v ?? false;
                          if (v == true) {
                            _isSingleOrMarriedSeparately = false;
                            _isMarriedOrQualifyingSurvivingSpouse = false;
                          }
                        }),
                        title: const Text('Head of Household', style: TextStyle(color: Colors.white)),
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: Colors.orange,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                      const SizedBox(height: 12),
                      CheckboxListTile(
                        value: _isMultipleJobsOrSpouseWorks,
                        onChanged: (v) => setState(() => _isMultipleJobsOrSpouseWorks = v ?? false),
                        title: const Text('Multiple Jobs or Spouse Works', style: TextStyle(color: Colors.white)),
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: Colors.orange,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                      const SizedBox(height: 20),
                      const Text('Employee Signature', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () async {
                          final base64Img = await showModalBottomSheet<String?>(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) => DraggableScrollableSheet(
                              expand: false,
                              builder: (_, controller) => Container(
                                padding: const EdgeInsets.all(16),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF201E1F),
                                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                                ),
                                child: SignaturePad(height: 320),
                              ),
                            ),
                          );
                          if (base64Img != null && base64Img.isNotEmpty) {
                            setState(() => _employeeSignatureController.text = base64Img);
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF2C252F),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.orange, width: 1),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: _employeeSignatureController.text.isNotEmpty
                                    ? Image.memory(base64Decode(_employeeSignatureController.text), height: 80, fit: BoxFit.contain)
                                    : const Text('Tap to draw your digital signature', style: TextStyle(color: Colors.white54)),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.edit_note, color: Colors.white54, size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      CustomMainButton(
                        text: _submitting ? 'Sending...' : 'Submit',
                        onPressed: _submitting ? null : _submitForm,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, {TextEditingController? controller, TextInputType keyboardType = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: label,
            hintStyle: const TextStyle(color: Colors.white54),
            filled: true,
            fillColor: const Color(0xFF2C252F),
            contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.orange, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.orange, width: 1.5),
            ),
          ),
          style: const TextStyle(color: Colors.white),
          inputFormatters: [
            if (keyboardType == TextInputType.number && label != 'City or town, state, and ZIP Code')
              FilteringTextInputFormatter.digitsOnly,
            if (label == 'Social Security Number') ...[
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(9),
              SSNInputFormatter(),
            ],
          ],
        ),
      ],
    );
  }
}