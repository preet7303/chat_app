import 'package:chat_app/data/repositries/auth_repository.dart';
import 'package:chat_app/data/repositries/chat_repository.dart';
import 'package:chat_app/data/repositries/contact_repository.dart';
import 'package:chat_app/presentation/chat/chat_message_screen.dart';
import 'package:chat_app/presentation/widgets/list_tile.dart';
import 'package:flutter/material.dart';

import '../../data/services/service_locator.dart';
import '../../logic/cubits/auth/auth_cubit.dart';
import '../../router/app_router.dart';
import '../screens/auth/login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ContactRepository _contactRepository;
  late final ChatRepository _chatRepository;
  late final String currentUserId;

  @override
  void initState() {
    // TODO: implement initState
    _contactRepository = getIt<ContactRepository>();
    _chatRepository = getIt<ChatRepository>();
    currentUserId = getIt<AuthRepository>().currentUser?.uid ?? "";

    super.initState();
  }

  void _showContactsList(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          width: MediaQuery.sizeOf(context).width,

          child: Column(
            children: [
              Text(
                "Contact",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _contactRepository.getRegisteredContacts(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(child: Text("Error : ${snapshot.error}"));
                    }
                    if (!snapshot.hasData) {
                      return Center(child: CircularProgressIndicator());
                    }
                    final contacts = snapshot.data!;
                    if (contacts.isEmpty) {
                      return const Text("No contacts");
                    }
                    return ListView.builder(
                      itemCount: contacts.length,
                      itemBuilder: (context, index) {
                        final contact = contacts[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(
                              context,
                            ).primaryColor.withOpacity(0.1),
                            child: Text(contact["name"][0].toUpperCase()),
                          ),
                          title: Text(contact["name"]),
                          onTap: () {
                            getIt<AppRouter>().push(
                              ChatMessageScreen(
                                receieverName: contact["name"],
                                receiverId: contact["id"],
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chats"),
        actions: [
          InkWell(
            onTap: () async {
              await getIt<AuthCubit>().signOut();
              getIt<AppRouter>().pushRemoveUntil(const LoginScreen());
            },
            child: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: _chatRepository.getChatRooms(currentUserId),
        builder: (context, snapshot){
          if (snapshot.hasError) {
            print(snapshot.error);
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if(!snapshot.hasData){
            return Center(
              child: CircularProgressIndicator(),
            );
          }
          final chats = snapshot.data!;
          if(chats.isEmpty){
            return const Center(child: Text("No recent chats"));
          }
          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index){
              final chat = chats[index];
            return ChatListTile(chat: chat , currentUserId: currentUserId, onTap: (){
              final otherUserId = chat.patrticipants.firstWhere((id) => id != currentUserId);
              final otherUsername = chat.participantsName![otherUserId] ?? "";
              getIt<AppRouter>().push(ChatMessageScreen(receieverName: otherUsername, receiverId: otherUserId,));
            });
          });
        },

      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showContactsList(context),
        child: const Icon(Icons.chat, color: Colors.white),
      ),
    );
  }
}
