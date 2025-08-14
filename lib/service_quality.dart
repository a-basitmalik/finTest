import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class ServiceQualityScreen extends StatefulWidget {
  const ServiceQualityScreen({Key? key}) : super(key: key);

  @override
  _ServiceQualityScreenState createState() => _ServiceQualityScreenState();
}

class _ServiceQualityScreenState extends State<ServiceQualityScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController =
  TextEditingController(text: "Shawaiz Khan");
  final TextEditingController _mobileController =
  TextEditingController(text: "03020493304");
  final TextEditingController _emailController =
  TextEditingController(text: "shawaizk558@gmail.com");
  final TextEditingController _ticketNoController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String? _selectedType;
  final List<String> _types = ['Station', 'Train', 'Other'];

  String? _selectedTrainIssue;
  final List<String> _trainIssues = [
    'Train delay',
    'Train cleanliness',
    'Staff behavior',
    'Safety issues onboard',
    'Lost & found items',
    'Other',
  ];

  String? _selectedStationIssue;
  final List<String> _stationIssues = [
    'Cleanliness of station',
    'Facilities (waiting rooms, toilets)',
    'Staff behavior at station',
    'Security issues',
    'Other',
  ];

  List<PlatformFile> _selectedFiles = [];
  static const int maxTotalFileSize = 10 * 1024 * 1024;

  int get totalSelectedFileSize {
    int total = 0;
    for (final f in _selectedFiles) {
      total += f.size;
    }
    return total;
  }

  Future<void> _pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );
    if (result != null) {
      List<PlatformFile> files = result.files;

      if (_selectedFiles.length + files.length > 5) {
        _showMessage('You can upload up to 5 images only.');
        return;
      }

      int newFilesSize = 0;
      for (var f in files) newFilesSize += f.size;

      if (totalSelectedFileSize + newFilesSize > maxTotalFileSize) {
        _showMessage('Total attachments size cannot exceed 10 MB.');
        return;
      }

      setState(() {
        _selectedFiles.addAll(files);
      });
    }
  }

  void _removeFile(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
    });
  }

  Future<void> _submitComplaint() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedType == null) {
      _showMessage('Please select a complaint type.');
      return;
    }

    if (_selectedType == 'Train' && _selectedTrainIssue == null) {
      _showMessage('Please select a train issue.');
      return;
    }

    if (_selectedType == 'Station' && _selectedStationIssue == null) {
      _showMessage('Please select a station issue.');
      return;
    }

    try {
      _showMessage('Submitting complaint... Please wait');

      // Upload attachments to Firebase Storage
      List<String> attachmentUrls = [];
      for (var file in _selectedFiles) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('complaint_attachments')
            .child(DateTime.now().millisecondsSinceEpoch.toString() +
            "_" +
            file.name);
        await ref.putFile(File(file.path!));
        String downloadUrl = await ref.getDownloadURL();
        attachmentUrls.add(downloadUrl);
      }

      // Save complaint to Firestore
      await FirebaseFirestore.instance.collection('complaints').add({
        'ticketNo': _ticketNoController.text.trim(),
        'name': _nameController.text.trim(),
        'mobile': _mobileController.text.trim(),
        'email': _emailController.text.trim(),
        'type': _selectedType,
        'trainIssue': _selectedTrainIssue,
        'stationIssue': _selectedStationIssue,
        'description': _descriptionController.text.trim(),
        'attachments': attachmentUrls,
        'timestamp': FieldValue.serverTimestamp(),
      });

      _showMessage('Complaint submitted successfully!');

      // Reset form
      _formKey.currentState!.reset();
      setState(() {
        _selectedFiles.clear();
        _selectedType = null;
        _selectedTrainIssue = null;
        _selectedStationIssue = null;
      });
    } catch (e) {
      _showMessage('Error submitting complaint: $e');
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.green.shade700),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: Colors.green.shade700, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: Colors.green.shade900, width: 2.5),
      ),
      prefixIcon: Icon(icon, color: const Color(0xFF006D5B)),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF006D5B),
      body: Stack(
        children: [
          Positioned(
            top: 5,
            left: 8,
            child: SafeArea(
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          Positioned(
            top: 60,
            left: 16,
            right: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Submit',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: size.width * 0.07,
                    fontWeight: FontWeight.bold,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  'Your Complaints',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: size.width * 0.05,
                    fontWeight: FontWeight.bold,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 10,
            right: 16,
            child: SizedBox(
              height: size.width * 0.30,
              width: size.width * 0.30,
              child: Image.asset(
                'assets/images/railway_logo-removebg.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          Positioned.fill(
            top: 130,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius:
                BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Ticket Information',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF006D5B))),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _ticketNoController,
                          decoration: _inputDecoration(
                            label: 'Ticket No (optional)',
                            icon: Icons.confirmation_number,
                          ),
                        ),
                        const SizedBox(height: 28),
                        const Text('Passenger Information',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF006D5B))),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _nameController,
                          decoration: _inputDecoration(
                            label: 'Full Name',
                            icon: Icons.person,
                          ),
                          validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Enter your name' : null,
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _mobileController,
                          keyboardType: TextInputType.phone,
                          decoration: _inputDecoration(
                            label: 'Mobile Number',
                            icon: Icons.phone,
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Enter mobile number';
                            }
                            if (!RegExp(r'^\d{11}$').hasMatch(v.trim())) {
                              return 'Enter valid 11-digit number';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _inputDecoration(
                            label: 'Email Address',
                            icon: Icons.email,
                          ),
                          validator: (v) =>
                          v != null && v.contains('@') ? null : 'Enter valid email',
                        ),
                        const SizedBox(height: 28),
                        const Text('Complaint Information',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF006D5B))),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _selectedType,
                          items: _types
                              .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(e, style: const TextStyle(fontWeight: FontWeight.w600)),
                          ))
                              .toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedType = val;
                              if (_selectedType != 'Train') _selectedTrainIssue = null;
                              if (_selectedType != 'Station') _selectedStationIssue = null;
                            });
                          },
                          decoration: _inputDecoration(
                            label: 'Select Type',
                            icon: Icons.category,
                          ),
                          validator: (v) => v == null ? 'Please select a type' : null,
                        ),
                        if (_selectedType == 'Train') ...[
                          const SizedBox(height: 18),
                          DropdownButtonFormField<String>(
                            value: _selectedTrainIssue,
                            items: _trainIssues
                                .map((issue) => DropdownMenuItem(
                              value: issue,
                              child: Text(issue,
                                  style: const TextStyle(fontWeight: FontWeight.w600)),
                            ))
                                .toList(),
                            onChanged: (val) {
                              setState(() {
                                _selectedTrainIssue = val;
                              });
                            },
                            decoration: _inputDecoration(
                              label: 'Select Train Issue',
                              icon: Icons.train,
                            ),
                            validator: (val) {
                              if (_selectedType == 'Train' && val == null) {
                                return 'Please select a train issue';
                              }
                              return null;
                            },
                          ),
                        ],
                        if (_selectedType == 'Station') ...[
                          const SizedBox(height: 18),
                          DropdownButtonFormField<String>(
                            value: _selectedStationIssue,
                            items: _stationIssues
                                .map((issue) => DropdownMenuItem(
                              value: issue,
                              child: Text(issue,
                                  style: const TextStyle(fontWeight: FontWeight.w600)),
                            ))
                                .toList(),
                            onChanged: (val) {
                              setState(() {
                                _selectedStationIssue = val;
                              });
                            },
                            decoration: _inputDecoration(
                              label: 'Select Station Issue',
                              icon: Icons.location_city,
                            ),
                            validator: (val) {
                              if (_selectedType == 'Station' && val == null) {
                                return 'Please select a station issue';
                              }
                              return null;
                            },
                          ),
                        ],
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 6,
                          maxLength: 3000,
                          decoration: _inputDecoration(
                            label: 'Description (max 500 words)',
                            icon: Icons.description,
                          ).copyWith(
                            alignLabelWithHint: true,
                            contentPadding:
                            const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Please enter description';
                            }
                            if (v.trim().length > 3000) {
                              return 'Description too long';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        const Text('Attachments (optional)',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF006D5B),
                                fontSize: 16)),
                        const SizedBox(height: 4),
                        const Text(
                          'You can upload up to 5 images (jpg, jpeg, png). Max total size: 10MB.',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        const SizedBox(height: 8),
                        if (_selectedFiles.isNotEmpty)
                          SizedBox(
                            height: 100,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: _selectedFiles.length,
                              itemBuilder: (context, index) {
                                final file = _selectedFiles[index];
                                return Stack(
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 8),
                                      width: 100,
                                      height: 100,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 6,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                        image: DecorationImage(
                                          image: FileImage(File(file.path!)),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 2,
                                      right: 2,
                                      child: GestureDetector(
                                        onTap: () => _removeFile(index),
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            color: Colors.black54,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.close,
                                              color: Colors.white, size: 20),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: _selectedFiles.length >= 5 ? null : _pickFiles,
                          child: Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.green.shade700,
                                width: 2,
                                style: BorderStyle.solid,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Icon(Icons.add, size: 48, color: Colors.green.shade700),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _submitComplaint,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF006D5B),
                              foregroundColor: Colors.white,
                              textStyle: const TextStyle(fontSize: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              elevation: 6,
                            ),
                            child: const Text('Submit Complaint'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
