import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/data/data_source/services/notification_service.dart';
import 'package:rizqmart/features/domain/usecase/main/chat/get_messages_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/chat/initiate_chat_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/chat/send_message_usecase.dart';
import 'package:rizqmart/features/presentation/bloc/main/chat/chat_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/chat/chat_state.dart';

/// Business logic for managing chat room creation and real-time messaging between users and admin.
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final CreateChatRoomUseCase createChatRoomUseCase;
  final GetMessagesUseCase getMessagesUseCase;
  final SendMessageUseCase sendMessageUseCase;
  final Future<String?> Function() _deviceToken;

  /// The app shares one ChatBloc, so only the most recently opened chat may
  /// keep emitting messages.
  String? _activeChatId;
  int _sendFailures = 0;

  ChatBloc({
    required this.createChatRoomUseCase,
    required this.getMessagesUseCase,
    required this.sendMessageUseCase,
    Future<String?> Function()? deviceToken,
  })  : _deviceToken = deviceToken ?? NotificationService().getDeviceToken,
        super(ChatInitialState()) {
    on<CreateChatRoomEvent>(_onCreateChatRoom);
    on<LoadMessagesEvent>(_onLoadMessages);
    on<SendMessageEvent>(_onSendMessage);
  }

  Future<void> _onCreateChatRoom(
    CreateChatRoomEvent event,
    Emitter<ChatState> emit,
  ) async {
    _activeChatId = null;
    emit(ChatLoadingState());
    final token = await _deviceToken();

    final result = await createChatRoomUseCase(
      orderId: event.orderId,
      userId: event.userId,
      adminId: event.adminId,
      productId: event.productId,
      productName: event.productName,
      productImage: event.productImage,
      userFcmToken: token,
    );

    result.fold(
      (failure) => emit(ChatErrorState(failure.message)),
      (chatId) {
        emit(ChatInitiatedState(chatId));
        add(LoadMessagesEvent(chatId));
      },
    );
  }

  Future<void> _onLoadMessages(
    LoadMessagesEvent event,
    Emitter<ChatState> emit,
  ) async {
    _activeChatId = event.chatId;
    await emit.forEach(
      getMessagesUseCase(event.chatId)
          .takeWhile((_) => _activeChatId == event.chatId),
      onData: (result) {
        return result.fold(
          (failure) => ChatErrorState(failure.message),
          (messages) => ChatMessagesLoadedState(messages),
        );
      },
      onError: (error, stackTrace) => ChatErrorState(error.toString()),
    );
  }

  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<ChatState> emit,
  ) async {
    final result = await sendMessageUseCase(
      chatId: event.chatId,
      senderId: event.senderId,
      text: event.text,
      senderRole: event.senderRole,
    );

    result.fold(
      (failure) {
        final current = state;
        // Keep the conversation on screen; the page restores the text.
        emit(ChatMessagesLoadedState(
          current is ChatMessagesLoadedState ? current.messages : const [],
          sendError: 'Message not sent. Check your connection and try again.',
          failedText: event.text,
          failureCount: ++_sendFailures,
        ));
      },
      (_) {
        // The message stream delivers the sent message.
      },
    );
  }
}
