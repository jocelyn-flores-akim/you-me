import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:you/composant/user_tile.dart';
import 'package:you/pages/chat_page.dart';
import 'package:you/pages/post.dart';
import 'package:you/pages/profile_page.dart';
import 'package:you/pages/settings_page.dart';
import 'package:you/service/auth/auth_service.dart';
import 'package:you/service/chat/chat_service.dart';
import 'package:you/service/local_users_cache_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  // Pages: recreate instances when needed so state (like profile) reloads on revisit
  List<Widget> get _pages => const [
    UserListPage(),
    Post(),
    ProfilePage(),
    SettingsPage(),
  ];

  void _showAddUserDialog(BuildContext context) {
    final emailController = TextEditingController();
    final chatService = ChatService();
    final authService = AuthService();

    showDialog(
      context: context,
      builder: (dialogContext) {
        bool isLoading = false;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Ajouter un utilisateur"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: "Entrer l'email",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (isLoading)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 8),
                        Text("Recherche en cours..."),
                      ],
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : () => Navigator.of(dialogContext).pop(),
                  child: const Text("Annuler"),
                ),
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          final email = emailController.text.trim();

                          if (email.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Veuillez entrer un email")),
                            );
                            return;
                          }

                          setState(() => isLoading = true);

                          try {
                            final user = await chatService.getUserByEmail(email);

                            if (user == null) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Utilisateur non trouvé")),
                                );
                              }
                              return;
                            }

                            // Vérifier que ce n'est pas l'utilisateur actuel
                            final currentUserEmail = authService.getCurrentUser()!.email;
                            if (email == currentUserEmail) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Vous ne pouvez pas vous ajouter")),
                                );
                              }
                              return;
                            }

                            if (context.mounted) {
                              Navigator.of(dialogContext).pop();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatPage(
                                    receiverEmail: user['email'] as String,
                                    receiverID: user['uid'] as String,
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Erreur: $e")),
                              );
                            }
                          } finally {
                            setState(() => isLoading = false);
                          }
                        },
                  child: const Text("Chercher"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          "Y O U _ a n d _ M E",
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Tooltip(
              message: "Ajouter un contact",
              child: InkResponse(
                onTap: () => _showAddUserDialog(context),
                borderRadius: BorderRadius.circular(20),
                radius: 24,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                  ),
                  child: Icon(
                    Icons.add,
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: Material(
          elevation: 8,
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12),
              child: GNav(
                backgroundColor: Colors.transparent,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                activeColor: Theme.of(context).colorScheme.primary,
                tabBackgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                gap: 6,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                onTabChange: (index) {
                  setState(() => _selectedIndex = index);
                },
                tabs: const [
                  GButton(icon: Icons.message_outlined, text: "HOME"),
                  GButton(icon: Icons.add_circle_outline, text: "STORIES"),
                  GButton(icon: Icons.person, text: "PROFILE"),
                  GButton(icon: Icons.settings, text: "SETTINGS"),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class UserListPage extends StatefulWidget {
  const UserListPage({super.key});

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  final LocalUsersCacheService _usersCache = LocalUsersCacheService();
  List<Map<String, dynamic>> _cachedUsers = [];
  bool _isCacheLoaded = false;

  void _showDeleteUserDialog(BuildContext context, String userId, String userEmail) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Bloquer cet utilisateur?"),
        content: Text("Voulez-vous bloquer $userEmail?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () async {
              final chatService = ChatService();
              await chatService.blockUser(userId);
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("$userEmail a été bloqué")),
                );
              }
            },
            child: const Text("Bloquer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showConfirmDeleteUserDialog(BuildContext context, String userEmail) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Supprimer définitivement?"),
        content: Text("Êtes-vous sûr de vouloir supprimer le compte de $userEmail? Cette action est irréversible."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _permanentlyDeleteUser(String userId, String userEmail) async {
    try {
      final authService = AuthService();
      // Récupérer le compte utilisateur par UID et le supprimer
      await authService.deleteUserAccount(userId);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("$userEmail a été définitivement supprimé")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur: $e")),
        );
      }
    }
  }

  Future<void> _loadCachedUsers() async {
    final users = await _usersCache.loadUsers();
    if (!mounted) return;
    setState(() {
      _cachedUsers = users;
      _isCacheLoaded = true;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadCachedUsers();
  }

  Widget _buildUsersList(List<Map<String, dynamic>> users, String currentUserEmail) {
    // Filtrer l'utilisateur actuel
    final filteredUsers = users.where((user) {
      final email = user["email"] as String?;
      return email != null && email != currentUserEmail;
    }).toList();

    if (filteredUsers.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.people_outline,
              size: 40,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              "Aucun utilisateur pour le moment",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: filteredUsers.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final userData = filteredUsers[index];
        final userId = userData["uid"] as String;
        final displayName = userData["displayName"] as String?;
        final email = userData["email"] as String?;
        final title = (displayName != null && displayName.isNotEmpty)
            ? displayName
            : (email ?? "Anonyme");

        return UserTile(
          text: title,
          photoUrl: userData["photoUrl"] as String?,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ChatPage(
                  receiverEmail: email ?? "",
                  receiverID: userId,
                ),
              ),
            );
          },
          onDelete: email == null
              ? null
              : () => _showDeleteUserDialog(context, userId, email),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatService = ChatService();
    final authService = AuthService();
    final currentUserEmail = authService.getCurrentUser()!.email!;

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: chatService.getUsersStream(),
      builder: (context, snapshot) {
        final users = snapshot.data ?? [];

        // En cas d'erreur, essayer de montrer le cache si disponible
        if (snapshot.hasError) {
          if (_cachedUsers.isNotEmpty) {
            return _buildUsersList(_cachedUsers, currentUserEmail);
          }
          return const Center(child: Text("Erreur de chargement"));
        }

        // Pendant le chargement initial, afficher soit le cache, soit un loader
        if (snapshot.connectionState == ConnectionState.waiting && !_isCacheLoaded) {
          if (_cachedUsers.isNotEmpty) {
            return _buildUsersList(_cachedUsers, currentUserEmail);
          }
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                    strokeWidth: 2.5,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "Chargement des utilisateurs...",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                ),
              ],
            ),
          );
        }

        // Si le stream ne renvoie rien mais que le cache existe, utiliser le cache
        if (users.isEmpty && _cachedUsers.isNotEmpty) {
          return _buildUsersList(_cachedUsers, currentUserEmail);
        }

        // Sauvegarder la dernière liste valide dans le cache (sans bloquer l'UI)
        if (users.isNotEmpty) {
          _usersCache.saveUsers(users);
          if (_isCacheLoaded == false || _cachedUsers.isEmpty) {
            _cachedUsers = users;
            _isCacheLoaded = true;
          }
        }

        return _buildUsersList(users, currentUserEmail);
      },
    );
  }
}