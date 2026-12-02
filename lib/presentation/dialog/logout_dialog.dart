import 'package:flutter/material.dart';

import '../theme/colors.dart';

class LogoutDialog extends StatelessWidget {
  const LogoutDialog({super.key, required this.logout});
  final Function logout;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(30, 28, 30, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Text(
              'Sign Out',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.text,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 28),

            // Message
            Text(
              'Do you want logout?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.secondary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 32),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {Navigator.pop(context);},
                    child: Container(
                      alignment: Alignment.center,
                      height: 42,
                      decoration: BoxDecoration(
                        border: BoxBorder.all(color: AppColors.primary, width: 1),
                        borderRadius: BorderRadius.circular(21),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        )
                      ),
                    ),
                  )
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {logout();},
                    child: Container(
                      alignment: Alignment.center,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(21),
                      ),
                      child: Text(
                          'Logout',
                          style: TextStyle(
                            color: AppColors.onPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          )
                      ),
                    ),
                  )
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
