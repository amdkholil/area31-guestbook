import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:guestbook/app/auth/auth_service.dart';
import 'package:guestbook/app/common/app_background.dart';
import 'package:rounded_loading_button_plus/rounded_loading_button.dart';
// import 'package:rounded_loading_button_plus/rounded_loading_button.dart';

import 'package:tiny_alert/tiny_alert.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController user = TextEditingController();
  TextEditingController pass = TextEditingController();
  RoundedLoadingButtonController buttonController =
      RoundedLoadingButtonController();
  AuthService authService = AuthService();
  bool hidePass = true;

  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      var auth =
          await authService.login(username: user.text, password: pass.text);
      if (auth != null) {
        if (auth.access != null && auth.refresh != null) {
          buttonController.success();
          if (mounted) {
            Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
          }
        } else {
          buttonController.error();
          if (mounted) {
            TinyAlert.warning(context,
                title: 'Failed!',
                message: auth.detail ?? "Please check your credentials!");
          }
        }
      }
    } else {
      buttonController.error();
      if (mounted) {
        TinyAlert.error(context,
            title: 'Error!', message: 'Something went wrong!');
      }
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: AppBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final landscape = constraints.maxWidth > constraints.maxHeight;
              return SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 32)
                        .clamp(0.0, double.infinity)
                        .toDouble(),
                  ),
                  child: Center(
                    child: Form(
                      key: _formKey,
                      child: SizedBox(
                        width: 350,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/img/logo_small.png',
                              height: landscape ? 36 : 50,
                            ),
                            Text(
                              'Login',
                              style: TextStyle(
                                fontSize: landscape ? 26 : 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.amber,
                              ),
                            ),
                            SizedBox(height: landscape ? 16 : 40),
                            TextFormField(
                              controller: user,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your username';
                                }
                                return null;
                              },
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                labelText: 'Username',
                              ),
                            ),
                            SizedBox(height: landscape ? 12 : 20),
                            Stack(
                              children: [
                                TextFormField(
                                  controller: pass,
                                  obscureText: hidePass,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your password';
                                    }
                                    return null;
                                  },
                                  style: const TextStyle(color: Colors.white),
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    labelText: 'Password',
                                  ),
                                ),
                                Positioned(
                                    right: 0,
                                    top: 4,
                                    child: TextButton(
                                      onPressed: () {
                                        setState(() {
                                          hidePass = !hidePass;
                                        });
                                      },
                                      child: hidePass
                                          ? const Text("show")
                                          : const Text("hide"),
                                    ))
                              ],
                            ),
                            SizedBox(height: landscape ? 18 : 32),
                            RoundedLoadingButton(
                              controller: buttonController,
                              onPressed: () async {
                                FocusManager.instance.primaryFocus?.unfocus();
                                await _login();
                                buttonController.reset();
                              },
                              color: Colors.amber[700],
                              child: const Text(
                                'Login',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
