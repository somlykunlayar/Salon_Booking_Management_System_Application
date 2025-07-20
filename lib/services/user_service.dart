import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_salon_booking_system/models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference _usersCollection = FirebaseFirestore.instance.collection("users");


  Future<bool> isNameTaken(String name) async {
    return (await _usersCollection.where("name", isEqualTo: name).get()).docs.isNotEmpty;
  }

 
  Future<bool> isEmailOrPhoneTaken(String email, String phone) async {
    final emailCheck = _usersCollection.where("email", isEqualTo: email).get();
    final phoneCheck = _usersCollection.where("phone", isEqualTo: phone).get();
    final results = await Future.wait([emailCheck, phoneCheck]);
    return results.any((query) => query.docs.isNotEmpty);
  }


  Future<bool> isValidEmployeeCode(String code) async {
    return (await _firestore.collection("employee_codes").doc(code).get()).exists;
  }


  Future<void> addUser(UserModel user) async {
    await _usersCollection.doc(user.id).set(user.toJson());
  }
}

