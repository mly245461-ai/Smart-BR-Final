
class Reading {
  final DateTime time;
  final double left;
  final double right;
  final double humidity;
  final double battery;

  const Reading({
    required this.time,
    required this.left,
    required this.right,
    this.humidity = 0,
    this.battery = 0,
  });

  double get difference => (left - right).abs();

  factory Reading.fromJson(Map<String, dynamic> json) {
    return Reading(
      time: DateTime.tryParse(
            json['time']?.toString() ?? '',
          ) ??
          DateTime.now(),
      left: _toDouble(json['left']),
      right: _toDouble(json['right']),
      humidity: _toDouble(json['humidity']),
      battery: _toDouble(json['battery']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'time': time.toIso8601String(),
      'left': left,
      'right': right,
      'humidity': humidity,
      'battery': battery,
    };
  }
}
