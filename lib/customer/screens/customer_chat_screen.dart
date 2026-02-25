import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CustomerChatScreen extends StatefulWidget {
  const CustomerChatScreen({super.key});

  @override
  State<CustomerChatScreen> createState() => _CustomerChatScreenState();
}

class _CustomerChatScreenState extends State<CustomerChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _messageFocusNode = FocusNode();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  Stream<QuerySnapshot>? _messageStream;

  @override
  void initState() {
    super.initState();
    _initMessageStream();
    // Request focus for better UX on new chats
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _messageFocusNode.requestFocus();
    });
  }

  void _initMessageStream() {
    final user = _auth.currentUser;
    if (user != null) {
      _messageStream = _firestore
          .collection('user_chats')
          .doc(user.uid)
          .collection('messages')
          .orderBy('timestamp', descending: true)
          .limit(40) // Performance fix: limit messages
          .snapshots();
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _messageFocusNode.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final user = _auth.currentUser;
    if (user == null) return;

    _messageController.clear();
    _messageFocusNode.requestFocus(); // Keep focus after sending

    // Use a subcollection 'messages' under a document for this user to keep it organized
    // user_chats/{userId}/messages/{messageId}

    try {
      // Use set without merge to ensure document creation and avoid internal UPDATE errors
      // providing all essential fields for the chat master document.
      await _firestore.collection('user_chats').doc(user.uid).set({
        'lastMessage': text,
        'lastUpdated': FieldValue.serverTimestamp(),
        'userName': user.displayName ?? 'Customer',
        'userEmail': user.email,
      });

      await _firestore
          .collection('user_chats')
          .doc(user.uid)
          .collection('messages')
          .add({
            'text': text,
            'senderId': user.uid,
            'sender': 'customer',
            'timestamp': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      debugPrint("Error sending message: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    if (user == null)
      return const Scaffold(body: Center(child: Text("Please login")));

    // Unfocus keyboard when tapping outside
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5DC), // Beige
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: () {
              FocusScope.of(context).unfocus();
              Navigator.pop(context);
            },
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "ZenGlow Support",
                style: TextStyle(
                  fontFamily: 'serif',
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF800020), // Burgundy
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    "Online",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF800020), // Burgundy
          elevation: 0,
          centerTitle: false,
          actions: [
            IconButton(
              icon: const Icon(
                Icons.info_outline,
                color: Color(0xFFD4AF37),
              ), // Gold
              onPressed: () {},
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _messageStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        "Error connection: ${snapshot.error}",
                        style: const TextStyle(fontSize: 12),
                      ),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF800020),
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data == null) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF800020),
                        strokeWidth: 2,
                      ),
                    );
                  }

                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 64,
                            color: const Color(0xFF800020).withOpacity(0.2),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            "How can we help you today?",
                            style: TextStyle(
                              fontFamily: 'Lato',
                              color: Color(0xFF4A2C2A),
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(16),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      final isMe = data['sender'] == 'customer';

                      return Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: isMe
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            if (!isMe)
                              const Padding(
                                padding: EdgeInsets.only(left: 12, bottom: 4),
                                child: Text(
                                  "Support Team",
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF4A2C2A), // Dark Brown
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                              constraints: const BoxConstraints(maxWidth: 280),
                              decoration: BoxDecoration(
                                color: isMe
                                    ? const Color(0xFF800020) // Burgundy
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(20)
                                    .copyWith(
                                      bottomRight: isMe
                                          ? Radius.zero
                                          : const Radius.circular(20),
                                      bottomLeft: !isMe
                                          ? Radius.zero
                                          : const Radius.circular(20),
                                    ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Text(
                                data['text'] ?? '',
                                style: TextStyle(
                                  color: isMe
                                      ? Colors.white
                                      : const Color(0xFF4A2C2A),
                                  fontSize: 15,
                                  fontFamily: 'Lato',
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            _buildInputArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF800020).withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              focusNode: _messageFocusNode,
              onSubmitted: (_) => _sendMessage(),
              decoration: InputDecoration(
                hintText: "Type your message...",
                hintStyle: TextStyle(color: Colors.grey.withOpacity(0.6)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: const Color(0xFFF5F5DC).withOpacity(0.3), // Beige
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: const BoxDecoration(
              color: Color(0xFF800020), // Burgundy
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF800020),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                  spreadRadius: -2,
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 22,
              ),
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}
