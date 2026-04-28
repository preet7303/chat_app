import 'package:chat_app/data/models/user_model.dart';
import 'package:chat_app/data/services/base_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

class ContactRepository extends BaseRepository {
  String get currentUserId => uid;

  Future<bool> requestContactPermission () async {
    return await FlutterContacts.requestPermission();
  }

  Future<List<Map<String, dynamic>>> getRegisteredContacts() async {
    try {
      final hasPermission = await FlutterContacts.requestPermission();
      if (!hasPermission) {
        debugPrint("Contacts permission denied");
        return [];
      }

      //get device contacts with phone number

      final contacts = await FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: true,
      );

      //extract phone number and normalize them
      final phoneNumbers = contacts
          .where((contact) => contact.phones.isNotEmpty)
          .map(
            (contact) => {
              'name': contact.displayName,
              'phoneNumber': contact.phones.first.number.replaceAll(RegExp(r'[^0-9]'), '')
                  .replaceFirst(RegExp(r'^91'), ''),
        'photo': contact.photo,
            },
          ).toList();

      //get all user from firestore
      final userSnapshot = await firestore.collection("users").get();

      final registeredUsers = userSnapshot.docs.map((doc)=> UserModel.fromFirestore(doc)).toList();

      //match contacts with register users
      final matchedContacts = phoneNumbers.where((contact){
        final phoneNumber = contact["phoneNumber"];
        return registeredUsers.any((user) => user.phoneNumber==phoneNumber && user.uid!= currentUserId);
      }).map((contact){
        final registeredUser = registeredUsers.firstWhere((user) => user.phoneNumber == contact["phoneNumber"]);
        return{
          'id': registeredUser.uid,
          'name': contact['name'],
          'phoneNumber': contact['phoneNumber']
        };
      }
      ).toList();
      return matchedContacts;
    } catch (e){
      print("error getting registered user");
      return[];
    }
  }
}
