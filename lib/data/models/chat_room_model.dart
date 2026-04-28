import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ChatRoomModel {
  final String id;
  final List<String> patrticipants;
  final String?   lastMessage;
  final String? lastMessageSenderId;
  final Timestamp? lastMessageTime;
  final Map<String, Timestamp>? lastReadTime;
  final Map<String, String>? participantsName;
  final bool isTyping;
  final String? typingUserId;
  final bool isCallActive;

  ChatRoomModel({
    required this.id,
    required this.patrticipants,
    this.lastMessage,
    this.lastMessageSenderId,
    this.lastMessageTime,
    Map<String, Timestamp>? lastReadTime,
    Map<String, String>? participantsName,
    this.isTyping= false,
    this.typingUserId,
    this.isCallActive = false,
  }): lastReadTime = lastReadTime ?? {},
  participantsName = participantsName ?? {};

  factory ChatRoomModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatRoomModel(id: doc.id, patrticipants: List<String>.from(data['patrticipants']),
        lastMessage: data['lastMessage'],
        lastMessageSenderId: data['lastMessageSenderId'],
        lastMessageTime: data['lastMessageTime'],
        lastReadTime:Map<String, Timestamp>.from(data['lastReadTime'] ?? {} ),
        participantsName: Map<String, String>.from(data['participantsName']),
        isTyping: data['isTyping'] ?? false,
        typingUserId: data['typingUserId'],
        isCallActive: data['isCallActive'] ?? false,

    );
  }

Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patrticipants': patrticipants,
      'lastMessage': lastMessage,
      'lastMessageSenderId': lastMessageSenderId,
      'lastMessageTime': lastMessageTime,
      'lastReadTime': lastReadTime,
      'participantsName': participantsName,
      'isTyping': isTyping,
      'typingUserId': typingUserId,
      'isCallActive': isCallActive,
    };
  }
}
