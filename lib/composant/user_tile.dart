import 'package:flutter/material.dart';

class UserTile extends StatelessWidget {
  final String text;
  final String? photoUrl;
  final String? userId;
  final void Function()? onTap;
  final void Function()? onDelete;
  const UserTile({
    super.key,
    required this.text,
    this.photoUrl,
    this.userId,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            // avatar: use photoUrl if available, otherwise show person icon
            CircleAvatar(
              radius: 18,
              backgroundColor: Theme.of(context).colorScheme.primary,
              backgroundImage: (photoUrl != null && photoUrl!.isNotEmpty) ? NetworkImage(photoUrl!) : null,
              child: (photoUrl == null || photoUrl!.isEmpty)
                  ? Icon(Icons.person, color: Theme.of(context).colorScheme.onPrimary)
                  : null,
            ),

            const SizedBox(width: 20),
            //user name 
            Expanded(child: Text(text)),
            
            // Delete button
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}