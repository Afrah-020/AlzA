import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileForm extends StatefulWidget {
  final String role;
  const ProfileForm({Key? key, required this.role}) : super(key: key);

  @override
  _ProfileFormState createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  XFile? _image;
  bool _isLoading = false;

  List<String> dropdownList = [];
  String? selectedValue;

  @override
  void initState() {
    super.initState();
    _fetchDropdownData();
    _loadUserData();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _dobController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final userData = await FirebaseFirestore.instance
            .collection(widget.role)
            .doc(user.uid)
            .get();

        if (userData.exists) {
          setState(() {
            _firstNameController.text = userData.data()?['firstName'] ?? '';
            _lastNameController.text = userData.data()?['lastName'] ?? '';
            _dobController.text = userData.data()?['dateOfBirth'] ?? '';
            _addressController.text = userData.data()?['address'] ?? '';
          });
        }
      }
    } catch (e) {
      _showErrorSnackBar('Error loading profile: ${e.toString()}');
    }
  }

  Future<void> _fetchDropdownData() async {
    try {
      String collectionName = widget.role == 'patient' ? 'doctors' : 'patients';
      final snapshot =
          await FirebaseFirestore.instance.collection(collectionName).get();

      setState(() {
        dropdownList = snapshot.docs
            .map((doc) => doc['email'] as String)
            .where((email) => email.isNotEmpty)
            .toList();
      });
    } catch (e) {
      _showErrorSnackBar('Error fetching data: ${e.toString()}');
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    try {
      final DateTime? pickedDate = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(1900),
        lastDate: DateTime.now(),
      );
      if (pickedDate != null) {
        setState(() {
          _dobController.text =
              '${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}';
        });
      }
    } catch (e) {
      _showErrorSnackBar('Error selecting date: ${e.toString()}');
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('No authenticated user found');

      final userData = {
        'firstName': _firstNameController.text,
        'lastName': _lastNameController.text,
        'dateOfBirth': _dobController.text,
        'address': _addressController.text,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection('${widget.role}s')
          .doc(user.uid)
          .set(userData, SetOptions(merge: true));

      _showSuccessSnackBar('Profile updated successfully');
      Navigator.pushNamed(context, '/${widget.role}dashboard');
    } catch (e) {
      _showErrorSnackBar('Error updating profile: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    setState(() {
      _image = pickedFile;
    });
  }

  Widget _buildFormField({
    required String label,
    required TextEditingController controller,
    bool required = true,
    bool readOnly = false,
    int maxLines = 1,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        maxLines: maxLines,
        onTap: onTap,
        validator: (value) => required && (value == null || value.isEmpty)
            ? '$label is required'
            : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage:
                      _image != null ? FileImage(File(_image!.path)) : null,
                  child:
                      _image == null ? Icon(Icons.camera_alt, size: 50) : null,
                ),
              ),
              const SizedBox(height: 30),
              _buildFormField(
                  label: 'First Name', controller: _firstNameController),
              _buildFormField(
                  label: 'Last Name', controller: _lastNameController),
              _buildFormField(
                  label: 'Date of Birth',
                  controller: _dobController,
                  readOnly: true,
                  onTap: () => _selectDate(context)),
              _buildFormField(
                  label: 'Address',
                  controller: _addressController,
                  maxLines: 3),
              const SizedBox(height: 40),
              ElevatedButton(
                  onPressed: _isLoading ? null : _updateProfile,
                  child: Text('Submit')),
            ],
          ),
        ),
      ),
    );
  }
}
