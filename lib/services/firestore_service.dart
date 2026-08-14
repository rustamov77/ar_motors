import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/car.dart';
import '../models/inquiry.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;
  static const _carsCol      = 'cars';
  static const _inquiriesCol = 'inquiries';

  // ── Cars ──────────────────────────────────────────

  Stream<List<Car>> carsStream() {
    return _db.collection(_carsCol).snapshots().map(
      (snap) => snap.docs.map((d) => Car.fromMap(d.id, d.data())).toList(),
    );
  }

  Future<void> addCar(Car car) async {
    await _db.collection(_carsCol).add(car.toMap());
  }

  Future<void> updateCar(Car car) async {
    await _db.collection(_carsCol).doc(car.id).update(car.toMap());
  }

  Future<void> deleteCar(String id) async {
    await _db.collection(_carsCol).doc(id).delete();
  }

  Future<void> seedCars(List<Car> cars) async {
    final batch = _db.batch();
    for (final car in cars) {
      final ref = _db.collection(_carsCol).doc();
      batch.set(ref, car.toMap());
    }
    await batch.commit();
  }

  Future<void> reseedCars(List<Car> cars) async {
    final existing = await _db.collection(_carsCol).get();
    final deleteBatch = _db.batch();
    for (final doc in existing.docs) {
      deleteBatch.delete(doc.reference);
    }
    await deleteBatch.commit();

    final addBatch = _db.batch();
    for (final car in cars) {
      final ref = _db.collection(_carsCol).doc();
      addBatch.set(ref, car.toMap());
    }
    await addBatch.commit();
  }

  // ── Inquiries ─────────────────────────────────────

  Future<void> addInquiry(Inquiry inquiry) async {
    await _db.collection(_inquiriesCol).add(inquiry.toMap());
  }

  // Стрим заявок конкретного пользователя (для обычного юзера)
  Stream<List<Inquiry>> userInquiriesStream(String userId) {
    return _db
        .collection(_inquiriesCol)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => Inquiry.fromMap(d.id, d.data()))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  // Стрим всех заявок (для администратора)
  Stream<List<Inquiry>> allInquiriesStream() {
    return _db.collection(_inquiriesCol).snapshots().map((snap) {
      final list = snap.docs
          .map((d) => Inquiry.fromMap(d.id, d.data()))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> updateInquiryStatus(String id, String status) async {
    await _db.collection(_inquiriesCol).doc(id).update({'status': status});
  }
}