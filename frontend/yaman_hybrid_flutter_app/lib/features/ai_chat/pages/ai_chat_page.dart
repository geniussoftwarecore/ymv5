// ================================
// صفحة المحادثة الذكية
// AI Chat Page - Interactive Chat UI
// ================================

import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/ai_chat_models.dart';
import '../providers/ai_chat_provider.dart';

class AIChatPage extends ConsumerStatefulWidget {
  final int userId;
  final int? orderId;
  final String? initialMessage;

  const AIChatPage({
    super.key,
    required this.userId,
    this.orderId,
    this.initialMessage,
  });

  @override
  ConsumerState<AIChatPage> createState() => _AIChatPageState();
}

class _AIChatPageState extends ConsumerState<AIChatPage> {
  late TextEditingController _messageController;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _scrollController = ScrollController();

    // إرسال الرسالة الأولية إذا توفرت
    if (widget.initialMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _messageController.text = widget.initialMessage!;
      });
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('يرجى كتابة رسالة')));
      return;
    }

    final message = _messageController.text.trim();
    _messageController.clear();

    // Generate sessionId based on userId and orderId
    final sessionId = widget.orderId ?? widget.userId;

    final request = SendChatRequest(
      userId: widget.userId,
      orderId: widget.orderId,
      messageText: message,
      sessionId: sessionId,
      language: ref.read(selectedLanguageProvider),
      role: 'customer',
    );

    final sendChatNotifier = ref.read(sendChatProvider.notifier);
    await sendChatNotifier.sendMessage(request);

    Future.delayed(const Duration(milliseconds: 300), () => _scrollToBottom());
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(currentChatMessagesProvider);
    final sendChatState = ref.watch(sendChatProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('محادثة ذكية'),
        titleTextStyle: Theme.of(
          context,
        ).textTheme.headlineSmall?.copyWith(color: Colors.white),
        backgroundColor: Colors.deepOrange,
        elevation: 4,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Text(
                'ChatGPT',
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // منطقة الرسائل
          Expanded(
            child: messages.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: _buildMessageBubble(
                          message: message,
                          isUser: true,
                        ),
                      );
                    },
                  ),
          ),

          // شريط الإدخال
          const Divider(height: 1),
          Container(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    textDirection: ui.TextDirection.rtl,
                    enabled: !sendChatState.isLoading,
                    maxLines: null,
                    decoration: InputDecoration(
                      hintText: 'اكتب رسالتك...',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed: sendChatState.isLoading ? null : _sendMessage,
                  backgroundColor: Colors.deepOrange,
                  mini: true,
                  child: sendChatState.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'ابدأ محادثة جديدة',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'اطرح سؤالك وسيساعدك المساعد الذكي',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble({
    required ChatMessage message,
    required bool isUser,
  }) {
    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: isUser
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser ? Colors.deepOrange : Colors.grey[200],
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isUser ? message.messageText : message.replyText ?? '',
                    style: TextStyle(
                      color: isUser ? Colors.white : Colors.black87,
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                  if (!isUser && message.replyText != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.flash_on, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          '${message.responseTimeMs}ms',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                DateFormat('HH:mm', 'ar_SA').format(message.createdAt),
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// صفحة سجل المحادثات
class ChatHistoryPage extends ConsumerWidget {
  final int userId;

  const ChatHistoryPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(userChatHistoryProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('سجل المحادثات'),
        backgroundColor: Colors.deepOrange,
      ),
      body: historyAsync.when(
        data: (history) {
          if (history.chats.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text('لا توجد محادثات سابقة'),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: history.chats.length,
            itemBuilder: (context, index) {
              final chat = history.chats[index];
              return ListTile(
                title: Directionality(
                  textDirection: ui.TextDirection.rtl,
                  child: Text(
                    chat.messageText.length > 50
                        ? '${chat.messageText.substring(0, 50)}...'
                        : chat.messageText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                subtitle: Text(
                  DateFormat(
                    'yyyy-MM-dd HH:mm',
                    'ar_SA',
                  ).format(chat.createdAt),
                ),
                leading: Icon(
                  chat.replyText != null
                      ? Icons.check_circle
                      : Icons.access_time,
                  color: chat.replyText != null ? Colors.green : Colors.orange,
                ),
                onTap: () {
                  // عرض تفاصيل المحادثة
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text('خطأ: ${error.toString()}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(userChatHistoryProvider(userId)),
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
