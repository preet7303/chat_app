import 'package:chat_app/core/common/custom_button.dart';
import 'package:chat_app/core/common/custom_textfield.dart';
import 'package:chat_app/core/utils/ui_utils.dart';
import 'package:chat_app/data/repositries/auth_repository.dart';
import 'package:chat_app/logic/cubits/auth/auth_cubit.dart';
import 'package:chat_app/logic/cubits/auth/auth_state.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/services/service_locator.dart';
import '../../../router/app_router.dart';
import '../../Home/home_screen.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();

  bool _isPasswordVisible = false;

  final _nameFocus = FocusNode();
  final _usernameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    phoneController.dispose();
    usernameController.dispose();
    _nameFocus.dispose();
    _usernameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _phoneFocus.dispose();

    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return "Please enter full name";
    }
    return null;
  }

  String? _validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return "Please enter username";
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return "Please enter your email";
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return "Please enter valid email address";
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return "Please enter phone number";
    }
    final phoneRegex = RegExp(r'^\+?[\d\s-]{10,}$');
    if (!phoneRegex.hasMatch(value)) {
      return "Please enter valid phone number";
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return "Please enter your password";
    }
    if (value.length < 7) {
      return "Password should atleast have 7 characters";
    }
    return null;
  }

  Future<void> handleSignUp() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      try {
       await getIt<AuthCubit>().signUp(
          username: usernameController.text,
          fullName: nameController.text,
          email: emailController.text,
          password: passwordController.text,
          phoneNumber: phoneController.text,
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));

      }
    }else{
      debugPrint("Form validation failed");
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      bloc:  getIt<AuthCubit>(),
      listener: (context, state){
        if(state.status == AuthStatus.authenticated){
          getIt<AppRouter>().pushRemoveUntil(HomeScreen());

        }else if(state.status == AuthStatus.error && state.error != null){
          UiUtils.showSnackBar(context, message: state.error!);

        }
      },
      builder: (context, state){
        return Scaffold
    (
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Create Account",
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),

                    Text(
                      "Please fill in the details to continue",
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(color: Colors.grey),
                    ),
                    SizedBox(height: 30),
                    CustomTextfield(
                      controller: nameController,
                      hintText: "Full Name",
                      prefixIcon: Icon(Icons.person_outline),
                      validator: _validateName,
                      focusNode: _nameFocus,
                    ),
                    SizedBox(height: 16),
                    CustomTextfield(
                      controller: usernameController,
                      hintText: "Username",
                      prefixIcon: Icon(Icons.alternate_email_outlined),
                      validator: _validateUsername,
                      focusNode: _usernameFocus,
                    ),
                    SizedBox(height: 16),
                    CustomTextfield(
                      controller: emailController,
                      hintText: "Email",
                      prefixIcon: Icon(Icons.email_outlined),
                      validator: _validateEmail,
                      focusNode: _emailFocus,
                    ),
                    SizedBox(height: 16),
                    CustomTextfield(
                      controller: phoneController,
                      hintText: "Phone Number",
                      prefixIcon: Icon(Icons.phone_outlined),
                      validator: _validatePhone,
                      focusNode: _phoneFocus,
                    ),
                    SizedBox(height: 16),
                    CustomTextfield(
                      controller: passwordController,
                      hintText: "Password",
                      obscuretext: !_isPasswordVisible,
                      prefixIcon: Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                        icon: Icon(Icons.visibility),
                      ),
                      validator: _validatePassword,
                      focusNode: _passwordFocus,
                    ),
                    SizedBox(height: 30),
                    CustomButton(onPressed: () {
                      handleSignUp();
                    }, text: 'Create Account'),
                    SizedBox(height: 20),
                    Center(
                      child: RichText(
                        text: TextSpan(
                          text: "Already have an account?",
                          style: TextStyle(color: Colors.grey),
                          children: [
                            TextSpan(
                              text: "Login",
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.pop(context);
                                },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );},
    );
  }
}
