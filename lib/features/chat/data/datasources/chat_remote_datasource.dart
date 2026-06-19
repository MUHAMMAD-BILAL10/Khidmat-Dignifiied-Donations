import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/chat_entity.dart';
import '../../domain/entities/message_entity.dart';

/// Default page size for the message stream. Older messages stay in Firestore
/// but are not pulled into memory until explicitly requested.
const int kDefaultMessagePageSize = 100;

/// Remote data source for Chat operations with Firebase
abstract class ChatRemoteDataSource {
  Future<ChatEntity> createChat({
    required String requestId,
    required String donorId,
    required String recipientId,
  });
  Future<MessageEntity> sendMessage({
    required String chatId,
    required String senderId,
    required String content,
    MessageType type,
    String? attachmentUrl,
    String? attachmentName,
    int? attachmentSize,
    double? latitude,
    double? longitude,
    String? locationAddress,
    String? bankName,
    String? accountTitle,
    String? accountNumber,
    String? iban,
  });
  Stream<List<MessageEntity>> getMessages(String chatId, {int limit});
  Future<List<ChatEntity>> getChatsByUser(String userId);
  Stream<List<ChatEntity>> getUserChatsStream(String userId);
  Future<ChatEntity?> getChatByRequestId(String requestId);
  Future<void> markMessagesAsRead(String chatId, String readerId);
  Future<void> unmatchChat(String chatId);
  Future<void> deleteChat(String chatId);
  Future<void> markDonationComplete(String chatId);
  Future<void> updateBankDetailsShared(String chatId, bool shared);
}

