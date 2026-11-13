import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String role; // 'waiter', 'koki', 'kasir', 'owner'
  final String pin;
  final String outletName; // Field wajib outletName

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.pin,
    required this.outletName,
  });
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

class AuthRepository {
  // Mock Data Staf Bawaan dengan outletName
  final List<UserModel> _users = [
    UserModel(
      id: 'u1',
      name: 'Budi (Pelayan)',
      email: 'waiter@restohub.com',
      role: 'waiter',
      pin: '1234',
      outletName: 'RestoHub Pusat',
    ),
    UserModel(
      id: 'u2',
      name: 'Chef Juna',
      email: 'koki@restohub.com',
      role: 'koki',
      pin: '1234',
      outletName: 'RestoHub Pusat',
    ),
    UserModel(
      id: 'u3',
      name: 'Siti (Kasir)',
      email: 'kasir@restohub.com',
      role: 'kasir',
      pin: '1234',
      outletName: 'RestoHub Pusat',
    ),
    UserModel(
      id: 'u4',
      name: 'Pak Hendra',
      email: 'owner@restohub.com',
      role: 'owner',
      pin: '1234',
      outletName: 'RestoHub Pusat',
    ),
  ];

  Future<UserModel?> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _users.firstWhere(
          (u) => u.email.toLowerCase() == email.toLowerCase(),
      orElse: () => UserModel(
        id: 'u-temp',
        name: 'Staf Resto',
        email: email,
        role: 'waiter',
        pin: '1234',
        outletName: 'RestoHub Pusat',
      ),
    );
  }

  // Login instan berdasarkan Peran
  Future<UserModel?> loginAsRole(String role) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _users.firstWhere(
          (u) => u.role == role,
      orElse: () => _users.first,
    );
  }

  // Pendaftaran Pengguna Baru
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String role,
    required String pin,
    String outletName = 'RestoHub Pusat',
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final newUser = UserModel(
      id: 'u-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      role: role,
      pin: pin,
      outletName: outletName,
    );
    _users.add(newUser);
    return newUser;
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 100));
  }
}