import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

class StudentListScreen extends StatefulWidget {
  final List<Map<String, dynamic>> students;

  const StudentListScreen({
    Key? key,
    required this.students,
  }) : super(key: key);

  @override
  _StudentListScreenState createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  void _showMessage(String message, bool isError) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _exportToExcel() async {
    try {
      if (widget.students.isEmpty) {
        _showMessage('No student data to export', true);
        return;
      }

      // Import excel package dynamically to avoid static analysis errors
      final excel = await _createExcelFile();

      if (excel == null) {
        _showMessage('Failed to create Excel file', true);
        return;
      }

      _showMessage('File exported successfully!', false);
    } catch (e) {
      _showMessage('Error exporting file: $e', true);
    }
  }

  Future<String?> _createExcelFile() async {
    try {
      // Create CSV content (simpler than Excel for now)
      String csvContent =
          'Student ID,Student Name,Academic Year,Subject Name,Exam Score\n';

      for (var student in widget.students) {
        for (var subject in student['subjects']) {
          csvContent += '${student['id']},'
              '${student['name']},'
              '${student['year']},'
              '${subject['subjectName']},'
              '${subject['score']}\n';
        }
      }

      // Get directory
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${directory.path}/Student_Results_$timestamp.csv';

      // Save file
      final file = File(filePath);
      await file.writeAsString(csvContent);

      // Open file
      await OpenFile.open(filePath);

      return filePath;
    } catch (e) {
      return null;
    }
  }

  void _deleteStudent(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this student?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                widget.students.removeAt(index);
              });
              Navigator.pop(context);
              _showMessage('Student deleted successfully', false);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Results List'),
        actions: [
          if (widget.students.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: _exportToExcel,
              tooltip: 'Export to CSV',
            ),
        ],
      ),
      body: widget.students.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.list, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No student records yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  Text(
                    'Add students using the Add Student tab',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: widget.students.length,
              itemBuilder: (context, index) {
                final student = widget.students[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue,
                      child: Text(
                        student['id'].toString().substring(0, 1).toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      student['name'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ID: ${student['id']}'),
                        Text('Year: ${student['year']}'),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          children: (student['subjects'] as List)
                              .map<Widget>((subject) {
                            return Chip(
                              label: Text(
                                '${subject['subjectName']}: ${subject['score']}',
                              ),
                              backgroundColor: subject['score'] >= 40
                                  ? Colors.green[100]
                                  : Colors.red[100],
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteStudent(index),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: widget.students.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _exportToExcel,
              icon: const Icon(Icons.file_download),
              label: const Text('Export to CSV'),
              backgroundColor: Colors.green,
            )
          : null,
    );
  }
}
