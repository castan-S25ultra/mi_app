import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions no está configurado para web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions no está soportado en esta plataforma.',
        );
    }
  }

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD4c5Cd0NOX7l3OYngjAsg1TWOgSKPDTFs',
    appId: '1:339416806496:ios:1301214ac9ffee8da53f05',
    messagingSenderId: '339416806496',
    projectId: 'sistema-app-3c936',
    storageBucket: 'sistema-app-3c936.firebasestorage.app',
    iosBundleId: 'com.example.sistemaReportesEscolares',
  );
}