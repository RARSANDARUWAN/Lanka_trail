import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'models.dart';

// result of a write
enum SyncStatus { synced, queuedOffline, failed }

// what happened after a write
class WriteOutcome {
  final SyncStatus status;
  final String? id;
  final String? errorMessage;

  const WriteOutcome({
    required this.status,
    this.id,
    this.errorMessage,
  });

  // synced and queued both count as ok
  bool get isOk =>
      status == SyncStatus.synced || status == SyncStatus.queuedOffline;
}

// all the firebase calls live here
class FirebaseService {
  // login and register need internet
  static const Duration _opTimeout = Duration(seconds: 15);

  // how long to wait for the server before using the offline queue
  static const Duration _syncTimeout = Duration(seconds: 4);

  // auth and database instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  // id of the logged in user
  String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('User is not logged in.');
    }
    return user.uid;
  }

  // every user has their own trips and saved places
  CollectionReference get _tripsCol =>
      _db.collection('users').doc(_uid).collection('trips');

  CollectionReference get _savedCol =>
      _db.collection('users').doc(_uid).collection('savedPlaces');

  // quick check if the phone can reach firestore
  Future<bool> hasInternet() async {
    if (kIsWeb) return true;
    try {
      final result = await InternetAddress.lookup('firestore.googleapis.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  // run a write and say if it synced, queued or failed
  Future<WriteOutcome> _commitWrite(
      Future<void> writeFuture, {
        String? docId,
      }) async {
    final online = await hasInternet();
    // no internet so the write waits in the queue
    if (!online) {
      writeFuture.catchError((Object error) {
        debugPrint('Queued Firestore write failed later: $error');
      });
      return WriteOutcome(status: SyncStatus.queuedOffline, id: docId);
    }

    try {
      // wait a few seconds for the server
      await writeFuture.timeout(_syncTimeout);
      return WriteOutcome(status: SyncStatus.synced, id: docId);
    } on TimeoutException {
      // too slow, treat it as queued
      writeFuture.catchError((Object error) {
        debugPrint('Delayed Firestore write failed: $error');
      });
      return WriteOutcome(status: SyncStatus.queuedOffline, id: docId);
    } on FirebaseException catch (err) {
      // unavailable means offline, other codes are real errors
      if (err.code == 'unavailable') {
        return WriteOutcome(status: SyncStatus.queuedOffline, id: docId);
      }
      return WriteOutcome(
        status: SyncStatus.failed,
        id: docId,
        errorMessage: err.message ?? 'Permission denied or server error.',
      );
    } catch (_) {
      return WriteOutcome(
        status: SyncStatus.failed,
        id: docId,
        errorMessage: 'Database write failed.',
      );
    }
  }

  // read from the server, or the phone cache if offline
  Future<QuerySnapshot<Object?>> _read(Query<Object?> query) async {
    final online = await hasInternet();
    // no internet so read from the cache
    if (!online) {
      return query.get(const GetOptions(source: Source.cache));
    }
    try {
      return await query.get().timeout(_syncTimeout);
    } on TimeoutException {
      // server too slow so use the cache
      return query.get(const GetOptions(source: Source.cache));
    }
  }

  // make the account then save the profile
  Future registerUser({
    required String fullName,
    required String email,
    required String password,
  }) async {
    // sign up needs internet
    if (!await hasInternet()) {
      throw const SocketException('Internet connection required to register.');
    }
    final cred = await _auth
        .createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    )
        .timeout(_opTimeout);
    await _db
        .collection('users')
        .doc(cred.user!.uid)
        .set({
      'uid': cred.user!.uid,
      'fullName': fullName.trim(),
      'email': email.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    })
        .timeout(_opTimeout);
    return cred;
  }

  // sign in with email and password
  Future loginUser({
    required String email,
    required String password,
  }) async {
    // login needs internet
    if (!await hasInternet()) {
      throw const SocketException('Internet connection required to log in.');
    }
    return _auth
        .signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    )
        .timeout(_opTimeout);
  }

  // sign out
  Future logoutUser() async {
    await _auth.signOut().timeout(_opTimeout);
  }

  // add a trip, the id is made here
  Future<WriteOutcome> createTrip(Trip trip) async {
    final ref = _tripsCol.doc();
    return _commitWrite(
      ref.set({
        ...trip.toMap(),
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      }),
      docId: ref.id,
    );
  }

  // get trips, newest first
  Future<List<Trip>> loadTrips() async {
    final snap = await _read(
      _tripsCol.orderBy('createdAt', descending: true),
    );
    return snap.docs.map((doc) {
      final raw = doc.data();
      final map = raw is Map
          ? Map<String, dynamic>.from(raw)
          : <String, dynamic>{};
      return Trip.fromMap(doc.id, map);
    }).toList();
  }

  // true if some trip changes have not synced yet
  Future<bool> hasPendingTripWrites() async {
    try {
      final snap = await _tripsCol.get(const GetOptions(source: Source.cache));
      return snap.metadata.hasPendingWrites;
    } catch (_) {
      return false;
    }
  }

  // update a trip, merge keeps the other fields
  Future<WriteOutcome> updateTrip(Trip trip) async {
    return _commitWrite(
      _tripsCol.doc(trip.id).set({
        ...trip.toMap(),
        'updatedAt': Timestamp.now(),
      }, SetOptions(merge: true)),
      docId: trip.id,
    );
  }

  // delete a trip
  Future<WriteOutcome> deleteTrip(String tripId) async {
    return _commitWrite(
      _tripsCol.doc(tripId).delete(),
      docId: tripId,
    );
  }

  // save a place to favourites
  Future saveDestination(Destination dest) async {
    final outcome = await _commitWrite(
      _savedCol.doc(dest.id).set({
        'destinationId': dest.id,
        'name': dest.name,
        'province': dest.province,
        'category': dest.category,
        'imageAsset': dest.imageAsset,
        'savedAt': Timestamp.now(),
      }),
      docId: dest.id,
    );
    // throw so the page can show a message
    if (!outcome.isOk) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        message: outcome.errorMessage ?? 'Could not save destination.',
      );
    }
  }

  // remove a place from favourites
  Future removeSavedPlace(String destinationId) async {
    final outcome = await _commitWrite(
      _savedCol.doc(destinationId).delete(),
      docId: destinationId,
    );
    // same here
    if (!outcome.isOk) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        message: outcome.errorMessage ?? 'Could not remove saved place.',
      );
    }
  }

  // get favourites, newest first
  Future loadSavedPlaces() async {
    final snap = await _read(
      _savedCol.orderBy('savedAt', descending: true),
    );
    return snap.docs.map((d) {
      final raw = d.data();
      final map = raw is Map
          ? Map<String, dynamic>.from(raw)
          : <String, dynamic>{};
      return {'id': d.id, ...map};
    }).toList();
  }

  // get the places from firestore
  Future<List<Destination>> Load_destinations() async {
    final Snap = await _read(_db.collection('destinations'));
    return Snap.docs.map((Doc) {
      final raw = Doc.data();
      final Data = raw is Map
          ? Map<String, dynamic>.from(raw)
          : <String, dynamic>{};
      return Destination(
        id: Doc.id,
        name: (Data['name'] ?? Doc.id).toString(),
        province: (Data['province'] ?? '').toString(),
        category: (Data['category'] ?? '').toString(),
        bestTime: (Data['bestTime'] ?? '').toString(),
        description: (Data['description'] ?? '').toString(),
        imageAsset: (Data['imageAsset'] ?? 'sigiriya.jpg').toString(),
      );
    }).toList();
  }

  // upload the default places
  Future<void> Seed_destinations(List<Destination> Items) async {
    if (!await hasInternet()) return;
    final Batch = _db.batch();
    for (final Place in Items) {
      final Ref = _db.collection('destinations').doc(Place.id);
      Batch.set(
        Ref,
        {
          'name': Place.name,
          'province': Place.province,
          'category': Place.category,
          'bestTime': Place.bestTime,
          'description': Place.description,
          'imageAsset': Place.imageAsset,
        },
        SetOptions(merge: true),
      );
    }
    await Batch.commit().timeout(_syncTimeout);
  }
}