import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';

class JoinAsPartnerScreen extends StatelessWidget {
  const JoinAsPartnerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GoangotaColors.white,
      appBar: AppBar(
        backgroundColor: GoangotaColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: GoangotaColors.text),
          onPressed: () {
            if (AppRouter.canPop()) {
              AppRouter.pop();
            } else {
              AppRouter.go(AppRoutes.partnerSignIn);
            }
          },
        ),
        title: const Text('Join as a partner'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const Text(
                "Choose how you'd like to partner with Goangota",
                style: TextStyle(
                  fontSize: 14.5,
                  color: GoangotaColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),
              _buildOptionCard(
                icon: Icons.water_drop_outlined,
                title: 'Farmer partner',
                subtitle:
                    'Rear or grow trade batches on the ground and earn execution fees.',
                onTap: () {
                  AppRouter.go(AppRoutes.farmerPartnerSignup);
                },
              ),
              const SizedBox(height: 16),
              _buildOptionCard(
                icon: Icons.work_outline,
                title: 'FPC',
                subtitle:
                    'Manage trade batches end-to-end — sourcing, farmer partners, and market sale.',
                onTap: () {
                  AppRouter.go(AppRoutes.fpcSignup);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: GoangotaColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: GoangotaColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: GoangotaColors.primarySoftBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: GoangotaColors.primarySoftText, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: GoangotaColors.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: GoangotaColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right,
              color: GoangotaColors.textTertiary,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
