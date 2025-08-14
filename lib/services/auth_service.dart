import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/teacher.dart';

class AuthService extends ChangeNotifier {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  User? get user => _auth.currentUser;

  Future<UserCredential> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    notifyListeners();
    return cred;
  }

  Future<UserCredential> register({required String email, required String password, required Teacher teacher}) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final uid = cred.user!.uid;
    await _db.collection('teachers').doc(uid).set({
      ...teacher.toMap(),
      'uid': uid,
      'email': email,
      'aprovado': false,
      'isAdmin': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    notifyListeners();
    return cred;
  }

  Future<Teacher?> getProfile(String uid) async {
    final doc = await _db.collection('teachers').doc(uid).get();
    if (!doc.exists) return null;
    return Teacher.fromMap(doc.data()!);
  }

  Future<void> signOut() async {
    await _auth.signOut();
    notifyListeners();
  }

  Future<bool> currentUserIsAdmin() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;
    final doc = await _db.collection('teachers').doc(uid).get();
    return (doc.data()?['isAdmin'] ?? false) as bool;
  }

  Stream<List<Teacher>> streamTeachers({String? search}) {
    final q = _db.collection('teachers').orderBy('nomeCompleto');
    return q.snapshots().map((snap) {
      final list = snap.docs.map((d) => Teacher.fromMap(d.data())).toList();
      if (search != null && search.trim().isNotEmpty) {
        final s = search.toLowerCase();
        return list.where((t) => t.nomeCompleto.toLowerCase().contains(s) || t.email.toLowerCase().contains(s)).toList();
      }
      return list;
    });
  }

  Future<List<Teacher>> fetchAllTeachers() async {
    final snap = await _db.collection('teachers').orderBy('nomeCompleto').get();
    return snap.docs.map((d) => Teacher.fromMap(d.data())).toList();
  }

  Future<void> setApproval(String uid, bool aprovado) async {
    await _db.collection('teachers').doc(uid).update({'aprovado': aprovado});
  }

  Future<void> setAdmin(String uid, bool isAdmin) async {
    await _db.collection('teachers').doc(uid).update({'isAdmin': isAdmin});
  }
}
