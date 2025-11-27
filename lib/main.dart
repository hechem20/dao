import 'package:flutter/material.dart';
import 'home_page.dart';
import 'vote_page.dart';
import 'dao_dashboard.dart';

void main() {
  runApp(const DAOApp());
}

class DAOApp extends StatelessWidget {
  const DAOApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI DAO Interface',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.white,
      ),
      routes: {
        '/': (context) => const HomePage(),
        '/votes': (context) => const VotePage(),
        '/dashboard': (context) => const DaoDashboard(),
      },
    );
  }
}
