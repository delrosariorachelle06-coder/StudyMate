import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../theme/app_theme.dart';

class FirebaseAuthService {
  FirebaseAuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final displayName = '$firstName $lastName'.trim();
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Firebase did not return a user after registration.');
    }

    await user.updateDisplayName(displayName);
    await _firestore.collection('users').doc(user.uid).set({
      'displayName': displayName,
      'email': user.email,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await user.reload();
  }

  Future<void> signInWithGoogle() async {
    final provider = GoogleAuthProvider();
    final credential = kIsWeb
        ? await _auth.signInWithPopup(provider)
        : await _auth.signInWithProvider(provider);
    final user = credential.user;
    if (user == null) {
      throw StateError('Google sign-in completed without returning a user.');
    }
    await _firestore.collection('users').doc(user.uid).set({
      'displayName': user.displayName,
      'email': user.email,
      'lastSignInAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> updateProfile(String displayName) async {
    final trimmedName = displayName.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(
        displayName,
        'displayName',
        'Must not be empty.',
      );
    }

    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('A signed-in user is required to update the profile.');
    }

    await user.updateDisplayName(trimmedName);
    await _firestore.collection('users').doc(user.uid).set({
      'displayName': trimmedName,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await user.reload();
  }

  Future<void> signOut() => _auth.signOut();
}

class StudyDataService {
  StudyDataService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(
    String uid,
    String name,
  ) {
    return _firestore.collection('users').doc(uid).collection(name);
  }

  Future<({List<SubjectItem> subjects, List<SchoolworkItem> schoolwork})> load(
    String uid,
  ) async {
    final subjectsRef = _collection(uid, 'subjects');
    final schoolworkRef = _collection(uid, 'schoolwork');
    final subjectSnapshot = await subjectsRef.get();
    final schoolworkSnapshot = await schoolworkRef.get();

    return (
      subjects: subjectSnapshot.docs
          .map((doc) => _subjectFromMap(doc.id, doc.data()))
          .toList(),
      schoolwork: schoolworkSnapshot.docs
          .map((doc) => _schoolworkFromMap(doc.id, doc.data()))
          .toList(),
    );
  }

  Future<void> saveSubject(String uid, SubjectItem subject) async {
    await _collection(
      uid,
      'subjects',
    ).doc(subject.id).set(_subjectToMap(subject));
  }

  Future<void> saveSchoolwork(String uid, SchoolworkItem item) async {
    await _collection(
      uid,
      'schoolwork',
    ).doc(item.id).set(_schoolworkToMap(item));
  }

  Future<void> deleteSchoolwork(String uid, String schoolworkId) async {
    await _collection(uid, 'schoolwork').doc(schoolworkId).delete();
  }

  Future<void> deleteSubject(String uid, String subjectId) async {
    final subjectsRef = _collection(uid, 'subjects');
    final schoolworkRef = _collection(uid, 'schoolwork');
    final schoolwork = await schoolworkRef
        .where('subjectId', isEqualTo: subjectId)
        .get();
    const batchLimit = 499;

    if (schoolwork.docs.isEmpty) {
      await subjectsRef.doc(subjectId).delete();
      return;
    }

    for (var start = 0; start < schoolwork.docs.length; start += batchLimit) {
      final end = (start + batchLimit).clamp(0, schoolwork.docs.length);
      final batch = _firestore.batch();
      for (final doc in schoolwork.docs.sublist(start, end)) {
        batch.delete(doc.reference);
      }
      if (end == schoolwork.docs.length) {
        batch.delete(subjectsRef.doc(subjectId));
      }
      await batch.commit();
    }
  }

  Map<String, dynamic> _subjectToMap(SubjectItem subject) => {
    'code': subject.code,
    'name': subject.name,
    'instructor': subject.instructor,
    'statusText': subject.statusText,
  };

  SubjectItem _subjectFromMap(String id, Map<String, dynamic> data) =>
      SubjectItem(
        id: id,
        code: data['code'] as String,
        name: data['name'] as String,
        instructor: data['instructor'] as String,
        statusText: data['statusText'] as String? ?? 'Active',
        statusColor: StudyColors.onSurfaceVariant,
        badgeBgColor: StudyColors.primaryContainer,
        badgeTextColor: StudyColors.onPrimaryContainer,
      );

  Map<String, dynamic> _schoolworkToMap(SchoolworkItem item) => {
    'title': item.title,
    'subjectId': item.subjectId,
    'description': item.description,
    'dueDate': Timestamp.fromDate(item.dueDate),
    'dueHour': item.dueTime.hour,
    'dueMinute': item.dueTime.minute,
    'dueDisplay': item.dueDisplay,
    'priority': item.priority.name,
    'status': item.status.name,
    'reminderEnabled': item.reminderEnabled,
    'reminderOffset': item.reminderOffset,
  };

  SchoolworkItem _schoolworkFromMap(String id, Map<String, dynamic> data) {
    final dueDate = (data['dueDate'] as Timestamp).toDate();
    return SchoolworkItem(
      id: id,
      title: data['title'] as String,
      subjectId: data['subjectId'] as String,
      description: data['description'] as String,
      dueDate: dueDate,
      dueTime: TimeOfDay(
        hour: data['dueHour'] as int,
        minute: data['dueMinute'] as int,
      ),
      dueDisplay: data['dueDisplay'] as String,
      priority: SchoolworkPriority.values.byName(data['priority'] as String),
      status: SchoolworkStatus.values.byName(data['status'] as String),
      reminderEnabled: data['reminderEnabled'] as bool? ?? true,
      reminderOffset: data['reminderOffset'] as String? ?? '1 day before',
    );
  }
}

String firebaseAuthErrorMessage(FirebaseAuthException error) {
  switch (error.code) {
    case 'invalid-email':
      return 'Enter a valid email address.';
    case 'user-disabled':
      return 'This account has been disabled.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'The email or password is incorrect.';
    case 'email-already-in-use':
      return 'An account already exists for this email.';
    case 'weak-password':
      return 'Choose a stronger password (at least 6 characters).';
    case 'network-request-failed':
      return 'Check your internet connection and try again.';
    case 'operation-not-allowed':
      return 'This sign-in method is not enabled in Firebase Authentication.';
    default:
      return error.message ?? 'Authentication failed. Please try again.';
  }
}
