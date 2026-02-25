import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth State Stream
  Stream<User?> get authStateStream => _auth.authStateChanges();

  // Sign Up
  Future<UserModel?> registerUser({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        // Create user doc in Firestore
        // Default role is customer. Admin/Staff roles should be set securely or by an admin.
        // Logic: Check if email is in a pre-approved 'staff_emails' collection?
        // For now, defaulting to customer. Admin dashboard can promote users.

        UserModel newUser = UserModel(
          uid: user.uid,
          name: name,
          email: email,
          phone: phone,
          role: 'customer',
        );

        await _firestore.collection('users').doc(user.uid).set(newUser.toMap());
        return newUser;
      }
    } catch (e) {
      print('Error registering: $e');
      rethrow;
    }
    return null;
  }

  // Login
  Future<UserModel?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      print("[AuthService] Starting login for email: $email");
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;
      print("[AuthService] Firebase login successful, UID: ${user?.uid}");

      if (user != null) {
        print("[AuthService] Fetching user document from Firestore...");
        final userDocRef = _firestore.collection('users').doc(user.uid);
        print("[AuthService] Doc path: ${userDocRef.path}");

        final doc = await userDocRef.get().timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            print("[AuthService] Firestore GET timed out!");
            throw Exception("Firestore connection timeout");
          },
        );

        print(
          "[AuthService] Firestore document fetch complete. Exists: ${doc.exists}",
        );
        if (doc.exists) {
          return UserModel.fromMap(
            doc.data() as Map<String, dynamic>,
            user.uid,
          );
        }
      }
    } catch (e) {
      print('[AuthService] Error logging in: $e');
      rethrow;
    }
    return null;
  }

  // Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get User Details
  Future<UserModel?> getUserDetails() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return UserModel.fromDocument(doc);
      }
    }
    return null;
  }

  // Re-authenticate User
  Future<void> reauthenticateUser(String password) async {
    final user = _auth.currentUser;
    if (user != null && user.email != null) {
      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);
    }
  }

  // Update Password
  Future<void> updatePassword(String newPassword) async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.updatePassword(newPassword);
    }
  }

  // Update Email
  Future<void> updateEmail(String newEmail) async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.updateEmail(newEmail);
      await _firestore.collection('users').doc(user.uid).update({
        'email': newEmail,
      });
    }
  }

  // Update User Profile (Comprehensive)
  Future<void> updateUserProfile({
    String? name,
    String? photoUrl,
    String? phone,
    String? address,
  }) async {
    final user = _auth.currentUser;
    if (user != null) {
      // 1. Update Firebase Auth Profile
      if (name != null) await user.updateDisplayName(name);
      if (photoUrl != null) await user.updatePhotoURL(photoUrl);

      // 2. Update Firestore Document
      final Map<String, dynamic> data = {};
      if (name != null) data['name'] = name;
      if (photoUrl != null) data['profileImage'] = photoUrl;
      if (phone != null) data['phone'] = phone;
      if (address != null) data['address'] = address;

      if (data.isNotEmpty) {
        await _firestore.collection('users').doc(user.uid).update(data);
      }
    }
  }

  // Create Staff Account (Admin only)
  Future<void> createStaffAccount({
    required String email,
    required String password,
    required String name,
    required String staffId,
    required String specialty,
    required String experience,
    String? profileImageUrl,
  }) async {
    // We use a secondary Firebase App instance because createUserWithEmailAndPassword
    // automatically signs in the newly created user on the default app.
    FirebaseApp tempApp = await Firebase.initializeApp(
      name: 'TempStaffCreationApp',
      options: Firebase.app().options,
    );

    try {
      UserCredential result = await FirebaseAuth.instanceFor(
        app: tempApp,
      ).createUserWithEmailAndPassword(email: email, password: password);

      User? user = result.user;

      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'name': name,
          'email': email,
          'role': 'staff',
          'staffId': staffId,
          'specialty': specialty,
          'experience': experience,
          'profileImage': profileImageUrl,
          'availability': 'Available',
          'rating': 5.0,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } finally {
      await tempApp.delete();
    }
  }

  // Create Customer Account (Admin only)
  Future<void> createCustomerAccount({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    FirebaseApp tempApp = await Firebase.initializeApp(
      name: 'TempCustomerCreationApp',
      options: Firebase.app().options,
    );

    try {
      UserCredential result = await FirebaseAuth.instanceFor(
        app: tempApp,
      ).createUserWithEmailAndPassword(email: email, password: password);

      User? user = result.user;

      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'name': name,
          'email': email,
          'phone': phone,
          'role': 'customer',
          'status': 'Active',
          'totalBookings': 0,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } finally {
      await tempApp.delete();
    }
  }
}
