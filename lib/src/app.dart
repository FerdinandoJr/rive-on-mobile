import 'package:flutter/material.dart';

import 'features/rive_showcase/presentation/rive_home_page.dart';

class RiveDemoApp extends StatelessWidget {
  const RiveDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rive Mobile Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const RiveHomePage(),
    );
  }
}
