import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

enum MessageType { image, text, video }

enum MessageStatus { sent, read }

class ChatMessage {
  final String id;
  final String chatRoomId;
  final String senderId;
  final String receiverId;
  final String content;
  final MessageStatus status;
  final MessageType type;
  final Timestamp timestamp;
  final List<String> readBy;

  ChatMessage({
    required this.id,
    required this.chatRoomId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    this.status = MessageStatus.sent,
    this.type = MessageType.text,
    required this.timestamp,
    required this.readBy,
  });

  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;

    return ChatMessage(
      id: doc.id,
      chatRoomId: data?['chatRoomId'] ?? '',
      senderId: data?['senderId'] ?? '',
      receiverId: data?['receiverId'] ?? '',
      content: data?['content'] ?? '',

      status: MessageStatus.values.firstWhere(
            (e) => e.toString() == data?['status'],
        orElse: () => MessageStatus.sent,
      ),

      type: MessageType.values.firstWhere(
            (e) => e.toString() == data?['type'],
        orElse: () => MessageType.text,
      ),

      timestamp: data?['timestamp'] is Timestamp
          ? data!['timestamp']
          : Timestamp.now(),

      readBy: List<String>.from(data?['readBy'] ?? []),
    );
  }
  Map<String, dynamic> toMap() {
    return {
      "chatRoomId": chatRoomId,
      "senderId": senderId,
      "receiverId": receiverId,
      "content": content,
      "status": status.toString(),
      "type": type.toString(),
      "timestamp": timestamp,
      "readBy": readBy,
    };
  }

  ChatMessage copyWith({
    String? id,
    String? chatRoomId,
    String? senderId,
    String? receiverId,
    String? content,
    MessageStatus? status,
    MessageType? type,
    Timestamp? timestamp,
    List<String>? readBy,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      chatRoomId: chatRoomId ?? this.chatRoomId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      content: content ?? this.content,
      status: status ?? this.status,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      readBy: readBy ?? this.readBy,
    );
  }
}
