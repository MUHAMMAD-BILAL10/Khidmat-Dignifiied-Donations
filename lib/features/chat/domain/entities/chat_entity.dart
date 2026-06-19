import 'package:flutter/foundation.dart';

/// Chat entity representing a conversation between donor and recipient
@immutable
class ChatEntity {
  final String id;
  final String requestId;
  final String donorId;
  final String recipientId;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final DateTime createdAt;
  final int donorAnonymousId;
  final int recipientAnonymousId;
  final int unreadCountDonor;
  final int unreadCountRecipient;
  final bool isMatched; // false means unmatched - no messaging allowed
  final bool donationCompleted; // true when donation is marked as complete
  final bool bankDetailsShared; // true when recipient has shared bank details

  const ChatEntity({
    required this.id,
    required this.requestId,
    required this.donorId,
    required this.recipientId,
    this.lastMessage,
    this.lastMessageAt,
    required this.createdAt,
    required this.donorAnonymousId,
    required this.recipientAnonymousId,
    this.unreadCountDonor = 0,
    this.unreadCountRecipient = 0,
    this.isMatched = true,
    this.donationCompleted = false,
    this.bankDetailsShared = false,
  });

  /// Get anonymous display name for a user in this chat
  String getAnonymousName(String userId) {
    if (userId == donorId) {
      return 'Donor #$donorAnonymousId';
    } else if (userId == recipientId) {
      return 'Recipient #$recipientAnonymousId';
    }
    return 'Unknown';
  }

  /// Get the other participant's ID
  String getOtherUserId(String currentUserId) {
    return currentUserId == donorId ? recipientId : donorId;
  }

  /// Get unread count for a specific user
  int getUnreadCount(String currentUserId) {
    if (currentUserId == donorId) {
      return unreadCountDonor;
    } else if (currentUserId == recipientId) {
      return unreadCountRecipient;
    }
    return 0;
  }

  /// Check if user is the donor
  bool isDonor(String userId) => userId == donorId;

  ChatEntity copyWith({
    String? id,
    String? requestId,
    String? donorId,
    String? recipientId,
    String? lastMessage,
    DateTime? lastMessageAt,
    DateTime? createdAt,
    int? donorAnonymousId,
    int? recipientAnonymousId,
    int? unreadCountDonor,
    int? unreadCountRecipient,
    bool? isMatched,
    bool? donationCompleted,
    bool? bankDetailsShared,
  }) {
    return ChatEntity(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      donorId: donorId ?? this.donorId,
      recipientId: recipientId ?? this.recipientId,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      createdAt: createdAt ?? this.createdAt,
      donorAnonymousId: donorAnonymousId ?? this.donorAnonymousId,
      recipientAnonymousId: recipientAnonymousId ?? this.recipientAnonymousId,
      unreadCountDonor: unreadCountDonor ?? this.unreadCountDonor,
      unreadCountRecipient: unreadCountRecipient ?? this.unreadCountRecipient,
      isMatched: isMatched ?? this.isMatched,
      donationCompleted: donationCompleted ?? this.donationCompleted,
      bankDetailsShared: bankDetailsShared ?? this.bankDetailsShared,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatEntity && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
