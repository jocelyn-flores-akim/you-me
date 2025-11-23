import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:you/models/message.dart';


class ChatService {
  //get instance of firestore
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  //get user stream
  /*
  List<Map<String,dynamic> =
  [
  {
  'email': test@gmail.com,
  'id': ..
  },
  {
  'email': a@gmail.com,
  'id': ..
  },
  ]
  */
  Stream<List<Map<String,dynamic>>> getUsersStream() {
    return _firestore.collection("Users").snapshots().map((Snapshot) {
      return Snapshot.docs.map((doc) {
        //go throught each individual user
        final user = doc.data();
        //return user
        return user;

      }).toList();
    });

  }
  //send message
  Future<void> sendMessage(String receiverID, message)async {
    // get current user info 
    final String currentUserID = _auth.currentUser!.uid;
    final String currentUserEmail = _auth.currentUser!.email!;
    final Timestamp timestamp = Timestamp.now();
    // create a new message 
    Message newMessage = Message(
      senderID: currentUserID,
      senderEmail: currentUserEmail, 
      receiverID: receiverID, 
      message: message, 
      timestamp: timestamp,);
    // construct chat room id for the two users sortie unique 
    List<String>  ids = [currentUserID, receiverID];
    ids.sort();// sortie de ids precision de la chambre priver pour seulement les deux 
    String chatRoomId = ids.join('_');
    // add new message to database
    await _firestore.collection("chat_rooms")
    .doc(chatRoomId)
    .collection("messages")
    .add(newMessage.toMap());
  }
  //get message 
  Stream<QuerySnapshot> getMessages(String userID, otherUserID) {
    // constructer  de l'id de la chambre  de dialogue pour les deux utilisateurs 
    List<String> ids = [userID, otherUserID];
    ids.sort();
    String chatRoomId = ids.join('_');

    return _firestore
    .collection("chat_rooms")
    .doc(chatRoomId)
    .collection("messages")
    .orderBy("timestamp", descending: false)
    .snapshots();
  }
}