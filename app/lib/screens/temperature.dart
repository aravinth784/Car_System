import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/car_model.dart';

class TemperatureScreen extends StatelessWidget {
  final String carId;
  const TemperatureScreen({super.key, required this.carId});

  // Helper to determine color based on heat levels
  Color _getTempColor(double temp) {
    if (temp > 40) return Colors.red;
    if (temp > 30) return Colors.orange;
    return Colors.blue;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CarModel>(
      // FIX: Now using the real Firebase stream
      stream: FirebaseService.instance.streamFor(carId),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Scaffold(body: Center(child: Text("Error: ${snapshot.error}")));

        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(title: const Text('Temperature')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final car = snapshot.data!;
        final double currentTemp = car.temperature ?? 0.0;
        final Color themeColor = _getTempColor(currentTemp);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Live Temperature'),
            backgroundColor: themeColor.withOpacity(0.1),
          ),
          body: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Visual Temperature Gauge Style
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 200,
                      height: 200,
                      child: CircularProgressIndicator(
                        value: (currentTemp / 100).clamp(0.0, 1.0), // Assuming 0-100 range
                        strokeWidth: 12,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(themeColor),
                      ),
                    ),
                    Column(
                      children: [
                        Icon(Icons.thermostat, size: 50, color: themeColor),
                        Text(
                          '${currentTemp.toStringAsFixed(1)}°C',
                          style: TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                            color: themeColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // Temperature Status Card
                Card(
                  elevation: 0,
                  color: themeColor.withOpacity(0.05),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(color: themeColor.withOpacity(0.2)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        _buildDataRow(
                          "Condition",
                          currentTemp > 40 ? "WARNING: High Heat" : "Normal",
                          currentTemp > 40 ? Colors.red : Colors.green,
                        ),
                        const Divider(),
                        _buildDataRow("Vehicle Status", car.status, Colors.black87),
                        const Divider(),
                        _buildDataRow(
                          "Last Reading",
                          "${car.lastUpdated.hour}:${car.lastUpdated.minute}:${car.lastUpdated.second}",
                          Colors.grey,
                        ),
                      ],
                    ),
                  ),
                ),

                if (currentTemp > 40)
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.warning, color: Colors.red),
                        SizedBox(width: 8),
                        Text("High temperature detected!", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDataRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: valueColor)),
        ],
      ),
    );
  }
}