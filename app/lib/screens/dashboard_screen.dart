import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:app/screens/dashboard/notifications_screen.dart';

import 'package:app/providers/auth_provider.dart';
import 'package:app/screens/dashboard/contractor_market_tab.dart';
import 'package:app/screens/dashboard/contractor_projects_tab.dart';
import 'package:app/screens/dashboard/contractor_profile_tab.dart';
import 'package:app/screens/dashboard/client_market_tab.dart';
import 'package:app/screens/dashboard/client_projects_tab.dart';
import 'package:app/screens/dashboard/client_profile_tab.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final String mode = authProvider.activeMode ?? 'client';
    final bool isClient = mode == 'client';

    // Different tabs based on role
    final List<Widget> clientScreens = const [
      ClientMarketTab(),
      ClientProjectsTab(),
      ClientProfileTab(),
    ];

    final List<Widget> contractorScreens = const [
      ContractorMarketTab(),
      ContractorProjectsTab(),
      ContractorProfileTab(),
    ];

    final currentScreens = isClient ? clientScreens : contractorScreens;

    // Ensure index doesn't overshoot if somehow roles flap
    final activeScreen = currentScreens.length > _currentIndex
        ? currentScreens[_currentIndex]
        : currentScreens[0];

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 100,
        leading: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: const Icon(Icons.home_outlined),
              onPressed: () {
                setState(() {
                  _currentIndex = 0;
                });
              },
            ),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(authProvider.user?.uid)
                  .collection('notifications')
                  .where('read', isEqualTo: false)
                  .snapshots(),
              builder: (context, snapshot) {
                int unreadCount = snapshot.hasData ? snapshot.data!.docs.length : 0;
                return Badge(
                  isLabelVisible: unreadCount > 0,
                  label: Text('$unreadCount'),
                  child: IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
                    },
                  ),
                );
              },
            ),
          ],
        ),
        title: const Text(
          'KAAM DOWN',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authProvider.signOut(),
          ),
        ],
      ),
      body: activeScreen,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Market'),
          NavigationDestination(
            icon: Icon(Icons.work_outline),
            label: 'Projects',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
