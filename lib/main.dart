import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'home_page.dart';
import 'theme/loadout.dart';
import 'theme/type.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Keeps the page readable for screen readers from the first frame.
  SemanticsBinding.instance.ensureSemantics();
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LoadoutScope(
      child: MaterialApp(
        title: 'Yesra Fatima, Flutter Developer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: bodyFont,
          scaffoldBackgroundColor: paper,
          colorScheme: ColorScheme.fromSeed(seedColor: ink, surface: paper),
          focusColor: ink.withAlpha(40),
        ),
        home: const HomePage(),
      ),
    );
  }
}
