/// Flexible JSON readers shared by chat models and controllers.
///
/// The Saanbit API uses PascalCase keys for request bodies and a mix of
/// PascalCase / camelCase keys in responses, sometimes wrapping payloads in
/// `data`, `result` or `message` objects. These helpers keep parsing resilient
/// to those variations.
abstract final class ChatJson {
  static const _wrappers = [
    'data',
    'Data',
    'result',
    'Result',
    'response',
    'Response',
    'payload',
    'Payload',
  ];

  static dynamic _findValue(dynamic value, List<String> keys, int depth) {
    if (depth > 6) return null;
    if (value is Map) {
      for (final key in keys) {
        final field = value[key];
        if (field != null) return field;
      }
      for (final nested in value.values) {
        if (nested is Map || nested is List) {
          final found = _findValue(nested, keys, depth + 1);
          if (found != null) return found;
        }
      }
    } else if (value is List) {
      for (final nested in value) {
        if (nested is Map || nested is List) {
          final found = _findValue(nested, keys, depth + 1);
          if (found != null) return found;
        }
      }
    }
    return null;
  }

  static String text(dynamic value, List<String> keys, {String fallback = ''}) {
    final found = _findValue(value, keys, 0);
    if (found is String && found.trim().isNotEmpty) return found.trim();
    if (found is num) return found.toString();
    return fallback;
  }

  /// Reads a string without descending into nested objects.
  static String directText(
    dynamic value,
    List<String> keys, {
    String fallback = '',
  }) {
    if (value is Map) {
      for (final key in keys) {
        final field = value[key];
        if (field is String && field.trim().isNotEmpty) return field.trim();
        if (field is num) return field.toString();
      }
    }
    return fallback;
  }

  static int integer(dynamic value, List<String> keys, {int fallback = 0}) {
    final found = _findValue(value, keys, 0);
    if (found is int) return found;
    if (found is num) return found.toInt();
    if (found is String) return int.tryParse(found.trim()) ?? fallback;
    return fallback;
  }

  static int directInt(dynamic value, List<String> keys, {int fallback = 0}) {
    if (value is Map) {
      for (final key in keys) {
        final field = value[key];
        if (field is int) return field;
        if (field is num) return field.toInt();
        if (field is String) {
          final parsed = int.tryParse(field.trim());
          if (parsed != null) return parsed;
        }
      }
    }
    return fallback;
  }

  static bool boolean(
    dynamic value,
    List<String> keys, {
    bool fallback = false,
  }) {
    final found = _findValue(value, keys, 0);
    return _toBool(found, fallback);
  }

  static bool directBool(
    dynamic value,
    List<String> keys, {
    bool fallback = false,
  }) {
    if (value is Map) {
      for (final key in keys) {
        if (value.containsKey(key)) return _toBool(value[key], fallback);
      }
    }
    return fallback;
  }

  static bool _toBool(dynamic found, bool fallback) {
    if (found is bool) return found;
    if (found is num) return found != 0;
    if (found is String) {
      final normalized = found.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') return true;
      if (normalized == 'false' || normalized == '0') return false;
    }
    return fallback;
  }

  static DateTime? date(dynamic value, List<String> keys) =>
      _parseDate(_findValue(value, keys, 0));

