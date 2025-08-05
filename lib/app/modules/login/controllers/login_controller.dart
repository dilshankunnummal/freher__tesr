import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginController extends GetxController {
  var emailController = TextEditingController();
  var passwordController = TextEditingController();

  var isLoading = false.obs;
  var errorMessage = RxnString();
  var isLoggedIn = false.obs;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      errorMessage.value = "Please enter email and password";
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;
    isLoggedIn.value = false;

    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      isLoggedIn.value = true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        errorMessage.value = 'No user found for that email.';
      } else if (e.code == 'wrong-password') {
        errorMessage.value = 'Wrong password provided.';
      } else {
        errorMessage.value = 'Login failed: ${e.message}';
      }
    } catch (e) {
      errorMessage.value = 'Login failed. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    isLoggedIn.value = false;
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
