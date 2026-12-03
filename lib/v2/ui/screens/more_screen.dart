import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/prefs.dart';
import '../../core/scope.dart';
import '../../core/theme.dart';
import '../../notify/notifier.dart';
import 'onboarding_screen.dart';

const appVersion = '2.3.0';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(padding: const EdgeInsets.only(bottom: 28), children: [
        _Row(
          icon: Icons.notifications_active_rounded,
          color: AppPalette.accent,
          title: 'Notifications',
          subtitle: 'Goals, kick-off, results and red cards',
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _Notifications())),
        ),
        _Row(
          icon: Icons.palette_rounded,
          color: const Color(0xFF9B6BFF),
          title: 'Appearance',
          subtitle: s.themeMode == ThemeMode.light ? 'Light' : (s.themeMode == ThemeMode.system ? 'Match the phone' : 'Dark'),
          onTap: () => _pickTheme(context, s),
        ),
        _Row(
          icon: Icons.translate_rounded,
          color: const Color(0xFF3D8BFF),
          title: 'Data language',
          subtitle: s.dataLang == 'ar' ? 'العربية (team and league names)' : 'English (team and league names)',
          onTap: () => _pickLanguage(context, s),
        ),
        _Row(
          icon: Icons.star_rounded,
          color: const Color(0xFFFFB020),
          title: 'Following',
          subtitle: '${s.teams.length} teams · ${s.leagues.length} leagues',
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OnboardingScreen(fromSettings: true))),
        ),
        const SizedBox(height: 8),
        _Row(
          icon: Icons.favorite_rounded,
          color: const Color(0xFFFF5A8A),
          title: 'Support the developer',
          subtitle: 'paypal.me/Midroid5G',
          onTap: () => launchUrl(Uri.parse('https://paypal.me/Midroid5G'), mode: LaunchMode.externalApplication),
        ),
        _Row(
          icon: Icons.alternate_email_rounded,
          color: const Color(0xFF4FC3F7),
          title: 'Developer on X',
          subtitle: 'x.com/midroid5G',
          onTap: () => launchUrl(Uri.parse('https://x.com/midroid5G'), mode: LaunchMode.externalApplication),
        ),
        _Row(
          icon: Icons.info_outline_rounded,
          color: const Color(0xFF8E8E93),
          title: 'About',
          subtitle: 'Mi5G Score $appVersion · no ads, no tracking',
          onTap: () => showAboutDialog(
            context: context,
            applicationName: 'Mi5G Score',
            applicationVersion: appVersion,
            applicationLegalese: 'Mi5G Score by @Midroid5G, based on the open-source Live Score app by Rady Haggag (MIT License).\n\n'
                'Match data from the public 365scores web API. Not affiliated with 365scores or FotMob.',
          ),
        ),
        _Row(
          icon: Icons.description_outlined,
          color: const Color(0xFF6E7B8B),
          title: 'Open-source licenses',
          subtitle: 'Libraries used in this app',
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'Mi5G Score',
            applicationVersion: appVersion,
            applicationLegalese: 'Based on Live Score © 2026 Rady Haggag. MIT License.',
          ),
        ),
      ]),
    );
  }

  void _pickTheme(BuildContext context, FavoritesStore s) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: RadioGroup<ThemeMode>(
          groupValue: s.themeMode,
          onChanged: (v) {
            s.setTheme(v!);
            Navigator.pop(c);
          },
          child: const Column(mainAxisSize: MainAxisSize.min, children: [
            RadioListTile(value: ThemeMode.dark, title: Text('Dark theme')),
            RadioListTile(value: ThemeMode.light, title: Text('Light theme')),
            RadioListTile(value: ThemeMode.system, title: Text('Match the phone')),
          ]),
        ),
      ),
    );
  }

  void _pickLanguage(BuildContext context, FavoritesStore s) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: RadioGroup<String>(
          groupValue: s.dataLang,
          onChanged: (v) {
            s.setDataLang(v!);
            Navigator.pop(c);
          },
          child: const Column(mainAxisSize: MainAxisSize.min, children: [
            RadioListTile(value: 'en', title: Text('English'), subtitle: Text('Premier League, Arsenal')),
            RadioListTile(value: 'ar', title: Text('العربية'), subtitle: Text('الدوري الإنجليزي، أرسنال')),
          ]),
        ),
      ),
    );
  }
}

/// One settings entry: coloured icon tile, title and a one-line explanation.
class _Row extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _Row({required this.icon, required this.color, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: color.withValues(alpha: .18), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 23, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: fg)),
              const SizedBox(height: 2),
              Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: Surfaces.of(context).secondary, height: 1.25)),
            ]),
          ),
          Icon(Icons.chevron_right_rounded, size: 20, color: Surfaces.of(context).outline),
        ]),
      ),
    );
  }
}

/// Notification switches, moved here from the old flat settings list.
class _Notifications extends StatelessWidget {
  const _Notifications();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    const kinds = {'goal': 'Goals', 'kickoff': 'Kick-off', 'halftime': 'Half-time', 'fulltime': 'Full-time', 'red': 'Red cards'};
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(children: [
        for (final k in kinds.entries)
          SwitchListTile(title: Text(k.value), value: s.notifTypes.contains(k.key), onChanged: (v) => s.setNotifType(k.key, v)),
        ListTile(
          leading: const Icon(Icons.notifications_active_outlined),
          title: const Text('Allow notifications'),
          subtitle: const Text('Required on Android 13+'),
          onTap: () async {
            final ok = await Notifier.requestPermission();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Notifications enabled' : 'Permission not granted')));
            }
          },
        ),
        const ListTile(
          leading: Icon(Icons.battery_alert_outlined),
          title: Text('About alerts'),
          subtitle: Text('Alerts come from on-device checks (about every 15 min in the background, every minute while the app is open during a live match). '
              'Android may delay background checks (Doze/battery saver), so alerts are not instant. '
              'For best results, exclude Mi5G Score from battery optimisation.'),
        ),
      ]),
    );
  }
}
