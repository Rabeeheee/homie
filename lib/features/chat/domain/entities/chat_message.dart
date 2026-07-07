import 'package:equatable/equatable.dart';

/// Represents a single message in the chat thread.
class ChatMessage extends Equatable {
  final String text;
  final bool isUser;
  final String animType;
  final String provider;
  final DateTime timestamp;

  const ChatMessage({
    required this.text,
    required this.isUser,
    this.animType = 'normal',
    this.provider = '',
    required this.timestamp,
  });

  @override
  List<Object?> get props => [text, isUser, animType, provider, timestamp];
}
