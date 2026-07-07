import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../settings/presentation/cubit/settings_state.dart';
import '../../../weather/presentation/bloc/weather_bloc.dart';
import '../../../weather/presentation/bloc/weather_event.dart';
import '../../../weather/presentation/bloc/weather_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<SettingsCubit>()),
        BlocProvider(create: (_) => sl<WeatherBloc>()..add(const LoadWeather())),
      ],
      child: const _SettingsBody(),
    );
  }
}

class _SettingsBody extends StatelessWidget {
  const _SettingsBody();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsCubit, SettingsState>(
      listener: (context, state) {
        if (state is SettingsSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
        if (state is SettingsError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppTheme.destructive),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(title: const Text('Settings')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            _DeviceIpSection(),
            SizedBox(height: 16),
            _TimeSyncSection(),
            SizedBox(height: 16),
            _CitySection(),
            SizedBox(height: 16),
            _WifiSection(),
            SizedBox(height: 16),
            _MessageSection(),
            SizedBox(height: 16),
            _AlertSection(),
            SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

// ── Device IP ─────────────────────────────────────────────────────────────────
class _DeviceIpSection extends StatefulWidget {
  const _DeviceIpSection();
  @override
  State<_DeviceIpSection> createState() => _DeviceIpSectionState();
}

class _DeviceIpSectionState extends State<_DeviceIpSection> {
  final _ipController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSavedIp();
  }

  Future<void> _loadSavedIp() async {
    final prefs = await SharedPreferences.getInstance();
    final ip = prefs.getString(AppConstants.keyDeviceIp) ?? AppConstants.defaultDeviceIp;
    if (mounted) {
      _ipController.text = ip;
    }
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'DEVICE CONNECTION',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Device IP Address', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          const SizedBox(height: 8),
          TextField(
            controller: _ipController,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              hintText: '192.168.4.1',
              prefixIcon: Icon(Icons.router, color: AppTheme.textTertiary, size: 18),
            ),
            style: const TextStyle(color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: BlocBuilder<SettingsCubit, SettingsState>(
              builder: (context, state) {
                return ElevatedButton(
                  onPressed: state is SettingsLoading
                      ? null
                      : () => context.read<SettingsCubit>().updateDeviceIp(_ipController.text.trim()),
                  child: Text(state is SettingsLoading ? 'Saving...' : 'Save & Connect'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Time Sync ─────────────────────────────────────────────────────────────────
class _TimeSyncSection extends StatelessWidget {
  const _TimeSyncSection();

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'TIME',
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Sync device time', style: TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
                const SizedBox(height: 4),
                Text(
                  'Sends current phone time to Homie',
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          TapScale(
            onTap: () => context.read<SettingsCubit>().syncTime(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.textPrimary,
                borderRadius: AppTheme.buttonRadius,
              ),
              child: const Text(
                'Sync',
                style: TextStyle(color: AppTheme.background, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── City ──────────────────────────────────────────────────────────────────────
class _CitySection extends StatefulWidget {
  const _CitySection();
  @override
  State<_CitySection> createState() => _CitySectionState();
}

class _CitySectionState extends State<_CitySection> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'WEATHER CITY',
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'e.g. London',
                prefixIcon: Icon(Icons.location_city, color: AppTheme.textTertiary, size: 18),
              ),
              style: const TextStyle(color: AppTheme.textPrimary),
            ),
          ),
          const SizedBox(width: 10),
          TapScale(
            onTap: () {
              if (_controller.text.trim().isNotEmpty) {
                context.read<SettingsCubit>().updateCity(_controller.text.trim());
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: AppTheme.textPrimary,
                borderRadius: AppTheme.buttonRadius,
              ),
              child: const Text(
                'Set',
                style: TextStyle(color: AppTheme.background, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Wi-Fi ─────────────────────────────────────────────────────────────────────
class _WifiSection extends StatefulWidget {
  const _WifiSection();
  @override
  State<_WifiSection> createState() => _WifiSectionState();
}

class _WifiSectionState extends State<_WifiSection> {
  final _ssidController = TextEditingController();
  final _passController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _ssidController.dispose();
    _passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'WI-FI CONFIGURATION',
      child: Column(
        children: [
          TextField(
            controller: _ssidController,
            decoration: const InputDecoration(
              hintText: 'Network SSID',
              prefixIcon: Icon(Icons.wifi, color: AppTheme.textTertiary, size: 18),
            ),
            style: const TextStyle(color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _passController,
            obscureText: _obscure,
            decoration: InputDecoration(
              hintText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.textTertiary, size: 18),
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: AppTheme.textTertiary, size: 18),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            style: const TextStyle(color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: BlocBuilder<SettingsCubit, SettingsState>(
              builder: (context, state) {
                return ElevatedButton.icon(
                  onPressed: state is SettingsLoading
                      ? null
                      : () => context.read<SettingsCubit>().saveWifi(
                            _ssidController.text.trim(),
                            _passController.text,
                          ),
                  icon: const Icon(Icons.save_alt, size: 18),
                  label: Text(state is SettingsLoading ? 'Saving...' : 'Save Wi-Fi'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Send Message ──────────────────────────────────────────────────────────────
class _MessageSection extends StatefulWidget {
  const _MessageSection();
  @override
  State<_MessageSection> createState() => _MessageSectionState();
}

class _MessageSectionState extends State<_MessageSection> {
  final _senderController = TextEditingController();
  final _msgController = TextEditingController();

  @override
  void dispose() {
    _senderController.dispose();
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'SEND MESSAGE',
      child: Column(
        children: [
          TextField(
            controller: _senderController,
            decoration: const InputDecoration(
              hintText: 'Sender name',
              prefixIcon: Icon(Icons.person_outline, color: AppTheme.textTertiary, size: 18),
            ),
            style: const TextStyle(color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _msgController,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'Your message...'),
            style: const TextStyle(color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => context.read<SettingsCubit>().sendMessage(
                    _senderController.text.trim(),
                    _msgController.text.trim(),
                  ),
              child: const Text('Send Message'),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Alert ─────────────────────────────────────────────────────────────────────
class _AlertSection extends StatefulWidget {
  const _AlertSection();
  @override
  State<_AlertSection> createState() => _AlertSectionState();
}

class _AlertSectionState extends State<_AlertSection> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'SEND ALERT',
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'Alert text...',
                prefixIcon: Icon(Icons.notifications_outlined, color: AppTheme.textTertiary, size: 18),
              ),
              style: const TextStyle(color: AppTheme.textPrimary),
            ),
          ),
          const SizedBox(width: 10),
          TapScale(
            onTap: () {
              if (_controller.text.trim().isNotEmpty) {
                context.read<SettingsCubit>().sendAlert(_controller.text.trim());
                _controller.clear();
              }
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.textPrimary,
                borderRadius: AppTheme.buttonRadius,
              ),
              child: const Icon(Icons.send, color: AppTheme.background, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
