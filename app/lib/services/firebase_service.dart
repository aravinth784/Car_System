import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/car_model.dart';

class FirebaseService {
  FirebaseService._internal();
  static final FirebaseService instance = FirebaseService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream for the Dashboard (Car List)
  Stream<List<CarModel>> get carStream {
    return _db.collection('cars').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => CarModel.fromFirestore(doc)).toList();
    });
  }

  // Stream for individual screens (Detail, Map, Temperature)
  Stream<CarModel> streamFor(String carId) {
    return _db.collection('cars').doc(carId).snapshots().map((doc) {
      return CarModel.fromFirestore(doc);
    });
  }
}