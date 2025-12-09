// pages/profile_page.dart → VERSION CORRIGÉE POUR BOTTOM NAVIGATION BAR
import 'package:flutter/material.dart';
import 'package:you/service/auth/auth_service.dart';
import 'dart:io';
import 'package:you/service/profile_service.dart';
import 'package:you/service/upload_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:you/service/local_profile_cache_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _auth = AuthService();
  final ProfileService _profileService = ProfileService();
  final LocalProfileCacheService _cacheService = LocalProfileCacheService();

  final TextEditingController _nameController = TextEditingController();
  String? _photoUrl;
  String? _localPhotoPath;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = _auth.getCurrentUser();
    if (user == null) return;

    // 1. Tenter de charger depuis le cache local pour affichage immédiat hors-ligne
    final cached = await _cacheService.loadProfile(user.uid);
    if (cached != null && mounted) {
      setState(() {
        _nameController.text = (cached['displayName'] as String?) ?? '';
        _photoUrl = cached['photoUrl'] as String?;
      });
    }

    // 2. Charger depuis Firebase pour rafraîchir les données quand réseau dispo
    final profile = await _profileService.getUser(user.uid);
    if (!mounted || profile == null) return;

    setState(() {
      _nameController.text = profile.displayName ?? '';
      _photoUrl = profile.photoUrl;
    });

    // 3. Mettre le profil à jour dans le cache local
    await _cacheService.saveProfile(
      user.uid,
      displayName: profile.displayName,
      photoUrl: profile.photoUrl,
      email: user.email,
    );
  }

  Future<void> _pickAndUpload() async {
    final user = _auth.getCurrentUser();
    if (user == null) return;
    if (mounted) {
      setState(() { _loading = true; });
    }
    // Pick image locally so we can show immediate preview
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (!mounted) return;
    if (picked == null) {
      if (mounted) {
        setState(() { _loading = false; });
      }
      return;
    }

    // show local preview
    if (mounted) {
      setState(() {
        _localPhotoPath = picked.path;
      });
    }

    try {
      // Upload file and get URL
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename = 'profile_${timestamp}_${picked.name}';
      final uploadPath = 'profile_images/${user.uid}/$filename';
      final url = await UploadService(useLocal: true).uploadFilePath(picked.path, uploadPath);

      await _profileService.updateProfile(user.uid, photoUrl: url);
      await _cacheService.saveProfile(
        user.uid,
        displayName: _nameController.text.trim(),
        photoUrl: url,
        email: user.email,
      );
      if (!mounted) return;
      if (mounted) {
        setState(() {
          _photoUrl = url;
          _localPhotoPath = null;
        });
      }
    } catch (e) {
      // keep local preview but show error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur upload: $e')));
      }
    }
    if (mounted) {
      setState(() { _loading = false; });
    }
  }

  Future<void> _save() async {
    final user = _auth.getCurrentUser();
    if (user == null) return;
    if (!mounted) return;
    if (mounted) {
      setState(() { _loading = true; });
    }
    try {
      // Build update map: always include displayName, include photoUrl only if it was set
      final displayName = _nameController.text.trim();

      if (displayName.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Le nom ne peut pas être vide')),
          );
        }
        if (!mounted) return;
        if (mounted) {
          setState(() { _loading = false; });
        }
        return;
      }
      final updates = <String, String?>{};
      updates['displayName'] = displayName;
      // Only update photoUrl if it was actually set (not null and not empty)
      if (_photoUrl != null && _photoUrl!.isNotEmpty) {
        updates['photoUrl'] = _photoUrl;
      }
      
      await _profileService.updateProfile(user.uid, displayName: displayName);
      // If photoUrl was changed, update it separately
      if (_photoUrl != null && _photoUrl!.isNotEmpty) {
        await _profileService.updateProfile(user.uid, photoUrl: _photoUrl);
      }
      
      // Mettre à jour le cache local
      await _cacheService.saveProfile(
        user.uid,
        displayName: displayName,
        photoUrl: _photoUrl,
        email: user.email,
      );

      // Reload profile from RTDB to ensure UI reflects the saved data
      await _loadProfile();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil mis à jour')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la sauvegarde: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() { _loading = false; });
      }
    }
  }

  Future<void> _confirmAndDeleteAccount() async {
    final user = _auth.getCurrentUser();
    if (user == null || !mounted) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer mon compte ?'),
        content: const Text(
          'Cette action est irréversible. Votre profil, vos messages et vos données associées seront supprimés.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Supprimer',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() { _loading = true; });
    try {
      // Nettoyer les données côté RTDB
      await _auth.deleteUserAccount(user.uid);

      // Tenter de supprimer le compte FirebaseAuth (peut nécessiter une reconnexion récente)
      try {
        await user.delete();
      } catch (_) {
        // Si la suppression directe échoue, on continue quand même avec la déconnexion
      }

      await _auth.signOut();

      if (!mounted) return;
      // Revenir à la racine de l'application (AuthGate gérera la redirection)
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la suppression du compte : $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() { _loading = false; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.05),
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 120,
              floating: false,
              pinned: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  "Mon Profil",
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                centerTitle: true,
              ),
            ),
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 20 : 40,
                  vertical: 24,
                ),
                child: Column(
                  children: [
                    // Profile Photo Card
                    Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primaryContainer,
                              Theme.of(context).colorScheme.primary.withOpacity(0.2),
                            ],
                          ),
                        ),
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: _pickAndUpload,
                              child: Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                                          blurRadius: 12,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                    child: CircleAvatar(
                                      radius: 80,
                                      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                                      backgroundImage: _localPhotoPath != null
                                          ? FileImage(File(_localPhotoPath!)) as ImageProvider
                                          : (_photoUrl != null && _photoUrl!.isNotEmpty
                                              ? FileImage(File(_photoUrl!)) as ImageProvider
                                              : null),
                                      child: (_localPhotoPath == null && (_photoUrl == null || _photoUrl!.isEmpty))
                                          ? Icon(
                                              Icons.person,
                                              size: 100,
                                              color: Theme.of(context).colorScheme.primary,
                                            )
                                          : null,
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Theme.of(context).colorScheme.secondary,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    padding: const EdgeInsets.all(8),
                                    child: Icon(
                                      Icons.camera_alt,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "Appuyer pour changer",
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.outline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Name Input Card
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Nom d'affichage",
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _nameController,
                              style: Theme.of(context).textTheme.bodyLarge,
                              decoration: InputDecoration(
                                hintText: "Entrer votre pseudo",
                                prefixIcon: Icon(Icons.person_outline,
                                  color: Theme.of(context).colorScheme.primary),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Theme.of(context).colorScheme.primary,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Save Button
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.primary,
                            Theme.of(context).colorScheme.secondary,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _loading ? null : _save,
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                            child: Center(
                              child: _loading
                                  ? SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          Theme.of(context).colorScheme.onPrimary,
                                        ),
                                      ),
                                    )
                                  : Text(
                                      "ENREGISTRER",
                                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 1,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Delete account button
                    Align(
                      alignment: Alignment.center,
                      child: TextButton.icon(
                        onPressed: _loading ? null : _confirmAndDeleteAccount,
                        icon: const Icon(Icons.delete_forever, color: Colors.red),
                        label: const Text(
                          'Supprimer mon compte',
                          style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
