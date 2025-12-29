import 'package:cloud_firestore/cloud_firestore.dart';

class CarModel {
  final String carId;
  final String carName;
  final String numberPlate;
  final double? temperature;
  final double latitude;
  final double longitude;
  final DateTime lastUpdated;

  CarModel({
    required this.carId,
    required this.carName,
    required this.numberPlate,
    this.temperature,
    required this.latitude,
    required this.longitude,
    required this.lastUpdated,
  });

  String get location => "$latitude, $longitude";
  bool get isIdle => DateTime.now().difference(lastUpdated).inMinutes > 10;
  String get status => isIdle ? "Idle" : "Moving";

  factory CarModel.fromFirestore(DocumentSnapshot doc) {
    // Check if the document actually exists
    if (!doc.exists) {
      throw Exception("Document does not exist in Firestore!");
    }

    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return CarModel(
      carId: doc.id,
      carName: data['carName'] ?? 'MISSING_NAME',
      numberPlate: data['numberPlate'] ?? 'MISSING_PLATE',
      temperature: (data['lastTemp'] as num?)?.toDouble(),
      latitude: (data['lastLat'] as num?)?.toDouble() ?? 0.0,
      longitude: (data['lastLng'] as num?)?.toDouble() ?? 0.0,
      lastUpdated: (data['lastUpdate'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}