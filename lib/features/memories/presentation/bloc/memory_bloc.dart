import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/memory_remote_datasource.dart';
import 'memory_event.dart';
import 'memory_state.dart';

class MemoryBloc extends Bloc<MemoryEvent, MemoryState> {
  final MemoryRemoteDataSource dataSource;

  MemoryBloc({required this.dataSource}) : super(const MemoryInitial()) {
    on<LoadMemories>(_onLoad);
    on<DeleteMemory>(_onDelete);
    on<ClearAllMemories>(_onClearAll);
  }

  Future<void> _onLoad(LoadMemories event, Emitter<MemoryState> emit) async {
    emit(const MemoryLoading());
    try {
      final memories = await dataSource.getMemories();
      emit(MemoryLoaded(memories));
    } catch (e) {
      emit(MemoryError(e.toString()));
    }
  }

  Future<void> _onDelete(DeleteMemory event, Emitter<MemoryState> emit) async {
    try {
      await dataSource.deleteMemory(event.index);
      add(const LoadMemories());
    } catch (e) {
      emit(MemoryError(e.toString()));
    }
  }

  Future<void> _onClearAll(ClearAllMemories event, Emitter<MemoryState> emit) async {
    try {
      await dataSource.clearAllMemories();
      emit(const MemoryLoaded([]));
    } catch (e) {
      emit(MemoryError(e.toString()));
    }
  }
}
