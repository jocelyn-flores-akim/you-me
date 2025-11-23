import 'package:flutter/material.dart';
import 'package:you/composant/menu.dart';
import 'package:you/composant/user_tile.dart';
import 'package:you/pages/chat_page.dart';
import 'package:you/service/auth/auth_service.dart';
import 'package:you/service/chat/chat_service.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});
  //chat et auth service
  final ChatService _chatService = ChatService();
  final AuthService _authService = AuthService();


  void logout() {
    //get auth service 
    final auth = AuthService();
    auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(title: const Text("Home"),
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.grey,
      elevation: 0,
      ),
      drawer: const Menu(),
      body: _buildUserList(),
    );
  }
  // build a list of user except for the current logged in user 
  Widget _buildUserList() {
    return StreamBuilder(
      stream: _chatService.getUsersStream(), 
      builder: (context, snapshot) {
        //error 
        if (snapshot.hasError) {
          return const Text("Fou camp");
        }
        // loading....
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Text("Loading....");
        }
        // return list view 
        return ListView(
          children: snapshot.data!.map<Widget>((userData) => _buildUserListItem(userData,context)).toList(),
        );
      },);
  }
  //build indivudual list tile for user 
  Widget _buildUserListItem(Map<String, dynamic> userData, BuildContext context){
    // display all users except current user 
    if (userData["email"] != _authService.getCurrentUser()!.email) {
      return UserTile(
      text: userData["email"],
      onTap: () {
        //tapped on a user -> go to chat page 
        Navigator.push(context, 
        MaterialPageRoute(builder: (context) => ChatPage(
          receiverEmail: userData["email"],
          receiverID: userData["uid"],
        ),));
      },
    );
    }else{
     return Container();
  }
}
    }