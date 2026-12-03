import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../models/user.dart';
import '../persistencia/user_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthHelper {
  final UserHelper _userHelper = UserHelper();
  static const String _sessionKey = 'logged_user_id';


  // Realiza crypto na senha
  String _hash(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  // Valida se foi criado 
  Future<User?> register(String name, String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    // se existir volta null
    final existing = await _userHelper.findByEmail(cleanEmail);
    if (existing != null) return null;
    // se nao existe cadastra
    final user = User(
      name: name.trim(),
      email: cleanEmail,
      password: _hash(password),
    );
    final id = await _userHelper.save(user);

    return User(
      id: id,
      name: user.name,
      email: user.email,
      password: user.password,
    );
  }

  Future<User?> login(String email, String password) async {
    final user = await _userHelper.findByEmail(email.trim().toLowerCase());

    if (user == null) return null;                    
    if (user.password != _hash(password)) return null; 

    return user;
  }

  // Salva id de logind
  Future<void> saveSession(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_sessionKey, user.id!);
  }

  // Se possuir o id salvo devolve id da pessoa logada
 Future<int?> getSessionUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_sessionKey);
  }

  // Se tivermos alguem logado devolve id
  Future<User?> getSessionUser() async {
    final id = await getSessionUserId();

    if (id == null) return null;
    return _userHelper.findById(id);
  }

  // Logout
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}