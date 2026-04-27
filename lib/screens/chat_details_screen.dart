import 'dart:io';
import 'package:flutter/material.dart';
import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/supabase/supabase_client_provider.dart';
import '../tasks_provider.dart';

class ChatDetailsScreen extends StatefulWidget {
  const ChatDetailsScreen({super.key});

  @override
  State<ChatDetailsScreen> createState() => _ChatDetailsScreenState();
}

class _ChatDetailsScreenState extends State<ChatDetailsScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();

  bool _initialized = false;
  Map<String, dynamic>? _directConversation;
  String _directStatus = '';

  // اللون الفيروزي الأساسي
  final Color turquoiseColor = const Color(0xFF1ABC9C);
  final Color turquoiseLight = const Color(0xFFE8F8F5);

  @override
  void initState() {
    super.initState();
    // التمرير لآخر رسالة عند فتح الشاشة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final requestId = (args?['requestId'] ?? '').toString();
    final otherPartyId = (args?['otherPartyId'] ?? '').toString();
    final otherPartyName = (args?['otherPartyName'] ?? '').toString();
    
    final tasksProvider = Provider.of<TasksProvider>(context, listen: false);

    if (requestId.isNotEmpty) {
      unawaited(() async {
        await tasksProvider.ensureConversationMessagesLoaded(requestId);
        if (!mounted) return;
        tasksProvider.subscribeToConversation(requestId);
      }());
    } else if (otherPartyId.isNotEmpty || otherPartyName.trim().isNotEmpty) {
      unawaited(() async {
        Map<String, dynamic> conversation;
        if (otherPartyId.isNotEmpty) {
          conversation = await tasksProvider.ensureChatConversationByUserId(
            providerUserId: otherPartyId,
          );
        } else {
          conversation = await tasksProvider.ensureChatConversation(
            providerName: otherPartyName,
          );
        }
        
        if (!mounted) return;
        
        if (conversation['id'] != null) {
          await tasksProvider.ensureConversationMessagesLoaded(conversation['id']);
          if (!mounted) return;
          tasksProvider.subscribeToConversation(conversation['id']);
        }
        
        setState(() {
          _directConversation = conversation;
          _directStatus =
              conversation['isOnline'] == true ? 'متصل الآن' : 'غير متصل';
        });
      }());
    }
  }

  @override
  void dispose() {
    Provider.of<TasksProvider>(context, listen: false).unsubscribeFromConversation();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // التمرير لآخر رسالة
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // استقبال بيانات المحادثة من الـ arguments
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final requestId = (args?['requestId'] ?? '').toString();
    final otherPartyName = (args?['otherPartyName'] ?? 'غير معروف').toString();
    String otherPartyStatus = (args?['otherPartyStatus'] ?? '').toString();
    final bool isRequestConversation = requestId.isNotEmpty;

    if (otherPartyStatus.trim().isEmpty) {
      otherPartyStatus =
          _directStatus.isNotEmpty ? _directStatus : 'غير متصل';
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: turquoiseColor,
        elevation: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              child: const Icon(Icons.person, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    otherPartyName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color:
                              otherPartyStatus == 'متصل الآن'
                                  ? Colors.green
                                  : Colors.grey,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        otherPartyStatus,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: () {
              // فتح قائمة الخيارات
              _showChatOptions();
            },
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: Column(
        children: [
          // قائمة الرسائل
          Expanded(
            child:
                isRequestConversation
                    ? _buildRequestMessagesList(requestId)
                    : _buildDirectMessagesList(otherPartyName),
          ),

          // حقل إدخال الرسالة
          _buildMessageInput(
            requestId: requestId,
            otherPartyName: otherPartyName,
            isRequestConversation: isRequestConversation,
          ),
        ],
      ),
    );
  }

  Widget _buildRequestMessagesList(String requestId) {
    return Builder(
      builder: (context) {
        // SPRINT-5: Use context.select for specific message list
        final String targetId = requestId.isNotEmpty ? requestId : (_directConversation?['id'] ?? '');
        final messages =
            context.select<TasksProvider, List<Map<String, dynamic>>>(
              (p) => p.getMessages(targetId),
            );

        if (messages.isEmpty) {
          return _buildEmptyChat();
        }

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToBottom();
        });

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final message = messages[index];
            final isMe = message['senderId'] == context.read<TasksProvider>().currentUserId;
            return _buildMessageBubble(message, isMe);
          },
        );
      }
    );
  }

  Widget _buildDirectMessagesList(String providerName) {
    return Builder(
      builder: (context) {
        // SPRINT-5: Granular select for specific conversation
        final conversation = context.select<TasksProvider, Map<String, dynamic>>((p) => 
          p.getChatConversations().firstWhere(
            (item) => item['providerName'] == providerName,
            orElse: () => _directConversation ?? <String, dynamic>{},
          )
        );
        if (conversation.isEmpty) {
          unawaited(
            context.read<TasksProvider>().ensureChatConversation(providerName: providerName),
          );
        }
        final messages = List<Map<String, dynamic>>.from(
          conversation['messages'] ?? <Map<String, dynamic>>[],
        );

        if (messages.isEmpty) {
          return _buildEmptyChat();
        }

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToBottom();
        });

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final message = messages[index];
            final isMe = message['isMe'] == true;
            return _buildMessageBubble(message, isMe);
          },
        );
      }
    );
  }

  // عرض خيارات المحادثة
  void _showChatOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.chat_bubble_outline, color: turquoiseColor),
                title: const Text('محادثة داخل التطبيق'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.image_outlined, color: turquoiseColor),
                title: const Text('إرسال مرفق'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.block, color: Colors.red),
                title: const Text('حظر المستخدم'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('حذف المحادثة'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // حالة المحادثة الفارغة
  Widget _buildEmptyChat() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: turquoiseLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.chat_bubble_outline,
              size: 48,
              color: turquoiseColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'ابدأ المحادثة الآن',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'يمكنك التواصل بخصوص تفاصيل الخدمة',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  // فقاعة رسالة
  Widget _buildMessageBubble(Map<String, dynamic> message, bool isMe) {
    final messageText =
        (message['content'] ?? message['text'] ?? '').toString();
    final rawTime = (message['timestamp'] ?? message['time'] ?? '').toString();
    final messageImage = (message['imageUrl'] ?? '').toString();

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isMe ? turquoiseColor : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 16),
                ),
                boxShadow: [
                  if (!isMe)
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // محتوى الرسالة
                  Text(
                    messageText,
                    style: TextStyle(
                      color: isMe ? Colors.white : Colors.black87,
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                  // صورة مرفقة (إن وجدت)
                  if (messageImage.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _buildChatAttachmentImage(
                        imagePath: messageImage,
                        width: double.infinity,
                        height: 150,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 4),
            // وقت الرسالة وحالة القراءة
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(rawTime),
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message['isRead'] == true ? Icons.done_all : Icons.check,
                    size: 14,
                    color:
                        message['isRead'] == true
                            ? turquoiseColor
                            : Colors.grey.shade400,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // تنسيق الوقت
  String _formatTime(String timestamp) {
    if (timestamp.isEmpty) return '';
    if (timestamp.contains(':') &&
        !timestamp.contains('T') &&
        !timestamp.contains('-')) {
      return timestamp;
    }
    try {
      final date = DateTime.parse(timestamp);
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return timestamp;
    }
  }

  // حقل إدخال الرسالة
  Widget _buildMessageInput({
    required String requestId,
    required String otherPartyName,
    required bool isRequestConversation,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // زر إرفاق صورة
            IconButton(
              onPressed: () {
                // فتح معرض الصور
                _showImagePickerOptions(
                  requestId: requestId,
                  otherPartyName: otherPartyName,
                  isRequestConversation: isRequestConversation,
                );
              },
              icon: Icon(Icons.attach_file, color: turquoiseColor),
            ),
            // حقل النص
            Expanded(
              child: TextField(
                controller: _messageController,
                textDirection: TextDirection.rtl,
                decoration: InputDecoration(
                  hintText: 'اكتب رسالتك هنا...',
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
                onSubmitted: (text) async {
                  await _sendMessage(
                    requestId: requestId,
                    otherPartyName: otherPartyName,
                    isRequestConversation: isRequestConversation,
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            // زر الإرسال
            GestureDetector(
              onTap:
                  () async => await _sendMessage(
                    requestId: requestId,
                    otherPartyName: otherPartyName,
                    isRequestConversation: isRequestConversation,
                  ),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: turquoiseColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.send, color: Colors.white, size: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // خيارات اختيار الصورة
  void _showImagePickerOptions({
    required String requestId,
    required String otherPartyName,
    required bool isRequestConversation,
  }) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt, color: turquoiseColor),
                title: const Text('التقاط صورة'),
                onTap: () {
                  Navigator.pop(context);
                  unawaited(
                    _pickAndSendImage(
                      source: ImageSource.camera,
                      requestId: requestId,
                      otherPartyName: otherPartyName,
                      isRequestConversation: isRequestConversation,
                    ),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library, color: turquoiseColor),
                title: const Text('اختيار من المعرض'),
                onTap: () {
                  Navigator.pop(context);
                  unawaited(
                    _pickAndSendImage(
                      source: ImageSource.gallery,
                      requestId: requestId,
                      otherPartyName: otherPartyName,
                      isRequestConversation: isRequestConversation,
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // إرسال رسالة
  Future<void> _sendMessage({
    required String requestId,
    required String otherPartyName,
    required bool isRequestConversation,
  }) async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final tasksProvider = Provider.of<TasksProvider>(context, listen: false);

    if (isRequestConversation && requestId.isNotEmpty) {
      tasksProvider.sendMessage(
        requestId: requestId,
        senderId: tasksProvider.currentUserId,
        senderName: 'أنا', // يمكن استبداله بالاسم الفعلي
        content: text,
      );
    } else {
      await tasksProvider.sendChatMessage(
        providerName: otherPartyName,
        text: text,
        isMe: true,
        conversationId: _directConversation?['id'],
      );
      setState(() {});
    }

    _messageController.clear();
    _scrollToBottom();
  }

  Widget _buildChatAttachmentImage({
    required String imagePath,
    required double width,
    required double height,
  }) {
    final imageUrl = _resolveAttachmentUrl(imagePath);
    if (imageUrl != null) {
      return CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        placeholder:
            (_, __) => Container(
              width: width,
              height: height,
              color: Colors.grey.shade200,
              alignment: Alignment.center,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: turquoiseColor,
              ),
            ),
        errorWidget:
            (_, __, ___) => Container(
              width: width,
              height: height,
              color: Colors.grey.shade300,
              alignment: Alignment.center,
              child: const Icon(Icons.broken_image),
            ),
      );
    }
    return Image.file(
      File(imagePath),
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder:
          (_, __, ___) => Container(
            width: width,
            height: height,
            color: Colors.grey.shade300,
            alignment: Alignment.center,
            child: const Icon(Icons.broken_image),
          ),
    );
  }

  String? _resolveAttachmentUrl(String imagePath) {
    final trimmed = imagePath.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (_isStorageObjectPath(trimmed)) {
      return SupabaseClientProvider.client.storage
          .from('chat-attachments')
          .getPublicUrl(trimmed);
    }
    return null;
  }

  bool _isStorageObjectPath(String value) {
    if (value.isEmpty) return false;
    if (value.startsWith('assets/')) return false;
    if (value.startsWith('/') || value.startsWith(r'\\')) return false;
    if (value.contains(':\\') || value.contains(':/')) return false;
    return value.contains('/');
  }

  Future<void> _pickAndSendImage({
    required ImageSource source,
    required String requestId,
    required String otherPartyName,
    required bool isRequestConversation,
  }) async {
    final picked = await _imagePicker.pickImage(
      source: source,
      maxWidth: 1800,
      maxHeight: 1800,
      imageQuality: 85,
    );
    if (picked == null) return;

    try {
      final tasksProvider = Provider.of<TasksProvider>(context, listen: false);
      final uploadedPath = await _uploadChatAttachment(
        localPath: picked.path,
        userId: tasksProvider.currentUserId,
      );

      if (isRequestConversation && requestId.isNotEmpty) {
        tasksProvider.sendMessage(
          requestId: requestId,
          senderId: tasksProvider.currentUserId,
          senderName: 'أنا',
          content: '📷 صورة',
          imageUrl: uploadedPath,
        );
      } else {
        await tasksProvider.sendChatMessage(
          providerName: otherPartyName,
          text: '',
          imageUrl: uploadedPath,
          isMe: true,
        );
        if (mounted) {
          setState(() {});
        }
      }
      _scrollToBottom();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  Future<String> _uploadChatAttachment({
    required String localPath,
    required String userId,
  }) async {
    final extension = _fileExtensionFromPath(localPath);
    final objectPath =
        '$userId/${DateTime.now().microsecondsSinceEpoch}$extension';
    await SupabaseClientProvider.client.storage.from('chat-attachments').upload(
      objectPath,
      File(localPath),
      fileOptions: const FileOptions(upsert: false),
    );
    return objectPath;
  }

  String _fileExtensionFromPath(String path) {
    final clean = path.split('?').first;
    final dot = clean.lastIndexOf('.');
    if (dot < 0 || dot == clean.length - 1) return '.jpg';
    final ext = clean.substring(dot).toLowerCase();
    if (ext.length > 6) return '.jpg';
    return ext;
  }
}
