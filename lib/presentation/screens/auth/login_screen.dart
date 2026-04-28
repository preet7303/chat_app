import 'package:chat_app/core/common/custom_button.dart';
import 'package:chat_app/data/services/service_locator.dart';
import 'package:chat_app/logic/cubits/auth/auth_state.dart';
import 'package:chat_app/presentation/Home/home_screen.dart';
import 'package:chat_app/presentation/screens/auth/signup_screen.dart';
import 'package:chat_app/router/app_router.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../config/theme/app_theme.dart';
import '../../../core/common/custom_textfield.dart';
import '../../../core/utils/ui_utils.dart';
import '../../../logic/cubits/auth/auth_cubit.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isPasswordVisible = false; 
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();


  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return "Please enter your password";
    }
    if (value.length < 7) {
      return "Password should atleast have 7 characters";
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

  Future<void> handleSignIn() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      try {
        getIt<AuthCubit>().signIn(
          email: emailController.text,
          password: passwordController.text,
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));

      }
    }else{
      debugPrint("Form validation failed");
    }
  }




  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
        bloc:  getIt<AuthCubit>(),
    listener: (context, state){
    if(state.status == AuthStatus.authenticated){
    getIt<AppRouter>().pushRemoveUntil(HomeScreen());

    }else if(state.status == AuthStatus.error && state.error != null){
    UiUtils.showSnackBar(context, message: state.error!,);

    }
    },
    builder: (context, state){
    return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                //    padding: EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 30),
                    Text(
                      "Welcome Back",
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Sign in to continue",
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(color: Colors.grey),
                    ),
                    const SizedBox(height: 30),
                    CustomTextfield(
                      controller: emailController,
                      hintText: "Email",
                      prefixIcon: Icon(Icons.email_outlined),
                      validator: _validateEmail,
                      focusNode: _emailFocus,
                    ),
                    SizedBox(height: 16),
                    CustomTextfield(
                      controller: passwordController,
                      hintText: "Password",
                      obscuretext: !_isPasswordVisible,
                      prefixIcon: Icon(Icons.lock_clock_outlined),
                      suffixIcon:IconButton(onPressed: (){
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      }, icon: Icon(Icons.visibility)),
                      validator: _validatePassword,
                      focusNode: _passwordFocus,
                    ),
                    SizedBox(height: 30),
                    CustomButton(onPressed: () {
                      handleSignIn();
                    },
                    text: 'Login'
                    , child: state.status == AuthStatus.loading?
                      const CircularProgressIndicator():
                      const Text("Login", style: TextStyle(
                        color: Colors.white
                      ),),),
                    SizedBox(height: 20),
                    Center(
                      child: RichText(
                        text: TextSpan(
                          text: "Don't have an account?",
                          style: TextStyle(color: Colors.grey),
                          children: [
                            TextSpan(
                              text: "Sign Up",
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = ()  {
                                  // Navigator.push(
                                  //   context,
                                  //   // MaterialPageRoute(
                                  //   //   builder: (_) => SignupScreen(),
                                  //   // ),
                                  getIt<AppRouter>().push(SignupScreen());
                                  //);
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
