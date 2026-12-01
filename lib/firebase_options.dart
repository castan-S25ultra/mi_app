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
    apiKey: 'PEGA_AQUI_TU_API_KEY',
    appId: 'PEGA_AQUI_TU_GOOGLE_APP_ID',
    messagingSenderId: '339416806496',
    projectId: 'sistema-app-3c936',
    storageBucket: 'PEGA_AQUI_TU_STORAGE_BUCKET',
    iosBundleId: 'com.example.miApp',
  );
}