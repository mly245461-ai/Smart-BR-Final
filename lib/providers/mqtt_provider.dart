
import 'package:flutter/foundation.dart';

import '../models/reading.dart';
import '../services/mqtt_service.dart';

class MqttProvider extends ChangeNotifier {
  final MqttService _service = MqttService();

  Reading? latestReading;
  String status = 'Disconnected';

  bool get isConnected => _service.isConnected;

  MqttProvider() {
    _service.onReading = (reading) {
      latestReading = reading;
      notifyListeners();
    };

    _service.onStatus = (message) {
      status = message;
      notifyListeners();
    };
  }

  Future<void> connect() async {
    await _service.connect();
    notifyListeners();
  }

  void disconnect() {
    _service.disconnect();
    notifyListeners();
  }

  @override
  void dispose() {
    _service.disconnect();
    super.dispose();
  }
}
