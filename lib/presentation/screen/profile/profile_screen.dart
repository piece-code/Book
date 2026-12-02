import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../dialog/logout_dialog.dart';
import '../../theme/colors.dart';
import 'bloc/profile_bloc.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
      ProfileBloc()
        ..add(Init()),
      child: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state.showLogoutDialog) {
            showDialog(
              context: context,
              builder: (_) => LogoutDialog(
                logout: () {context.read<ProfileBloc>().add(Logout());},
              ),
            );
          }
        },
        builder: (context, state) {
          return Column(
            children: [
              // Header
              Container(
                height: 345,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 25),

                    // App bar
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox(width: 28),
                          const Text(
                            'Profile',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              context.read<ProfileBloc>().add(IsLogout());
                            },
                            icon: const Icon(
                              Icons.logout,
                              color: Colors.white,
                              size: 24,
                            ),
                          )
                        ],
                      ),
                    ),

                    const SizedBox(height: 50),

                    // Profile image
                    CircleAvatar(
                      radius: 66,
                      backgroundImage: NetworkImage(
                        state.userData?.photoURL ?? '',
                      ),
                      backgroundColor: AppColors.secondary,
                    ),

                    const SizedBox(height: 18),

                    Text(
                      state.userData?.displayName ?? '',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              Column(
                children: [
                  _profileRow('User Name', state.userData?.displayName ?? '',),
                  _profileRow('Email', state.userData?.email ?? '',),
                  _menuRow('Change Password', Icons.chevron_right, (){}),
                  _menuRow('Notification', Icons.notifications_none, (){}),
                  _menuRow('Enable Dark Mode', Icons.nightlight_round, (){}),
                  _menuRow('Settings', Icons.settings_outlined, (){}),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _profileRow(String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      height: 48,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.shade200,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 16,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.onBackgroundVariant,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuRow(String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        height: 48,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Colors.grey.shade200,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 16,
              ),
            ),
            Icon(
              icon,
              color: AppColors.onBackgroundVariant,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
