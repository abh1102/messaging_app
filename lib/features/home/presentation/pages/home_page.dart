import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../controllers/home_controller.dart';
import '../widgets/calls_page.dart';
import '../widgets/chats_page.dart';
import '../widgets/updates_page.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  static const _pages = [
    ChatsPage(),
    CallsPage(),
    UpdatesPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: controller.selectedTabIndex.value,
            children: _pages,
          ),
        ),
        floatingActionButton: controller.selectedTabIndex.value == 0
            ? FloatingActionButton(
                onPressed: () => Get.snackbar(
                  'New chat',
                  'Chat creation will be connected in a later phase.',
                  snackPosition: SnackPosition.BOTTOM,
                  margin: const EdgeInsets.all(16),
                ),
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.ink,
                elevation: 3,
                child: const Icon(Icons.add_comment_outlined),
              )
            : null,
        bottomNavigationBar: _BottomNavigationBar(
          selectedIndex: controller.selectedTabIndex.value,
          onSelected: controller.selectTab,
        ),
      ),
    );
  }
}

class _BottomNavigationBar extends StatelessWidget {
  const _BottomNavigationBar({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _icons = [
    Icons.chat_bubble_outline_rounded,
    Icons.call_outlined,
    Icons.circle_outlined,
    Icons.settings_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.blueGrey.shade100)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: List.generate(HomeController.tabs.length, (index) {
              final selected = selectedIndex == index;
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: HomeController.tabs[index],
                  child: InkWell(
                    onTap: () => onSelected(index),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 17,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFFF6F2EC)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            _icons[index],
                            size: 23,
                            color: selected
                                ? AppColors.ink
                                : const Color(0xFF5C6C82),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          HomeController.tabs[index],
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected
                                ? AppColors.ink
                                : const Color(0xFF5C6C82),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
