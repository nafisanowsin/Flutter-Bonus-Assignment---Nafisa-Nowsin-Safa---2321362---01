import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AddStudentsPage extends StatefulWidget {
  /// Pass a student to edit it; leave `null` to add a new one.
  final StudentModel? student;

  const AddStudentsPage({super.key, this.student});

  bool get isEditing => student != null;

  @override
  State<AddStudentsPage> createState() => _AddStudentsPageState();
}

class _AddStudentsPageState extends State<AddStudentsPage> {
  final formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController idController = TextEditingController();
  final TextEditingController cgpaController = TextEditingController();
  final TextEditingController disController = TextEditingController();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    if (s != null) {
      nameController.text = s.name;
      idController.text = s.id.toString();
      cgpaController.text = s.cgpa.toString();
      disController.text = s.department;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    idController.dispose();
    cgpaController.dispose();
    disController.dispose();
    super.dispose();
  }

  Future<void> _saveStudent() async {
    if (!formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final provider = context.read<StudentManagementProvider>();

    setState(() => _isSaving = true);

    final studentModel = StudentModel(
      docId: widget.student?.docId,
      id: int.parse(idController.text.trim()),
      name: nameController.text.trim(),
      department: disController.text.trim(),
      cgpa: double.parse(cgpaController.text.trim()),
    );

    try {
      if (widget.isEditing) {
        await provider.updateStudent(student: studentModel);
      } else {
        await provider.addStudent(student: studentModel);
      }

      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Student updated in Firestore'
                : 'Student saved to Firestore',
          ),
        ),
      );

      navigator.pop();
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Save failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Student' : 'Add Student'),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            foregroundColor: Colors.white,
            backgroundColor: Colors.pink,
          ),
          onPressed: _isSaving ? null : _saveStudent,
          child: _isSaving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(widget.isEditing ? 'Update Student' : 'Save Student'),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: nameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    label: const Text('Student Name'),
                    prefixIcon: const Icon(Icons.person, color: Colors.pink),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Name is required';
                    }
                    if (value.trim().length < 5) {
                      return 'Name must be at least 5 letters';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 10),
                TextFormField(
                  controller: idController,
                  textInputAction: TextInputAction.next,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    label: const Text('Student ID'),
                    prefixIcon:
                        const Icon(Icons.badge, color: Colors.pink),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty || int.tryParse(text) == null) {
                      return 'Enter a valid id';
                    }
                    if (text.length != 7) {
                      return 'Id must be 7 digits';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 10),
                TextFormField(
                  controller: cgpaController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    label: const Text('Student CGPA'),
                    prefixIcon: const Icon(Icons.numbers, color: Colors.pink),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) return 'CGPA is required';
                    final parsed = double.tryParse(text);
                    if (parsed == null) return 'Enter a valid number';
                    if (parsed < 0 || parsed > 4) {
                      return 'CGPA must be between 0.00 and 4.00';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 10),
                TextFormField(
                  controller: disController,
                  keyboardType: TextInputType.multiline,
                  maxLines: 5,
                  decoration: InputDecoration(
                    label: const Text('Student Info / Department'),
                    prefixIcon: const Icon(Icons.info, color: Colors.pink),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Department / info is required';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
