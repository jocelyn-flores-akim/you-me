import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:you/models/note.dart';
import 'package:you/service/note_service.dart';
import 'package:you/service/upload_service.dart';

class Post extends StatefulWidget {
  const Post({super.key});

  @override
  State<Post> createState() => _PostState();
}

class _PostState extends State<Post> {
  final NoteService _noteService = NoteService();
  List<Note> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    setState(() { _loading = true; });
    final notes = await _noteService.getNotes();
    setState(() {
      _notes = notes;
      _loading = false;
    });

    // Debug: print saved notes and whether photo files exist
    for (final n in notes) {
      try {
        final exists = n.photoPath != null && File(n.photoPath!).existsSync();
        print('Note ${n.id}: photoPath=${n.photoPath} exists=$exists');
      } catch (e) {
        print('Note ${n.id}: error checking file existence: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Notes'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      floatingActionButton: Container(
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
        child: FloatingActionButton(
          onPressed: _createNoteFlow,
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add_rounded, size: 28),
        ),
      ),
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
        child: _loading
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).colorScheme.primary,
                  ),
                ),
              )
            : _notes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.note_outlined, size: 64,
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.3)),
                        const SizedBox(height: 16),
                        Text('Aucune note',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          )),
                        const SizedBox(height: 8),
                        Text('Créez votre première note !',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.outlineVariant,
                          )),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadNotes,
                    color: Theme.of(context).colorScheme.primary,
                    child: ListView.builder(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 12 : 24,
                        vertical: 16,
                      ),
                      itemCount: _notes.length,
                      itemBuilder: (context, i) => AnimatedNoteCard(
                        note: _notes[i],
                        index: i,
                        onTap: () => _editNoteFlow(_notes[i]),
                        onDelete: () => _deleteNoteConfirm(_notes[i].id),
                      ),
                    ),
                  ),
      ),
    );
  }

  // Edit an existing note
  Future<void> _editNoteFlow(Note note) async {
    final picker = ImagePicker();
    String? newPhotoPath = note.photoPath;

    // options: change photo / remove photo / keep
    final action = await showModalBottomSheet<String?>(
      context: context,
      builder: (c) => SafeArea(
        child: Wrap(
          children: [
            ListTile(leading: const Icon(Icons.photo), title: const Text('Changer la photo'), onTap: () => Navigator.of(c).pop('change')),
            if (note.photoPath != null) ListTile(leading: const Icon(Icons.delete), title: const Text('Supprimer la photo'), onTap: () => Navigator.of(c).pop('remove')),
            ListTile(leading: const Icon(Icons.cancel), title: const Text('Annuler'), onTap: () => Navigator.of(c).pop(null)),
          ],
        ),
      ),
    );

    if (action == 'change') {
      final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (picked != null) {
        final saved = await UploadService(useLocal: true).uploadFilePath(picked.path, 'notes/${picked.name}');
        if (saved != null) {
          newPhotoPath = saved;
        } else {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Impossible d'enregistrer la photo")));
        }
      }
    } else if (action == 'remove') {
      newPhotoPath = null;
    }

    // date
    final original = DateTime.fromMillisecondsSinceEpoch(note.scheduledAt);
    final date = await showDatePicker(context: context, initialDate: original, firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (date == null) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(original));
    if (time == null) return;
    final scheduled = DateTime(date.year, date.month, date.day, time.hour, time.minute);

    // caption
    final captionController = TextEditingController(text: note.caption);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Modifier la description'),
        content: TextField(controller: captionController, decoration: const InputDecoration(hintText: 'Description (optionnel)')),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.of(c).pop(true), child: const Text('Enregistrer')),
        ],
      ),
    );
    if (ok != true) return;

    // edit subnotes
    final editedSubnotes = await _editSubnotesDialog(note.subnotes);
    if (editedSubnotes == null) return; // cancelled

    final updated = Note(
      id: note.id,
      photoPath: newPhotoPath,
      caption: captionController.text.trim(),
      scheduledAt: scheduled.millisecondsSinceEpoch,
      createdAt: note.createdAt,
      subnotes: editedSubnotes,
    );

    await _noteService.updateNote(updated);
    await _loadNotes();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Note mise à jour')));
  }

  // Dialog to edit subnotes list
  Future<List<String>?> _editSubnotesDialog(List<String> initial) async {
    final subnotes = List<String>.from(initial);
    return await showDialog<List<String>>(
      context: context,
      builder: (c) {
        final controller = TextEditingController();
        return StatefulBuilder(builder: (context, setSt) {
          return AlertDialog(
            title: const Text('Sous-notes'),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (subnotes.isNotEmpty)
                    SizedBox(
                      height: 150,
                      child: ListView.builder(
                        itemCount: subnotes.length,
                        itemBuilder: (context, i) => ListTile(
                          title: Text(subnotes[i]),
                          trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () { setSt(() => subnotes.removeAt(i)); }),
                        ),
                      ),
                    ),
                  TextField(controller: controller, decoration: const InputDecoration(hintText: 'Ajouter une sous-note')),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(c).pop(null), child: const Text('Annuler')),
              TextButton(
                onPressed: () {
                  final text = controller.text.trim();
                  if (text.isNotEmpty) {
                    setSt(() { subnotes.add(text); controller.clear(); });
                    return;
                  }
                },
                child: const Text('Ajouter'),
              ),
              TextButton(onPressed: () => Navigator.of(c).pop(subnotes), child: const Text('Terminé')),
            ],
          );
        });
      },
    );
  }

  Future<void> _deleteNoteConfirm(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Supprimer la note ?'),
        content: const Text('Cette action est irréversible'),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _noteService.deleteNote(id);
      await _loadNotes();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Note supprimée'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  Future<void> _createNoteFlow() async {
    final picker = ImagePicker();
    XFile? picked;
    final pickAction = await showModalBottomSheet<String?>(
      context: context,
      builder: (c) => SafeArea(
        child: Wrap(
          children: [
            ListTile(leading: const Icon(Icons.photo), title: const Text('Photo'), onTap: () => Navigator.of(c).pop('photo')),
            ListTile(leading: const Icon(Icons.cancel), title: const Text('Annuler'), onTap: () => Navigator.of(c).pop(null)),
          ],
        ),
      ),
    );

    if (pickAction == 'photo') {
      picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (picked == null) return;
    }

    // ask for date
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(now));
    if (time == null) return;

    final scheduled = DateTime(date.year, date.month, date.day, time.hour, time.minute);

    // caption input
    final captionController = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Ajouter une description'),
        content: TextField(controller: captionController, decoration: const InputDecoration(hintText: 'Description (optionnel)')),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.of(c).pop(true), child: const Text('Enregistrer')),
        ],
      ),
    );
    if (ok != true) return;

    String? localPath;
    if (picked != null) {
      // copy to app dir using UploadService local mode
      final saved = await UploadService(useLocal: true).uploadFilePath(picked.path, 'notes/${picked.name}');
      if (saved == null) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Impossible d'enregistrer la photo")));
        localPath = null;
      } else {
        localPath = saved;
      }
    }

    final note = Note(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      photoPath: localPath,
      caption: captionController.text.trim(),
      scheduledAt: scheduled.millisecondsSinceEpoch,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    await _noteService.addNote(note);
    await _loadNotes();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Note enregistrée')));
  }
}

