import 'package:flutter/material.dart';

class SettingsSection {
  const SettingsSection({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String key;
  final String title;
  final String subtitle;
  final IconData icon;

  static const items = [
    SettingsSection(
      key: 'account',
      title: 'Account',
      subtitle: 'Security, profile & username',
      icon: Icons.key_outlined,
    ),
    SettingsSection(
      key: 'wallet',
      title: 'Wallet',
      subtitle: 'Add money, buy username & plans',
      icon: Icons.account_balance_wallet_outlined,
    ),
    SettingsSection(
      key: 'privacy',
      title: 'Privacy',
      subtitle: 'Blocklist, disappearing & last seen',
      icon: Icons.lock_outline,
    ),
    SettingsSection(
      key: 'chats',
      title: 'Chats',
      subtitle: 'Quota Confirmation & chat export',
      icon: Icons.chat_bubble_outline,
    ),
    SettingsSection(
      key: 'theme',
      title: 'Color & Background Theme',
      subtitle: 'Colors, accent & night mode',
      icon: Icons.palette_outlined,
    ),
    SettingsSection(
      key: 'notifications',
      title: 'Notifications',
      subtitle: 'Sounds, badges & alerts',
      icon: Icons.notifications_none_outlined,
    ),
    SettingsSection(
      key: 'storage',
      title: 'Storage and data',
      subtitle: 'Network & storage usage',
      icon: Icons.swap_vert,
    ),
  ];
}
