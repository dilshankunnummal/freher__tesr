import 'package:flutter/material.dart';

import 'package:get/get.dart';

class LoginflutterView extends GetView {
  const LoginflutterView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LoginflutterView'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'LoginflutterView is working',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
