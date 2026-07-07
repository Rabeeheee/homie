import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/reminder_remote_datasource.dart';
import 'reminder_event.dart';
import 'reminder_state.dart';

class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  final ReminderRemoteDataSource dataSource;

  ReminderBloc({required this.dataSource}) : super(const ReminderInitial()) {
    on<LoadReminders>(_onLoad);
    on<DeleteReminder>(_onDelete);
  }

  Future<void> _onLoad(LoadReminders event, Emitter<ReminderState> emit) async {
    emit(const ReminderLoading());
    try {
      final reminders = await dataSource.getReminders();
      emit(ReminderLoaded(reminders));
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  Future<void> _onDelete(DeleteReminder event, Emitter<ReminderState> emit) async {
    try {
      await dataSource.deleteReminder(event.index);
      add(const LoadReminders());
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }
}
