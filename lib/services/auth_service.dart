import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DatabaseReference _rtdb = FirebaseDatabase.instance.ref();

  // ✅ Web Client ID (client_type = 3) from google-services.json
  // Used for oauth_client type 3
  static const String _webClientId =
      "562885198822-siravv97bb6nsun6cnald9ajb1qm76jo.apps.googleusercontent.com";

  // ✅ google_sign_in v7 uses singleton instance
  // Initialization and scopes are handled via initialize()
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  // ------------------------------------------------------------
  // Google Sign-In
  // ------------------------------------------------------------
  /// Returns a record with the UserCredential and whether the user is new.
  Future<({UserCredential? credential, bool isNewUser})> signInWithGoogle() async {
    try {
      // ✅ v7 singleton initialization
      await _googleSignIn.initialize(serverClientId: _webClientId);

      // ✅ optional: to force account picker
      await _googleSignIn.signOut();

      // ✅ v7: use authenticate() instead of signIn()
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();

      // ✅ v7: Accessing authentication tokens is synchronous
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      if (googleAuth.idToken == null) {
        throw Exception("Google Sign-In failed: idToken is null");
      }

      // ✅ Create credential using idToken (v7 logic)
      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // ✅ Firebase sign in
      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );

      // ✅ Detect if user is new
      final bool isNewUser = userCredential.additionalUserInfo?.isNewUser ?? false;

      // ✅ Firestore create/update user
      final user = userCredential.user;
      if (user != null) {
        final userDoc = _firestore.collection('users').doc(user.uid);
        final doc = await userDoc.get();

        if (!doc.exists) {
          await userDoc.set({
            'uid': user.uid,
            'name': user.displayName ?? 'Google User',
            'email': user.email,
            'photoUrl': user.photoURL,
            'role': 'seeker',
            'provider': 'google',
            'createdAt': FieldValue.serverTimestamp(),
            'lastLoginAt': FieldValue.serverTimestamp(),
            'isBanned': false,
          });
        } else {
          await userDoc.update({
            'photoUrl': user.photoURL,
            'lastLoginAt': FieldValue.serverTimestamp(),
          });
        }
      }

      return (credential: userCredential, isNewUser: isNewUser);
    } on FirebaseAuthException catch (e, s) {
      debugPrint("Firebase Auth Error: [${e.code}] ${e.message}");
      debugPrint("Stack: $s");
      rethrow;
    } catch (e, s) {
      debugPrint("Google Sign-In Error: $e");
      debugPrint("Stack: $s");
      rethrow;
    }
  }

  // ------------------------------------------------------------
  // Apple Sign-In (using Firebase AppleAuthProvider)
  // ------------------------------------------------------------
  /// Generate a random nonce for Apple Sign-In security
  String _generateNonce([int length = 32]) {
    const charset = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  /// SHA256 hash of the nonce
  String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Returns a record with the UserCredential and whether the user is new.
  Future<({UserCredential? credential, bool isNewUser})> signInWithApple() async {
    try {
      // ✅ Generate nonce for security
      final rawNonce = _generateNonce();
      final nonce = _sha256ofString(rawNonce);

      // ✅ Use sign_in_with_apple package to get Apple credential WITH name
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      // ✅ Extract name DIRECTLY from Apple's response (only available on first sign-in)
      final String? givenName = appleCredential.givenName;
      final String? familyName = appleCredential.familyName;
      final String appleName = [givenName, familyName]
          .where((s) => s != null && s.isNotEmpty)
          .join(' ');

      debugPrint('Apple Sign-In: givenName=$givenName, familyName=$familyName, appleName="$appleName"');

      // ✅ Create OAuthCredential for Firebase from Apple's response
      if (appleCredential.identityToken == null) {
        throw Exception('Apple Sign-In failed: identityToken is null');
      }

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce,
        accessToken: appleCredential.authorizationCode,
      );

      // ✅ Sign in to Firebase with the credential
      final UserCredential userCredential =
          await _auth.signInWithCredential(oauthCredential);

      // ✅ Detect if user is new
      final bool isNewUser = userCredential.additionalUserInfo?.isNewUser ?? false;

      // ✅ Firestore create/update user
      final user = userCredential.user;
      if (user != null) {
        final userDoc = _firestore.collection('users').doc(user.uid);
        final doc = await userDoc.get();

        if (!doc.exists) {
          // === Build the best name possible ===
          String name = appleName;

          if (name.isEmpty) {
            name = user.displayName ?? '';
          }

          if (name.isEmpty) {
            name = 'Apple User';
          }

          // === Get email ===
          String? email = appleCredential.email ?? user.email;

          // ✅ Update Firebase Auth displayName so it persists
          if (name != 'Apple User') {
            await user.updateDisplayName(name);
            await user.reload();
            debugPrint('Apple Sign-In: Updated Firebase displayName to "$name"');
          }

          await userDoc.set({
            'uid': user.uid,
            'name': name,
            'email': email,
            'photoUrl': user.photoURL,
            'role': 'seeker',
            'provider': 'apple',
            'createdAt': FieldValue.serverTimestamp(),
            'lastLoginAt': FieldValue.serverTimestamp(),
            'isBanned': false,
          });

          debugPrint('Apple Sign-In: New user created — name="$name", email="$email"');
        } else {
          // === Existing user — update lastLogin ===
          final existingData = doc.data();
          final Map<String, dynamic> updateData = {
            'lastLoginAt': FieldValue.serverTimestamp(),
          };

          // If stored name is 'Apple User' and we now got the real name, fix it
          if (existingData != null &&
              (existingData['name'] == 'Apple User' ||
                  existingData['name'] == null ||
                  (existingData['name'] as String).isEmpty) &&
              appleName.isNotEmpty) {
            updateData['name'] = appleName;
            await user.updateDisplayName(appleName);
            await user.reload();
            debugPrint('Apple Sign-In: Fixed existing user name to "$appleName"');
          }

          await userDoc.update(updateData);
        }
      }

      return (credential: userCredential, isNewUser: isNewUser);
    } on FirebaseAuthException catch (e, s) {
      // ✅ Account Linking: same email exists with different provider (e.g., Google)
      if (e.code == 'account-exists-with-different-credential' &&
          e.credential != null) {
        debugPrint("Apple Sign-In: Account exists with different credential. Attempting link...");

        try {
          // Try to sign in with Google to link the Apple credential
          await _googleSignIn.initialize(serverClientId: _webClientId);
          await _googleSignIn.signOut();
          final GoogleSignInAccount googleUser =
              await _googleSignIn.authenticate();
          final GoogleSignInAuthentication googleAuth =
              googleUser.authentication;

          if (googleAuth.idToken == null) {
            throw Exception("Google re-auth failed during account linking");
          }

          final googleCredential = GoogleAuthProvider.credential(
            idToken: googleAuth.idToken,
          );

          // Sign in with Google
          final UserCredential googleUserCred =
              await _auth.signInWithCredential(googleCredential);

          // Link Apple credential to the existing Google account
          final UserCredential linkedCred =
              await googleUserCred.user!.linkWithCredential(e.credential!);

          // Update Firestore
          final user = linkedCred.user;
          if (user != null) {
            await _firestore.collection('users').doc(user.uid).update({
              'lastLoginAt': FieldValue.serverTimestamp(),
            });
          }

          return (credential: linkedCred, isNewUser: false);
        } catch (linkError) {
          debugPrint("Account linking failed: $linkError");
          // If linking fails, rethrow original Apple error
          rethrow;
        }
      }

      debugPrint("Firebase Auth (Apple) Error: [${e.code}] ${e.message}");
      debugPrint("Stack: $s");
      rethrow;
    } catch (e, s) {
      debugPrint("Apple Sign-In Error: $e");
      debugPrint("Stack: $s");
      rethrow;
    }
  }

  // ------------------------------------------------------------
  // Anonymous Sign-In
  // ------------------------------------------------------------
  Future<UserCredential?> signInAnonymously() async {
    try {
      final UserCredential userCredential = await _auth.signInAnonymously();

      final user = userCredential.user;
      if (user != null) {
        final userDoc = _firestore.collection('users').doc(user.uid);
        final doc = await userDoc.get();

        if (!doc.exists) {
          await userDoc.set({
            'uid': user.uid,
            'name': 'Guest',
            'email': null,
            'photoUrl': null,
            'role': 'seeker',
            'provider': 'anonymous',
            'createdAt': FieldValue.serverTimestamp(),
            'lastLoginAt': FieldValue.serverTimestamp(),
            'isBanned': false,
          });
        } else {
          await userDoc.update({'lastLoginAt': FieldValue.serverTimestamp()});
        }
      }

      return userCredential;
    } on FirebaseAuthException catch (e, s) {
      debugPrint("Firebase Auth (Anonymous) Error: [${e.code}] ${e.message}");
      debugPrint("Stack: $s");
      rethrow;
    } catch (e, s) {
      debugPrint("Anonymous Sign-In Error: $e");
      debugPrint("Stack: $s");
      rethrow;
    }
  }

  // ------------------------------------------------------------
  // Check if user is admin (RTDB)
  // ------------------------------------------------------------
  Future<bool> isAdmin() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    try {
      final snapshot = await _rtdb.child('admin/${user.uid}').get();
      return snapshot.exists;
    } catch (e) {
      debugPrint("isAdmin error: $e");
      return false;
    }
  }


  // ------------------------------------------------------------
  // Sign Up with Email/Password
  // ------------------------------------------------------------
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String name,
    bool isOwner = false,
  }) async {
    try {
      final UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      if (userCredential.user != null) {
        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'uid': userCredential.user!.uid,
          'name': name,
          'email': email,
          'role': isOwner ? 'owner' : 'seeker',
          'provider': 'email',
          'createdAt': FieldValue.serverTimestamp(),
          'lastLoginAt': FieldValue.serverTimestamp(),
          'isBanned': false,
        });
      }

      return userCredential;
    } on FirebaseAuthException catch (e, s) {
      debugPrint("Firebase Sign-Up Error: [${e.code}] ${e.message}");
      debugPrint("Stack: $s");
      rethrow;
    } catch (e, s) {
      debugPrint("SignUp Error: $e");
      debugPrint("Stack: $s");
      rethrow;
    }
  }

  // ------------------------------------------------------------
  // Sign In with Email/Password
  // ------------------------------------------------------------
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential userCredential = await _auth
          .signInWithEmailAndPassword(email: email, password: password);

      // update lastLogin
      if (userCredential.user != null) {
        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'lastLoginAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      return userCredential;
    } on FirebaseAuthException catch (e, s) {
      debugPrint("Firebase Sign-In Error: [${e.code}] ${e.message}");
      debugPrint("Stack: $s");
      rethrow;
    } catch (e, s) {
      debugPrint("SignIn Error: $e");
      debugPrint("Stack: $s");
      rethrow;
    }
  }

  // ------------------------------------------------------------
  // Delete Account
  // ------------------------------------------------------------
  Future<void> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.delete();
        await _googleSignIn.signOut();
      }
    } on FirebaseAuthException catch (e, s) {
      debugPrint("Firebase Delete Account Error: [${e.code}] ${e.message}");
      debugPrint("Stack: $s");
      rethrow;
    } catch (e, s) {
      debugPrint("Delete Account Error: $e");
      debugPrint("Stack: $s");
      rethrow;
    }
  }

  // ------------------------------------------------------------
  // Sign Out
  // ------------------------------------------------------------
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e, s) {
      debugPrint("Sign Out Error: $e");
      debugPrint("Stack: $s");
      rethrow;
    }
  }

  // ------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------
  User? getCurrentUser() => _auth.currentUser;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<Map<String, dynamic>?> getUserData() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      return doc.data();
    } catch (e) {
      debugPrint("getUserData error: $e");
      return null;
    }
  }

  /// Updates the user's role in Firestore (called after UserTypeDialog).
  Future<void> updateUserRole(bool isOwner) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore.collection('users').doc(user.uid).update({
        'role': isOwner ? 'owner' : 'seeker',
      });
    } catch (e) {
      debugPrint("updateUserRole error: $e");
      rethrow;
    }
  }
}
