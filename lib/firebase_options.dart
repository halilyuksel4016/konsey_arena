// lib/firebase_options.dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCKZzBIXa55YszKdjMPmE_QS788bMnE7do',
    appId: '1:644823126964:android:70bedbf1be04aafd6bd8e1',
    messagingSenderId: '644823126964',
    projectId: 'konsey-arena-2ea7f',
    storageBucket: 'konsey-arena-2ea7f.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCtz6BqK05ohdaHTxRk_3pOkUYqPAry5DU',
    appId: '1:644823126964:ios:9a0d4a8035abc2a66bd8e1',
    messagingSenderId: '644823126964',
    projectId: 'konsey-arena-2ea7f',
    storageBucket: 'konsey-arena-2ea7f.firebasestorage.app',
    iosBundleId: 'com.konsey.arena',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCKZzBIXa55YszKdjMPmE_QS788bMnE7do',
    appId: '1:644823126964:web:70bedbf1be04aafd6bd8e1',
    messagingSenderId: '644823126964',
    projectId: 'konsey-arena-2ea7f',
    authDomain: 'konsey-arena-2ea7f.firebaseapp.com',
    storageBucket: 'konsey-arena-2ea7f.firebasestorage.app',
  );
}
