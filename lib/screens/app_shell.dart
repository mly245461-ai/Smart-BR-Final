
import 'package:flutter/material.dart';

import '../models/reading.dart';
import '../services/mqtt_service.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final mqtt = MqttService();

  final hostController = TextEditingController(
    text: 'test.mosquitto.org',
  );

  final topicController = TextEditingController(
    text: 'smartbr/readings',
  );

  final readings = <Reading>[];

  int tab = 0;
  bool connected = false;
  bool connecting = false;

  @override
  void dispose() {
    mqtt.disconnect();
    hostController.dispose();
    topicController.dispose();
    super.dispose();
  }

  Future<void> toggleConnection() async {
    if (connected || connecting) {
      mqtt.disconnect();

      setState(() {
        connected = false;
        connecting = false;
      });
      return;
    }

    setState(() => connecting = true);

    await mqtt.connect(
      host: hostController.text.trim(),
      port: 1883,
      topic: topicController.text.trim(),
      onStatus: (value) {
        if (mounted) {
          setState(() {
            connected = value;
            connecting = false;
          });
        }
      },
      onReading: (reading) {
        if (mounted) {
          setState(() => readings.insert(0, reading));
        }
      },
    );

    if (mounted && !connected) {
      setState(() => connecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final latest = readings.isEmpty ? null : readings.first;

    final pages = [
      dashboard(latest),
      simplePage(
        'التنبيهات',
        'ستظهر التنبيهات عند وصول قراءات تحتاج إلى المتابعة.',
        Icons.notifications_active_outlined,
      ),
      simplePage(
        'السجل',
        readings.isEmpty
            ? 'لا توجد قراءات بعد.'
            : readings.map((r) =>
                'اليسار: ${r.left.toStringAsFixed(1)}°C\n'
                'اليمين: ${r.right.toStringAsFixed(1)}°C\n'
                'فرق الحرارة: ${r.difference.toStringAsFixed(2)}°C'
              ).join('\n\n'),
        Icons.history,
      ),
      simplePage(
        'ملفي الشخصي',
        'Smart-BR\nنظام متابعة التغيرات الحرارية.\n'
        'هذا التطبيق ليس أداة تشخيص طبي.',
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
        backgroundColor: const Color(0xFFFFE3F0),
        foregroundColor: const Color(0xFF81245C),
      ),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) {
          setState(() => tab = value);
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

  Widget dashboard(Reading? latest) {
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
              Text(
                'Smart-BR',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF81245C),
                ),
              ),
              SizedBox(height: 8),
              Text('Smart Breast Temperature Monitoring'),
              SizedBox(height: 12),
              Icon(
                Icons.favorite,
                size: 35,
                color: Color(0xFFB83280),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        infoCard(
          'حالة الاتصال',
          connected ? 'متصل عبر MQTT' :
          connecting ? 'جاري الاتصال...' : 'غير متصل',
          connected ? Icons.wifi : Icons.wifi_off,
        ),
        infoCard(
          'درجة حرارة الجانب الأيسر',
          latest == null ? '-- °C' :
          '${latest.left.toStringAsFixed(2)} °C',
          Icons.thermostat,
        ),
        infoCard(
          'درجة حرارة الجانب الأيمن',
          latest == null ? '-- °C' :
          '${latest.right.toStringAsFixed(2)} °C',
          Icons.thermostat,
        ),
        infoCard(
          'فرق الحرارة ΔT',
          latest == null ? '-- °C' :
          '${latest.difference.toStringAsFixed(2)} °C',
          Icons.compare_arrows,
        ),
        const SizedBox(height: 18),
        const Text(
          'إعداد اتصال الإنترنت',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: hostController,
          decoration: const InputDecoration(
            labelText: 'MQTT Broker',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: topicController,
          decoration: const InputDecoration(
            labelText: 'MQTT Topic',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: connecting ? null : toggleConnection,
          icon: Icon(connected ? Icons.link_off : Icons.wifi),
          label: Text(
            connected ? 'قطع الاتصال' :
            connecting ? 'جاري الاتصال...' : 'اتصال عبر Wi-Fi',
          ),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFB83280),
            padding: const EdgeInsets.all(16),
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          'تنبيه: النظام مخصص للمتابعة الحرارية '
          'ولا يقدم تشخيصاً طبياً.',
          style: TextStyle(color: Colors.black54),
        ),
      ],
    );
  }

  Widget infoCard(String title, String value, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: const Color(0xFFFFF0F6),
      child: ListTile(
        leading: Icon(
          icon,
          color: const Color(0xFF81245C),
          size: 30,
        ),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  Widget simplePage(String title, String body, IconData icon) {
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Icon(icon, size: 55, color: const Color(0xFFB83280)),
        const SizedBox(height: 15),
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        Card(
          color: const Color(0xFFFFF0F6),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Text(
              body,
              style: const TextStyle(fontSize: 16, height: 1.7),
            ),
          ),
        ),
      ],
    );
  }
}
