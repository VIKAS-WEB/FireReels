import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'LoginScreen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isUploading = false; 

  // --- Bottom Sheet ---
  void _showImageSourceActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text("Select Profile Picture", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.orange),
              title: const Text('Camera', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _pickAndUploadImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.redAccent),
              title: const Text('Gallery', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _pickAndUploadImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  // --- Upload Logic ---
  Future<void> _pickAndUploadImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(source: source, imageQuality: 50);

      // Har baar fresh user fetch karo
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (pickedFile == null || currentUser == null) return;

      setState(() => _isUploading = true);

      File imageFile = File(pickedFile.path);
      String uid = currentUser.uid;

      Reference ref = FirebaseStorage.instance.ref().child('profilePics').child('$uid.jpg');
      await ref.putFile(imageFile);
      String downloadUrl = await ref.getDownloadURL();

      await currentUser.updatePhotoURL(downloadUrl);
      
      await FirebaseFirestore.instance.collection('users').doc(uid).set(
        {'profilePic': downloadUrl}, 
        SetOptions(merge: true) 
      );

      // Backend se fresh data reload karo
      await currentUser.reload();
      
      // Screen ko refresh karo nayi photo ke sath
      setState(() => _isUploading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture updated successfully! 🔥'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      setState(() => _isUploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error uploading image: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ MAGIC FIX: Har baar screen refresh hone par NAYA data aayega!
    final User? currentUser = FirebaseAuth.instance.currentUser;

    String loginTime = "N/A";
    if (currentUser?.metadata.lastSignInTime != null) {
      loginTime = DateFormat('dd MMM yyyy, hh:mm a').format(currentUser!.metadata.lastSignInTime!);
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned(
            top: -100, right: -100,
            child: Container(
              width: 300, height: 300,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.red.withOpacity(0.15)),
            ),
          ),
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                children: [
                  const SizedBox(height: 80),
                  // Yahan hum currentUser pass kar rahe hain
                  _buildProfileHeader(currentUser?.displayName ?? "Fire User", currentUser?.photoURL),
                  const SizedBox(height: 40),
                  _buildInfoTile("Email Address", currentUser?.email ?? "Not Available", Icons.email_outlined),
                  _buildInfoTile("Last Login", loginTime, Icons.access_time_rounded),
                  _buildInfoTile("App Version", "1.0.2 (Beta)", Icons.info_outline),
                  const SizedBox(height: 50),
                  _buildLogoutButton(context),
                  const SizedBox(height: 20),
                  const Text("Made By Vikas Sharma", style: TextStyle(color: Colors.white24, fontSize: 12)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(String name, String? photoUrl) {
    // Cache bust karne ke liye timestamp add kiya (taaki hamesha fresh photo load ho)
    String? uniquePhotoUrl = photoUrl != null ? "$photoUrl&v=${DateTime.now().millisecondsSinceEpoch}" : null;

    return Column(
      children: [
        GestureDetector(
          onTap: () => _showImageSourceActionSheet(context),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [Colors.orange, Colors.red, Colors.deepPurple]),
                ),
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.black,
                  // Yahan fresh photo set hogi
                  backgroundImage: uniquePhotoUrl != null ? NetworkImage(uniquePhotoUrl) : null,
                  child: uniquePhotoUrl == null 
                      ? const Icon(Icons.person, size: 60, color: Colors.white) 
                      : null,
                ),
              ),
              if (_isUploading)
                Container(
                  width: 110, height: 110,
                  decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), shape: BoxShape.circle),
                  child: const CircularProgressIndicator(color: Colors.orangeAccent),
                ),
              Positioned(
                bottom: 0, right: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle, border: Border.all(color: Colors.black, width: 2)),
                  child: const Icon(Icons.edit, color: Colors.white, size: 16),
                ),
              )
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(name.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        const SizedBox(height: 5),
        // Container(
        //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        //   decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.orange.withOpacity(0.3))),
        //   child: const Text("PRO DEVELOPER", style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
        // ),
      ],
    );
  }

  Widget _buildInfoTile(String title, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white.withOpacity(0.1))),
      child: Row(
        children: [
          Icon(icon, color: Colors.orangeAccent, size: 24),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white38, fontSize: 12)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity, height: 55,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: const LinearGradient(colors: [Colors.orange, Colors.red]),
          boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
            if (context.mounted) {
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
            }
          },
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.logout_rounded, color: Colors.white), SizedBox(width: 10), Text("LOGOUT ACCOUNT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1))]),
        ),
      ),
    );
  }
}