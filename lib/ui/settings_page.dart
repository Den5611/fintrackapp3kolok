import 'package:fin_tracker/ccomponents/my_gradient.dart';
import 'package:fin_tracker/services/privacy_service.dart';
import 'package:fin_tracker/services/theme_service.dart';
import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _darkTheme = false;
  bool _screenProtection = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final darkTheme = await SettingsService.loadDarkTheme();
    final protection = await PrivacyService.loadScreenshotProtection();
    if (!mounted) return;
    setState(() {
      _darkTheme = darkTheme;
      _screenProtection = protection;
      _isLoading = false;
    });
  }

  Future<void> _toggleTheme(bool value) async {
    await SettingsService.saveDarkTheme(value);
    if (mounted) {
      setState(() => _darkTheme = value);
    }
  }

  Future<void> _toggleProtection(bool value) async {
    await PrivacyService.saveScreenshotProtection(value);
    await PrivacyService.setScreenshotProtection(value);
    if (mounted) {
      setState(() => _screenProtection = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: myGradient),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: myGradient,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preferences',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Tune the app the way you want before sharing your device or switching modes.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SettingsTile(
                  icon: Icons.dark_mode_outlined,
                  title: 'Dark theme',
                  subtitle: 'Switch the interface to a darker appearance',
                  value: _darkTheme,
                  onChanged: _toggleTheme,
                ),
                const SizedBox(height: 12),
                _SettingsTile(
                  icon: Icons.shield_outlined,
                  title: 'Screenshot protection',
                  subtitle: 'Hide sensitive information from screenshots',
                  value: _screenProtection,
                  onChanged: _toggleProtection,
                ),
              ],
            ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: appSurfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE9DCCA)),
      ),
      child: SwitchListTile(
        secondary: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: appAccentSoftColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: appAccentColor),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(subtitle),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
