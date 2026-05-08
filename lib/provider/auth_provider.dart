import 'package:chatify/utils/custom_snackbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

enum AuthStatus { notAuthenticated, authenticating, authenticated, error }

class AuthProvider extends ChangeNotifier {
  AuthStatus status = AuthStatus.notAuthenticated;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? user;

  static AuthProvider instance = AuthProvider();

  Future<void> loginWithEmailAndPassword(
    BuildContext context,
    String email,
    String password,
  ) async {
    status = AuthStatus.authenticating;

    notifyListeners();

    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      user = result.user;

      status = AuthStatus.authenticated;
      print('login sucessfuly');
      CustomSnackBar.showSuccess(context, 'Login Successfully');
      notifyListeners();
    } on FirebaseAuthException catch (e) {
      CustomSnackBar.errorSnackBar(context, 'Login Failed');
      print('ERROR CODE: ${e.code}');
      print('ERROR MESSAGE: ${e.message}');
    }
  }
}
