import 'package:get/get.dart';

/// Controller utama navigasi 5 tab Owner LaundryKu (Milestone 05).
class OwnerMainController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void changeTab(int index) {
    if (index == currentIndex.value) return;
    currentIndex.value = index;
  }
}
