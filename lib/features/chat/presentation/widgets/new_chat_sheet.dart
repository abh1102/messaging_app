import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../account/data/services/search_users_service.dart';
import '../../../auth/data/api_http_client.dart';
import '../../data/services/create_private_chat_service.dart';
import '../../domain/models/chat_models.dart';
import '../controllers/chats_controller.dart';
import 'chat_avatar.dart';

Future<void> showNewChatSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFFF7F2EA),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _NewChatSheet(),
  );
}

class _NewChatSheet extends StatefulWidget {
  const _NewChatSheet();

  @override
  State<_NewChatSheet> createState() => _NewChatSheetState();
}

class _NewChatSheetState extends State<_NewChatSheet> {
  final _searchController = TextEditingController();
  final _searchUsers = Get.find<SearchUsersService>();
  final _createPrivateChat = Get.find<CreatePrivateChatService>();
  final _results = <ChatUser>[];
  bool _isSearching = false;
  bool _hasSearched = false;
  String _error = '';
  String _startingUsername = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isSearching = true;
      _hasSearched = true;
      _error = '';
    });
    try {
      final response = await _searchUsers.call(query);
      if (!mounted) return;
      setState(() {
        _results
          ..clear()
          ..addAll(ChatUser.listFrom(response));
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _results.clear();
        _error = error is AuthApiException
            ? error.message
            : 'Could not search users.';
      });
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<void> _startChat(ChatUser user) async {
    if (_startingUsername.isNotEmpty) return;
    final username = user.username.isNotEmpty ? user.username : user.phone;
    if (username.isEmpty) {
      Get.snackbar(
        'Saanbit',
        'This user has no username to start a chat with.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return;
    }
    setState(() => _startingUsername = username);
    try {
      final response = await _createPrivateChat.call(username);
      if (!mounted) return;
      final nested = ChatJson.object(response, const [
        'conversation',
        'Conversation',
        'chat',
        'Chat',
      ]);
      final source = nested.isNotEmpty ? nested : response;
      var id = ChatJson.directText(source, const [
        '_id',
        'id',
        'conversationId',
        'ConversationId',
      ]);
      if (id.isEmpty) {
        id = ChatJson.text(response, const [
          '_id',
          'id',
          'conversationId',
          'ConversationId',
        ]);
      }
      if (Get.isRegistered<ChatsController>()) {
        Get.find<ChatsController>().loadConversations(silent: true);
      }
      Navigator.of(context).pop();
      if (id.isNotEmpty) {
        Get.toNamed(
          AppRoutes.chatDetail,
          arguments: {
            'conversationId': id,
            'title': user.displayName,
            'isGroup': false,
          },
        );
      } else {
        Get.snackbar(
          'Saanbit',
          'Chat started.',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
      }
    } on Object catch (error) {
      if (mounted) setState(() => _startingUsername = '');
      Get.snackbar(
        'Saanbit',
        error is AuthApiException
            ? error.message
            : 'Could not start the chat. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  void _openRoute(String route) {
    Navigator.of(context).pop();
    Get.toNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.78;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: height,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 10, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'New chat',
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close new chat',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openRoute(AppRoutes.createGroup),
                        icon: const Icon(Icons.group_add_outlined, size: 18),
                        label: const Text('New group'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.ink,
                          side: const BorderSide(color: Color(0xFFD8C3A6)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openRoute(AppRoutes.messageRequests),
                        icon: const Icon(
                          Icons.mark_chat_unread_outlined,
                          size: 18,
                        ),
                        label: const Text('Requests'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.ink,
                          side: const BorderSide(color: Color(0xFFD8C3A6)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _search(),
                        style: const TextStyle(color: AppColors.ink),
                        decoration: InputDecoration(
                          hintText: 'Search by name, username or phone',
                          hintStyle: const TextStyle(color: Color(0xFF8A9AB1)),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: Color(0xFF8191A6),
                            size: 21,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: Color(0xFFE4E4E4),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: AppColors.gold),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Search users',
                      onPressed: _search,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(46, 46),
                      ),
                      icon: const Icon(Icons.search),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildResults()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_isSearching) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error.isNotEmpty) {
      return _SheetHint(
        icon: Icons.error_outline,
        title: 'Search failed',
        subtitle: _error,
        actionLabel: 'Try again',
        onAction: _search,
      );
    }
    if (!_hasSearched) {
      return const _SheetHint(
        icon: Icons.person_search_outlined,
        title: 'Find someone on Saanbit',
        subtitle: 'Search for a user to start a private chat.',
      );
    }
    if (_results.isEmpty) {
      return const _SheetHint(
        icon: Icons.search_off_outlined,
        title: 'No users found',
        subtitle: 'Try a different name, username or phone number.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 16),
      itemCount: _results.length,
      separatorBuilder: (_, _) =>
          const Divider(height: 1, indent: 68, color: Color(0xFFE9E4DC)),
      itemBuilder: (context, index) {
        final user = _results[index];
        final lookup = user.username.isNotEmpty ? user.username : user.phone;
        final isStarting =
            _startingUsername.isNotEmpty && _startingUsername == lookup;
        return ListTile(
          onTap: _startingUsername.isEmpty ? () => _startChat(user) : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          leading: ChatAvatar(
            label: user.displayName,
            isGroup: false,
            imageSource: user.profilePic,
            size: 42,
          ),
          title: Text(
            user.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            [
              if (user.username.isNotEmpty) '@${user.username}',
              if (user.phone.isNotEmpty) user.phone,
            ].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF7B8794), fontSize: 12),
          ),
          trailing: isStarting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.chevron_right, color: Color(0xFF8A96A5)),
        );
      },
    );
  }
}

class _SheetHint extends StatelessWidget {
  const _SheetHint({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: const Color(0xFF8794A5)),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF718096), fontSize: 13),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 14),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
