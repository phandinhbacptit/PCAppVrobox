import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:vrobox/home/home.dart';
import 'package:collection/collection.dart';
import 'package:vrobox/peripheral_details/peripheral_program.dart';
import 'package:vrobox/setup/SetupPage.dart';
void main(List<String> args) {
 
  if (args.firstOrNull == 'multi_window') {
    final windowId = int.parse(args[1]);
    print(args[2]);
    Map<String, dynamic> decodedData = jsonDecode(args[2]);
    if ( decodedData['args1'] == 'Sub window 2') {
      runApp(const MaterialApp(
        home: PeripheralPrograme('1', 'demo only'),
      ));
    } else {
      runApp(const SetupPage());
    }
    
  } else {
     runApp(
      MaterialApp(
        title: 'Vrobox',
        debugShowCheckedModeBanner: false,
        darkTheme: ThemeData.dark(),
        themeMode: ThemeMode.system,
        home: const MyApp(),
      ),
    );
  }
}

