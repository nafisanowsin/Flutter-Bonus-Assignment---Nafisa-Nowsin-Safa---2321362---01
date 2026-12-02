import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class StudentManagementProvider with ChangeNotifier {
  /// Collection: /students/{docId}
  final CollectionReference<Map<String, dynamic>> _studentsCollection =
      FirebaseFirestore.instance.collection('students');

  // ---------------------------------------------------------------------------
  // READ (real time)
  // ---------------------------------------------------------------------------

  /// Cached so `StreamBuilder` does not re-subscribe on every rebuild.
  late final Stream<List<StudentModel>> _studentsStream =
      _studentsCollection.snapshots().map((QuerySnapshot<Map<String, dynamic>> snapshot) {
    final students = snapshot.docs
        .map((DocumentSnapshot<Map<String, dynamic>> doc) =>
            StudentModel.fromSnapshot(doc))
        .toList();

    // Oldest first (by numeric student id) so newly added rows appear at the end.
    students.sort((a, b) => a.id.compareTo(b.id));
    return students;
  });

  /// Live list of students from Firestore.
  Stream<List<StudentModel>> get studentsStream => _studentsStream;

  /// One-shot fetch (used e.g. if you ever need a Future-based read).
  Future<List<StudentModel>> getStudentsOnce() async {
    final snapshot = await _studentsCollection.get();
    return snapshot.docs
        .map((doc) => StudentModel.fromSnapshot(doc))
        .toList();
  }

  // ---------------------------------------------------------------------------
  // CREATE
  // ---------------------------------------------------------------------------

  Future<void> addStudent({required StudentModel student}) async {
    try {
      final docRef = await _studentsCollection.add({
        ...student.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('----------------------------');
      debugPrint('Added student: ${student.name} -> ${docRef.id}');
      debugPrint('----------------------------');

      notifyListeners();
    } on FirebaseException catch (e) {
      debugPrint('addStudent failed: ${e.code} :: ${e.message}');
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // UPDATE
  // ---------------------------------------------------------------------------

  Future<void> updateStudent({required StudentModel student}) async {
    if (student.docId == null || student.docId!.isEmpty) {
      throw ArgumentError('Cannot update a student without a docId.');
    }

    try {
      await _studentsCollection.doc(student.docId).update({
        ...student.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('Updated student: ${student.docId}');
      notifyListeners();
    } on FirebaseException catch (e) {
      debugPrint('updateStudent failed: ${e.code} :: ${e.message}');
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // DELETE
  // ---------------------------------------------------------------------------

  Future<void> deleteStudent(String docId) async {
    try {
      await _studentsCollection.doc(docId).delete();
      debugPrint('Deleted student: $docId');
      notifyListeners();
    } on FirebaseException catch (e) {
      debugPrint('deleteStudent failed: ${e.code} :: ${e.message}');
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers kept from the class demo
  // ---------------------------------------------------------------------------

  Future<void> printStudentList() async {
    final students = await getStudentsOnce();
    for (final s in students) {
      debugPrint(s.toString());
    }
    debugPrint('Total: ${students.length}');
  }
}
