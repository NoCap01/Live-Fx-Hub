import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/forex_provider.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const LiveFxHubApp());
}

class LiveFxHubApp extends StatelessWidget {
  const LiveFxHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ForexProvider(),
      child: MaterialApp(
        title: 'Live Fx Hub',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          scaffoldBackgroundColor: const Color(0xFF1E1E1E),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF2D2D2D),
            foregroundColor: Colors.white,
          ),
          textTheme: const TextTheme(
            bodyLarge: TextStyle(color: Colors.white),
            bodyMedium: TextStyle(color: Colors.white),
          ),
        ),
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
