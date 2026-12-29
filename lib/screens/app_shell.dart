
import 'package:flutter/material.dart';

import '../models/reading.dart';
import '../services/mqtt_service.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final MqttService mqtt = MqttService();

  Reading? latest;
  String status = 'غير متصل';
  bool connecting = false;
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    mqtt.onStatus = (message) {
      if (!mounted) return;
      setState(() {
        status = message;
        connecting = message == 'Connecting...';
      });
    };

    mqtt.onReading = (reading) {
      if (!mounted) return;
      setState(() => latest = reading);
    };
  }

  @override
  void dispose() {
    mqtt.disconnect();
    super.dispose();
  }

  Future<void> toggleConnection() async {
    if (mqtt.isConnected || connecting) {
      mqtt.disconnect();
      setState(() {
        status = 'غير متصل';
        connecting = false;
      });
      return;
    }

    setState(() => connecting = true);
    await mqtt.connect();

    if (mounted) {
      setState(() => connecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),
      simplePage(
        'التنبيهات',
        'ستظهر هنا التنبيهات الخاصة بالقراءات.',
        Icons.notifications_active_outlined,
      ),
      simplePage(
        'السجل',
        latest == null
            ? 'لا توجد قراءات حتى الآن.'
            : 'آخر قراءة:\n'
              'اليسار: ${latest!.left.toStringAsFixed(2)} °C\n'
              'اليمين: ${latest!.right.toStringAsFixed(2)} °C\n'
              'الفرق: ${latest!.difference.toStringAsFixed(2)} °C',
        Icons.history,
      ),
      simplePage(
        'ملفي الشخصي',
        'Smart-BR Health Monitoring\n'
        'نظام متابعة حرارية تجريبي.',
        Icons.person_outline,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Smart-BR',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            label: 'التنبيهات',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'السجل',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'ملفي',
          ),
        ],
      ),
    );
  }

  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFFD9EA),
                Color(0xFFFFF0F6),
              ],
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.favorite,
                color: Color(0xFFB83280),
                size: 40,
              ),
              SizedBox(height: 10),
              Text(
                'Smart-BR',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF81245C),
                ),
              ),
              Text('Smart Breast Temperature Monitoring'),
            ],
          ),
        ),
        const SizedBox(height: 18),
        infoCard(
          'حالة الاتصال',
          status,
          mqtt.isConnected ? Icons.wifi : Icons.wifi_off,
        ),
        infoCard(
          'حرارة الجانب الأيسر',
          latest == null
              ? '-- °C'
              : '${latest!.left.toStringAsFixed(2)} °C',
          Icons.thermostat,
        ),
        infoCard(
          'حرارة الجانب الأيمن',
          latest == null
              ? '-- °C'
              : '${latest!.right.toStringAsFixed(2)} °C',
          Icons.thermostat,
        ),
        infoCard(
          'فرق الحرارة ΔT',
          latest == null
              ? '-- °C'
              : '${latest!.difference.toStringAsFixed(2)} °C',
          Icons.compare_arrows,
        ),
        const SizedBox(height: 15),
        FilledButton.icon(
          onPressed: connecting ? null : toggleConnection,
          icon: Icon(
            mqtt.isConnected ? Icons.link_off : Icons.wifi,
          ),
          label: Text(
            mqtt.isConnected
                ? 'قطع الاتصال'
                : connecting
                    ? 'جاري الاتصال...'
                    : 'اتصال عبر Wi-Fi',
          ),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFB83280),
            padding: const EdgeInsets.all(16),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'الاتصال يتم عبر الإنترنت باستخدام MQTT. '
          'هذا النظام للمتابعة وليس للتشخيص الطبي.',
          style: TextStyle(color: Colors.black54),
        ),
      ],
    );
  }

  Widget infoCard(String title, String value, IconData icon) {
    return Card(
      color: const Color(0xFFFFF0F6),
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(
          icon,
          color: const Color(0xFF81245C),
          size: 30,
        ),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 17),
        ),
      ),
    );
  }

  Widget simplePage(String title, String body, IconData icon) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 60, color: const Color(0xFFB83280)),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}


          
