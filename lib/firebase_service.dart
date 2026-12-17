import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'models.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('User is not logged in.');
    }
    return user.uid;
  }

  CollectionReference get _tripsCol =>
      _db.collection('users').doc(_uid).collection('trips');

  CollectionReference get _savedCol =>
      _db.collection('users').doc(_uid).collection('savedPlaces');

  Future registerUser({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await _db.collection('users').doc(cred.user!.uid).set({
      'uid': cred.user!.uid,
      'fullName': fullName.trim(),
      'email': email.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return cred;
  }

  Future loginUser({
    required String email,
    required String password,
  }) async {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future logoutUser() async {
    await _auth.signOut();
  }

  Future createTrip(Trip trip) async {
    final docRef = await _tripsCol.add({
      ...trip.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  Future loadTrips() async {
    final snap = await _tripsCol.orderBy('createdAt', descending: true).get();
    return snap.docs.map((doc) {
      final raw = doc.data();
      final map = raw is Map
          ? Map<String, dynamic>.from(raw)
          : <String, dynamic>{};
      return Trip.fromMap(doc.id, map);
    }).toList();
  }

  Future updateTrip(Trip trip) async {
    await _tripsCol.doc(trip.id).update({
      ...trip.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future deleteTrip(String tripId) async {
    await _tripsCol.doc(tripId).delete();
  }

  Future saveDestination(Destination dest) async {
    await _savedCol.doc(dest.id).set({
      'destinationId': dest.id,
      'name': dest.name,
      'province': dest.province,
      'category': dest.category,
      'imageAsset': dest.imageAsset,
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  Future removeSavedPlace(String destinationId) async {
    await _savedCol.doc(destinationId).delete();
  }

  Future loadSavedPlaces() async {
    final snap = await _savedCol.orderBy('savedAt', descending: true).get();
    return snap.docs.map((d) {
      final raw = d.data();
      final map = raw is Map
          ? Map<String, dynamic>.from(raw)
          : <String, dynamic>{};
      return {'id': d.id, ...map};
    }).toList();
  }
}