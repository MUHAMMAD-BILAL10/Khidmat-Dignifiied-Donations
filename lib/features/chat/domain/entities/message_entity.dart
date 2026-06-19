import 'package:flutter/foundation.dart';

/// Sender id used for system-generated messages (e.g. unmatch notice).
const String kSystemSenderId = '__system__';

/// Message types for different content
enum MessageType {
  text,
  image,
  document,
  donation,
  bankRequest,
  bankDetails,
  location,
  system,
}

/// Message entity for chat messages
@immutable
class MessageEntity {
  final String id;
  final String chatId;
  final String senderId;
  final String content;
  final DateTime timestamp;
  final bool isRead;
  final MessageType type;
  final String? attachmentUrl; // URL for image or document
  final String? attachmentName; // Original filename for documents
  final int? attachmentSize; // File size in bytes
  // Location message fields
  final double? latitude;
  final double? longitude;
  final String? locationAddress;
  // Bank details message fields (structured rather than pipe-encoded in content)
  final String? bankName;
  final String? accountTitle;
  final String? accountNumber;
  final String? iban;

  const MessageEntity({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.content,
    required this.timestamp,
    this.isRead = false,
    this.type = MessageType.text,
    this.attachmentUrl,
    this.attachmentName,
    this.attachmentSize,
    this.latitude,
    this.longitude,
    this.locationAddress,
    this.bankName,
    this.accountTitle,
    this.accountNumber,
    this.iban,
  });

  bool get isSystem => senderId == kSystemSenderId || type == MessageType.system;

  MessageEntity copyWith({
    String? id,
    String? chatId,
    String? senderId,
    String? content,
    DateTime? timestamp,
    bool? isRead,
    MessageType? type,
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
  }) {
    return MessageEntity(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      attachmentName: attachmentName ?? this.attachmentName,
      attachmentSize: attachmentSize ?? this.attachmentSize,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationAddress: locationAddress ?? this.locationAddress,
      bankName: bankName ?? this.bankName,
      accountTitle: accountTitle ?? this.accountTitle,
      accountNumber: accountNumber ?? this.accountNumber,
      iban: iban ?? this.iban,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessageEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
