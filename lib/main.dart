import 'package:chat_app/data/repositries/chat_repository.dart';
import 'package:chat_app/data/services/service_locator.dart';
import 'package:chat_app/logic/cubits/auth/auth_cubit.dart';
import 'package:chat_app/logic/cubits/auth/auth_state.dart';
import 'package:chat_app/logic/observer/app_life_cycle_observer.dart';
import 'package:chat_app/presentation/Home/home_screen.dart';
import 'package:chat_app/presentation/screens/auth/login_screen.dart';
import 'package:chat_app/router/app_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'config/theme/app_theme.dart';
import 'firebase_options.dart';

void main() async {
  await setupServiceLocator();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // This widget is the root of your application.

  late AppLifeCycleObserver _lifeCycleObserver;

  @override
  void initState() {
    getIt<AuthCubit>().stream.listen((state) {
      if (state.status == AuthStatus.authenticated && state.user != null) {
        _lifeCycleObserver = AppLifeCycleObserver(
          userId: state.user!.uid,
          chatRepository: getIt<ChatRepository>(),
        );
      }
      WidgetsBinding.instance.addObserver(_lifeCycleObserver);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Chit Chat',
        navigatorKey: getIt<AppRouter>().navigatorKey,
        theme: AppTheme.lightTheme,
        home:  BlocBuilder<AuthCubit, AuthState>(
            bloc: getIt<AuthCubit>(),
            builder: (context, state){
              if(state.status == AuthStatus.initial){
                return Center(
                  child: CircularProgressIndicator(),
                );
              }
              if(state.status == AuthStatus.authenticated){
                return HomeScreen();
              }
              return LoginScreen();
            })
      ),
    );
  }
}

//base repository
//getit
//cubit
