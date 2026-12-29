
import 'package:flutter/material.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selectedIndex = 0;

  final List<String> titles = [
    'Smart-BR',
    'Alerts',
    'History',
    'AI Assistant',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomePage(),
      const SimplePage(
        icon: Icons.notifications_active_outlined,
        title: 'Alerts',
        subtitle: 'Your health alerts will appear here.',
      ),
      const SimplePage(
        icon: Icons.history,
        title: 'Monitoring History',
        subtitle: 'Your previous readings will appear here.',
      ),
      const SimplePage(
        icon: Icons.smart_toy_outlined,
        title: 'Personal AI Assistant',
        subtitle: 'Your personal health assistant.',
      ),
      const SimplePage(
        icon: Icons.person_outline,
        title: 'My Profile',
        subtitle: 'Manage your personal information.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[selectedIndex],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF9B276B),
        elevation: 0,
      ),
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            label: 'Alerts',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.smart_toy_outlined),
            label: 'AI',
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

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome to Smart-BR',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF9B276B),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your personal breast health monitoring system.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 25),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF9E2EF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.favorite,
                  color: Color(0xFFB83280),
                  size: 35,
                ),
                SizedBox(height: 12),
                Text(
                  'Monitoring Dashboard',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text('Connect your Smart-BR device to view readings.'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Row(
            children: [
              Expanded(
                child: ReadingCard(
                  title: 'Right Side',
                  value: '-- °C',
                  icon: Icons.thermostat,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: ReadingCard(
                  title: 'Left Side',
                  value: '-- °C',
                  icon: Icons.thermostat,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const ReadingCard(
            title: 'Temperature Difference',
            value: '-- °C',
            icon: Icons.compare_arrows,
          ),
          const SizedBox(height: 15),
          const ReadingCard(
            title: 'Battery Status',
            value: '-- %',
            icon: Icons.battery_charging_full,
          ),
          const SizedBox(height: 20),
          const Text(
            'Important',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Smart-BR is an experimental monitoring system. '
            'It does not diagnose breast cancer or replace medical screening.',
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class ReadingCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const ReadingCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF0D5E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFB83280), size: 28),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Color(0xFF9B276B),
            ),
          ),
        ],
      ),
    );
  }
}

class SimplePage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const SimplePage({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 65, color: const Color(0xFFB83280)),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(subtitle, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

          
