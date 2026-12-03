import 'package:flutter/foundation.dart';
import '../helpers/auth_helper.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  final AuthHelper _helper = AuthHelper();

  // State
  User? _user;          
  bool _loading = true; 

  // Getters
  User? get user => _user;
  bool get isLogged => _user != null;
  bool get loading => _loading;

  // Função de recuperacao
  Future<void> load() async {
    _user = await _helper.getSessionUser();
    _loading = false;
    notifyListeners();
  }

  // Valida se logou ou não 
  Future<bool> login(String email, String password) async {
    final user = await _helper.login(email, password);
    if (user == null) return false;

    await _helper.saveSession(user);
    _user = user;
    notifyListeners();
    return true;
  }

  // Cadastra o email ou se já foi cadastrado
  Future<bool> register(String name, String email, String password) async {
    final user = await _helper.register(name, email, password);
    if (user == null) return false;

    await _helper.saveSession(user);  
    _user = user;
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    await _helper.clearSession();
    _user = null;
    notifyListeners();
  }
}