import 'package:flutter/material.dart';
import '../services/firebase_service.dart'; // Updated from DummyService
import '../models/car_model.dart';

class IdleScreen extends StatelessWidget {
  final String carId;
  const IdleScreen({super.key, required this.carId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CarModel>(
      // FIX: Now listening to real-time Firebase updates
      stream: FirebaseService.instance.streamFor(carId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(appBar: AppBar(), body: Center(child: Text("Error: ${snapshot.error}")));
        }

        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(title: const Text('Idle Status')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final car = snapshot.data!;
        final duration = DateTime.now().difference(car.lastUpdated);

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: const Text('Activity Status'),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Main Status Icon with Pulse Animation Effect (Stylized)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        color: (car.isIdle ? Colors.orange : Colors.green).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Icon(
                      car.isIdle ? Icons.timer_outlined : Icons.speed,
                      size: 80,
                      color: car.isIdle ? Colors.orange : Colors.green,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  car.isIdle ? 'VEHICLE IDLE' : 'VEHICLE MOVING',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: car.isIdle ? Colors.orange[800] : Colors.green[800],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Current State: ${car.status}",
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 40),

                // Time Statistics Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Card(
                    elevation: 0,
                    color: Colors.grey[100],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          _buildInfoRow(
                              Icons.history,
                              "Time in this state",
                              "${duration.inMinutes} mins ${duration.inSeconds % 60} secs"
                          ),
                          const Divider(height: 30),
                          _buildInfoRow(
                              Icons.update,
                              "Last Signal Received",
                              "${car.lastUpdated.hour}:${car.lastUpdated.minute}:${car.lastUpdated.second}"
                          ),
                          const Divider(height: 30),
                          _buildInfoRow(
                              Icons.info_outline,
                              "Hardware Status",
                              "Active & Sending"
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    "Note: The vehicle is marked as 'Idle' automatically if no movement or GPS updates are received for more than 10 minutes.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 24, color: Colors.blueGrey),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}