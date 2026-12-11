import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/utils/order/order_progress.dart';
import 'package:rizqmart/features/presentation/bloc/main/chat/chat_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/chat/chat_state.dart';
import 'package:rizqmart/features/presentation/cubits/chat/chat_page_init_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/chat/chat_send_cubit.dart';
import 'package:rizqmart/features/presentation/pages/main/chat/widgets/chat_bubble.dart';
import 'package:rizqmart/features/presentation/pages/main/chat/widgets/chat_cancelled_banner.dart';
import 'package:rizqmart/features/presentation/pages/main/chat/widgets/chat_date_divider.dart';
import 'package:rizqmart/features/presentation/pages/main/chat/widgets/chat_input_section.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';

/// Order support chat between the customer and the RizqMart team.
class ChatPage extends StatefulWidget {
  final String orderId;
  final String orderDisplayId;
  final String deliveryPartnerName;
  final String? productId;
  final String? productName;
  final String? productImage;
  final String? sellerId;
  final String orderStatus;

  /// Signed-in user lookup; defaults to Firebase Auth.
  final String? Function()? currentUserId;

  const ChatPage({
    super.key,
    required this.orderId,
    required this.orderDisplayId,
    required this.deliveryPartnerName,
    this.productId,
    this.productName,
    this.productImage,
    this.sellerId,
    this.orderStatus = 'active',
    this.currentUserId,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  late final ChatSendCubit _chatSendCubit;
  late final ChatPageInitCubit _chatPageInitCubit;

  @override
  void initState() {
    super.initState();
    final chatBloc = context.read<ChatBloc>();
    _chatSendCubit = ChatSendCubit(chatBloc: chatBloc);
    _chatPageInitCubit = ChatPageInitCubit(
        chatBloc: chatBloc, currentUserId: widget.currentUserId);
    _openChat();
  }

  void _openChat() {
    _chatPageInitCubit.initChat(
      orderId: widget.orderId,
      sellerId: widget.sellerId,
      productId: widget.productId,
      productName: widget.productName,
      productImage: widget.productImage,
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _chatSendCubit.close();
    _chatPageInitCubit.close();
    super.dispose();
  }

  /// The list is reversed, so offset 0 is the newest message.
  void _scrollToLatest() {
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      _scrollController.animateTo(0,
          duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  void _sendMessage(String currentUserId) {
    final sent = _chatSendCubit.sendMessage(
      text: _messageController.text,
      chatId: widget.orderId,
      senderId: currentUserId,
      senderRole: 'user',
    );
    if (sent) _messageController.clear();
  }

  void _onChatState(BuildContext context, ChatState state) {
    if (state is! ChatMessagesLoadedState) return;
    if (state.sendError != null) {
      if (_messageController.text.trim().isEmpty) {
        _messageController.text = state.failedText ?? '';
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(state.sendError!),
        backgroundColor: context.cs.error,
      ));
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToLatest());
  }

  @override
  Widget build(BuildContext context) {
    final closed = OrderProgress.of(widget.orderStatus).chatClosed;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.deliveryPartnerName),
            Text('Order #${widget.orderDisplayId}',
                style: context.ts.bodySmall
                    ?.copyWith(color: context.cs.onSurfaceVariant)),
          ],
        ),
      ),
      body: BlocBuilder<ChatPageInitCubit, ChatPageInitState>(
        bloc: _chatPageInitCubit,
        builder: (context, initState) {
          if (initState.isError) {
            return const AppStateView(
              icon: Icons.lock_outline,
              title: 'Sign in to chat',
              message: 'Support chat is available after you sign in.',
            );
          }
          return BlocConsumer<ChatBloc, ChatState>(
            listener: _onChatState,
            builder: (context, state) {
              if (state is ChatErrorState) {
                return AppStateView(
                  icon: Icons.cloud_off_outlined,
                  title: 'Chat could not load',
                  message: state.message,
                  actionLabel: 'Retry',
                  onAction: _openChat,
                  isError: true,
                );
              }
              if (state is! ChatMessagesLoadedState) {
                return const Center(child: CircularProgressIndicator());
              }
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                      maxWidth: AppSpacing.contentMaxWidth),
                  child: Column(
                    children: [
                      Expanded(
                        child: _MessageList(
                          state: state,
                          currentUserId: initState.currentUserId,
                          controller: _scrollController,
                          emptyText: closed
                              ? 'No messages for this order.'
                              : 'Ask us anything about this order.',
                        ),
                      ),
                      if (closed)
                        const ChatCancelledBanner()
                      else
                        ChatInputSection(
                          messageController: _messageController,
                          onSend: () => _sendMessage(initState.currentUserId),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  final ChatMessagesLoadedState state;
  final String currentUserId;
  final ScrollController controller;
  final String emptyText;

  const _MessageList(
      {required this.state,
      required this.currentUserId,
      required this.controller,
      required this.emptyText});

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final messages = state.messages;
    if (messages.isEmpty) {
      return Center(
        child: Padding(
          padding: context.pagePadding,
          child: Text(emptyText,
              textAlign: TextAlign.center,
              style: context.ts.bodyMedium
                  ?.copyWith(color: context.cs.onSurfaceVariant)),
        ),
      );
    }
    // Messages arrive newest first; the reversed list shows newest at the
    // bottom, and a date divider sits above the first message of each day.
    return ListView.builder(
      controller: controller,
      reverse: true,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        final older = index + 1 < messages.length ? messages[index + 1] : null;
        final local = message.timestamp.toLocal();
        return Column(
          children: [
            if (older == null || !_sameDay(local, older.timestamp.toLocal()))
              ChatDateDivider(timestamp: local),
            ChatBubble(
                message: message, isMe: message.senderId == currentUserId),
          ],
        );
      },
    );
  }
}
