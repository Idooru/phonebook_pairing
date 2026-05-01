import 'package:flutter/material.dart';
import 'package:phonebook_pairing/contacts_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      home: ContactsScreen(),
    ),
  );
}
