import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../controllers/customer_main_controller.dart';
import 'customer_booking_tab.dart';
import 'customer_history_tab.dart';
import 'customer_home_tab.dart';
import 'customer_profile_tab.dart';
import 'customer_tracking_tab.dart';

/// Halaman utama Customer dengan 5 tab bottom navigation.
class CustomerMainView extends GetView<CustomerMainController> {
  const CustomerMainView({super.key});

  static const List<Widget> _tabs = [
    CustomerHomeTab(),
    CustomerBookingTab(),
    CustomerTrackingTab(),
    CustomerHistoryTab(),
    CustomerProfileTab(),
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
                  Icons.home_outlined,
                  color: AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Icons.home_rounded,
                  color: AppColors.primary,
                ),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.add_box_outlined,
                  color: AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Icons.add_box_rounded,
                  color: AppColors.primary,
                ),
                label: 'Booking',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.track_changes_outlined,
                  color: AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Icons.track_changes_rounded,
                  color: AppColors.primary,
                ),
                label: 'Tracking',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.history_outlined,
                  color: AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Icons.history_rounded,
                  color: AppColors.primary,
                ),
                label: 'History',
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
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
