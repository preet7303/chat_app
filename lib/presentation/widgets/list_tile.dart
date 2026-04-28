import 'package:chat_app/data/models/chat_room_model.dart';
import 'package:chat_app/data/repositries/chat_repository.dart';
import 'package:flutter/material.dart';

import '../../data/services/service_locator.dart';

class ChatListTile extends StatelessWidget {
  final ChatRoomModel chat;
  final String currentUserId;
  final VoidCallback onTap;

  const ChatListTile({
    super.key,
    required this.chat,
    required this.currentUserId,
    required this.onTap,
  });

String _getOtherUsername(){
  final otherUserId = chat.patrticipants.firstWhere((id) => id != currentUserId);
  return chat.participantsName![otherUserId] ?? "Unkown";
}

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
        child: Text(_getOtherUsername()[0].toUpperCase()),
      ),
      title: Text(_getOtherUsername(), style: TextStyle(
        fontWeight: FontWeight.bold
      ),),
      subtitle: Text(chat.lastMessage ?? "",
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.grey[600],

        ),
      ),
      trailing: StreamBuilder<int>(stream: getIt<ChatRepository>().getUnreadCount(chat.id, currentUserId ), builder: (context, snapshot){
        if(!snapshot.hasData|| snapshot.data == 0){
          return SizedBox();
        }
        return  Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              shape: BoxShape.circle

          ),
          child: Text(snapshot.data.toString(), style: TextStyle(color: Colors.white, fontSize: 12),),
        );
      }),
      onTap: onTap,
    );
  }
}
