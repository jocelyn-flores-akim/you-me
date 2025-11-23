import 'package:flutter/material.dart';
import 'package:you/service/auth/auth_service.dart';
import 'package:you/service/profile_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _auth = AuthService();
  final ProfileService _profileService = ProfileService();

  final TextEditingController _nameController = TextEditingController();
  String? _photoUrl;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = _auth.getCurrentUser();
    if (user == null) return;
    final profile = await _profileService.getUser(user.uid);
    if (profile != null) {
      _nameController.text = profile.displayName ?? '';
      setState(() { _photoUrl = profile.photoUrl; });
    }
  }

  Future<void> _pickAndUpload() async {
    final user = _auth.getCurrentUser();
    if (user == null) return;
    setState(() { _loading = true; });
    final url = await _profileService.pickAndUploadProfileImage(user.uid);
    if (url != null) {
      await _profileService.updateProfile(user.uid, photoUrl: url);
      setState(() { _photoUrl = url; });
    }
    setState(() { _loading = false; });
  }

  Future<void> _save() async {
    final user = _auth.getCurrentUser();
    if (user == null) return;
    setState(() { _loading = true; });
    await _profileService.updateProfile(user.uid, displayName: _nameController.text.trim());
    setState(() { _loading = false; });
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil mis à jour')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickAndUpload,
              child: CircleAvatar(
                radius: 48,
                backgroundImage: _photoUrl != null && _photoUrl!.isNotEmpty ? NetworkImage(_photoUrl!) : null,
                child: _photoUrl == null || _photoUrl!.isEmpty ? const Icon(Icons.person, size: 48) : null,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nom affiché'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loading ? null : _save,
              child: _loading ? const CircularProgressIndicator() : const Text('Enregistrer'),
            )
          ],
        ),
      ),
    );
  }
}
