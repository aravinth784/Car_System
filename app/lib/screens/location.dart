import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'; // Add this import
import '../services/firebase_service.dart';
import '../models/car_model.dart';

class LocationScreen extends StatefulWidget {
  final String carId;
  const LocationScreen({super.key, required this.carId});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  GoogleMapController? _mapController;

  // Helper to move camera when GPS updates
  void _updateCamera(double lat, double lng) {
    _mapController?.animateCamera(
      CameraUpdate.newLatLng(LatLng(lat, lng)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CarModel>(
      stream: FirebaseService.instance.streamFor(widget.carId),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Scaffold(body: Center(child: Text("Error: ${snapshot.error}")));
        if (!snapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));

        final car = snapshot.data!;
        final carPosition = LatLng(car.latitude, car.longitude);

        // Move camera if map is already loaded
        _updateCamera(car.latitude, car.longitude);

        return Scaffold(
          appBar: AppBar(
            title: Text('Live: ${car.carName}'),
            actions: [
              IconButton(
                icon: const Icon(Icons.my_location),
                onPressed: () => _updateCamera(car.latitude, car.longitude),
              )
            ],
          ),
          body: Stack(
            children: [
              // 1. The Real Google Map
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: carPosition,
                  zoom: 15.0,
                ),
                onMapCreated: (controller) => _mapController = controller,
                markers: {
                  Marker(
                    markerId: MarkerId(car.carId),
                    position: carPosition,
                    infoWindow: InfoWindow(
                      title: car.carName,
                      snippet: "Status: ${car.status}",
                    ),
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                      car.isIdle ? BitmapDescriptor.hueOrange : BitmapDescriptor.hueAzure,
                    ),
                  ),
                },
              ),

              // 2. Floating Info Overlay
              Positioned(
                bottom: 20,
                left: 10,
                right: 10,
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.location_on, color: car.isIdle ? Colors.orange : Colors.blue),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Current Coordinates", style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                                  Text("${car.latitude.toStringAsFixed(5)}, ${car.longitude.toStringAsFixed(5)}",
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: car.isIdle ? Colors.orange.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                car.status,
                                style: TextStyle(color: car.isIdle ? Colors.orange : Colors.green, fontWeight: FontWeight.bold),
                              ),
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}