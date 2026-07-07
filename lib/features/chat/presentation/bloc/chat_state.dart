import 'package:equatable/equatable.dart';
import '../../domain/entities/chat_message.dart';

abstract class ChatState extends Equatable {
  final List<ChatMessage> messages;
  const ChatState({this.messages = const []});
  @override
  List<Object?> get props => [messages];
}

class ChatInitial extends ChatState {
  const ChatInitial() : super(messages: const []);
}

class ChatSending extends ChatState {
  const ChatSending({required super.messages});
}

class ChatThinking extends ChatState {
  const ChatThinking({required super.messages});
}

class ChatLoaded extends ChatState {
  const ChatLoaded({required super.messages});
}

class ChatError extends ChatState {
  final String error;
  const ChatError({required super.messages, required this.error});
  @override
  List<Object?> get props => [messages, error];
}
