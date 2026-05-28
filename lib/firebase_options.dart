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
        return macos;
      case TargetPlatform.windows:
        return windows;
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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDXMPfoDy5B02_gEuK43t8UTFW9sN8sNLQ',
    appId: '1:735106498958:web:d69fe8a0accb82b0c024df',
    messagingSenderId: '735106498958',
    projectId: 'trendnest-2d86d',
    authDomain: 'trendnest-2d86d.firebaseapp.com',
    storageBucket: 'trendnest-2d86d.firebasestorage.app',
    measurementId: 'G-P25HVVTPGP',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD62tjvZTTr4lfLJpQAhDTHcSwQRH7JIqo',
    appId: '1:735106498958:android:33abf5fdcf212358c024df',
    messagingSenderId: '735106498958',
    projectId: 'trendnest-2d86d',
    storageBucket: 'trendnest-2d86d.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDoPXmkTyot35_ViTcMZBCAQEGS0_50_ng',
    appId: '1:735106498958:ios:bb7ab4bd985621bac024df',
    messagingSenderId: '735106498958',
    projectId: 'trendnest-2d86d',
    storageBucket: 'trendnest-2d86d.firebasestorage.app',
    iosBundleId: 'com.example.trendnest',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDoPXmkTyot35_ViTcMZBCAQEGS0_50_ng',
    appId: '1:735106498958:ios:bb7ab4bd985621bac024df',
    messagingSenderId: '735106498958',
    projectId: 'trendnest-2d86d',
    storageBucket: 'trendnest-2d86d.firebasestorage.app',
    iosBundleId: 'com.example.trendnest',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDXMPfoDy5B02_gEuK43t8UTFW9sN8sNLQ',
    appId: '1:735106498958:web:bf0edbb924a9b499c024df',
    messagingSenderId: '735106498958',
    projectId: 'trendnest-2d86d',
    authDomain: 'trendnest-2d86d.firebaseapp.com',
    storageBucket: 'trendnest-2d86d.firebasestorage.app',
    measurementId: 'G-80ESMMC6NW',
  );
}
