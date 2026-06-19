import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../domain/entities/chat_entity.dart';
import '../../domain/entities/message_entity.dart';

/// Chat state enum
enum ChatState { initial, loading, success, error }

/// Provider for managing chat state
class ChatProvider extends ChangeNotifier {
  final ChatRemoteDataSource _dataSource;

  ChatProvider({ChatRemoteDataSource? dataSource})
    : _dataSource = dataSource ?? ChatRemoteDataSourceImpl();

  // State
  ChatState _state = ChatState.initial;
  ChatState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<ChatEntity> _chats = [];
  List<ChatEntity> get chats => _chats;

  ChatEntity? _currentChat;
  ChatEntity? get currentChat => _currentChat;

  List<MessageEntity> _messages = [];
  List<MessageEntity> get messages => _messages;

  StreamSubscription<List<ChatEntity>>? _chatsSubscription;
  StreamSubscription<List<MessageEntity>>? _messagesSubscription;

  // Total unread count for the current user
  int getTotalUnreadCount(String currentUserId) {
    int count = 0;
    for (final chat in _chats) {
      count += chat.getUnreadCount(currentUserId);
    }
    return count;
  }

  // Create a new chat when donor matches with request
  Future<ChatEntity?> createChat({
    required String requestId,
    required String donorId,
    required String recipientId,
  }) async {
    try {
      _state = ChatState.loading;
      notifyListeners();

      final chat = await _dataSource.createChat(
        requestId: requestId,
        donorId: donorId,
        recipientId: recipientId,
      );

      _currentChat = chat;
      _state = ChatState.success;
      notifyListeners();
      return chat;
    } catch (e) {
      _state = ChatState.error;
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // Subscribe to chats for real-time updates
  void subscribeToChats(String userId) {
    _chatsSubscription?.cancel();
    _state = ChatState.loading;
    notifyListeners();

    _chatsSubscription = _dataSource
        .getUserChatsStream(userId)
        .listen(
          (chats) {
            _chats = chats;
            _state = ChatState.success;
            notifyListeners();
          },
          onError: (e) {
            _state = ChatState.error;
            _errorMessage = e.toString();
            notifyListeners();
          },
        );
  }

  // Tracks the latest unread inbound message id we've already marked as read,
  // so each snapshot doesn't trigger a fresh batch write.
  String? _lastInboundMarkedId;

  // Open a specific chat and start listening to messages
  void openChat(ChatEntity chat, String currentUserId) {
    _currentChat = chat;
    _messages = [];
    _lastInboundMarkedId = null;
    notifyListeners();

    // Cancel previous subscription if any
    _messagesSubscription?.cancel();

    // Start listening to messages
    _messagesSubscription = _dataSource
        .getMessages(chat.id)
        .listen(
          (messages) {
            _messages = messages;
            notifyListeners();

            // Only mark as read when there's actually a new unread inbound
            // message — otherwise every snapshot would burn writes.
            MessageEntity? newestInboundUnread;
            for (final m in messages.reversed) {
              if (!m.isRead && m.senderId != currentUserId && !m.isSystem) {
                newestInboundUnread = m;
                break;
              }
            }
            if (newestInboundUnread != null &&
                newestInboundUnread.id != _lastInboundMarkedId) {
              _lastInboundMarkedId = newestInboundUnread.id;
              _dataSource.markMessagesAsRead(chat.id, currentUserId);
            }
          },
          onError: (e) {
            _errorMessage = e.toString();
            notifyListeners();
          },
        );
  }

  // Send message with explicit senderId
  Future<void> sendMessageFromUser(String senderId, String content) async {
    if (_currentChat == null || content.trim().isEmpty) return;

    try {
      await _dataSource.sendMessage(
        chatId: _currentChat!.id,
        senderId: senderId,
        content: content.trim(),
      );
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Send attachment message (image or document)
  Future<void> sendAttachment({
    required String senderId,
    required MessageType type,
    required String attachmentUrl,
    String? attachmentName,
    int? attachmentSize,
    String content = '',
  }) async {
    if (_currentChat == null) return;

    try {
      await _dataSource.sendMessage(
        chatId: _currentChat!.id,
        senderId: senderId,
        content: content,
        type: type,
        attachmentUrl: attachmentUrl,
        attachmentName: attachmentName,
        attachmentSize: attachmentSize,
      );
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Send a location message
  Future<void> sendLocation({
    required String senderId,
    required double latitude,
    required double longitude,
    String? locationAddress,
  }) async {
    if (_currentChat == null) return;
    try {
      await _dataSource.sendMessage(
        chatId: _currentChat!.id,
        senderId: senderId,
        content: '$latitude,$longitude',
        type: MessageType.location,
        latitude: latitude,
        longitude: longitude,
        locationAddress: locationAddress,
      );
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Send a bank details request (donor asking for recipient's bank info)
  Future<void> sendBankRequest(String senderId) async {
    if (_currentChat == null) return;

    try {
      await _dataSource.sendMessage(
        chatId: _currentChat!.id,
        senderId: senderId,
        content: 'bank_request', // Marker for bank request
        type: MessageType.bankRequest,
      );
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Send bank details (recipient sharing their bank info)
  Future<void> sendBankDetails({
    required String senderId,
    required String bankName,
    required String accountTitle,
    required String accountNumber,
    String? iban,
  }) async {
    if (_currentChat == null) return;

    try {
      await _dataSource.sendMessage(
        chatId: _currentChat!.id,
        senderId: senderId,
        // `content` is kept as a human-readable summary; the actual fields
        // are written as separate Firestore properties below.
        content: 'Bank details shared',
        type: MessageType.bankDetails,
        bankName: bankName,
        accountTitle: accountTitle,
        accountNumber: accountNumber,
        iban: iban,
      );
      // Mark that bank details have been shared
      await _dataSource.updateBankDetailsShared(_currentChat!.id, true);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Check if current chat has bank details shared
  bool get hasBankDetailsShared => _currentChat?.bankDetailsShared ?? false;

  // Check if current chat is still matched
  bool get isMatched => _currentChat?.isMatched ?? true;

  // Check if donation is completed
  bool get isDonationCompleted => _currentChat?.donationCompleted ?? false;

  // Unmatch chat (keeps history but disables messaging)
  Future<bool> unmatchChat() async {
    if (_currentChat == null) return false;

    try {
      await _dataSource.unmatchChat(_currentChat!.id);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Unmatch and delete chat completely
  Future<bool> unmatchAndDeleteChat() async {
    if (_currentChat == null) return false;

    try {
      await _dataSource.deleteChat(_currentChat!.id);
      closeChat();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Mark donation as complete (only works if bank details were shared)
  Future<bool> markDonationComplete() async {
    if (_currentChat == null) return false;
    if (!hasBankDetailsShared) return false;

    try {
      await _dataSource.markDonationComplete(_currentChat!.id);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Close current chat
  void closeChat() {
    _messagesSubscription?.cancel();
    _messagesSubscription = null;
    _currentChat = null;
    _messages = [];
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _chatsSubscription?.cancel();
    _messagesSubscription?.cancel();
    super.dispose();
  }
}
