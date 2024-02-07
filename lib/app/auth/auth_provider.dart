import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:guestbook/app/auth/auth.dart';

final AuthService authService = AuthService();

final authRefresToken = FutureProvider<AuthModel?>((ref) async {
  var auth = await authService.refreshToken();
  return auth;
});
