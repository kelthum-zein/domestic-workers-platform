/// Modele User, identique a UserSerializer dans le backend.
/// Champs : id, username, email, phone, role, telephone_verifie
class UserModel {
  final int id;
  final String username;
  final String? email;
  final String? phone;
  final String role; // CLIENT / AGENT / ADMIN
  final bool telephoneVerifie;

  UserModel({
    required this.id,
    required this.username,
    this.email,
    this.phone,
    required this.role,
    this.telephoneVerifie = false,
  });

  /// Construit un UserModel a partir du JSON renvoye par l'API.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      username: json['username'] ?? '',
      email: json['email'],
      phone: json['phone'],
      role: json['role'] ?? '',
      telephoneVerifie: json['telephone_verifie'] ?? false,
    );
  }

  /// Indique si l'utilisateur est un CLIENT (le seul autorise dans l'app mobile).
  bool get isClient => role == 'CLIENT';
}