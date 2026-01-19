import 'package:flutter/material.dart';

class InputScreen extends StatefulWidget {
  final Function(Map<String, dynamic>) onStudentAdded;

  const InputScreen({Key? key, required this.onStudentAdded}) : super(key: key);

  @override
  _InputScreenState createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();

  final List<Map<String, TextEditingController>> _subjectControllers = [
    {
      'subject': TextEditingController(),
      'score': TextEditingController(),
    }
  ];

  void _showMessage(String message, bool isError) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  void _addSubjectField() {
    setState(() {
      _subjectControllers.add({
        'subject': TextEditingController(),
        'score': TextEditingController(),
      });
    });
  }

  void _removeSubjectField(int index) {
    if (_subjectControllers.length > 1) {
      _subjectControllers[index]['subject']!.dispose();
      _subjectControllers[index]['score']!.dispose();
      setState(() {
        _subjectControllers.removeAt(index);
      });
    }
  }

  void _saveStudent() {
    if (_formKey.currentState!.validate()) {
      try {
        // Validate all subjects
        for (var controller in _subjectControllers) {
          if (controller['subject']!.text.isEmpty) {
            throw Exception('Please enter subject name for all subjects');
          }
          final score = int.tryParse(controller['score']!.text);
          if (score == null || score < 0 || score > 100) {
            throw Exception(
                'Please enter valid score (0-100) for all subjects');
          }
        }

        // Create subject list
        List<Map<String, dynamic>> subjects = [];
        for (var controller in _subjectControllers) {
          subjects.add({
            'subjectName': controller['subject']!.text,
            'score': int.parse(controller['score']!.text),
          });
        }

        // Create student object
        Map<String, dynamic> student = {
          'id': _idController.text,
          'name': _nameController.text,
          'year': _yearController.text,
          'subjects': subjects,
        };

        // Add student
        widget.onStudentAdded(student);

        // Clear form
        _idController.clear();
        _nameController.clear();
        _yearController.clear();
        for (var controller in _subjectControllers) {
          controller['subject']!.clear();
          controller['score']!.clear();
        }

        _showMessage('Student added successfully!', false);
      } catch (e) {
        _showMessage(e.toString(), true);
      }
    }
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _yearController.dispose();
    for (var controller in _subjectControllers) {
      controller['subject']!.dispose();
      controller['score']!.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Student Results'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Student ID
              TextFormField(
                controller: _idController,
                decoration: const InputDecoration(
                  labelText: 'Student ID',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter student ID';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Student Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Student Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter student name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Academic Year
              TextFormField(
                controller: _yearController,
                decoration: const InputDecoration(
                  labelText: 'Academic Year (e.g., 2023-2024)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter academic year';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Subjects Section
              const Text(
                'Subjects & Scores',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              // Subjects List
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _subjectControllers.length,
                itemBuilder: (context, index) {
                  return _buildSubjectRow(index);
                },
              ),

              // Add Subject Button
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: ElevatedButton.icon(
                  onPressed: _addSubjectField,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Another Subject'),
                ),
              ),

              // Save Button
              ElevatedButton(
                onPressed: _saveStudent,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text(
                  'Save Student',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectRow(int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _subjectControllers[index]['subject'],
                    decoration: const InputDecoration(
                      labelText: 'Subject Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _subjectControllers[index]['score'],
                    decoration: const InputDecoration(
                      labelText: 'Score (0-100)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                if (_subjectControllers.length > 1)
                  IconButton(
                    icon: const Icon(Icons.remove_circle, color: Colors.red),
                    onPressed: () => _removeSubjectField(index),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