  static DateTime? directDate(dynamic value, List<String> keys) {
    if (value is Map) {
      for (final key in keys) {
        final parsed = _parseDate(value[key]);
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  static DateTime? _parseDate(dynamic found) {
    if (found == null) return null;
    if (found is Map) {
      return _parseDate(found[r'$date'] ?? found['date'] ?? found['Date']);
    }
    if (found is num) {
      final millis = found > 100000000000
          ? found.toInt()
          : (found * 1000).toInt();
      return DateTime.fromMillisecondsSinceEpoch(millis);
    }
    if (found is String) return DateTime.tryParse(found.trim());
    return null;
  }

  /// Returns the first object found under [keys] (or inside wrapper objects).
  static Map<String, dynamic> object(dynamic value, List<String> keys) {
    if (value is Map) {
      for (final key in keys) {
        final candidate = value[key];
        if (candidate is Map) return Map<String, dynamic>.from(candidate);
      }
      for (final wrapper in _wrappers) {
        final candidate = value[wrapper];
        if (candidate is Map) {
          final found = object(candidate, keys);
          if (found.isNotEmpty) return found;
        }
      }
    }
    return const {};
  }

  /// Returns the list of objects found under [keys] (or inside wrappers).
  static List<Map<String, dynamic>> list(dynamic value, List<String> keys) {
    if (value is List) return _toMaps(value);
    if (value is Map) {
      for (final key in keys) {
        final candidate = value[key];
        if (candidate is List) return _toMaps(candidate);
      }
      for (final wrapper in _wrappers) {
        final candidate = value[wrapper];
        if (candidate != null) {
          final found = list(candidate, keys);
          if (found.isNotEmpty) return found;
        }
      }
      for (final nested in value.values) {
        if (nested is List &&
            nested.isNotEmpty &&
            nested.every((e) => e is Map)) {
          return _toMaps(nested);
        }
      }
    }
    return const [];
  }

  static List<Map<String, dynamic>> _toMaps(List<dynamic> values) => values
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();

  static List<String> strings(dynamic value, List<String> keys) {
    final found = _findValue(value, keys, 0);
    if (found is List) {
      return found
          .map((entry) => entry?.toString().trim() ?? '')
          .where((entry) => entry.isNotEmpty)
          .toList();
    }
    return const [];
  }
}

class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.isGroup,
    required this.isArchived,
    required this.isLocked,
    required this.unreadCount,
    required this.lastActivityAt,
    required this.avatar,
    required this.raw,
  });

  final String id;
  final String title;
  final String subtitle;
  final bool isGroup;
  final bool isArchived;
  final bool isLocked;
  final int unreadCount;
  final DateTime? lastActivityAt;
  final String avatar;
  final Map<String, dynamic> raw;

  static List<ChatConversation> listFrom(Map<String, dynamic> response) {
    return ChatJson.list(response, const [
      'conversations',
      'Conversations',
      'items',
      'Items',
    ]).map(ChatConversation.fromJson).toList();
  }

