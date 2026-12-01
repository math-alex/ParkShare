import 'package:flutter/material.dart';
import 'package:park_share/Parking_map/http_helper.dart';
import 'Account_Management/account_handler.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'Account_Management/login.dart';
import 'Parking_map/provider_helper.dart';

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  // The archived course prototype operates against a local demo project.
  await Firebase.initializeApp(options: const FirebaseOptions(
    apiKey: 'local-emulator-only',
    appId: '1:000000000000:android:0000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'demo-parkshare',
    storageBucket: 'demo-parkshare.appspot.com',
  ));
  const emulatorHost = String.fromEnvironment('EMULATOR_HOST',
      defaultValue: '10.0.2.2');
  FirebaseFirestore.instance.useFirestoreEmulator(emulatorHost, 8080);
  await FirebaseStorage.instance.useStorageEmulator(emulatorHost, 9199);
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ProviderHelper()),
      ChangeNotifierProvider(create: (_) => AccountHandler.accountHandler),
      ChangeNotifierProvider(create: (_) => HttpHelper())
    ],
    child: MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PARK IT',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
