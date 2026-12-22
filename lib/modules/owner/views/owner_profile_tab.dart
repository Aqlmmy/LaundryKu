import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../data/services/owner_demo_service.dart';
import '../../../shared/helpers/formatters.dart';
import '../../../shared/widgets/laundry_card.dart';
import '../../auth/controllers/auth_controller.dart';

/// Tab Profil Owner LaundryKu (Milestone 05).
class OwnerProfileTab extends GetView<AuthController> {
  const OwnerProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final outletInfo = Get.find<OwnerDemoService>().getDemoOutletInfo();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Obx(() {
              final profile = controller.currentUserProfile.value;
              final displayName = (profile?.name.isNotEmpty ?? false)
                  ? profile!.name
                  : 'Pemilik LaundryKu';
              final displayPhone = controller.currentUserPhone.isNotEmpty
                  ? controller.currentUserPhone
                  : '-';
              final roleLabel = profile?.role.label ?? 'Owner';
              final joinedDate = profile != null
                  ? Formatters.dateTime(profile.createdAt)
                  : '-';
              final uidText =
                  (profile?.uid.isNotEmpty ?? false) ? profile!.uid : '-';

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Profil Owner',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  LaundryCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryDark,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.storefront_rounded,
                            color: Colors.white,
                            size: 34,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          displayName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          displayPhone,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryDark,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Role: $roleLabel',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  LaundryCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informasi Akun',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _buildInfoRow(
                          icon: Icons.phone_android_rounded,
                          label: 'Nomor Telepon',
                          value: displayPhone,
                        ),
                        const Divider(height: 22, color: AppColors.border),
                        _buildInfoRow(
                          icon: Icons.badge_outlined,
                          label: 'Role Pengguna',
                          value: roleLabel,
                        ),
                        const Divider(height: 22, color: AppColors.border),
                        _buildInfoRow(
                          icon: Icons.calendar_today_rounded,
                          label: 'Terdaftar Sejak',
                          value: joinedDate,
                        ),
                        const Divider(height: 22, color: AppColors.border),
                        _buildInfoRow(
                          icon: Icons.fingerprint_rounded,
                          label: 'UID Akun',
                          value: uidText,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  LaundryCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informasi Outlet',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          icon: Icons.store_rounded,
                          label: 'Nama Outlet',
                          value: outletInfo['name'] ?? '-',
                        ),
                        const Divider(height: 22, color: AppColors.border),
                        _buildInfoRow(
                          icon: Icons.location_on_outlined,
                          label: 'Alamat',
                          value: outletInfo['address'] ?? '-',
                        ),
                        const Divider(height: 22, color: AppColors.border),
                        _buildInfoRow(
                          icon: Icons.access_time_rounded,
                          label: 'Jam Operasional',
                          value: outletInfo['hours'] ?? '-',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed:
                        controller.isLoading.value ? null : controller.logout,
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Logout'),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '${AppConstants.appName} v${AppConstants.appVersion}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
