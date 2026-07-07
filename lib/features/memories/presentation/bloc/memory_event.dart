import 'package:equatable/equatable.dart';

abstract class MemoryEvent extends Equatable {
  const MemoryEvent();
  @override
  List<Object?> get props => [];
}

class LoadMemories extends MemoryEvent {
  const LoadMemories();
}

class DeleteMemory extends MemoryEvent {
  final int index;
  const DeleteMemory(this.index);
  @override
  List<Object?> get props => [index];
}

class ClearAllMemories extends MemoryEvent {
  const ClearAllMemories();
}
