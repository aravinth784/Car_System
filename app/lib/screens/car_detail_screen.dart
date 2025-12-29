// screens/car_detail_screen.dart
import 'package:flutter/material.dart';
import '../services/firebase_service.dart'; // Using the real Firebase service
import '../models/car_model.dart';
import 'temperature.dart';
import 'location.dart';
import 'idle_screen.dart';

class CarDetailScreen extends StatelessWidget {
  final String carId;
  const CarDetailScreen({super.key, required this.carId});

  // Helper to determine color based on live status
  Color _statusColor(String status) {
    switch (status) {
      case 'Moving':
        return Colors.green;
      case 'Idle':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CarModel>(
      // FIX: Changed from DummyService to FirebaseService instance
      stream: FirebaseService.instance.streamFor(carId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(child: Text('Error: ${snapshot.error}')),
          );
        }

        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final car = snapshot.data!;

        return Scaffold(
          appBar: AppBar(
            title: Text('${car.carName} • ${car.numberPlate}'),
            backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                // Car Info Card
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          car.carName,
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const Divider(height: 24),

                        // Status Row
                        Row(
                          children: [
                            CircleAvatar(
                                radius: 6,
                                backgroundColor: _statusColor(car.status)
                            ),
                            const SizedBox(width: 8),
                            Text(
                                car.status,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _statusColor(car.status)
                                )
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: car.isIdle ? Colors.orange.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                car.isIdle ? 'IDLE MODE' : 'ACTIVE',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: car.isIdle ? Colors.orange : Colors.green
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Temperature Info
                        Row(
                          children: [
                            const Icon(Icons.thermostat, color: Colors.redAccent),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Temperature', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                Text(
                                  car.temperature != null
                                      ? '${car.temperature!.toStringAsFixed(1)} °C'
                                      : 'Waiting for data...',
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Location Info
                        Row(
                          children: [
                            const Icon(Icons.location_on, color: Colors.blue),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Current Coordinates', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                  Text(
                                      car.location,
                                      style: const TextStyle(fontSize: 16, fontFamily: 'monospace')
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Last Updated Info
                        Row(
                          children: [
                            const Icon(Icons.history, color: Colors.grey, size: 20),
                            const SizedBox(width: 12),
                            Text(
                              'Last Update: ${car.lastUpdated.toLocal().toString().split('.')[0]}',
                              style: const TextStyle(fontSize: 13, color: Colors.black54),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Navigation Actions
                const Text(
                  "Detailed Analysis",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.5,
                  children: [
                    _buildActionCard(
                      context,
                      title: 'Temperature',
                      icon: Icons.thermostat_outlined,
                      color: Colors.red,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TemperatureScreen(carId: car.carId))),
                    ),
                    _buildActionCard(
                      context,
                      title: 'Map View',
                      icon: Icons.map_outlined,
                      color: Colors.blue,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LocationScreen(carId: car.carId))),
                    ),
                    _buildActionCard(
                      context,
                      title: 'Idle Time',
                      icon: Icons.hourglass_empty,
                      color: Colors.orange,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => IdleScreen(carId: car.carId))),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Helper to build a consistent action button
  Widget _buildActionCard(BuildContext context, {required String title, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}