  factory ChatConversation.fromJson(Map<String, dynamic> json) {
    final nested = ChatJson.object(json, const [
      'conversation',
      'Conversation',
    ]);
    final source = nested.isNotEmpty ? {...json, ...nested} : json;

    final groupName = ChatJson.text(source, const [
      'GroupName',
      'groupName',
      'groupTitle',
      'GroupTitle',
    ]);
    final hasGroupKeys = source.keys.any(
      (key) => key.toLowerCase().startsWith('group'),
    );
    final isGroup = ChatJson.boolean(source, const [
      'isGroup',
      'IsGroup',
      'groupChat',
      'GroupChat',
    ], fallback: groupName.isNotEmpty || hasGroupKeys);

    final other = ChatJson.object(source, const [
      'otherUser',
      'OtherUser',
      'receiver',
      'Receiver',
      'recipient',
      'Recipient',
      'participant',
      'Participant',
      'user',
      'User',
      'peer',
      'Peer',
    ]);

    String title;
    if (isGroup) {
      title = groupName.isNotEmpty
          ? groupName
          : ChatJson.text(source, const ['title', 'Title', 'name', 'Name']);
    } else if (other.isNotEmpty) {
      title = ChatJson.text(other, const [
        'Name',
        'name',
        'Username',
        'username',
        'Phone',
        'phone',
      ]);
    } else {
      title = ChatJson.text(source, const [
        'title',
        'Title',
        'Name',
        'name',
        'Username',
        'username',
        'Phone',
        'phone',
      ]);
    }
    if (title.isEmpty) title = isGroup ? 'Group chat' : 'Chat';

    final lastMessage =
        source['lastMessage'] ??
        source['LastMessage'] ??
        source['latestMessage'] ??
        source['LatestMessage'];
    var subtitle = '';
    if (lastMessage is String) {
      subtitle = lastMessage.trim();
    } else if (lastMessage is Map) {
      subtitle = ChatJson.text(lastMessage, const [
        'Content',
        'content',
        'text',
        'Text',
        'message',
        'Message',
        'caption',
        'Caption',
      ]);
      if (subtitle.isEmpty) {
        subtitle = ChatJson.directText(lastMessage, const [
          'MessageType',
          'messageType',
          'type',
          'Type',
        ]);
      }
    }
    if (subtitle.isEmpty) {
      subtitle = ChatJson.directText(source, const [
        'lastMessagePreview',
        'LastMessagePreview',
        'lastMessageText',
      ]);
    }

    final id = ChatJson.text(source, const [
      '_id',
      'id',
      'conversationId',
      'ConversationId',
      'chatId',
      'ChatId',
    ]);

    final avatar = ChatJson.text(source, const [
      'groupIcon',
      'GroupIcon',
      'profilePic',
      'ProfilePic',
      'avatar',
      'Avatar',
    ]);

    return ChatConversation(
      id: id,
      title: title,
      subtitle: subtitle,
      isGroup: isGroup,
      isArchived: ChatJson.boolean(source, const [
        'isArchived',
        'IsArchived',
        'archived',
        'Archived',
      ]),
      isLocked: ChatJson.boolean(source, const [
        'isLocked',
        'IsLocked',
        'locked',
        'Locked',
        'hasPassword',
      ]),
      unreadCount: ChatJson.integer(source, const [
        'unreadCount',
        'UnreadCount',
        'unreadMessages',
        'unread',
        'Unread',
      ]),
      lastActivityAt: ChatJson.date(source, const [
        'lastMessageAt',
        'LastMessageAt',
        'updatedAt',
        'UpdatedAt',
        'createdAt',
        'CreatedAt',
      ]),
      avatar: avatar,
      raw: source,
    );
  }
}

class ChatUser {
  const ChatUser({
    required this.id,
    required this.name,
    required this.username,
    required this.phone,
    required this.profilePic,
    required this.raw,
  });

  final String id;
  final String name;
  final String username;
  final String phone;
  final String profilePic;
  final Map<String, dynamic> raw;

  String get displayName {
    if (name.isNotEmpty) return name;
    if (username.isNotEmpty) return username;
    if (phone.isNotEmpty) return phone;
    return 'Saanbit user';
  }

  static List<ChatUser> listFrom(Map<String, dynamic> response) {
    return ChatJson.list(response, const [
      'users',
      'Users',
      'items',
      'Items',
      'results',
      'Results',
    ]).map(ChatUser.fromJson).toList();
  }

  factory ChatUser.fromJson(Map<String, dynamic> json) {
    return ChatUser(
      id: ChatJson.text(json, const ['_id', 'id', 'userId', 'UserId']),
      name: ChatJson.text(json, const ['Name', 'name']),
      username: ChatJson.text(json, const ['Username', 'username']),
      phone: ChatJson.text(json, const ['Phone', 'phone']),
      profilePic: ChatJson.text(json, const [
        'ProfilePic',
        'profilePic',
        'avatar',
      ]),
      raw: json,
    );
  }
}

class PollInfo {
  const PollInfo({
    required this.question,
    required this.options,
    required this.votes,
    required this.multipleAnswers,
    this.votedOptions = const [],
  });

  final String question;
  final List<String> options;
  final List<int> votes;
  final bool multipleAnswers;
  final List<int> votedOptions;

  int votesFor(int index) =>
      index >= 0 && index < votes.length ? votes[index] : 0;

  int get totalVotes => votes.fold(0, (sum, value) => sum + value);

  bool hasVoted(int index) => votedOptions.contains(index);

