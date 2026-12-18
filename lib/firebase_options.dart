// Généré pour le projet Firebase flutterapptp6-284f3.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Options Firebase de l'application Campus Trouvés.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'Campus Trouvés est configuré pour Android et le web.',
        );
      default:
        throw UnsupportedError(
          'Plateforme non prise en charge par Firebase.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCfT-O07yWgQRrlyjrtdLWUWpMHOdUbIWI',
    appId: '1:334527805089:web:8c67be0d356ef8c53b22e0',
    messagingSenderId: '334527805089',
    projectId: 'flutterapptp6-284f3',
    authDomain: 'flutterapptp6-284f3.firebaseapp.com',
    storageBucket: 'flutterapptp6-284f3.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyChiZZ7j2d5HJuEP3Lq4mI0DxKNl2vGaXU',
    appId: '1:334527805089:android:f2638a0dc0df5f223b22e0',
    messagingSenderId: '334527805089',
    projectId: 'flutterapptp6-284f3',
    storageBucket: 'flutterapptp6-284f3.firebasestorage.app',
  );
}
