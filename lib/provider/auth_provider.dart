import 'package:chatify/utils/custom_snackbar.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

enum AuthStatus { notAuthenticated, authenticating, authenticated, error }

class AuthProvider extends ChangeNotifier {
  AuthStatus status = AuthStatus.notAuthenticated;

  FirebaseAuth _auth = FirebaseAuth.instance;

  User? user;

  AuthProvider() {
    _checkCurrentUserIsAuthenticated();
  }

  void _checkCurrentUserIsAuthenticated() async {
    user = _auth.currentUser;

    if (user != null) {
      status = AuthStatus.authenticated;
    } else {
      status = AuthStatus.notAuthenticated;
    }

    notifyListeners();
  }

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

  //signup
  Future<void> registerWithEmailAndPassword(
    String email,
    String password,
    Future<void> onSuccess(String uid),
  ) async {
    status = AuthStatus.authenticating;

    notifyListeners();

    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      user = result.user;

      status = AuthStatus.authenticated;

      notifyListeners();

      if (user != null) {
        await onSuccess(user!.uid);
      }
    } on FirebaseAuthException catch (e) {
      status = AuthStatus.notAuthenticated;

      notifyListeners();

      print('ERROR CODE: ${e.code}');
      print('ERROR MESSAGE: ${e.message}');
    }
  }

  Future<void> logOutUser(
    Future<void> Function() onSuccess,
    BuildContext context,
  ) async {
    try {
      await _auth.signOut();

      user = null;
      status = AuthStatus.notAuthenticated;

      notifyListeners();

      await onSuccess();

      CustomSnackBar.showSuccess(context, 'Logout Successfully');
    } catch (e) {
      CustomSnackBar.errorSnackBar(context, 'Error Logging Out');
    }
  }
}
