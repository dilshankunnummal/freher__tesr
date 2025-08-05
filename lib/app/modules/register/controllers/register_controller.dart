import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:muhammed_dilshan_k/app/modules/home/bindings/home_binding.dart';

import '../../home/views/home_view.dart';

class RegisterController extends GetxController {
  var emailController = TextEditingController();
  var passwordController = TextEditingController();
  var confirmPasswordController = TextEditingController();

  var isLoading = false.obs;
  var errorMessage = RxnString();
  var isRegistered = false.obs;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> register() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      errorMessage.value = "Please fill all fields";
      return;
    }

    if (password != confirmPassword) {
      errorMessage.value = "Passwords do not match";
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;
    isRegistered.value = false;

    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Removed updating displayName since no username

      isRegistered.value = true;
      Get.offAll(() => const HomeView(), binding: HomeBinding());
      Get.snackbar('Success', 'Registration Successful!');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        errorMessage.value = 'The password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage.value = 'The account already exists for that email.';
      } else {
        errorMessage.value = 'Registration failed: ${e.message}';
      }
    } catch (e) {
      errorMessage.value = 'Registration failed. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }
}
