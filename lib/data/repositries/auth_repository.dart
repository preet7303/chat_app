import 'dart:developer';
import 'dart:ffi';

import 'package:chat_app/data/models/user_model.dart';
import 'package:chat_app/data/services/base_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository extends BaseRepository {
  Stream<User?> get authStateChanges => auth.authStateChanges();

  Future<UserModel> signUp({
    required String username,
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final formattedPhoneNumber = phoneNumber.replaceAll(
        RegExp(r'\s+'),
        "".trim(),
      );
      final phoneNumberExist = await checkPhoneExist(formattedPhoneNumber);
      if(phoneNumberExist){
        log("phone already exist");
        throw "Phone number already exist";

      }

      final usernameExist = await checkUsernameExist(username);
      if(usernameExist){
        throw"username already exist";
      }

      final userCredential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (userCredential == null) {
        throw "User not found";
      }
      final user = UserModel(
        uid: userCredential.user!.uid,
        username: username,
        fullName: fullName,
        email: email,
        phoneNumber: formattedPhoneNumber,
      );
      await saveUserData(user);
      return user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw 'Email already exist';
      } else if (e.code == 'weak-password') {
        throw 'Password is too weak';
      } else if (e.code == 'invalid-email') {
        throw 'Invalid email address';
      } else {
        throw e.message ?? 'Signup failed';
      }
    }catch(e){
      log("SignUp Error : $e");
      rethrow;
    }
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (userCredential == null) {
        throw "User not found";
      }
      final userData = await getUserData(userCredential.user!.uid);
      return userData;
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  Future<UserModel> getUserData(String uid) async {
    try {
      final doc = await firestore.collection("users").doc(uid).get();
      if (!doc.exists) {
        throw "User data not found";
      }
      log(doc.id);
      return UserModel.fromFirestore(doc);
    } catch (e) {
      throw "Failed to get user data";
    }
  }

  Future<void> saveUserData(UserModel user) async {
    try {
      await firestore.collection("users").doc(user.uid).set(user.toMap());
    } catch (e) {
      throw "Failed to save user data";
    }
  }

  Future<bool> checkPhoneExist(String phoneNumber) async {
    try {
      final formattedPhoneNumber = phoneNumber.replaceAll(
        RegExp(r'\s+'),
        "".trim(),
      );
      final querySnapshot = await firestore
          .collection("users")
          .where("phoneNumber", isEqualTo: formattedPhoneNumber)
          .get();
      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      throw "Failed to check phone number";
    }
  }

  Future<bool> checkUsernameExist(String username) async {
    try {
      final snapshot = await firestore
          .collection("users")
          .where("username", isEqualTo: username)
          .limit(1)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      throw "Failed to check username";
    }
  }

  Future<void> signOut() async {
    await auth.signOut();
  }
}
