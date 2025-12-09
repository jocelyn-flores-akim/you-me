// migrated to Realtime Database streams
import 'package:flutter/material.dart';
import 'package:you/composant/champ.dart';
import 'package:you/composant/chat_buble.dart';
import 'package:you/models/app_user.dart';
import 'package:you/service/profile_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:you/service/upload_service.dart';
import 'package:you/service/auth/auth_service.dart';
import 'package:you/service/chat/chat_service.dart';

class ChatPage extends StatefulWidget {
  final String receiverEmail;
  final String receiverID;
  const ChatPage({super.key,required this.receiverEmail, required this.receiverID});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  //text controller 
  final TextEditingController _messageController = TextEditingController();

  //chat & auth services
  final ChatService _chatService = ChatService();

  final AuthService _authService = AuthService();

  //for textfield focus
  FocusNode myFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // add listener to focus node 
    myFocusNode.addListener(() {
      if (myFocusNode.hasFocus) {
        // cause a delay so that keyboard 
        //then the amount oh reamning 
        //scrool down 
        Future.delayed(const Duration(milliseconds: 500),
        () => scrollDown(),
        );
      }
    });

    // ensure we scroll after the first frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) => scrollDown());
  }
  @override
  void dispose() {
    myFocusNode.dispose();
    _messageController.dispose();
    super.dispose();
  }

  //scroll
  final ScrollController _scrollController = ScrollController();
  // keep track of last seen message id to notify on new messages
  String? _lastMessageId;
  bool _isUploading = false;

  void scrollDown() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    _animateScrollTo(max);
  }

  void _animateScrollTo(double max) {
    _scrollController.animateTo(
      max,
      duration: const Duration(milliseconds: 300),
      curve: Curves.fastOutSlowIn,
    );
  }

