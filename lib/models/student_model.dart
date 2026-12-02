import 'package:cloud_firestore/cloud_firestore.dart';

class StudentModel {
  /// Firestore document id. `null` until the document is created.
  final String? docId;

  final int id;
  final String name;
  final String department;
  final double cgpa;

  StudentModel({
    this.docId,
    required this.id,
    required this.name,
    required this.department,
    required this.cgpa,
  });

  /// Build a model from a Firestore document snapshot.
  factory StudentModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? <String, dynamic>{};
    return StudentModel(
      docId: snapshot.id,
      id: (data['id'] as num?)?.toInt() ?? 0,
      name: data['name'] as String? ?? '',
      department: data['department'] as String? ?? '',
      cgpa: (data['cgpa'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Build a model from a raw map (used together with a document id).
  factory StudentModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    return StudentModel(
      docId: documentId,
      id: (map['id'] as num?)?.toInt() ?? 0,
      name: map['name'] as String? ?? '',
      department: map['department'] as String? ?? '',
      cgpa: (map['cgpa'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Fields that are written to Firestore.
  /// (`docId` is the document key, so it is never stored inside the document.)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'department': department,
      'cgpa': cgpa,
    };
  }

  StudentModel copyWith({
    String? docId,
    int? id,
    String? name,
    String? department,
    double? cgpa,
  }) {
    return StudentModel(
      docId: docId ?? this.docId,
      id: id ?? this.id,
      name: name ?? this.name,
      department: department ?? this.department,
      cgpa: cgpa ?? this.cgpa,
    );
  }

  @override
  String toString() {
    return "docId: $docId | ID: $id , name: $name, dis: $department , CGPA: $cgpa ";
  }
}
