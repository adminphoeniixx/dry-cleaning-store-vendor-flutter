// Firebase options are deliberately supplied at build time so API keys are not
// stored in source control. See README.md for the required --dart-define values.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError('Firebase is not configured for this platform.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBijjvs7x53yRxj1aq9n1WtuGCeuepTLVs',
    appId: '1:1067904610914:web:cdadfc7c20b4dcd4bf973b',
    messagingSenderId: '1067904610914',
    projectId: 'mamchandi-laundry-express',
    authDomain: 'mamchandi-laundry-express.firebaseapp.com',
    storageBucket: 'mamchandi-laundry-express.firebasestorage.app',
    measurementId: 'G-NRJ61KXHT2',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDqTpsVdFpn9FmcFvqXVkVNs9gCAhUFwqk',
    appId: '1:1067904610914:android:da515d73e257056cbf973b',
    messagingSenderId: '1067904610914',
    projectId: 'mamchandi-laundry-express',
    storageBucket: 'mamchandi-laundry-express.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAdI90gLHXMIjbr3-iwZ-KY8IURfLHhKTk',
    appId: '1:1067904610914:ios:697574c4d0b652e3bf973b',
    messagingSenderId: '1067904610914',
    projectId: 'mamchandi-laundry-express',
    storageBucket: 'mamchandi-laundry-express.firebasestorage.app',
    iosBundleId: 'com.mamchandi.laundryexpress.vendor',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAdI90gLHXMIjbr3-iwZ-KY8IURfLHhKTk',
    appId: '1:1067904610914:ios:ede5eb2641f5da81bf973b',
    messagingSenderId: '1067904610914',
    projectId: 'mamchandi-laundry-express',
    storageBucket: 'mamchandi-laundry-express.firebasestorage.app',
    iosBundleId: 'com.example.drycleanSallerApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBijjvs7x53yRxj1aq9n1WtuGCeuepTLVs',
    appId: '1:1067904610914:web:cc5a313db2291f07bf973b',
    messagingSenderId: '1067904610914',
    projectId: 'mamchandi-laundry-express',
    authDomain: 'mamchandi-laundry-express.firebaseapp.com',
    storageBucket: 'mamchandi-laundry-express.firebasestorage.app',
    measurementId: 'G-NLLXH31TM7',
  );
}
