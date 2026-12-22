import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../controllers/owner_main_controller.dart';
import 'owner_dashboard_tab.dart';
import 'owner_orders_tab.dart';
import 'owner_profile_tab.dart';
import 'owner_services_tab.dart';
import 'owner_transactions_tab.dart';

/// Halaman utama Owner dengan 5 menu bottom navigation (Milestone 05).
class OwnerMainView extends GetView<OwnerMainController> {
  const OwnerMainView({super.key});

  static const List<Widget> _tabs = [
    OwnerDashboardTab(),
    OwnerOrdersTab(),
    OwnerServicesTab(),
    OwnerTransactionsTab(),
    OwnerProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: _tabs,
        ),
        bottomNavigationBar: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: AppColors.surface,
            indicatorColor: AppColors.primaryLight,
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: controller.currentIndex.value,
            onDestinationSelected: controller.changeTab,
            elevation: 2,
            surfaceTintColor: Colors.transparent,
            destinations: const [
              NavigationDestination(
                icon: Icon(
                  Icons.dashboard_outlined,
                  color: AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Icons.dashboard_rounded,
                  color: AppColors.primary,
                ),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.receipt_long_outlined,
                  color: AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.primary,
                ),
                label: 'Pesanan',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.design_services_outlined,
                  color: AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Icons.design_services_rounded,
                  color: AppColors.primary,
                ),
                label: 'Layanan',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.payments_outlined,
                  color: AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Icons.payments_rounded,
                  color: AppColors.primary,
                ),
                label: 'Transaksi',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.person_outline_rounded,
                  color: AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Icons.person_rounded,
                  color: AppColors.primary,
                ),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
