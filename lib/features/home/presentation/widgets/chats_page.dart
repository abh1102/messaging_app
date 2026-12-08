import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../controllers/home_controller.dart';
import 'home_navigation_drawer.dart';

class ChatsPage extends GetView<HomeController> {
  const ChatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                tooltip: 'Open navigation menu',
                onPressed: () {
                  showGeneralDialog<void>(
                    context: context,
                    barrierDismissible: true,
                    barrierLabel: 'Close navigation menu',
                    barrierColor: Colors.black54,
                    transitionDuration: const Duration(milliseconds: 220),
                    pageBuilder: (context, animation, secondaryAnimation) {
                      return HomeNavigationDrawer(
                        onClose: Get.back,
                        onSelect: (item) {
                          Get.back();
                          controller.selectDrawerItem(item);
                        },
                      );
                    },
                    transitionBuilder:
                        (context, animation, secondaryAnimation, child) {
                          final slide =
                              Tween<Offset>(
                                begin: const Offset(-1, 0),
                                end: Offset.zero,
                              ).animate(
                                CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeOutCubic,
                                ),
                              );
                          return SlideTransition(position: slide, child: child);
                        },
                  );
                },
                icon: const Icon(Icons.more_horiz),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFF3F4F5),
                  foregroundColor: AppColors.ink,
                  fixedSize: const Size(40, 40),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Chats',
                style: TextStyle(
                  fontSize: 29,
                  height: 1.1,
                  letterSpacing: -0.8,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: controller.updateSearchQuery,
                style: const TextStyle(color: AppColors.ink),
                decoration: InputDecoration(
                  hintText: 'Search or start a new chat',
                  hintStyle: const TextStyle(color: Color(0xFF929292)),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF8191A6),
                    size: 21,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: const BorderSide(color: Color(0xFFE4E4E4)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: const BorderSide(color: AppColors.gold),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 42,
          child: Obx(() {
            final selectedFilter = controller.selectedChatFilter.value;
            return ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              scrollDirection: Axis.horizontal,
              itemCount: HomeController.chatFilters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = HomeController.chatFilters[index];
                final selected = selectedFilter == filter;
                return ChoiceChip(
                  label: Text(filter),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => controller.selectChatFilter(filter),
                  labelStyle: TextStyle(
                    color: selected
                        ? const Color(0xFF8C672C)
                        : const Color(0xFF526176),
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  backgroundColor: Colors.white,
                  selectedColor: const Color(0xFFF4F0E9),
                  side: BorderSide(
                    color: selected
                        ? const Color(0xFFD8C3A6)
                        : Colors.transparent,
                  ),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                );
              },
            );
          }),
        ),
        const Divider(height: 1, color: Color(0xFFE9E9E9)),
        const Expanded(child: SizedBox()),
      ],
    );
  }
}
