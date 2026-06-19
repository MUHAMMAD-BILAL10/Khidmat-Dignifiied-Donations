import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/chat_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../providers/chat_provider.dart';
import '../widgets/bank_request_card.dart';
import '../widgets/bank_details_card.dart';
import '../widgets/bank_details_entry_dialog.dart';
import '../widgets/location_message_bubble.dart';

/// Chat Screen with message bubbles
class ChatScreen extends StatefulWidget {
  final ChatEntity chat;

  const ChatScreen({super.key, required this.chat});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final chatProvider = context.read<ChatProvider>();
      final userId = authProvider.user?.id ?? '';
      chatProvider.openChat(widget.chat, userId);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    context.read<ChatProvider>().closeChat();
    super.dispose();
  }

  void _sendMessage() {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();
    final userId = authProvider.user?.id ?? '';

    chatProvider.sendMessageFromUser(userId, content);
    _messageController.clear();

    // Scroll to bottom
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showAttachmentOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Share',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAttachmentOption(
                  icon: Icons.camera_alt_rounded,
                  label: 'Camera',
                  color: Colors.blue,
                  onTap: () {
                    Navigator.pop(context);
                    _pickFromCamera();
                  },
                ),
                _buildAttachmentOption(
                  icon: Icons.photo_library_rounded,
                  label: 'Gallery',
                  color: Colors.purple,
                  onTap: () {
                    Navigator.pop(context);
                    _pickFromGallery();
                  },
                ),
                _buildAttachmentOption(
                  icon: Icons.account_balance_wallet,
                  label: 'Request\nBank Details',
                  color: AppTheme.successColor,
                  onTap: () {
                    Navigator.pop(context);
                    _sendBankRequest();
                  },
                ),
                _buildAttachmentOption(
                  icon: Icons.location_on_rounded,
                  label: 'Location',
                  color: Colors.red,
                  onTap: () {
                    Navigator.pop(context);
                    _sendLocation();
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _confirmUnmatch({bool delete = false}) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(delete ? 'Unmatch & Delete?' : 'Unmatch User?'),
        content: Text(
          delete
              ? 'Are you sure you want to unmatch and delete this chat? This action cannot be undone and message history will be lost.'
              : 'Are you sure you want to unmatch? You will not be able to send messages to this user anymore.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // Close dialog
              final chatProvider = context.read<ChatProvider>();
              bool success;

              if (delete) {
                success = await chatProvider.unmatchAndDeleteChat();
              } else {
                success = await chatProvider.unmatchChat();
              }

              if (mounted && success) {
                // Both actions should close the chat screen now
                Navigator.pop(context);
              }
            },
            child: Text(
              delete ? 'Delete' : 'Unmatch',
              style: TextStyle(
                color: delete ? AppTheme.errorColor : AppTheme.warningColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _markDonationComplete() async {
    final chatProvider = context.read<ChatProvider>();
    final success = await chatProvider.markDonationComplete();

    if (mounted && success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Donation marked as complete! 🎉'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    }
  }

  Future<void> _pickFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
        maxWidth: 1200,
        maxHeight: 1200,
      );
      if (image != null) {
        await _uploadAndSendImage(image);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error accessing camera: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 1200,
        maxHeight: 1200,
      );
      if (image != null) {
        await _uploadAndSendImage(image);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error accessing gallery: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _uploadAndSendImage(XFile image) async {
    setState(() => _isUploading = true);

    try {
      // Read image bytes
      final bytes = await image.readAsBytes();
      if (bytes.isEmpty) throw Exception('Image file is empty');

      // Generate unique filename
      final fileName =
          '${const Uuid().v4()}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Upload to Firebase Storage
      final ref = FirebaseStorage.instance
          .ref()
          .child('chat_attachments')
          .child(widget.chat.id)
          .child(fileName);

      // Use putData for web/mobile compatibility
      final uploadTask = await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      final downloadUrl = await uploadTask.ref.getDownloadURL();

      // Send message with attachment
      if (!mounted) return;

      final authProvider = context.read<AuthProvider>();
      final chatProvider = context.read<ChatProvider>();
      final userId = authProvider.user?.id ?? '';

      await chatProvider.sendAttachment(
        senderId: userId,
        type: MessageType.image,
        attachmentUrl: downloadUrl,
        attachmentName: image.name,
        attachmentSize: bytes.length,
      );

      // Scroll to bottom
      if (mounted) {
        Future.delayed(const Duration(milliseconds: 100), () {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  Future<void> _sendLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location permission denied. Enable it in settings.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      if (mounted) setState(() => _isUploading = true);

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      String? address;
      try {
        final placemarks = await placemarkFromCoordinates(
            position.latitude, position.longitude);
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          final parts = [p.subLocality, p.locality, p.administrativeArea]
              .where((s) => s != null && s.isNotEmpty)
              .toList();
          address = parts.take(2).join(', ');
        }
      } catch (_) {
        // Geocoding failed — send coords without address
      }

      if (!mounted) return;
      final userId = context.read<AuthProvider>().user?.id ?? '';
      await context.read<ChatProvider>().sendLocation(
            senderId: userId,
            latitude: position.latitude,
            longitude: position.longitude,
            locationAddress: address,
          );

      if (mounted) {
        Future.delayed(const Duration(milliseconds: 100), () {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not get location: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _sendBankRequest() {
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();
    final userId = authProvider.user?.id ?? '';

    // Send bank details request
    chatProvider.sendBankRequest(userId);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Bank details request sent!'),
        backgroundColor: AppTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showBankDetailsDialog() {
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();
    final userId = authProvider.user?.id ?? '';

    showDialog(
      context: context,
      builder: (context) => BankDetailsEntryDialog(
        onSubmit: (bankName, accountTitle, accountNumber, iban) {
          chatProvider.sendBankDetails(
            senderId: userId,
            bankName: bankName,
            accountTitle: accountTitle,
            accountNumber: accountNumber,
            iban: iban,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Bank details sent to donor!'),
              backgroundColor: AppTheme.successColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final authProvider = context.watch<AuthProvider>();
    final chatProvider = context.watch<ChatProvider>();
    final currentUserId = authProvider.user?.id ?? '';
    final isDonor = chatProvider.currentChat?.isDonor(currentUserId) ?? false;
    final isMatched = chatProvider.isMatched;
    final isDonationCompleted = chatProvider.isDonationCompleted;

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: colors.cardBackground,
        foregroundColor: colors.textPrimary,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.chat.getAnonymousName(
                widget.chat.getOtherUserId(currentUserId),
              ),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
            ),
            if (!isMatched)
              const Text(
                'Unmatched',
                style: TextStyle(fontSize: 12, color: AppTheme.errorColor),
              )
            else if (isDonationCompleted)
              const Text(
                'Donation Completed',
                style: TextStyle(fontSize: 12, color: AppTheme.successColor),
              ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: colors.textPrimary),
            onSelected: (value) {
              switch (value) {
                case 'unmatch':
                  _confirmUnmatch(delete: false);
                  break;
                case 'unmatch_delete':
                case 'delete_chat': // Handle simple delete for unmatched
                  _confirmUnmatch(delete: true);
                  break;
                case 'complete_donation':
                  _markDonationComplete();
                  break;
              }
            },
            itemBuilder: (context) {
              if (!isMatched) {
                // If unmatched, only show Delete option
                return [
                  const PopupMenuItem(
                    value: 'delete_chat',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_forever,
                          color: AppTheme.errorColor,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text('Delete Chat'),
                      ],
                    ),
                  ),
                ];
              }

              // Normal options for matched chat
              return [
                if (isDonor &&
                    chatProvider.hasBankDetailsShared &&
                    !isDonationCompleted)
                  const PopupMenuItem(
                    value: 'complete_donation',
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: AppTheme.successColor,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text('Donation Complete'),
                      ],
                    ),
                  ),
                const PopupMenuItem(
                  value: 'unmatch',
                  child: Row(
                    children: [
                      Icon(
                        Icons.person_off,
                        color: AppTheme.warningColor,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text('Unmatch'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'unmatch_delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_forever,
                        color: AppTheme.errorColor,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text('Unmatch & Delete'),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, chatProvider, child) {
                if (chatProvider.state == ChatState.loading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (chatProvider.state == ChatState.error) {
                  return Center(
                    child: Text(chatProvider.errorMessage ?? 'Error'),
                  );
                }

                final messages = chatProvider.messages;

                if (messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 64,
                          color: colors.textMuted,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No messages yet',
                          style: TextStyle(
                            fontSize: 16,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Start the conversation!',
                          style: TextStyle(
                            fontSize: 14,
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe = message.senderId == currentUserId;
                    return _buildMessageBubble(message, isMe);
                  },
                );
              },
            ),
          ),

          // Upload indicator
          if (_isUploading)
            Container(
              padding: const EdgeInsets.all(16),
              color: colors.cardBackground,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Uploading...',
                    style: TextStyle(color: colors.textSecondary),
                  ),
                ],
              ),
            ),

          // Message input - only show if matched
          if (!isMatched)
            Container(
              padding: const EdgeInsets.all(20),
              color: colors.cardBackground,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline, color: AppTheme.textMuted),
                  SizedBox(width: 12),
                  Text(
                    'Conversation ended',
                    style: TextStyle(color: AppTheme.textMuted),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.cardBackground,
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    // Attachment button
                    IconButton(
                      icon: Icon(
                        Icons.attach_file_rounded,
                        color: _isUploading
                            ? Colors.grey
                            : AppTheme.primaryColor,
                      ),
                      onPressed: _isUploading
                          ? null
                          : () => _showAttachmentOptions(context),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: 'Type a message...',
                          filled: true,
                          fillColor: AppTheme.of(context).isDark
                              ? Colors.grey.shade900
                              : Colors.grey.shade100,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.send_rounded),
                        color: Colors.white,
                        onPressed: _sendMessage,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(MessageEntity message, bool isMe) {
    final colors = AppTheme.of(context);

    // System messages (e.g. unmatch notice) render centered, not as a bubble.
    if (message.isSystem) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: colors.cardBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              message.content,
              style: TextStyle(
                fontSize: 12,
                color: colors.textMuted,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isMe) const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: message.type == MessageType.image
                  ? const EdgeInsets.all(4)
                  : const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isMe ? AppTheme.primaryColor : colors.cardBackground,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Image message
                  if (message.type == MessageType.image &&
                      message.attachmentUrl != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: GestureDetector(
                        onTap: () => _showFullImage(message.attachmentUrl!),
                        child: Image.network(
                          message.attachmentUrl!,
                          width: 200,
                          height: 200,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              width: 200,
                              height: 200,
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 200,
                              height: 200,
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.broken_image, size: 50),
                            );
                          },
                        ),
                      ),
                    )
                  // Document message
                  else if (message.type == MessageType.document)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.insert_drive_file_rounded,
                          color: isMe ? Colors.white : AppTheme.primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            message.attachmentName ?? 'Document',
                            style: TextStyle(
                              color: isMe ? Colors.white : colors.textPrimary,
                              fontSize: 15,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    )
                  // Bank request message (donor asking for bank details)
                  else if (message.type == MessageType.bankRequest)
                    BankRequestCard(
                      isMe: isMe,
                      onRespond: isMe ? null : () => _showBankDetailsDialog(),
                    )
                  // Bank details message (recipient sharing their bank info)
                  else if (message.type == MessageType.bankDetails)
                    _buildBankDetailsFromMessage(message, isMe)
                  // Location message
                  else if (message.type == MessageType.location &&
                      message.latitude != null &&
                      message.longitude != null)
                    LocationMessageBubble(
                      latitude: message.latitude!,
                      longitude: message.longitude!,
                      address: message.locationAddress,
                      isMe: isMe,
                    )
                  // Text message
                  else
                    Text(
                      message.content,
                      style: TextStyle(
                        color: isMe ? Colors.white : colors.textPrimary,
                        fontSize: 15,
                      ),
                    ),
                  const SizedBox(height: 4),

                  Text(
                    _formatTime(message.timestamp),
                    style: TextStyle(
                      fontSize: 11,
                      color: isMe
                          ? Colors.white.withValues(alpha: 0.7)
                          : colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isMe) const SizedBox(width: 8),
        ],
      ),
    );
  }

  void _showFullImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            InteractiveViewer(child: Image.network(imageUrl)),
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build the bank details card from the structured message fields.
  Widget _buildBankDetailsFromMessage(MessageEntity message, bool isMe) {
    final bankName = message.bankName;
    final accountTitle = message.accountTitle;
    final accountNumber = message.accountNumber;
    if (bankName != null && accountTitle != null && accountNumber != null) {
      return BankDetailsCard(
        isMe: isMe,
        bankName: bankName,
        accountTitle: accountTitle,
        accountNumber: accountNumber,
        iban: (message.iban?.isNotEmpty ?? false) ? message.iban : null,
      );
    }
    // Fallback for malformed message (shouldn't happen post-migration).
    return Text(
      'Bank details shared',
      style: TextStyle(
        color: isMe ? Colors.white : AppTheme.textPrimary,
        fontSize: 15,
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