  static PollInfo? tryParse(Map<String, dynamic> source) {
    final nested = source['poll'] ?? source['Poll'];
    final poll = nested is Map
        ? {...source, ...Map<String, dynamic>.from(nested)}
        : source;

    final question = ChatJson.text(poll, const [
      'PollQuestion',
      'pollQuestion',
      'question',
      'Question',
    ]);
    final rawOptions =
        poll['PollOptions'] ??
        poll['pollOptions'] ??
        poll['options'] ??
        poll['Options'];
    final options = <String>[];
    final votes = <int>[];
    if (rawOptions is List) {
      for (final entry in rawOptions) {
        if (entry is Map) {
          options.add(
            ChatJson.text(entry, const [
              'text',
              'Text',
              'option',
              'Option',
              'label',
              'Label',
            ]),
          );
          votes.add(
            ChatJson.directInt(entry, const [
              'votes',
              'Votes',
              'voteCount',
              'VoteCount',
              'count',
              'Count',
            ]),
          );
        } else if (entry != null) {
          options.add(entry.toString());
          votes.add(0);
        }
      }
    }
    if (question.isEmpty && options.isEmpty) return null;

    final rawVotes =
        poll['PollVotes'] ??
        poll['pollVotes'] ??
        poll['votes'] ??
        poll['Votes'];
    if (rawVotes is List && rawVotes.length >= votes.length) {
      for (var i = 0; i < votes.length; i++) {
        final value = rawVotes[i];
        if (value is num) {
          votes[i] = value.toInt();
        } else if (value is String) {
          votes[i] = int.tryParse(value) ?? votes[i];
        } else if (value is Map) {
          votes[i] = ChatJson.directInt(value, const [
            'votes',
            'count',
            'counts',
          ], fallback: votes[i]);
        }
      }
    } else if (rawVotes is Map) {
      for (var i = 0; i < options.length; i++) {
        final value = rawVotes[i] ?? rawVotes['$i'] ?? rawVotes[options[i]];
        if (value is num) votes[i] = value.toInt();
      }
    }

    final votedOptions = <int>[];
    final rawVoted =
        poll['votedOptions'] ??
        poll['selectedOptions'] ??
        poll['myVotes'] ??
        poll['votedOptionIndexes'];
    if (rawVoted is List) {
      for (final entry in rawVoted) {
        if (entry is num) votedOptions.add(entry.toInt());
        if (entry is String) {
          final parsed = int.tryParse(entry);
          if (parsed != null) votedOptions.add(parsed);
        }
      }
    } else if (rawVoted is num) {
      votedOptions.add(rawVoted.toInt());
    }
    final single = ChatJson._findValue(poll, const [
      'votedOption',
      'selectedOption',
      'votedOptionIndex',
    ], 0);
    if (single is num && !votedOptions.contains(single.toInt())) {
      votedOptions.add(single.toInt());
    }

    return PollInfo(
      question: question,
      options: options,
      votes: votes,
      multipleAnswers: ChatJson.boolean(poll, const [
        'PollMultipleAnswers',
        'pollMultipleAnswers',
        'multipleAnswers',
        'MultipleAnswers',
        'allowMultipleAnswers',
      ]),
      votedOptions: votedOptions,
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.type,
    required this.mediaUrl,
    required this.fileName,
    required this.fileSize,
    required this.createdAt,
    required this.isEdited,
    required this.status,
    required this.poll,
    required this.raw,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String content;
  final String type;
  final String mediaUrl;
  final String fileName;
  final String fileSize;
  final DateTime? createdAt;
  final bool isEdited;
  final String status;
  final PollInfo? poll;
  final Map<String, dynamic> raw;

  ChatMessage copyWith({
    String? content,
    bool? isEdited,
    PollInfo? poll,
    String? status,
  }) {
    final updatedRaw = Map<String, dynamic>.from(raw);
    if (content != null) {
      updatedRaw['Content'] = content;
      updatedRaw['content'] = content;
    }
    if (isEdited != null) {
      updatedRaw['IsEdited'] = isEdited;
      updatedRaw['isEdited'] = isEdited;
    }
    if (status != null) {
      updatedRaw['Status'] = status;
      updatedRaw['status'] = status;
    }
    if (poll != null) {
      updatedRaw['PollQuestion'] = poll.question;
      updatedRaw['PollOptions'] = poll.options;
      updatedRaw['PollVotes'] = poll.votes;
      updatedRaw['PollMultipleAnswers'] = poll.multipleAnswers;
      updatedRaw['votedOptions'] = poll.votedOptions;
    }
    return ChatMessage(
      id: id,
      senderId: senderId,
      senderName: senderName,
      content: content ?? this.content,
      type: type,
      mediaUrl: mediaUrl,
      fileName: fileName,
      fileSize: fileSize,
      createdAt: createdAt,
      isEdited: isEdited ?? this.isEdited,
      status: status ?? this.status,
      poll: poll ?? this.poll,
      raw: updatedRaw,
    );
  }

  bool get hasPoll => poll != null || type == 'poll';

  /// Orders messages oldest-first for display (WhatsApp style).
  ///
  /// The API returns messages newest-first. Messages without a timestamp keep
  /// their relative order by falling back to the reverse of the API order.
  static List<ChatMessage> chronological(List<ChatMessage> apiOrdered) {
    final indexed = apiOrdered.indexed.toList();
    indexed.sort((a, b) {
      final firstDate = a.$2.createdAt;
      final secondDate = b.$2.createdAt;
      if (firstDate != null && secondDate != null) {
        final byDate = firstDate.compareTo(secondDate);
        if (byDate != 0) return byDate;
      } else if (firstDate != secondDate) {
        // Undated messages are treated as oldest so they stay at the top.
        return firstDate == null ? -1 : 1;
      }
      // API order is newest-first, so a later index is older and comes first.
      return b.$1.compareTo(a.$1);
    });
    return [for (final entry in indexed) entry.$2];
  }

  static List<ChatMessage> listFrom(Map<String, dynamic> response) {
    return ChatJson.list(response, const [
      'messages',
      'Messages',
      'items',
      'Items',
    ]).map(ChatMessage.fromJson).toList();
  }

  /// Reads a single message from a create/send response, if present.
  static ChatMessage? singleFrom(Map<String, dynamic> response) {
    var source = response;
    final nested = ChatJson.object(response, const [
      'message',
      'Message',
      'createdMessage',
    ]);
    if (nested.isNotEmpty) {
      source = nested;
    } else {
      final data = ChatJson.object(response, const [
        'data',
        'Data',
        'result',
        'Result',
      ]);
      if (data.isNotEmpty) source = data;
    }
    final id = ChatJson.directText(source, const [
      '_id',
      'id',
      'messageId',
      'MessageId',
    ]);
    if (id.isEmpty) return null;
    if (!source.containsKey('Content') &&
        !source.containsKey('content') &&
        !source.containsKey('MessageType') &&
        !source.containsKey('messageType')) {
      return null;
    }
    return ChatMessage.fromJson(source);
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final sender = ChatJson.object(json, const [
      'sender',
      'Sender',
      'from',
      'From',
      'user',
      'User',
    ]);
    final senderRaw = json['sender'] ?? json['Sender'];

    var senderId = ChatJson.directText(json, const [
      'senderId',
      'SenderId',
      'fromId',
      'FromId',
    ]);
    if (senderId.isEmpty && senderRaw is String) senderId = senderRaw.trim();
    if (senderId.isEmpty && sender.isNotEmpty) {
      senderId = ChatJson.directText(sender, const [
        '_id',
        'id',
        'userId',
        'UserId',
      ]);
    }

    var senderName = ChatJson.directText(json, const [
      'senderName',
      'SenderName',
      'senderUsername',
    ]);
    if (senderName.isEmpty && sender.isNotEmpty) {
      senderName = ChatJson.text(sender, const [
        'Name',
        'name',
        'Username',
        'username',
        'Phone',
        'phone',
      ]);
    }

    final type = ChatJson.directText(json, const [
      'MessageType',
      'messageType',
      'type',
      'Type',
    ], fallback: 'text').toLowerCase();

    final mediaRaw = json['media'] ?? json['Media'];
    String mediaUrl = ChatJson.directText(json, const [
      'MediaUrl',
      'mediaUrl',
      'fileUrl',
      'FileUrl',
      'url',
      'Url',
    ]);
    if (mediaUrl.isEmpty && mediaRaw is String) mediaUrl = mediaRaw.trim();
    if (mediaUrl.isEmpty && mediaRaw is Map) {
      mediaUrl = ChatJson.text(mediaRaw, const [
        'url',
        'Url',
        'MediaUrl',
        'mediaUrl',
        'uri',
      ]);
    }

    return ChatMessage(
      id: ChatJson.directText(json, const [
        '_id',
        'id',
        'messageId',
        'MessageId',
      ]),
      senderId: senderId,
      senderName: senderName,
      content: ChatJson.directText(json, const [
        'Content',
        'content',
        'text',
        'Text',
        'caption',
        'Caption',
      ]),
      type: type.isEmpty ? 'text' : type,
      mediaUrl: mediaUrl,
      fileName: ChatJson.directText(json, const [
        'FileName',
        'fileName',
        'filename',
        'Filename',
      ]),
      fileSize: ChatJson.directText(json, const [
        'FileSize',
        'fileSize',
        'size',
        'Size',
      ]),
      createdAt: ChatJson.directDate(json, const [
        'createdAt',
        'CreatedAt',
        'created_at',
        'timestamp',
        'Timestamp',
        'sentAt',
        'SentAt',
      ]),
      isEdited:
          ChatJson.directBool(json, const [
            'isEdited',
            'IsEdited',
            'edited',
            'Edited',
          ]) ||
          json['editedAt'] != null,
      status: ChatJson.directText(json, const [
        'status',
        'Status',
        'messageStatus',
        'MessageStatus',
      ]),
      poll: PollInfo.tryParse(json),
      raw: json,
    );
  }
}

class MessageRequest {
  const MessageRequest({
    required this.id,
    required this.senderName,
    required this.username,
    required this.preview,
    required this.createdAt,
    required this.raw,
  });

  final String id;
  final String senderName;
  final String username;
  final String preview;
  final DateTime? createdAt;
  final Map<String, dynamic> raw;

  static List<MessageRequest> listFrom(Map<String, dynamic> response) {
    return ChatJson.list(response, const [
      'requests',
      'Requests',
      'messageRequests',
      'MessageRequests',
      'items',
      'Items',
    ]).map(MessageRequest.fromJson).toList();
  }

  factory MessageRequest.fromJson(Map<String, dynamic> json) {
    final nested = ChatJson.object(json, const [
      'request',
      'Request',
      'conversation',
      'Conversation',
    ]);
    final source = nested.isNotEmpty ? {...json, ...nested} : json;
    final sender = ChatJson.object(source, const [
      'sender',
      'Sender',
      'requester',
      'Requester',
      'from',
      'From',
      'user',
      'User',
    ]);
    final id = ChatJson.directText(source, const [
      'requestId',
      'RequestId',
      '_id',
      'id',
      'conversationId',
      'ConversationId',
    ]);
    return MessageRequest(
      id: id,
      senderName: ChatJson.text(source, const [
        'Name',
        'name',
        'senderName',
        'SenderName',
        'Username',
        'username',
      ]),
      username: sender.isNotEmpty
          ? ChatJson.text(sender, const ['Username', 'username'])
          : ChatJson.directText(source, const ['username', 'Username']),
      preview: ChatJson.directText(source, const [
        'lastMessage',
        'LastMessage',
        'preview',
        'Preview',
        'content',
        'Content',
        'message',
        'Message',
      ]),
      createdAt: ChatJson.date(source, const [
        'createdAt',
        'CreatedAt',
        'requestedAt',
        'RequestedAt',
        'updatedAt',
        'UpdatedAt',
      ]),
      raw: source,
    );
  }
}
