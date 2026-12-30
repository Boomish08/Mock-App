import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppTheme.pink.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: AppTheme.pink,
                  size: 40,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Your calendar is clear',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Celebrations and due dates will appear here.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppTheme.navy.withValues(alpha: 0.68)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
