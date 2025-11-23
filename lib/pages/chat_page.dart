import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:you/composant/champ.dart';
import 'package:you/composant/chat_buble.dart';
import 'package:you/models/message.dart';
import 'package:you/models/app_user.dart';
import 'package:you/service/profile_service.dart';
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
    // TODO: implement initState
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
    // TODO: implement dispose
    super.dispose();
  }

  //scroll
  final ScrollController _scrollController = ScrollController();
  // keep track of last seen message id to notify on new messages
  String? _lastMessageId;
  void scrollDown() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    _scrollController.animateTo(max, duration: const Duration(milliseconds: 300), curve: Curves.fastOutSlowIn);
  }

//send message 
void sendMessage() async {
  //if there is something inside the textfield
  if (_messageController.text.isNotEmpty) {
    await _chatService.sendMessage(widget.receiverID, _messageController.text);
    // clear text controller 
    _messageController.clear();
    // scroll to bottom after the frame is rendered so the new message is visible
    WidgetsBinding.instance.addPostFrameCallback((_) => scrollDown());
  }

}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: FutureBuilder<AppUser?>(
          future: ProfileService().getUser(widget.receiverID),
          builder: (context, snap) {
            if (snap.hasData && snap.data != null && snap.data!.displayName != null && snap.data!.displayName!.isNotEmpty) {
              return Text(snap.data!.displayName!);
            }
            return Text(widget.receiverEmail);
          },
        ),
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.grey,
      elevation: 0,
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
     builder: (context, snapshot){
      // errors 
      if (snapshot.hasError) {
        return const Text("error");
      }
      //loading
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Text("Loading .....");
      }
        // detect new messages and notify
        final docs = snapshot.data!.docs;
        if (docs.isNotEmpty) {
          final lastDoc = docs.last;
          final lastId = lastDoc.id;
          final Map<String, dynamic> lastData = lastDoc.data() as Map<String, dynamic>;

          // if we've seen a previous message and the id changed -> new message arrived
          if (_lastMessageId != null && _lastMessageId != lastId) {
            // notify only if the new message is not from the current user
            if (lastData['senderID'] != senderID) {
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                final sender = await ProfileService().getUser(lastData['senderID']);
                final display = (sender != null && sender.displayName != null && sender.displayName!.isNotEmpty)
                    ? sender.displayName!
                    : (lastData['senderEmail'] ?? lastData['senderID']);
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Nouveau message de $display')),
                );
              });
            }
          }

          // update last seen id (initial load will set this without notifying)
          _lastMessageId = lastId;
        }

        // schedule scroll to bottom after widgets rebuild so last messages are visible
        WidgetsBinding.instance.addPostFrameCallback((_) => scrollDown());

        // return list view
        return ListView(
          controller: _scrollController,
          children: snapshot.data!.docs.map((doc) => _buildMessageItem(doc)).toList(),
        );
     }
     
     );
  }

  //
  Widget _buildMessageItem(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    // is current user 
    bool isCurrentUser = data['senderID'] == _authService.getCurrentUser()!.uid;

    // align message to the right if sender is the current user otherwise left

    return Container(child: Column(
      crossAxisAlignment: isCurrentUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        ChatBuble(isCurrentUser: isCurrentUser, message: data["message"])
      ],
    ));

  }

  // build message input 
  Widget _buildUserInput() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 50.0),
      child: Row(
        children: [
          //textfield should take up most of the space
          Expanded(child: Champ(
            focusNode: myFocusNode,
            hintText: "Entrer un message", 
            obscureText: false, 
            controller: _messageController)),
          //send button
          Container(
            decoration: BoxDecoration(color: Colors.green,
            shape: BoxShape.circle
            ),
            margin: const EdgeInsets.only(right: 25),
            child: IconButton(onPressed: sendMessage, icon: Icon(Icons.arrow_upward, color: Colors.white,)))
        ],
      ),
    );
  }
}