/// Implementation of ChatRemoteDataSource using Firebase Firestore
class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseFirestore _firestore;
  final Random _rand = Random();

  ChatRemoteDataSourceImpl({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _chatsRef =>
      _firestore.collection('chats');

  /// Pick two anonymous ids guaranteed to differ within this chat.
  (int, int) _anonymousIdPair() {
    final a = _rand.nextInt(9000) + 1000;
    int b = _rand.nextInt(9000) + 1000;
    while (b == a) {
      b = _rand.nextInt(9000) + 1000;
    }
    return (a, b);
  }

  @override
  Future<ChatEntity> createChat({
    required String requestId,
    required String donorId,
    required String recipientId,
  }) async {
    final existing = await getChatByRequestId(requestId);
    if (existing != null) return existing;

    final now = DateTime.now();
    final (donorAnon, recipientAnon) = _anonymousIdPair();
    final chatData = {
      'requestId': requestId,
      'donorId': donorId,
      'recipientId': recipientId,
      'lastMessage': null,
      'lastMessageAt': null,
      'createdAt': Timestamp.fromDate(now),
      'donorAnonymousId': donorAnon,
      'recipientAnonymousId': recipientAnon,
      'unreadCountDonor': 0,
      'unreadCountRecipient': 0,
    };

    final docRef = await _chatsRef.add(chatData);
    final doc = await docRef.get();
    return _chatFromFirestore(doc);
  }

  @override
  Future<MessageEntity> sendMessage({
    required String chatId,
    required String senderId,
    required String content,
    MessageType type = MessageType.text,
    String? attachmentUrl,
    String? attachmentName,
    int? attachmentSize,
    double? latitude,
    double? longitude,
    String? locationAddress,
    String? bankName,
    String? accountTitle,
    String? accountNumber,
    String? iban,
  }) async {
    final now = DateTime.now();
    final messageData = <String, dynamic>{
      'senderId': senderId,
      'content': content,
      'timestamp': Timestamp.fromDate(now),
      'isRead': false,
      'type': type.name,
    };

    if (attachmentUrl != null) messageData['attachmentUrl'] = attachmentUrl;
    if (attachmentName != null) messageData['attachmentName'] = attachmentName;
    if (attachmentSize != null) messageData['attachmentSize'] = attachmentSize;
    if (latitude != null) messageData['latitude'] = latitude;
    if (longitude != null) messageData['longitude'] = longitude;
    if (locationAddress != null) messageData['locationAddress'] = locationAddress;
    if (bankName != null) messageData['bankName'] = bankName;
    if (accountTitle != null) messageData['accountTitle'] = accountTitle;
    if (accountNumber != null) messageData['accountNumber'] = accountNumber;
    if (iban != null && iban.isNotEmpty) messageData['iban'] = iban;

    final msgRef = await _chatsRef
        .doc(chatId)
        .collection('messages')
        .add(messageData);

    String lastMessageText = content;
    switch (type) {
      case MessageType.image:
        lastMessageText = '📷 Image';
        break;
      case MessageType.document:
        lastMessageText = '📄 ${attachmentName ?? "Document"}';
        break;
      case MessageType.bankRequest:
        lastMessageText = '💳 Bank details requested';
        break;
      case MessageType.bankDetails:
        lastMessageText = '🏦 Bank details shared';
        break;
      case MessageType.location:
        lastMessageText = '📍 Location shared';
        break;
      case MessageType.system:
        lastMessageText = content;
        break;
      case MessageType.text:
      case MessageType.donation:
        lastMessageText = content;
        break;
    }

    final chatDoc = await _chatsRef.doc(chatId).get();
    final chatData = chatDoc.data();

    final updateData = <String, dynamic>{
      'lastMessage': lastMessageText,
      'lastMessageAt': Timestamp.fromDate(now),
    };

    if (chatData != null && type != MessageType.system) {
      if (senderId == chatData['donorId']) {
        updateData['unreadCountRecipient'] = FieldValue.increment(1);
      } else if (senderId == chatData['recipientId']) {
        updateData['unreadCountDonor'] = FieldValue.increment(1);
      }
    }

    await _chatsRef.doc(chatId).update(updateData);

    return MessageEntity(
      id: msgRef.id,
      chatId: chatId,
      senderId: senderId,
      content: content,
      timestamp: now,
      isRead: false,
      type: type,
      attachmentUrl: attachmentUrl,
      attachmentName: attachmentName,
      attachmentSize: attachmentSize,
      latitude: latitude,
      longitude: longitude,
      locationAddress: locationAddress,
      bankName: bankName,
      accountTitle: accountTitle,
      accountNumber: accountNumber,
      iban: iban,
    );
  }

  @override
  Stream<List<MessageEntity>> getMessages(
    String chatId, {
    int limit = kDefaultMessagePageSize,
  }) {
    return _chatsRef
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          final messages = snapshot.docs.map(_messageFromDoc).toList();
          // We pulled the most recent N descending; flip back to chronological.
          return messages.reversed.toList();
        });
  }

  @override
  Future<List<ChatEntity>> getChatsByUser(String userId) async {
    final donorChats = await _chatsRef
        .where('donorId', isEqualTo: userId)
        .get();

    final recipientChats = await _chatsRef
        .where('recipientId', isEqualTo: userId)
        .get();

    final byId = <String, ChatEntity>{};
    for (final doc in [...donorChats.docs, ...recipientChats.docs]) {
      byId[doc.id] = _chatFromFirestore(doc);
    }
    final chats = byId.values.toList();

    chats.sort((a, b) {
      final aTime = a.lastMessageAt ?? a.createdAt;
      final bTime = b.lastMessageAt ?? b.createdAt;
      return bTime.compareTo(aTime);
    });

    return chats;
  }

  @override
  Stream<List<ChatEntity>> getUserChatsStream(String userId) {
    return _chatsRef
        .where(
          Filter.or(
            Filter('donorId', isEqualTo: userId),
            Filter('recipientId', isEqualTo: userId),
          ),
        )
        .snapshots()
        .map((snapshot) {
          final chats = snapshot.docs
              .map((doc) => _chatFromFirestore(doc))
              .toList();

          chats.sort((a, b) {
            final aTime = a.lastMessageAt ?? a.createdAt;
            final bTime = b.lastMessageAt ?? b.createdAt;
            return bTime.compareTo(aTime);
          });

          return chats;
        });
  }

  @override
  Future<ChatEntity?> getChatByRequestId(String requestId) async {
    final snapshot = await _chatsRef
        .where('requestId', isEqualTo: requestId)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return _chatFromFirestore(snapshot.docs.first);
  }

  @override
  Future<void> markMessagesAsRead(String chatId, String readerId) async {
    final chatRef = _chatsRef.doc(chatId);
    final unreadFromOthers = await chatRef
        .collection('messages')
        .where('isRead', isEqualTo: false)
        .get();

    // Filter out reader's own messages and any system messages.
    final toMark = unreadFromOthers.docs.where((d) {
      final sender = d.data()['senderId'];
      return sender != readerId && sender != kSystemSenderId;
    }).toList();

    if (toMark.isEmpty) return;

    // Atomic: flip isRead on inbound messages AND zero the reader's counter
    // in one batch so we never reset a counter while a write is in flight.
    final batch = _firestore.batch();
    for (final doc in toMark) {
      batch.update(doc.reference, {'isRead': true});
    }

    final chatSnap = await chatRef.get();
    final chatData = chatSnap.data();
    if (chatData != null) {
      if (readerId == chatData['donorId']) {
        batch.update(chatRef, {'unreadCountDonor': 0});
      } else if (readerId == chatData['recipientId']) {
        batch.update(chatRef, {'unreadCountRecipient': 0});
      }
    }

    await batch.commit();
  }

  @override
  Future<void> unmatchChat(String chatId) async {
    final now = DateTime.now();
    // Drop a system message into the subcollection so the chat screen and the
    // chat list stay in sync about why the conversation ended.
    await _chatsRef.doc(chatId).collection('messages').add({
      'senderId': kSystemSenderId,
      'content': 'Conversation ended.',
      'timestamp': Timestamp.fromDate(now),
      'isRead': true,
      'type': MessageType.system.name,
    });

    await _chatsRef.doc(chatId).update({
      'isMatched': false,
      'lastMessage': '❌ Unmatched',
      'lastMessageAt': Timestamp.fromDate(now),
    });
  }

  @override
  Future<void> deleteChat(String chatId) async {
    final messages = await _chatsRef.doc(chatId).collection('messages').get();
    final batch = _firestore.batch();
    for (final doc in messages.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_chatsRef.doc(chatId));
    await batch.commit();
  }

  @override
  Future<void> markDonationComplete(String chatId) async {
    await _chatsRef.doc(chatId).update({
      'donationCompleted': true,
      'lastMessage': '✅ Donation completed',
      'lastMessageAt': Timestamp.now(),
    });
  }

  @override
  Future<void> updateBankDetailsShared(String chatId, bool shared) async {
    await _chatsRef.doc(chatId).update({'bankDetailsShared': shared});
  }

  MessageEntity _messageFromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final type = MessageType.values.firstWhere(
      (t) => t.name == data['type'],
      orElse: () => MessageType.text,
    );

    // Bank details: prefer structured fields, fall back to legacy
    // pipe-encoded `content` for messages written by older clients.
    String? bankName = data['bankName'] as String?;
    String? accountTitle = data['accountTitle'] as String?;
    String? accountNumber = data['accountNumber'] as String?;
    String? iban = data['iban'] as String?;
    if (type == MessageType.bankDetails &&
        bankName == null &&
        accountTitle == null &&
        accountNumber == null) {
      final parts = (data['content'] as String? ?? '').split('|');
      if (parts.length >= 3) {
        bankName = parts[0];
        accountTitle = parts[1];
        accountNumber = parts[2];
        iban = parts.length > 3 && parts[3].isNotEmpty ? parts[3] : null;
      }
    }

    return MessageEntity(
      id: doc.id,
      chatId: doc.reference.parent.parent?.id ?? '',
      senderId: data['senderId'] ?? '',
      content: data['content'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: data['isRead'] ?? false,
      type: type,
      attachmentUrl: data['attachmentUrl'],
      attachmentName: data['attachmentName'],
      attachmentSize: data['attachmentSize'],
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      locationAddress: data['locationAddress'] as String?,
      bankName: bankName,
      accountTitle: accountTitle,
      accountNumber: accountNumber,
      iban: iban,
    );
  }

  ChatEntity _chatFromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ChatEntity(
      id: doc.id,
      requestId: data['requestId'] ?? '',
      donorId: data['donorId'] ?? '',
      recipientId: data['recipientId'] ?? '',
      lastMessage: data['lastMessage'],
      lastMessageAt: data['lastMessageAt'] != null
          ? (data['lastMessageAt'] as Timestamp).toDate()
          : null,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      donorAnonymousId: data['donorAnonymousId'] ?? 0,
      recipientAnonymousId: data['recipientAnonymousId'] ?? 0,
      unreadCountDonor: data['unreadCountDonor'] ?? 0,
      unreadCountRecipient: data['unreadCountRecipient'] ?? 0,
      isMatched: data['isMatched'] ?? true,
      donationCompleted: data['donationCompleted'] ?? false,
      bankDetailsShared: data['bankDetailsShared'] ?? false,
    );
  }
}
