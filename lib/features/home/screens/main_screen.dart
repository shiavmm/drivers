import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'earnings_screen.dart';
import 'profile_screen.dart';
import '../../rides/screens/my_rides_screen.dart';
import '../../rides/presentation/screens/driver_requests_screen.dart';
import '../../rides/presentation/providers/ride_notifications_provider.dart';
import '../../rides/presentation/providers/ride_requests_provider.dart';
import '../widgets/request_popup.dart';
import '../../../core/theme/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const DriverRequestsScreen(),
    const MyRidesScreen(),
    const EarningsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // Global listener for new ride requests
    ref.listen(rideNotificationsProvider, (previous, next) {
      next.whenData((request) {
        _showNewRequestPopup(request);
      });
    });

    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          border: Border(
            top: BorderSide(
              color: Colors.white.withValues(alpha: 0.05),
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.primaryEmerald,
          unselectedItemColor: AppColors.textSecondary,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_filled),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notifications_active_rounded),
              label: 'Requests',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.directions_car_filled_rounded),
              label: 'Rides',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_rounded),
              label: 'Earnings',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  void _showNewRequestPopup(request) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => RequestPopup(
        request: request,
        onAccept: () async {
          Navigator.pop(context);
          final success = await ref.read(rideRequestsControllerProvider).acceptRequest(request.id);
          if (mounted && !success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Could not accept. Request might be taken.')),
            );
          }
        },
        onReject: () {
          Navigator.pop(context);
          ref.read(rideRequestsControllerProvider).rejectRequest(request.id);
        },
      ),
    );
  }
}