//send message 
void sendMessage() async {
  final text = _messageController.text.trim();

  //if there is something inside the textfield
  if (text.isEmpty) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Impossible d'envoyer un message vide"),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
    return;
  }

  await _chatService.sendMessage(widget.receiverID, text);
  // clear text controller 
  _messageController.clear();
  // scroll to bottom after the frame is rendered so the new message is visible
  WidgetsBinding.instance.addPostFrameCallback((_) => scrollDown());
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        title: FutureBuilder<AppUser?>(
          future: ProfileService().getUser(widget.receiverID),
          builder: (context, snap) {
            final theme = Theme.of(context);
            if (snap.hasData &&
                snap.data != null &&
                snap.data!.displayName != null &&
                snap.data!.displayName!.isNotEmpty) {
              return Text(
                snap.data!.displayName!,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              );
            }
            return Text(
              widget.receiverEmail,
              style: theme.textTheme.titleMedium,
            );
          },
        ),
      ),
      body: Column(
        children: [
          //display all messages
          Expanded(child: _buildMessageList(),),
          // user input
          _buildUserInput(),
        ],
      ),
    );
  }

  // build message list
  Widget _buildMessageList(){
     String senderID = _authService.getCurrentUser()!.uid;
     return StreamBuilder(stream: _chatService.getMessages(widget.receiverID, senderID),
     builder: (context, AsyncSnapshot<List<Map<String, dynamic>>> snapshot){
      // errors 
      if (snapshot.hasError) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text("Erreur de chargement", 
                style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        );
      }
      //loading
      if (snapshot.connectionState == ConnectionState.waiting) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 42,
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
                "Chargement des messages...",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
            ],
          ),
        );
      }
        // detect new messages and notify
        final docs = snapshot.data ?? [];
        if (docs.isNotEmpty) {
          final lastDoc = docs.last;
          final lastId = lastDoc['id'] as String?;
          final Map<String, dynamic> lastData = Map<String, dynamic>.from(lastDoc);

          if (lastId != null) {
            // if we've seen a previous message and the id changed -> new message arrived
            if (_lastMessageId != null && _lastMessageId != lastId) {
              if (lastData['senderID'] != senderID) {
                if (!mounted) return const SizedBox.shrink();
                WidgetsBinding.instance.addPostFrameCallback((_) async {
                  final sender = await ProfileService().getUser(lastData['senderID']);
                  final display = (sender != null && sender.displayName != null && sender.displayName!.isNotEmpty)
                      ? sender.displayName!
                      : (lastData['senderEmail'] ?? lastData['senderID']);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Nouveau message de $display'),
                        backgroundColor: Theme.of(context).colorScheme.secondary,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        margin: const EdgeInsets.all(16),
                      ),
                    );
                  }
                });
              }
            }

            // update last seen id (initial load will set this without notifying)
            _lastMessageId = lastId;
          }
        }

        // schedule scroll to bottom after widgets rebuild so last messages are visible
        WidgetsBinding.instance.addPostFrameCallback((_) => scrollDown());

        // return list view with animated items
        return docs.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.chat_bubble_outline,
                      size: 64,
                      color: Theme.of(context).colorScheme.outline.withOpacity(0.7),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Aucun message encore",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Commencez la conversation avec un premier message",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            : ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  return AnimatedItemBuilder(
                    index: index,
                    child: _buildMessageItemFromMap(docs[index]),
                  );
                },
              );
     }
     
     );
  }
  // Build message widget from RTDB map
  //
  Widget _buildMessageItemFromMap(Map<String, dynamic> doc) {
    Map<String, dynamic> data = Map<String, dynamic>.from(doc);
    // is current user 
    bool isCurrentUser = data['senderID'] == _authService.getCurrentUser()!.uid;

    // align message to the right if sender is the current user otherwise left
    return GestureDetector(
      onLongPress: isCurrentUser ? () => _showMessageOptions(context, doc['id'] as String) : null,
      child: Padding(
        padding: EdgeInsets.only(
          left: isCurrentUser ? 32 : 8,
          right: isCurrentUser ? 8 : 32,
          top: 4,
          bottom: 4,
        ),
        child: Row(
          mainAxisAlignment: isCurrentUser ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!isCurrentUser)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.primaryContainer,
                  ),
                  child: Icon(Icons.person, size: 16, 
                    color: Theme.of(context).colorScheme.primary),
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: isCurrentUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  ChatBuble(
                    isCurrentUser: isCurrentUser,
                    message: data['message'] ?? '',
                    attachmentUrl: data['attachmentUrl'] as String?,
                    attachmentType: data['attachmentType'] as String?,
                    attachmentName: data['attachmentName'] as String?,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Text(
                      _formatTimestamp(data['timestamp'] as int?),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (isCurrentUser)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.secondary,
                      ],
                    ),
                  ),
                  child: const Icon(Icons.check_circle, size: 16, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(int? timestamp) {
    if (timestamp == null) return '';
    final now = DateTime.now();
    final messageTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final diff = now.difference(messageTime);
    
    if (diff.inMinutes < 1) return 'À l\'instant';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${messageTime.day}/${messageTime.month}';
  }

  // Afficher les options pour un message (modifier/supprimer)
  void _showMessageOptions(BuildContext context, String messageID) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.blue),
              title: const Text('Modifier'),
              onTap: () {
                Navigator.of(context).pop();
                _showEditMessageDialog(messageID);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Supprimer'),
              onTap: () {
                Navigator.of(context).pop();
                _deleteMessage(messageID);
              },
            ),
          ],
        ),
      ),
    );
  }

  // Modifier un message
  void _showEditMessageDialog(String messageID) {
    final editController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier le message'),
        content: TextField(
          controller: editController,
          decoration: const InputDecoration(
            hintText: 'Nouveau message',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              if (editController.text.isNotEmpty) {
                await _chatService.updateMessage(
                  widget.receiverID,
                  messageID,
                  editController.text.trim(),
                );
                if (mounted) Navigator.of(context).pop();
              }
            },
            child: const Text('Modifier'),
          ),
        ],
      ),
    );
  }

  // Supprimer un message
  Future<void> _deleteMessage(String messageID) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le message?'),
        content: const Text('Cette action est irréversible'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              await _chatService.deleteMessage(widget.receiverID, messageID);
              if (mounted) Navigator.of(context).pop();
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // build message input 
  Widget _buildUserInput() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.only(
        bottom: 16,
        top: 12,
        left: 12,
        right: 12,
      ),
      child: Row(
        children: [
          // attachment button
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.7),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: _isUploading ? null : () {
                showModalBottomSheet(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  builder: (context) => SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Wrap(
                        children: [
                          ListTile(
                            leading: Icon(Icons.photo, 
                              color: Theme.of(context).colorScheme.primary),
                            title: const Text('Photo'),
                            onTap: () { Navigator.of(context).pop(); _pickImageAndSend(); },
                          ),
                          ListTile(
                            leading: Icon(Icons.videocam,
                              color: Theme.of(context).colorScheme.primary),
                            title: const Text('Vidéo'),
                            onTap: () { Navigator.of(context).pop(); _pickVideoAndSend(); },
                          ),
                          ListTile(
                            leading: Icon(Icons.audiotrack,
                              color: Theme.of(context).colorScheme.primary),
                            title: const Text('Vocal'),
                            onTap: () { Navigator.of(context).pop(); _recordAudioAndSend(); },
                          ),
                          ListTile(
                            leading: Icon(Icons.insert_drive_file,
                              color: Theme.of(context).colorScheme.primary),
                            title: const Text('Fichier'),
                            onTap: () { Navigator.of(context).pop(); _pickFileAndSend(); },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              icon: _isUploading 
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  )
                : Icon(Icons.attach_file, 
                    color: Theme.of(context).colorScheme.primary),
            ),
          ),
          const SizedBox(width: 8),
          //textfield should take up most of the space
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
              constraints: const BoxConstraints(minHeight: 48),
              child: Champ(
                focusNode: myFocusNode,
                hintText: "Entrer un message", 
                obscureText: false, 
                controller: _messageController,
              ),
            ),
          ),
          const SizedBox(width: 8),
          //send button
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.secondary,
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              onPressed: sendMessage,
              icon: const Icon(Icons.send_rounded, color: Colors.white),
            ),
          )
        ],
      ),
    );
  }

  // utility methods need access to instance members, so they're methods on the state

  // pick image from gallery and send
  Future<void> _pickImageAndSend() async {
    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (file == null) return;
      setState(() { _isUploading = true; });
      // upload
      final uid = _authService.getCurrentUser()!.uid;
      final path = 'chat_attachments/$uid/${DateTime.now().millisecondsSinceEpoch}_${file.name}';
      final url = await UploadService(useLocal: true).uploadFilePath(file.path, path);
      await _chatService.sendAttachment(widget.receiverID, url: url, type: 'image', name: file.name);
      WidgetsBinding.instance.addPostFrameCallback((_) => scrollDown());
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur upload image: $e')));
    } finally {
      if (mounted) setState(() { _isUploading = false; });
    }
  }

  // pick video from gallery and send
  Future<void> _pickVideoAndSend() async {
    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickVideo(source: ImageSource.gallery);
      if (file == null) return;
      setState(() { _isUploading = true; });
      final uid = _authService.getCurrentUser()!.uid;
      final path = 'chat_attachments/$uid/${DateTime.now().millisecondsSinceEpoch}_${file.name}';
      final url = await UploadService(useLocal: true).uploadFilePath(file.path, path);
      await _chatService.sendAttachment(widget.receiverID, url: url, type: 'video', name: file.name);
      WidgetsBinding.instance.addPostFrameCallback((_) => scrollDown());
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur upload vidéo: $e')));
    } finally {
      if (mounted) setState(() { _isUploading = false; });
    }
  }

  // pick generic file and send
  Future<void> _pickFileAndSend() async {
    try {
      final res = await FilePicker.platform.pickFiles(withData: false);
      if (res == null || res.files.isEmpty) return;
      final f = res.files.first;
      if (f.path == null) return;
      setState(() { _isUploading = true; });
      final uid = _authService.getCurrentUser()!.uid;
      final path = 'chat_attachments/$uid/${DateTime.now().millisecondsSinceEpoch}_${f.name}';
      final url = await UploadService(useLocal: true).uploadFilePath(f.path!, path);
      await _chatService.sendAttachment(widget.receiverID, url: url, type: 'file', name: f.name);
      WidgetsBinding.instance.addPostFrameCallback((_) => scrollDown());
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur upload fichier: $e')));
    } finally {
      if (mounted) setState(() { _isUploading = false; });
    }
  }

  // record audio (placeholder - full implementation requires platform-specific setup)
  Future<void> _recordAudioAndSend() async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Audio recording not yet configured on this platform'),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

}

// Animated item builder for list items
class AnimatedItemBuilder extends StatefulWidget {
  final int index;
  final Widget child;

  const AnimatedItemBuilder({
    Key? key,
    required this.index,
    required this.child,
  }) : super(key: key);

  @override
  State<AnimatedItemBuilder> createState() => _AnimatedItemBuilderState();
}

class _AnimatedItemBuilderState extends State<AnimatedItemBuilder>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 300 + (widget.index * 50)),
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
    return FadeTransition(
      opacity: _animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.1, 0),
          end: Offset.zero,
        ).animate(_animation),
        child: widget.child,
      ),
    );
  }
}