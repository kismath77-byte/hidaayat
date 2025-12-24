import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// --- User Profile Model (Shared between dashboard and dialog) ---
class UserProfileModel {
  final String uid;
  final String email;
  String displayName;
  String mobileNumber;
  String address;
  String photoURL; // <--- NEW: Field for the Firebase Storage image URL

  UserProfileModel({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.mobileNumber,
    required this.address,
    required this.photoURL, // <--- NEW
  });

  // Factory to create model from Firebase/Firestore data
  factory UserProfileModel.fromFirestore(
    User user,
    Map<String, dynamic>? data,
  ) {
    return UserProfileModel(
      uid: user.uid,
      email: user.email ?? 'N/A',
      displayName: data?['displayName'] ?? user.displayName ?? 'New User',
      mobileNumber: data?['mobileNumber'] ?? 'Not Set',
      address: data?['address'] ?? 'Not Set',
      photoURL:
          data?['photoURL'] ??
          user.photoURL ??
          '', // <--- NEW: Read from Firestore or Firebase Auth, default to empty string
    );
  }

  // Converts editable fields back to a map for Firestore update
  Map<String, dynamic> toFirestoreUpdateMap() {
    return {
      'displayName': displayName,
      'mobileNumber': mobileNumber,
      'address': address,
      // photoURL is typically updated via a separate function that handles file upload to Storage
    };
  }
}

class EditProfileDialog extends StatefulWidget {
  final UserProfileModel userProfile;
  final Function(UserProfileModel updatedProfile) onProfileUpdated;

  const EditProfileDialog({
    Key? key,
    required this.userProfile,
    required this.onProfileUpdated,
  }) : super(key: key);

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  bool _isLoading = false;

  final Color _primaryBrandColor = const Color.fromARGB(255, 24, 120, 115);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.userProfile.displayName,
    );
    _phoneController = TextEditingController(
      text: widget.userProfile.mobileNumber,
    );
    _addressController = TextEditingController(
      text: widget.userProfile.address,
    );
    print("INIT EDIT");
    print("photoURL :: ${widget.userProfile.photoURL}");
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {Color backgroundColor = Colors.red}) {
    // Check if the widget is mounted before showing SnackBar
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: backgroundColor),
      );
    }
  }

  Future<void> _saveChanges() async {
    setState(() {
      _isLoading = true;
    });

    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showSnackBar('Authentication error: User not logged in.');
      setState(() => _isLoading = false);
      return;
    }

    // 1. Prepare data for update
    final updatedProfile = UserProfileModel(
      uid: widget.userProfile.uid,
      email: widget.userProfile.email,
      displayName: _nameController.text.trim(),
      mobileNumber: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      photoURL: widget.userProfile.photoURL, // Keep existing photoURL
    );

    try {
      // 2. Update Firebase Auth display name
      await user.updateDisplayName(updatedProfile.displayName);

      print("USER ID >>> ::: ${user.uid}");
      // 3. Update Firestore document (using the same collection path as in dashboard)
      final userDocRef = FirebaseFirestore.instance
          // .collection('artifacts')
          // .doc('default-app-id') // Replace with __app_id variable if available
          .collection('users')
          .doc(user.uid);
      // .collection('user_data')
      // .doc('profile');

      print(updatedProfile.toFirestoreUpdateMap());
      await userDocRef.set(
        updatedProfile.toFirestoreUpdateMap(),
        // SetOptions(merge: true),
      );

      // 4. Notify parent widget (dashboard) of the successful update
      widget.onProfileUpdated(updatedProfile);

      _showSnackBar(
        'Profile updated successfully!',
        backgroundColor: Colors.green,
      );
      if (mounted) {
        Navigator.of(context).pop(); // Close the dialog
      }
    } catch (e) {
      _showSnackBar('Failed to update profile: $e');
      print('Firestore/Auth Update Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profile'),
      content: SingleChildScrollView(
        child: Form(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Email (Read-Only)
              _buildReadOnlyField(
                label: 'Email',
                value: widget.userProfile.email,
              ),
              const SizedBox(height: 16),

              // Display Name (Editable)
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Phone Number (Editable)
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Address (Editable)
              TextFormField(
                controller: _addressController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: Colors.grey.shade700)),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveChanges,
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryBrandColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child:
              _isLoading
                  ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                  : const Text('Save Changes'),
        ),
      ],
    );
  }

  // Utility widget for non-editable fields
  Widget _buildReadOnlyField({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey.shade300),
          ),
          width: double.infinity,
          child: Text(
            value,
            style: TextStyle(
              color: Colors.grey.shade800,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }
}
