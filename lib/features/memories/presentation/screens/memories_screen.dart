import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../bloc/memory_bloc.dart';
import '../bloc/memory_event.dart';
import '../bloc/memory_state.dart';

class MemoriesScreen extends StatelessWidget {
  const MemoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MemoryBloc>()..add(const LoadMemories()),
      child: const _MemoriesBody(),
    );
  }
}

class _MemoriesBody extends StatelessWidget {
  const _MemoriesBody();

  @override
  Widget build(BuildContext context) {
    return BlocListener<MemoryBloc, MemoryState>(
      listener: (context, state) {
        if (state is MemoryError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppTheme.destructive),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: const Text('Memories'),
          actions: [
            BlocBuilder<MemoryBloc, MemoryState>(
              builder: (ctx, state) {
                if (state is! MemoryLoaded || state.memories.isEmpty) return const SizedBox();
                return IconButton(
                  icon: const Icon(Icons.delete_sweep_outlined),
                  tooltip: 'Clear all',
                  onPressed: () => _confirmClearAll(ctx),
                );
              },
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh',
              onPressed: () => context.read<MemoryBloc>().add(const LoadMemories()),
            ),
          ],
        ),
        body: BlocBuilder<MemoryBloc, MemoryState>(
          builder: (context, state) {
            if (state is MemoryLoading) {
              return const Center(child: CircularProgressIndicator(color: AppTheme.textPrimary, strokeWidth: 2));
            }
            if (state is MemoryLoaded && state.memories.isEmpty) {
              return const EmptyState(
                emoji: '🧠',
                title: 'No memories yet',
                subtitle: 'Homie will remember important\nthings from your conversations.',
              );
            }
            if (state is MemoryLoaded) {
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.memories.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final memory = state.memories[i];
                  return _MemoryTile(
                    keyText: memory.key,
                    valueText: memory.value,
                    index: i + 1,
                    onDelete: () => context.read<MemoryBloc>().add(DeleteMemory(memory.index)),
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

  void _confirmClearAll(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: const RoundedRectangleBorder(borderRadius: AppTheme.cardRadius),
        title: const Text('Clear All Memories?', style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text(
          'This will permanently delete all stored memories.',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<MemoryBloc>().add(const ClearAllMemories());
            },
            child: const Text('Clear All', style: TextStyle(color: AppTheme.destructive)),
          ),
        ],
      ),
    );
  }
}

class _MemoryTile extends StatelessWidget {
  final String keyText;
  final String valueText;
  final int index;
  final VoidCallback onDelete;

  const _MemoryTile({
    required this.keyText,
    required this.valueText,
    required this.index,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: AppTheme.cardRadius,
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: AppTheme.surfaceVariant,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppTheme.border),
            ),
            child: Center(
              child: Text(
                '$index',
                style: const TextStyle(color: AppTheme.textTertiary, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (keyText.isNotEmpty)
                  Text(
                    keyText.toUpperCase(),
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                if (keyText.isNotEmpty) const SizedBox(height: 4),
                Text(
                  valueText.isNotEmpty ? valueText : '(No details)',
                  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14, height: 1.5),
                ),
              ],
            ),
          ),
          TapScale(
            onTap: onDelete,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.close, size: 18, color: AppTheme.textTertiary),
            ),
          ),
        ],
      ),
    );
  }
}
