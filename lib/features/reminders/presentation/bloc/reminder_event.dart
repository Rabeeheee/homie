import 'package:equatable/equatable.dart';

abstract class ReminderEvent extends Equatable {
  const ReminderEvent();
  @override
  List<Object?> get props => [];
}

class LoadReminders extends ReminderEvent {
  const LoadReminders();
}

class DeleteReminder extends ReminderEvent {
  final int index;
  const DeleteReminder(this.index);
  @override
  List<Object?> get props => [index];
}
