import '../persistencia/user_helper.dart';

class User {
  final int? id;
  final String name;
  final String email;
  final String password;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toMap() {
    return {
      UserHelper.nameColumn: name,
      UserHelper.emailColumn: email,
      UserHelper.passwordColumn: password,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map[UserHelper.idColumn],
      name: map[UserHelper.nameColumn],
      email: map[UserHelper.emailColumn],
      password: map[UserHelper.passwordColumn],
    );
  }
}