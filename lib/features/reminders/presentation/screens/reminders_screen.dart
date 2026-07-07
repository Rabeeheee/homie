import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../bloc/reminder_bloc.dart';
import '../bloc/reminder_event.dart';
import '../bloc/reminder_state.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ReminderBloc>()..add(const LoadReminders()),
      child: const _RemindersBody(),
    );
  }
}

class _RemindersBody extends StatelessWidget {
  const _RemindersBody();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReminderBloc, ReminderState>(
      listener: (context, state) {
        if (state is ReminderError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppTheme.destructive),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: const Text('Reminders'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => context.read<ReminderBloc>().add(const LoadReminders()),
            ),
          ],
        ),
        body: BlocBuilder<ReminderBloc, ReminderState>(
          builder: (context, state) {
            if (state is ReminderLoading) {
              return const Center(child: CircularProgressIndicator(color: AppTheme.textPrimary, strokeWidth: 2));
            }
            if (state is ReminderLoaded && state.reminders.isEmpty) {
              return const EmptyState(
                emoji: '⏰',
                title: 'No reminders',
                subtitle: 'Ask Homie to set a reminder\nand it will appear here.',
              );
            }
            if (state is ReminderLoaded) {
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.reminders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final r = state.reminders[i];
                  return _ReminderTile(
                    note: r.note,
                    time: r.timeFormatted,
                    date: r.dateFormatted,
                    onDelete: () => context.read<ReminderBloc>().add(DeleteReminder(r.index)),
                  );
                },
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  final String note;
  final String time;
  final String date;
  final VoidCallback onDelete;

  const _ReminderTile({
    required this.note,
    required this.time,
    required this.date,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: AppTheme.cardRadius,
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.alarm, color: AppTheme.textSecondary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(note, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14, height: 1.4)),
                if (time.isNotEmpty || date.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        if (time.isNotEmpty)
                          _Chip(label: '⏰ $time'),
                        if (time.isNotEmpty && date.isNotEmpty)
                          const SizedBox(width: 6),
                        if (date.isNotEmpty)
                          _Chip(label: '📅 $date'),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          TapScale(
            onTap: onDelete,
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.close, size: 18, color: AppTheme.textTertiary),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.border),
      ),
      child: Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
    );
  }
}
