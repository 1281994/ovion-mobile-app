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

class W9Form1Screen extends StatefulWidget {
  final void Function(Map<String, dynamic> formData)? onNext;
  final String? userId;

  const W9Form1Screen({super.key, this.userId, this.onNext});

  @override
  State<W9Form1Screen> createState() => _W9Form1ScreenState();
}

class _W9Form1ScreenState extends State<W9Form1Screen> {
  final _entityNameController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _ssnItinController = TextEditingController();
  final _signatureController = TextEditingController();
  final _otherTaxClassificationController = TextEditingController();
  final _exemptPayeeCodeController = TextEditingController();
  final _fatcaExemptionCodeController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityStateZipController = TextEditingController();
  final _requesterNameAddressController = TextEditingController();
  final _accountNumbersController = TextEditingController();

  final List<String> _federalOptions = [
    'Individual/sole proprietor',
    'C corporation',
    'S corporation',
    'Partnership',
    'Trust/estate',
    'LLC(Specify type below)',
    'Other',
  ];

  // Por defecto seleccionado
  String? _selectedFederalClassification = 'Individual/sole proprietor';

  // Para LLC classification values: 'C','S','P'
  String? _llcClassification;
  bool _submitting = false;
  bool _showOptionalFields = false;
  bool _hasForeignPartners = false;

  @override
  void dispose() {
    _entityNameController.dispose();
    _businessNameController.dispose();
    _ssnItinController.dispose();
    _signatureController.dispose();
    _otherTaxClassificationController.dispose();
    _exemptPayeeCodeController.dispose();
    _fatcaExemptionCodeController.dispose();
    _addressController.dispose();
    _cityStateZipController.dispose();
    _requesterNameAddressController.dispose();
    _accountNumbersController.dispose();
    super.dispose();
  }

