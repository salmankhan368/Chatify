import 'package:chatify/services/fcm_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DBService {
  static DBService instance = DBService();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final String _userCollection = "Users";
  final String _chatCollection = "Chats";

  // ── User create ──
  Future<void> createUserInDB(
    String uid,
    String name,
    String email,
    String imageURL,
  ) async {
    try {
      await _db.collection(_userCollection).doc(uid).set({
        "name": name,
        "email": email,
        "image": imageURL,
        "lastSeen": DateTime.now(),
      });
    } catch (e) {
      print(e);
    }
  }

  // ── fetch all the user and leave current user
  Stream<List<Map<String, dynamic>>> getAllUsers(String currentUid) {
    return _db
        .collection(_userCollection)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .where((doc) => doc.id != currentUid)
              .map((doc) => {"uid": doc.id, ...doc.data()})
              .toList(),
        );
  }

  // ── generate chat id
  String getChatId(String uid1, String uid2) {
    final sorted = [uid1, uid2]..sort();
    return '${sorted[0]}_${sorted[1]}';
  }

  // ── sent message
  Future<void> sendMessage(
    String currentUid,
    String otherUid,
    String message,
  ) async {
    final chatId = getChatId(currentUid, otherUid);
    final time = DateTime.now();

    // 1. save message in firestore
    await _db
        .collection(_chatCollection)
        .doc(chatId)
        .collection('Messages')
        .add({"senderId": currentUid, "message": message, "sentAt": time});

    // 2. update the last message
    await _db.collection(_chatCollection).doc(chatId).set({
      "lastMessage": message,
      "lastMessageTime": time,
      "members": [currentUid, otherUid],
    }, SetOptions(merge: true));

    // 3.sent notification
    await _sendNotification(currentUid, otherUid, message);
  }

  // ── sent notification
  Future<void> _sendNotification(
    String senderUid,
    String receiverUid,
    String message,
  ) async {
    try {
      // name of sender
      final senderDoc = await _db
          .collection(_userCollection)
          .doc(senderUid)
          .get();
      final senderName = senderDoc.data()?['name'] ?? 'Someone';

      //recive toker
      final receiverToken = await FCMService.instance.getUserToken(receiverUid);
      if (receiverToken == null) return;

      await _db.collection('Notifications').add({
        'token': receiverToken,
        'title': senderName,
        'body': message,
        'sentAt': DateTime.now(),
      });
    } catch (e) {
      print('Notification error: $e');
    }
  }

  // ── Messages stream (real-time) ──
  Stream<QuerySnapshot> getMessages(String currentUid, String otherUid) {
    final chatId = getChatId(currentUid, otherUid);
    return _db
        .collection(_chatCollection)
        .doc(chatId)
        .collection('Messages')
        .orderBy('sentAt', descending: false)
        .snapshots();
  }

  // ── Last seen update ──
  Future<void> updateLastSeen(String uid) async {
    await _db.collection(_userCollection).doc(uid).update({
      "lastSeen": DateTime.now(),
    });
  }

  // ── Current user ke sare chats fetch karo ──
  Stream<QuerySnapshot> getUserChats(String currentUid) {
    return _db
        .collection(_chatCollection)
        .where('members', arrayContains: currentUid)
        .orderBy('lastMessageTime', descending: true)
        .snapshots();
  }

  // ── User by UID fetch karo ──
  Future<DocumentSnapshot> getUserById(String uid) {
    return _db.collection(_userCollection).doc(uid).get();
  }
}