// Animated Note Card Widget
class AnimatedNoteCard extends StatefulWidget {
  final Note note;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const AnimatedNoteCard({
    Key? key,
    required this.note,
    required this.index,
    required this.onTap,
    required this.onDelete,
  }) : super(key: key);

  @override
  State<AnimatedNoteCard> createState() => _AnimatedNoteCardState();
}

class _AnimatedNoteCardState extends State<AnimatedNoteCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 400 + (widget.index * 60)),
      vsync: this,
    );

    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dt = DateTime.fromMillisecondsSinceEpoch(widget.note.scheduledAt);
    final theme = Theme.of(context);
    
    return FadeTransition(
      opacity: _animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.1, 0),
          end: Offset.zero,
        ).animate(_animation),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Card(
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    theme.colorScheme.surface,
                    theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Photo
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Builder(builder: (ctx) {
                        if (widget.note.photoPath != null &&
                            File(widget.note.photoPath!).existsSync()) {
                          return GestureDetector(
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (_) => Dialog(
                                  child: InteractiveViewer(
                                    child: Image.file(File(widget.note.photoPath!)),
                                  ),
                                ),
                              );
                            },
                            child: Image.file(
                              File(widget.note.photoPath!),
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            ),
                          );
                        }
                        return Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: LinearGradient(
                              colors: [
                                theme.colorScheme.primaryContainer,
                                theme.colorScheme.secondaryContainer,
                              ],
                            ),
                          ),
                          child: Icon(
                            Icons.note_rounded,
                            size: 40,
                            color: theme.colorScheme.primary,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(width: 16),
                    // Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.note.caption.isNotEmpty
                                ? widget.note.caption
                                : 'Sans titre',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 14,
                                color: theme.colorScheme.outline,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.outline,
                                ),
                              ),
                            ],
                          ),
                          if (widget.note.subnotes.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Chip(
                              label: Text(
                                '${widget.note.subnotes.length} sous-note${widget.note.subnotes.length > 1 ? 's' : ''}',
                                style: theme.textTheme.labelSmall,
                              ),
                              backgroundColor: theme.colorScheme.secondary
                                  .withOpacity(0.2),
                              side: BorderSide(
                                color: theme.colorScheme.secondary
                                    .withOpacity(0.3),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Delete button
                    IconButton(
                      icon: Icon(Icons.delete_outline,
                        color: theme.colorScheme.error),
                      onPressed: widget.onDelete,
                      tooltip: 'Supprimer',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
