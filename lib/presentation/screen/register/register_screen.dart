import 'package:book/presentation/screen/login/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../theme/colors.dart';
import '../../widget/app_button.dart';
import '../../widget/email_input.dart';
import '../../widget/password_input.dart';
import '../main/main_screen.dart';
import 'bloc/register_bloc.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RegisterBloc(),
      child: Builder(
        builder: (context) {
          return BlocListener<RegisterBloc, RegisterState>(
            listener: (context, state) {
              if (state.toLogin) {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
              }
              if (state.toMain) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const MainScreen()),
                      (route) => false,
                );
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              body: SafeArea(
                  child: Stack(
                      children: [
                        Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: Image.asset('assets/img/img_bg_element.png',
                              fit: BoxFit.fitWidth,
                              width: double.infinity,
                            )
                        ),
                        Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // back button
                                FittedBox(
                                  child: InkWell(
                                    onTap: () {
                                      context.read<RegisterBloc>().add(Back());
                                    },
                                    borderRadius: BorderRadius.circular(24),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                      child: Row(
                                        children: [
                                          Image.asset('assets/img/img_back.png',
                                            width: 24,
                                            height: 24,
                                            color: AppColors.secondary,
                                          ),
                                          SizedBox(width: 10),
                                          Text('Go Back',
                                            style: TextStyle(
                                              color: AppColors.secondary,
                                              fontSize: 20,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 50),
                                Image.asset('assets/img/img_logo.png', width: 100, height: 100, fit: BoxFit.cover),
                                const SizedBox(height: 10),
                                Text('Create an Account',
                                  style: TextStyle(
                                    color: AppColors.text,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text('Register to continue',
                                  style: TextStyle(
                                    color: AppColors.secondary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                BlocBuilder<RegisterBloc, RegisterState>(
                                  builder: (context, state) {
                                    return Text(
                                      state.errorMessage,
                                      style: TextStyle(color: AppColors.error, fontSize: 14, fontWeight: FontWeight.w400),
                                    );
                                  },
                                ),
                                const SizedBox(height: 10),
                                BlocBuilder<RegisterBloc, RegisterState>(
                                  builder: (context, state) {
                                    return EmailInput(hint: 'Email Address', controller: state.emailController);
                                  },
                                ),
                                const SizedBox(height: 20),
                                BlocBuilder<RegisterBloc, RegisterState>(
                                  builder: (context, state) {
                                    return PasswordInput(hint: 'Password', controller: state.passwordController);
                                  },
                                ),
                                const SizedBox(height: 20),
                                BlocBuilder<RegisterBloc, RegisterState>(
                                  builder: (context, state) {
                                    return PasswordInput(hint: 'Retype password', controller: state.confirmPasswordController);
                                  },
                                ),
                                const SizedBox(height: 50),
                                Container(
                                  alignment: Alignment.center,
                                  child: BlocBuilder<RegisterBloc, RegisterState>(
                                    builder: (context, state) {
                                      if (state.isLoading) {
                                        return SizedBox(
                                            width: 40,
                                            height: 40,
                                            child: CircularProgressIndicator(color: AppColors.primary)
                                        );
                                      }
                                      return SizedBox(
                                          width: 200,
                                          child: AppButton(
                                            text: 'REGISTER',
                                            onTap: () {
                                              context.read<RegisterBloc>().add(Register());
                                            },
                                          )
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Container(
                                  alignment: Alignment.center,
                                  child: Text('or sign in using',
                                    style: TextStyle(
                                      color: AppColors.secondary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      IconButton(onPressed: () {
                                        context.read<RegisterBloc>().add(Google());
                                      }, icon: Image.asset('assets/img/img_google.png', width: 40, height: 40)),
                                      const SizedBox(width: 20),
                                      IconButton(onPressed: () {
                                        context.read<RegisterBloc>().add(Facebook());
                                      }, icon: Image.asset('assets/img/img_facebook.png', width: 40, height: 40)),
                                    ]
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Already have an account? ",
                                      style: TextStyle(
                                        color: AppColors.text,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        context.read<RegisterBloc>().add(ToLogin());
                                      },
                                      child: Text(
                                        'Sign In',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ]
                  )
              ),
            ),
          );
        },
      ),
    );
  }
}
