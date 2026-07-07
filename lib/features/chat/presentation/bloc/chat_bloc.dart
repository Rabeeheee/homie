import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../domain/entities/chat_message.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRemoteDataSource dataSource;

  ChatBloc({required this.dataSource}) : super(const ChatInitial()) {
    on<SendMessage>(_onSendMessage);
    on<ClearChat>(_onClearChat);
  }

  Future<void> _onSendMessage(SendMessage event, Emitter<ChatState> emit) async {
    final userMsg = ChatMessage(
      text: event.text,
      isUser: true,
      timestamp: DateTime.now(),
    );

    final currentMessages = List<ChatMessage>.from(state.messages)..add(userMsg);

    emit(ChatSending(messages: currentMessages));

    try {
      // 1. Trigger AI processing
      await dataSource.sendMessage(event.text);

      emit(ChatThinking(messages: currentMessages));

      // 2. Poll /aistatus until thinking is false
      String response = '';
      String animType = 'normal';
      String provider = '';
      bool resolved = false;

      for (int i = 0; i < 60; i++) {
        await Future.delayed(AppConstants.aiPollInterval);
        final aiStatus = await dataSource.getAiStatus();
        if (!aiStatus.thinking) {
          response = aiStatus.response;
          animType = aiStatus.animType;
          provider = aiStatus.provider;
          resolved = true;
          break;
        }
      }

      if (!resolved) {
        throw Exception('AI response timed out');
      }

      final aiMsg = ChatMessage(
        text: response,
        isUser: false,
        animType: animType,
        provider: provider,
        timestamp: DateTime.now(),
      );

      emit(ChatLoaded(messages: List<ChatMessage>.from(currentMessages)..add(aiMsg)));
    } catch (e) {
      emit(ChatError(messages: currentMessages, error: e.toString()));
    }
  }

  void _onClearChat(ClearChat event, Emitter<ChatState> emit) {
    emit(const ChatInitial());
  }
}
