import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StudentModel', () {
    test('toMap produces the expected Firestore fields', () {
      final student = StudentModel(
        id: 2301234,
        name: 'Ayon Das',
        department: 'CSE',
        cgpa: 3.75,
      );

      final map = student.toMap();

      expect(map['id'], 2301234);
      expect(map['name'], 'Ayon Das');
      expect(map['department'], 'CSE');
      expect(map['cgpa'], 3.75);
      // docId must NOT be written into the document body
      expect(map.containsKey('docId'), isFalse);
    });

    test('fromMap round-trips a StudentModel', () {
      final map = <String, dynamic>{
        'id': 2301234,
        'name': 'Ayon Das',
        'department': 'CSE',
        'cgpa': 3.75,
      };

      final student = StudentModel.fromMap(map, documentId: 'abc123');

      expect(student.docId, 'abc123');
      expect(student.id, 2301234);
      expect(student.name, 'Ayon Das');
      expect(student.department, 'CSE');
      expect(student.cgpa, 3.75);
    });

    test('fromMap tolerates missing fields', () {
      final student = StudentModel.fromMap(<String, dynamic>{});

      expect(student.id, 0);
      expect(student.name, '');
      expect(student.department, '');
      expect(student.cgpa, 0.0);
    });

    test('copyWith only replaces provided fields', () {
      final original = StudentModel(
        docId: 'abc',
        id: 1,
        name: 'Ayon Das',
        department: 'CSE',
        cgpa: 3.5,
      );

      final updated = original.copyWith(cgpa: 4.0);

      expect(updated.docId, 'abc');
      expect(updated.name, 'Ayon Das');
      expect(updated.cgpa, 4.0);
    });
  });
}
