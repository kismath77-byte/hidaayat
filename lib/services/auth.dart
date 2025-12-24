import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/fireUser.dart';

class AuthServicesFire {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // User userFromFirebaseUser(FirebaseUser user) {
  //   return user != null ? User(uid: user.uid) : null;
  // }
  MUser? userFromFirebaseUser(User? user) {
    return user != null
        ? MUser(uid: user.uid, phoneNumber: user.phoneNumber!)
        : null;
  }

  Stream<MUser?> get user {
    return _auth.authStateChanges().map((firebaseUser) {
      //return firebaseUser == null ? userFromFirebaseUser(firebaseUser);
      //if (firebaseUser == null){
      return userFromFirebaseUser(firebaseUser!);
      //}else{
      //userFromFirebaseUser(firebaseUser);
      //}
    });
  }

  // Future signinWithEmailandPassword(String email, String password) async {
  //   try {
  //     AuthResult result = await _auth.signInWithEmailAndPassword(
  //         email: email, password: password);
  //     FirebaseUser user = result.user;

  //     return user;
  //   } catch (e) {

  //     return null;
  //   }
  // }
  Future signinWithEmailandPassword(String email, String password) async {
    try {
      UserCredential? result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      User user = result.user!;
      return user;
    } catch (e) {
      // print('');
      return null;
    }
  }

  //sign register email pass

  Future registerWithEmailandPassword(String email, String password) async {
    try {
      UserCredential? result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User user = result.user!;
      // print('');
      return MUser(
        uid: user.uid,
        phoneNumber: user.phoneNumber,
        code: "success",
        message: "Account has been crested successfully",
      ); //userFromFirebaseUser(user);
    } on FirebaseAuthException catch (e) {
      // print('');
      return MUser(code: e.code, uid: null, message: e.message);
    }
  }

  // Future registerWithMobilePhone(String mobileno, BuildContext context) async {
  //   try {
  //     await _auth.verifyPhoneNumber(
  //         phoneNumber: mobileno,
  //         timeout: Duration(seconds: 60),
  //         verificationCompleted: (AuthCredential credential) async {
  //           Navigator.of(context).pop();
  //           AuthResult result1 = await _auth.signInWithCredential(credential);
  //           FirebaseUser user = result1.user;

  //           if (user != null) {
  //             userFromFirebaseUser(user);
  //           }
  //         },
  //         verificationFailed: (AuthException exception) {

  //         },
  //         codeSent: (String verificationId, [int forceResendingToken]) {
  //           Navigator.of(context).push(PageRouteBuilder(
  //             opaque: false,
  //             pageBuilder: (BuildContext context, _, __) =>
  //                 MobileVerify(verificationId),
  //           ));
  //         },
  //         codeAutoRetrievalTimeout: null);
  //   } catch (e) {

  //     return null;
  //   }
  // }

  // bool isLogged() {
  //   if (FirebaseAuth.instance.currentUser() != null) {
  //     return true;
  //   } else {
  //     return false;
  //   }
  // }

  bool isLogged() {
    if (FirebaseAuth.instance.currentUser != null) {
      return true;
    } else {
      return false;
    }
  }

  Future<bool> signOut() async {
    try {
      SharedPreferences _pref = await SharedPreferences.getInstance();
      //_pref.setString('uid', '');

      _pref.clear();

      await _auth.signOut();
      return true;
    } catch (e) {
      // print('');
      return false;
    }
  }
}
