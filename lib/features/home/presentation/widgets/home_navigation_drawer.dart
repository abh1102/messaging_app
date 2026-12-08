import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class HomeNavigationDrawer extends StatelessWidget {
  const HomeNavigationDrawer({
    required this.onClose,
    required this.onSelect,
    super.key,
  });

  final VoidCallback onClose;
  final ValueChanged<String> onSelect;

  static const _items = [
    _DrawerItem('Chats', Icons.chat_bubble_outline_rounded),
    _DrawerItem('Meet', Icons.videocam_outlined),
    _DrawerItem('Status', Icons.circle_outlined, highlighted: true),
    _DrawerItem('Calls', Icons.call_outlined),
    _DrawerItem('Calendar', Icons.calendar_month_outlined),
    _DrawerItem('Communities', Icons.people_outline),
    _DrawerItem('Message Requests', Icons.chat_bubble_outline),
    _DrawerItem('Archived', Icons.inventory_2_outlined),
    _DrawerItem('Starred', Icons.star_border_rounded),
    _DrawerItem('Settings', Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final drawerWidth = (MediaQuery.sizeOf(context).width * 0.94).clamp(
      0.0,
      440.0,
    );

    return Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: drawerWidth,
        height: double.infinity,
        child: Material(
          color: const Color(0xFF0D1217),
          child: SafeArea(
            child: Column(
              children: [
                SizedBox(
                  height: 91,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF141A20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.gold.withValues(alpha: 0.12),
                              blurRadius: 28,
                            ),
                          ],
                        ),
                        child: Image.asset(
                          'assets/images/saanbit_icon.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      Positioned(
                        right: 12,
                        child: IconButton(
                          tooltip: 'Close navigation menu',
                          onPressed: onClose,
                          icon: const Icon(
                            Icons.close,
                            size: 29,
                            color: Color(0xFF9BA8B8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFF22282F)),
                Expanded(
                  child: ListView.builder(
                    key: const ValueKey('homeNavigationDrawerItems'),
                    padding: const EdgeInsets.fromLTRB(18, 19, 18, 12),
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: _NavigationItem(
                          item: item,
                          onTap: () => onSelect(item.label),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 15),
                  child: _MediaCard(onTap: () => onSelect('Media')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerItem {
  const _DrawerItem(this.label, this.icon, {this.highlighted = false});

  final String label;
  final IconData icon;
  final bool highlighted;
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({required this.item, required this.onTap});

  final _DrawerItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = item.highlighted
        ? const Color(0xFFF0EDE8)
        : const Color(0xFF8795A7);

    return Material(
      color: item.highlighted ? const Color(0xFF282725) : Colors.transparent,
      borderRadius: BorderRadius.circular(23),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(23),
        child: Container(
          height: 76,
          padding: const EdgeInsets.symmetric(horizontal: 28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(23),
            border: item.highlighted
                ? Border.all(color: const Color(0xFF766448), width: 1.5)
                : null,
          ),
          child: Row(
            children: [
              Icon(
                item.icon,
                size: 33,
                color: item.highlighted ? AppColors.gold : foreground,
              ),
              const SizedBox(width: 48),
              Expanded(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 20,
                    fontWeight: item.highlighted
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MediaCard extends StatelessWidget {
  const _MediaCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF121921),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          height: 96,
          padding: const EdgeInsets.symmetric(horizontal: 25),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF393A37), width: 1.5),
          ),
          child: Row(
            children: [
              const Icon(Icons.image_outlined, color: AppColors.gold, size: 26),
              const SizedBox(width: 13),
              const Text(
                'Media',
                style: TextStyle(
                  color: AppColors.gold,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              const Text(
                '0 items',
                style: TextStyle(color: Color(0xFF8997A8), fontSize: 17),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
