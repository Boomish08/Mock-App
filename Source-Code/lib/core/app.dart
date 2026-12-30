import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/bookings/bookings_screen.dart';
import '../features/bookings/booking_form_screen.dart';
import '../features/bookings/booking_details_screen.dart';
import '../features/bookings/models/booking.dart';
import '../features/calendar/calendar_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/splash/splash_screen.dart';
import 'app_theme.dart';

class NotifyloopApp extends StatefulWidget {
  const NotifyloopApp({super.key});

  @override
  State<NotifyloopApp> createState() => _NotifyloopAppState();
}

class _NotifyloopAppState extends State<NotifyloopApp> {
  static const _onboardingCompleteKey = 'notifyloop_onboarding_complete';

  final ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;
  bool _splashFinished = false;
  bool _onboardingLoaded = false;
  bool _onboardingComplete = false;
  final List<Booking> _bookings = [];

  @override
  void initState() {
    super.initState();
    _loadOnboardingState();
  }

  Future<void> _loadOnboardingState() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _onboardingComplete =
          preferences.getBool(_onboardingCompleteKey) ?? false;
      _onboardingLoaded = true;
    });
  }

  void _finishSplash() {
    if (!mounted || _splashFinished) return;
    setState(() => _splashFinished = true);
  }

  Future<void> _finishOnboarding() async {
    if (_onboardingComplete) return;
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setBool(_onboardingCompleteKey, true);
    if (!saved) {
      throw StateError('Could not save Notifyloop onboarding completion.');
    }
    if (!mounted) return;
    setState(() => _onboardingComplete = true);
  }

  void _saveBooking(Booking booking) {
    setState(() {
      final index = _bookings.indexWhere((item) => item.id == booking.id);
      if (index == -1) {
        _bookings.add(booking);
      } else {
        _bookings[index] = booking;
      }
    });
  }

  Future<Booking?> _openBookingForm(BuildContext context, {Booking? booking}) {
    return Navigator.of(context).push<Booking>(
      MaterialPageRoute<Booking>(
        builder: (context) =>
            BookingFormScreen(booking: booking, onSave: _saveBooking),
      ),
    );
  }

  void _openBookingDetails(BuildContext context, Booking booking) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => BookingDetailsScreen(
          booking: booking,
          onEdit: (booking) => _openBookingForm(context, booking: booking),
          onDelete: () => _deleteBooking(booking.id),
        ),
      ),
    );
  }

  void _deleteBooking(String id) {
    setState(() => _bookings.removeWhere((booking) => booking.id == id));
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      Builder(
        builder: (context) => DashboardScreen(
          bookings: _bookings,
          onAddBooking: () {
            _openBookingForm(context);
          },
          onOpenBookings: () => setState(() => _selectedIndex = 1),
          onOpenCalendar: () => setState(() => _selectedIndex = 2),
        ),
      ),
      Builder(
        builder: (context) => BookingsScreen(
          bookings: _bookings,
          onAddBooking: () {
            _openBookingForm(context);
          },
          onOpenBooking: (booking) => _openBookingDetails(context, booking),
        ),
      ),
      const CalendarScreen(),
      const SettingsScreen(),
    ];

    final Widget home;
    if (!_splashFinished || !_onboardingLoaded) {
      home = SplashScreen(
        key: const ValueKey('splash'),
        onComplete: _finishSplash,
      );
    } else if (!_onboardingComplete) {
      home = OnboardingScreen(
        key: const ValueKey('onboarding'),
        onComplete: _finishOnboarding,
      );
    } else {
      home = Scaffold(
        key: const ValueKey('app-shell'),
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A0B1B3F),
                    blurRadius: 22,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: NavigationBarTheme(
                  data: NavigationBarThemeData(
                    backgroundColor: Colors.transparent,
                    surfaceTintColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    elevation: 0,
                    height: 72,
                    indicatorColor: AppTheme.purple.withValues(alpha: 0.12),
                    labelTextStyle: WidgetStateProperty.resolveWith(
                      (states) => TextStyle(
                        color: states.contains(WidgetState.selected)
                            ? AppTheme.purple
                            : AppTheme.navy,
                        fontSize: 11,
                        fontWeight: states.contains(WidgetState.selected)
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    iconTheme: WidgetStateProperty.resolveWith(
                      (states) => IconThemeData(
                        color: states.contains(WidgetState.selected)
                            ? AppTheme.purple
                            : AppTheme.navy,
                      ),
                    ),
                  ),
                  child: NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (index) =>
                        setState(() => _selectedIndex = index),
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home_rounded),
                        label: 'Home',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.event_note_outlined),
                        selectedIcon: Icon(Icons.event_note_rounded),
                        label: 'Bookings',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.calendar_month_outlined),
                        selectedIcon: Icon(Icons.calendar_month_rounded),
                        label: 'Calendar',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.settings_outlined),
                        selectedIcon: Icon(Icons.settings_rounded),
                        label: 'Settings',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'Notifyloop',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: home,
      ),
    );
  }
}
