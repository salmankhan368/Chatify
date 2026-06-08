import 'package:chatify/components/custom_textfield.dart';
import 'package:chatify/provider/auth_provider.dart';
import 'package:chatify/utils/routes.dart';
import 'package:chatify/utils/sizes.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  String email = '';
  String password = '';

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(25),
          child: Column(
            children: [
              SizedBox(height: 30),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: AppSizes.screenHeight * 0.050),
                  Image.asset('assets/logo/blue-chat.png', height: 150),
                  SizedBox(height: AppSizes.screenHeight * 0.02),
                  Text(
                    'Welcome back!',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  SizedBox(height: AppSizes.screenHeight * 0.015),
                  Text(
                    'please login into your account',
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: AppSizes.screenHeight * 0.025),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        CustomTextfield(
                          labelText: 'Email',
                          prefixIcon: Iconsax.direct_right,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Enter your email please';
                            } else {
                              return null;
                            }
                          },
                          onSaved: (value) {
                            email = value!.trim();
                            print(email);
                          },
                        ),

                        SizedBox(height: AppSizes.screenHeight * 0.015),

                        // ),
                        CustomTextfield(
                          obsecureText: true,
                          prefixIcon: Iconsax.password_check,
                          suffixIcon: Iconsax.eye,
                          labelText: 'Password',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'enter your password';
                            }
                            if (value.length < 6) {
                              return 'password is too short!';
                            }
                            return null;
                          },
                          onSaved: (value) {
                            password = value!.trim();
                            print(password);
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,

                            children: [
                              Row(
                                children: [
                                  Checkbox(value: true, onChanged: (value) {}),
                                  SizedBox(width: AppSizes.screenWidth * 0.010),
                                  Text('Remember Me'),
                                ],
                              ),
                              TextButton(
                                onPressed: () {},
                                child: Text(
                                  'Forget Password?',
                                  style: TextStyle(color: Colors.blue),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: AppSizes.screenHeight * 0.050),
                        Consumer<AuthProvider>(
                          builder: (context, authProvider, child) {
                            if (authProvider.status ==
                                AuthStatus.authenticating) {
                              return SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(),
                              );
                            }
                            return SizedBox(
                              height: 40,
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                ),
                                onPressed: () async {
                                  if (_formKey.currentState!.validate()) {
                                    _formKey.currentState!.save();
                                    await context
                                        .read<AuthProvider>()
                                        .loginWithEmailAndPassword(
                                          context,
                                          email,
                                          password,
                                        );

                                    final isLogin =
                                        context.read<AuthProvider>().status ==
                                        AuthStatus.authenticated;

                                    if (isLogin) {
                                      Navigator.pushReplacementNamed(
                                        context,
                                        AppRoutes.navigationMenu,
                                      );
                                    }
                                  }
                                },
                                child: Center(
                                  child: Text(
                                    'Login',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        SizedBox(height: AppSizes.screenHeight * 0.030),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.registrationPage,
                            );
                          },
                          child: Center(child: Text('Register')),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
