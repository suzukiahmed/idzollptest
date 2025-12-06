import 'dart:developer';

class User {
  final int id;
  final String username;
  final String? email;
  final String? phone;
  final String? firstName;
  final String? lastName;
  final String userType;
  final UserRoles roles;

  User({
    required this.id,
    required this.username,
    this.email,
    this.phone,
    this.firstName,
    this.lastName,
    required this.userType,
    required this.roles,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      phone: json['phone'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      userType: json['userType'],
      roles: UserRoles.fromJson(json['roles']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'phone': phone,
      'firstName': firstName,
      'lastName': lastName,
      'userType': userType,
      'roles': roles.toJson(),
    };
  }
}

class UserRoles {
  final bool isDealer;
  final bool isBuyer;
  final bool isAdmin;

  UserRoles({
    required this.isDealer,
    required this.isBuyer,
    required this.isAdmin,
  });

  factory UserRoles.fromJson(Map<String, dynamic> json) {
    return UserRoles(
      isDealer: json['dealer'] ?? false,
      isBuyer: json['buyer'] ?? false,
      isAdmin: json['admin'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dealer': isDealer,
      'buyer': isBuyer,
      'admin': isAdmin,
    };
  }
}