  bool get _isEINType {
    final s = _selectedFederalClassification ?? '';
    return s == 'C corporation' ||
        s == 'S corporation' ||
        s == 'Partnership' ||
        s == 'Trust/estate' ||
        s == 'LLC(Specify type below)' ||
        s == 'Other';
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
        okText: 'Aceptar',
        showCancel: false,
      ),
    );
  }

  bool _validateRequiredFields() {
    final missing = <String>[];
    if (_entityNameController.text.trim().length < 2) {
      missing.add('Name of entity/individual');
    }
    if ((_selectedFederalClassification ?? '').isEmpty) {
      missing.add('Federal tax classification');
    }

    if (_isEINType) {
      if ((_ssnItinController.text.trim().length) < 10) {
        missing.add('EIN (formato 22-2222222)');
      }
      if (_selectedFederalClassification == 'LLC(Specify type below)') {
        if ((_llcClassification ?? '').isEmpty) {
          missing.add('Select LLC classification (C, S, P)');
        }
      }
      if (_selectedFederalClassification == 'Other') {
        if (_otherTaxClassificationController.text.trim().length < 2) {
          missing.add('Other tax classification (specify)');
        }
      }
    } else {
      if ((_ssnItinController.text.trim().length) < 11) {
        missing.add('SSN / ITIN (format 333-33-3333)');
      }
    }

    if (_signatureController.text.trim().isEmpty) missing.add('Signature');

    if (missing.isNotEmpty) {
      _showResultDialog(
        false,
        'Required fields',
        'Missing: ${missing.join(', ')}',
      );
      return false;
    }
    return true;
  }

  Future<void> _openSignaturePad() async {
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
      setState(() => _signatureController.text = base64Img);
    }
  }

  String _stripDataPrefix(String s) {
    if (s.isEmpty) return s;
    final idx = s.indexOf(',');
    return (idx >= 0) ? s.substring(idx + 1) : s;
  }

  Future<void> _submitForm() async {
    if (_submitting) return;
    if (!_validateRequiredFields()) return;

    setState(() => _submitting = true);

    final usuario = Provider.of<UsuarioProvider>(
      context,
      listen: false,
    ).usuario;
    final userId = (widget.userId != null && widget.userId!.trim().isNotEmpty)
        ? widget.userId!.trim()
        : (usuario?.id ?? '').trim();
    final token = usuario?.token ?? '';

    if (userId.isEmpty) {
      // print('W9 submit -> missing userId');
      await _showResultDialog(
        false,
        'Missing user id',
        'The user id could not be retrieved.',
      );
      setState(() => _submitting = false);
      return;
    }

    final isIndividualOrSoleProprietor =
        _selectedFederalClassification == 'Individual/sole proprietor';
    final isCCorporation = _selectedFederalClassification == 'C corporation';
    final isSCorporation = _selectedFederalClassification == 'S corporation';
    final isPartnership = _selectedFederalClassification == 'Partnership';
    final isTrustOrEstate = _selectedFederalClassification == 'Trust/estate';
    final isLLC = _selectedFederalClassification == 'LLC(Specify type below)';

    final signatureBase64 = _stripDataPrefix(_signatureController.text.trim());
    final ssnValue = !_isEINType ? _ssnItinController.text.trim() : '';
    final einValue = _isEINType ? _ssnItinController.text.trim() : '';

    // Construir payload EXACTO según spec de la API (solo estas claves)
    final payload = {
      'name': _entityNameController.text.trim(),
      'businessName': _businessNameController.text.trim(),
      'isIndividualOrSoleProprietor': isIndividualOrSoleProprietor,
      'isCCorporation': isCCorporation,
      'isSCorporation': isSCorporation,
      'isPartnership': isPartnership,
      'isTrustOrEstate': isTrustOrEstate,
      'isLLC': isLLC,
      'llcClassification': _llcClassification,
      'otherTaxClassification': _otherTaxClassificationController.text.trim(),
      'hasForeignPartnerOwnerBeneficiary': _hasForeignPartners,
      'exemptPayeeCode': _exemptPayeeCodeController.text.trim(),
      'fatcaExemptionCode': _fatcaExemptionCodeController.text.trim(),
      'address': _addressController.text.trim(),
      'cityStateZip': _cityStateZipController.text.trim(),
      'requesterNameAddress': _requesterNameAddressController.text.trim(),
      'accountNumbers': _accountNumbersController.text.trim(),
      'ssn': ssnValue,
      'ein': einValue,
      'signature': signatureBase64,
      'signatureDate': DateTime.now().toUtc().toIso8601String(),
    };

    // usar el endpoint correcto (fw9) — verifica con la API si corresponde
    final url = Uri.parse(
      'https://ovion-documents-service.livelymoss-5dbc2da5.centralus.azurecontainerapps.io/documents/users/$userId/register/fw9',
    );
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token.isNotEmpty) headers['Authorization'] = 'Bearer $token';

    // Debug prints: URL, headers, payload y body antes de enviar
    // print('W9 submit -> URL: $url');
    // print('W9 submit -> headers: $headers');
    // print('W9 submit -> payload map: $payload');

    try {
      final body = jsonEncode(payload);
      // print('W9 submit -> body json: $body');

      final response = await http
          .post(url, headers: headers, body: body)
          .timeout(const Duration(seconds: 30));

      // print('W9 response -> status: ${response.statusCode}');
      // print('W9 response -> body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _showResultDialog(
          true,
          'Successful shipment',
          'The data was successfully sent.',
        );
        _clearForm();
        widget.onNext?.call(payload);
      } else {
        String detail = response.body;
        // sólo parsear JSON si el body no está vacío
        if (response.body.isNotEmpty) {
          try {
            final decoded = jsonDecode(response.body);
            if (decoded is Map && decoded.containsKey('errors')) {
              // print('W9 response -> errors: ${decoded['errors']}');
              // normaliza detalle para mostrar en la alerta
              if (decoded['errors'] is Map) {
                detail = (decoded['errors'] as Map).entries
                    .map((e) => '${e.key}: ${e.value}')
                    .join('\n');
              } else {
                detail = decoded['errors'].toString();
              }
            } else if (decoded is Map && decoded.containsKey('description')) {
              detail = decoded['description'].toString();
            }
          } catch (parseErr) {
            // print('W9 response -> JSON parse error: $parseErr');
          }
        } else {
          // print('W9 response -> empty body for status ${response.statusCode}');
        }
        await _showResultDialog(
          false,
          'Error al enviar (code ${response.statusCode})',
          detail,
        );
      }
    } on TimeoutException {
      // print('W9 submit -> TimeoutException');
      await _showResultDialog(
        false,
        'Timeout',
        'The request took too long. Please check your connection and try again.',
      );
    } catch (e) {
      // print('W9 submit -> Exception: $e');
      // print('W9 submit -> StackTrace: $st');
      await _showResultDialog(false, 'Error', e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: label,
            hintStyle: const TextStyle(color: Colors.white54),
            filled: true,
            fillColor: const Color(0xFF2C252F),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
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
        ),
      ],
    );
  }

  void _clearForm() {
    _entityNameController.clear();
    _businessNameController.clear();
    _ssnItinController.clear();
    _signatureController.clear();
    _otherTaxClassificationController.clear();
    _exemptPayeeCodeController.clear();
    _fatcaExemptionCodeController.clear();
    _addressController.clear();
    _cityStateZipController.clear();
    _requesterNameAddressController.clear();
    _accountNumbersController.clear();
    if (!mounted) return;
    setState(() {
      _selectedFederalClassification = 'Individual/sole proprietor';
      _llcClassification = null;
      _submitting = false;
      _showOptionalFields = false;
      _hasForeignPartners = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      child: Scaffold(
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
                          margin: const EdgeInsets.only(
                            left: 8.0,
                            right: 8.0,
                            bottom: 8.0,
                            top: 8.0,
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 14.0,
                            horizontal: 16.0,
                          ),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 43, 38, 45),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: const [
                              Icon(
                                Icons.arrow_back,
                                color: Colors.white,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Center(
                                  child: Text(
                                    'W9 Form',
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
                    border: const Border(
                      top: BorderSide(color: Colors.orange, width: 3),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTextField(
                          'Name of entity/individual',
                          _entityNameController,
                        ),
                        const SizedBox(height: 12),
                        _buildTextField(
                          'Business name/disregarded entity name (if different)',
                          _businessNameController,
                        ),
                        const SizedBox(height: 12),

                        Text(
                          'Federal tax classification',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedFederalClassification,
                          items: _federalOptions
                              .map(
                                (o) =>
                                    DropdownMenuItem(value: o, child: Text(o)),
                              )
                              .toList(),
                          onChanged: (v) => setState(() {
                            _selectedFederalClassification = v;
                            _ssnItinController.clear();
                            if (_selectedFederalClassification !=
                                'LLC(Specify type below)') {
                              _llcClassification = null;
                            }
                            if (_selectedFederalClassification != 'Other') {
                              _otherTaxClassificationController.clear();
                            }
                          }),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFF2C252F),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Colors.orange,
                                width: 1,
                              ),
                            ),
                          ),
                          dropdownColor: const Color(0xFF201E1F),
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 12),

                        // SSN / ITIN or EIN input con formato dinámico
                        Text(
                          '${_isEINType ? 'EIN' : 'SSN / ITIN'}:',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _ssnItinController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(9),
                            _isEINType
                                ? EINTextInputFormatter()
                                : SSNTextInputFormatter(),
                          ],
                          decoration: InputDecoration(
                            hintText: _isEINType ? '22-2222222' : '333-33-3333',
                            hintStyle: const TextStyle(color: Colors.white54),
                            filled: true,
                            fillColor: const Color(0xFF2C252F),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 15,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Colors.orange,
                                width: 1,
                              ),
                            ),
                          ),
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 12),

                        // Si seleccionó LLC -> mostrar dropdown de clasificación LLC
                        if (_selectedFederalClassification ==
                            'LLC(Specify type below)') ...[
                          Text(
                            'Select LLC classification (C, S, P):',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: _llcClassification,
                            items: const [
                              DropdownMenuItem(
                                value: 'C',
                                child: Text('C - C Corporation'),
                              ),
                              DropdownMenuItem(
                                value: 'S',
                                child: Text('S - S Corporation'),
                              ),
                              DropdownMenuItem(
                                value: 'P',
                                child: Text('P - Partnership'),
                              ),
                            ],
                            onChanged: (v) =>
                                setState(() => _llcClassification = v),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: const Color(0xFF2C252F),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Colors.orange,
                                  width: 1,
                                ),
                              ),
                            ),
                            dropdownColor: const Color(0xFF201E1F),
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Si seleccionó Other -> mostrar input para especificar
                        if (_selectedFederalClassification == 'Other') ...[
                          Text(
                            'Other tax classification (specify)',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _otherTaxClassificationController,
                            decoration: InputDecoration(
                              hintText: 'Specify other tax classification',
                              hintStyle: const TextStyle(color: Colors.white54),
                              filled: true,
                              fillColor: const Color(0xFF2C252F),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 15,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Colors.orange,
                                  width: 1,
                                ),
                              ),
                            ),
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 12),
                        ],

                        // campos principales (aparecen después de Federal tax classification / SSN-EIN)
                        _buildTextField(
                          'Exempt payee code',
                          _exemptPayeeCodeController,
                        ),
                        const SizedBox(height: 12),
                        _buildTextField(
                          'FATCA exemption code',
                          _fatcaExemptionCodeController,
                        ),
                        const SizedBox(height: 12),
                        _buildTextField('Address', _addressController),
                        const SizedBox(height: 12),
                        _buildTextField(
                          'City, State, ZIP Code',
                          _cityStateZipController,
                        ),
                        const SizedBox(height: 12),

                        // Checkbox: opcionales — ahora está justo después de City, State, ZIP Code
                        CheckboxListTile(
                          value: _showOptionalFields,
                          onChanged: (v) =>
                              setState(() => _showOptionalFields = v ?? false),
                          title: const Text(
                            'optional fields',
                            style: TextStyle(color: Colors.white),
                          ),
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: Colors.orange,
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        ),
                        const SizedBox(height: 8),

                        // Opcionales que muestran si el checkbox está marcado
                        if (_showOptionalFields) ...[
                          _buildTextField(
                            'Name and address of the requester (optional)',
                            _requesterNameAddressController,
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            'List of account numbers here (optional)',
                            _accountNumbersController,
                          ),
                          const SizedBox(height: 12),
                          CheckboxListTile(
                            value: _hasForeignPartners,
                            onChanged: (v) => setState(
                              () => _hasForeignPartners = v ?? false,
                            ),
                            title: const Text(
                              'Check if you have foreign partners, owners, or beneficiaries',
                              style: TextStyle(color: Colors.white),
                            ),
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor: Colors.orange,
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Firma digital al final
                        const SizedBox(height: 16),
                        const Text(
                          'Employee Signature',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: _openSignaturePad,
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF2C252F),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.orange,
                                width: 1,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _signatureController.text.isNotEmpty
                                      ? Image.memory(
                                          base64Decode(
                                            _signatureController.text,
                                          ),
                                          height: 80,
                                          fit: BoxFit.contain,
                                        )
                                      : const Text(
                                          'Tap to draw your digital signature',
                                          style: TextStyle(
                                            color: Colors.white54,
                                          ),
                                        ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.edit_note,
                                  color: Colors.white54,
                                  size: 20,
                                ),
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
      ),
    );
  }
}

/// Formatea 9 dígitos a `XXX-XX-XXXX`
class SSNTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digitsOnly.length > 9
        ? digitsOnly.substring(0, 9)
        : digitsOnly;
    final buffer = StringBuffer();
    for (var i = 0; i < limited.length; i++) {
      if (i == 3 || i == 5) buffer.write('-');
      buffer.write(limited[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Formatea 9 dígitos a `XX-XXXXXXX` (EIN)
class EINTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digitsOnly.length > 9
        ? digitsOnly.substring(0, 9)
        : digitsOnly;
    final buffer = StringBuffer();
    for (var i = 0; i < limited.length; i++) {
      if (i == 2) buffer.write('-');
      buffer.write(limited[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
