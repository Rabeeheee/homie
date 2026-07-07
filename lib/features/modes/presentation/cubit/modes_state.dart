import 'package:equatable/equatable.dart';

abstract class ModesState extends Equatable {
  final int? activeMode;
  final int? activeMood;
  const ModesState({this.activeMode, this.activeMood});
  @override
  List<Object?> get props => [activeMode, activeMood];
}

class ModesInitial extends ModesState {
  const ModesInitial() : super(activeMode: null, activeMood: null);
}

class ModesActionSuccess extends ModesState {
  const ModesActionSuccess({super.activeMode, super.activeMood});
}

class ModesActionLoading extends ModesState {
  const ModesActionLoading({super.activeMode, super.activeMood});
}

class ModesActionError extends ModesState {
  final String message;
  const ModesActionError({required this.message, super.activeMode, super.activeMood});
  @override
  List<Object?> get props => [message, activeMode, activeMood];
}
