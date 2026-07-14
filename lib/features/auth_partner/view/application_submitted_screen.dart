import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';

class ApplicationSubmittedScreen extends StatelessWidget {
  const ApplicationSubmittedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GoangotaColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  color: GoangotaColors.tealSoftBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.access_time_outlined,
                  size: 38,
                  color: GoangotaColors.tealSoftText,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Application submitted',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: GoangotaColors.text,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "We'll review your details and verify documents within 2–3 business days. You'll get an SMS and email once your partner account is approved.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: GoangotaColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const Spacer(),
              PrimaryButton(
                text: 'Back to login',
                onPressed: () {
                  AppRouter.go(AppRoutes.partnerSignIn);

                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
