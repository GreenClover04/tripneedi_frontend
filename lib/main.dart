import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'pages/login.dart';

const String webClientId =
    '149723047374-n8phqta2ucss7vo20noqe42mubdn3kju.apps.googleusercontent.com';
const String iosClientId =
    '149723047374-ndf1i90iktu3fh8v8ooosogi648djlib.apps.googleusercontent.com';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GoogleSignIn.instance.initialize(
    clientId: kIsWeb
        ? webClientId
        : (defaultTargetPlatform == TargetPlatform.iOS ? iosClientId : null),
    serverClientId: kIsWeb ? null : webClientId,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TripNeeDii',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const LoginPage(),
    );
  }
}
