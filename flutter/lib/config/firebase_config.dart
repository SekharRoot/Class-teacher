import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class FirebaseConfig {
  static const String projectId = 'gen-lang-client-0585042587';
  static const String appId = '1:726047687888:web:9485a56a4231bce2850ad5';
  static const String apiKey = 'AIzaSyAdx22IS8TqEGXRLHTcFZEgI9Nd7HQFACs';
  static const String authDomain = 'gen-lang-client-0585042587.firebaseapp.com';
  static const String storageBucket = 'gen-lang-client-0585042587.firebasestorage.app';
  static const String messagingSenderId = '726047687888';

  // Primary Firestore Database ID
  static const String firestoreDatabaseId =
      'ai-studio-classroommanager-8aa49b14-f5c6-4205-880f-741ed7c2c80a';

  static FirebaseOptions get currentPlatformOptions {
    return const FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      authDomain: authDomain,
      storageBucket: storageBucket,
    );
  }

  /// Returns the Firestore instance configured with the primary named database.
  static FirebaseFirestore get firestore {
    return FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: firestoreDatabaseId,
    );
  }
}
