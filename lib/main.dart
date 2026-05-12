import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'config/app_theme.dart';
import 'config/app_routes.dart';
import 'providers/auth_provider.dart' as app_auth;
import 'providers/announcement_provider.dart';
import 'providers/event_provider.dart';
import 'providers/advisory_provider.dart';
import 'providers/job_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const BulletinApp());

  // Seed default admin account AFTER app starts rendering (non-blocking)
  _seedAdminAccount().timeout(
    const Duration(seconds: 10),
    onTimeout: () => debugPrint('⚠️ Admin seed timed out — skipping.'),
  );
}

/// Creates a default admin account on first run.
/// Email: admin@bulletin.com  |  Password: admin123456
Future<void> _seedAdminAccount() async {
  try {
    final db = FirebaseFirestore.instance;
    final auth = FirebaseAuth.instance;

    // Check if this specific admin account already exists in Firestore
    const email = 'jeroneyy@gmail.com';
    const password = 'jeroneyyadmin';

    final adminQuery = await db
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();

    if (adminQuery.docs.isNotEmpty) return; // This admin already exists

    UserCredential credential;
    try {
      credential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        // Auth account exists but Firestore doc may be missing — sign in to get UID
        credential = await auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        rethrow;
      }
    }

    if (credential.user != null) {
      await credential.user!.updateDisplayName('Admin');
      await db.collection('users').doc(credential.user!.uid).set({
        'email': email,
        'displayName': 'Admin',
        'role': 'admin',
        'isApproved': true,
        'createdAt': FieldValue.serverTimestamp(),
        'lastLogin': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    // Sign out so the app starts fresh on the public home screen
    await auth.signOut();
    debugPrint('✅ Default admin account seeded: jeroneyy@gmail.com');
  } catch (e) {
    debugPrint('⚠️ Admin seed skipped: $e');
  }
}

class BulletinApp extends StatelessWidget {
  const BulletinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => app_auth.AuthProvider()),
        ChangeNotifierProvider(create: (_) => AnnouncementProvider()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => AdvisoryProvider()),
        ChangeNotifierProvider(create: (_) => JobProvider()),
      ],
      child: MaterialApp(
        title: 'De La Paz Bulletin',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        initialRoute: AppRoutes.home,
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
  }
}
