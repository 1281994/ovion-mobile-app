import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/usuario_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UsuarioProvider extends ChangeNotifier {
  UsuarioData? _usuario;

  UsuarioData? get usuario => _usuario;
  String? get userId => _usuario?.id;
  String get role => _usuario?.role ?? '';
  bool get isAuthenticated => (_usuario?.token ?? '').isNotEmpty;
  String get name => _usuario?.name ?? '';
  String get email => _usuario?.email ?? '';

  Future<void> setUsuario(UsuarioData usuario) async {
    _usuario = usuario;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'usuario_data',
      jsonEncode({
        'id': usuario.id,
        'token': usuario.token,
        'role': usuario.role,
        'name': usuario.name,
        'email': usuario.email,
      }),
    );

    notifyListeners();
  }

  Future<void> loadUsuario() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getString('usuario_data');

    if (data == null) return;

    final decoded = jsonDecode(data);

    _usuario = UsuarioData(
      id: decoded['id'],
      token: decoded['token'],
      role: decoded['role'],
      name: decoded['name'],
      email: decoded['email'],
    );

    notifyListeners();
  }

  Future<void> updateToken(String token) async {
    final u = _usuario;

    if (u == null || u.token == token) return;

    _usuario = u.copyWith(token: token);

    await _saveCurrentUser();

    notifyListeners();
  }

  Future<void> updateProfileInfo({
    String? name,
    String? email,
    String? role,
  }) async {
    final u = _usuario;

    if (u == null) return;

    final next = u.copyWith(name: name, email: email, role: role);

    if (next == u) return;

    _usuario = next;

    await _saveCurrentUser();

    notifyListeners();
  }

  Future<void> clearUsuario() async {
    if (_usuario == null) return;

    _usuario = null;

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('usuario_data');

    notifyListeners();
  }

  Future<void> _saveCurrentUser() async {
    if (_usuario == null) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'usuario_data',
      jsonEncode({
        'id': _usuario!.id,
        'token': _usuario!.token,
        'role': _usuario!.role,
        'name': _usuario!.name,
        'email': _usuario!.email,
      }),
    );
  }
}
