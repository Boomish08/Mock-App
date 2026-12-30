import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../calculator/calculator_screen.dart';
import '../guide/guide_screen.dart';
import '../history/history_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'More tools',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                _ToolTile(
                  icon: Icons.calculate_outlined,
                  title: 'Calculator',
                  subtitle: 'Estimate rainwater potential',
                  onTap: () => _open(context, const CalculatorScreen()),
                ),
                const Divider(height: 1, indent: 68),
                _ToolTile(
                  icon: Icons.history_rounded,
                  title: 'History',
                  subtitle: 'View saved calculations',
                  onTap: () => _open(context, const HistoryScreen()),
                ),
                const Divider(height: 1, indent: 68),
                _ToolTile(
                  icon: Icons.menu_book_outlined,
                  title: 'Guide',
                  subtitle: 'Read harvesting tips',
                  onTap: () => _open(context, const GuideScreen()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context)
        .push<void>(MaterialPageRoute<void>(builder: (context) => screen));
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppTheme.purple),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}
