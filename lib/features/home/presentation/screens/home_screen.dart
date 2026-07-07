import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../homie_face/presentation/widgets/homie_face_widget.dart';
import '../../../status/presentation/bloc/status_bloc.dart';
import '../../../status/presentation/bloc/status_event.dart';
import '../../../status/presentation/bloc/status_state.dart';
import '../../../modes/presentation/cubit/modes_cubit.dart';
import '../../../modes/presentation/cubit/modes_state.dart';
import '../../../../core/constants/app_constants.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<StatusBloc>()..add(const StartStatusPolling())),
        BlocProvider(create: (_) => sl<ModesCubit>()),
      ],
      child: const _HomeBody(),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: BlocBuilder<StatusBloc, StatusState>(
          builder: (context, state) {
            final status = state is StatusLoaded ? state.status : null;
            final mood = status?.moodName.toLowerCase() ?? 'normal';
            return CustomScrollView(
              slivers: [
                // ── App Bar ──────────────────────────────────────────────
                SliverAppBar(
                  backgroundColor: AppTheme.background,
                  floating: true,
                  title: Row(
                    children: [
                      const Text(
                        'Homie',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Text(
                        ' AI',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 22,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    _ConnectionDot(state: state),
                    const SizedBox(width: 16),
                  ],
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // ── Face ─────────────────────────────────────────────
                      Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: HomieFaceWidget(
                            key: ValueKey(mood),
                            mood: mood,
                            size: 160,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── Status Card ───────────────────────────────────────
                      _StatusCard(state: state),
                      const SizedBox(height: 16),

                      // ── Quick Modes ────────────────────────────────────────
                      _QuickModesCard(),
                      const SizedBox(height: 16),

                      // ── Quick Moods ────────────────────────────────────────
                      _QuickMoodsCard(),
                      const SizedBox(height: 80),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ConnectionDot extends StatelessWidget {
  final StatusState state;
  const _ConnectionDot({required this.state});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    if (state is StatusLoaded) {
      color = AppTheme.success;
      label = 'Online';
    } else if (state is StatusError) {
      color = AppTheme.destructive;
      label = 'Offline';
    } else {
      color = AppTheme.warning;
      label = '...';
    }
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  final StatusState state;
  const _StatusCard({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state is StatusLoading) {
      return const SectionCard(
        child: Center(child: CircularProgressIndicator(color: AppTheme.textPrimary, strokeWidth: 2)),
      );
    }
    if (state is StatusError) {
      return SectionCard(
        child: Row(
          children: [
            const Icon(Icons.wifi_off, color: AppTheme.destructive, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Cannot reach device. Check Wi-Fi & IP in Settings.',
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }
    if (state is StatusLoaded) {
      final s = (state as StatusLoaded).status;
      return SectionCard(
        title: 'DEVICE STATUS',
        child: Column(
          children: [
            _StatusRow(icon: Icons.memory, label: 'Mode', value: s.modeName),
            _StatusRow(icon: Icons.face, label: 'Mood', value: s.moodName),
            _StatusRow(icon: Icons.thermostat, label: 'Temperature', value: '${s.temperature.toStringAsFixed(1)}°C'),
            _StatusRow(icon: Icons.psychology, label: 'Memories', value: '${s.memCount}'),
            if (s.wifiSSID.isNotEmpty)
              _StatusRow(icon: Icons.wifi, label: 'Wi-Fi', value: s.wifiSSID),
            if (s.city.isNotEmpty)
              _StatusRow(icon: Icons.location_city, label: 'City', value: s.city),
          ],
        ),
      );
    }
    return const SectionCard(child: SizedBox());
  }
}

class _StatusRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatusRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.textSecondary, size: 16),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          const Spacer(),
          Text(value, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _QuickModesCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ModesCubit, ModesState>(
      builder: (context, state) {
        return SectionCard(
          title: 'QUICK MODES',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppConstants.modes.asMap().entries.map((e) {
              final isActive = state.activeMode == e.key;
              return TapScale(
                onTap: () => context.read<ModesCubit>().setMode(e.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isActive ? AppTheme.textPrimary : AppTheme.surfaceVariant,
                    borderRadius: AppTheme.chipRadius,
                    border: Border.all(color: isActive ? AppTheme.textPrimary : AppTheme.border),
                  ),
                  child: Text(
                    e.value,
                    style: TextStyle(
                      color: isActive ? AppTheme.background : AppTheme.textSecondary,
                      fontSize: 12,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

class _QuickMoodsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ModesCubit, ModesState>(
      builder: (context, state) {
        return SectionCard(
          title: 'MOODS',
          child: GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.8,
            children: AppConstants.moods.asMap().entries.map((e) {
              final isActive = state.activeMood == e.key;
              return TapScale(
                onTap: () => context.read<ModesCubit>().setMood(e.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isActive ? AppTheme.textPrimary : AppTheme.surfaceVariant,
                    borderRadius: AppTheme.buttonRadius,
                    border: Border.all(color: isActive ? AppTheme.textPrimary : AppTheme.border),
                  ),
                  child: Center(
                    child: Text(
                      e.value,
                      style: TextStyle(
                        color: isActive ? AppTheme.background : AppTheme.textSecondary,
                        fontSize: 12,
                        fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
