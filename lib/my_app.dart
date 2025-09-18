import 'package:flutter/material.dart';
import 'package:flutter_chat_app/auth/login_page.dart';
import 'package:flutter_chat_app/utilities/constants.dart';

class MyApp extends StatelessWidget {
  static String? authTokenValue;
  static String? userId;
  static String? userDetails;

  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Chat App",
      theme: ThemeData(
        appBarTheme: const AppBarTheme(
          titleTextStyle: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 15,
            color: Colors.black,
          ),
        ),
        primarySwatch: MaterialColor(0xffF2D19B, {
          50: Constants.kMain,
          100: Constants.kMain,
          200: Constants.kMain,
          300: Constants.kMain,
          400: Constants.kMain2,
          500: Constants.kMain2,
          600: Constants.kMain2,
          700: Constants.kMain3,
          800: Constants.kMain3,
          900: Constants.kMain3,
        }),
        primaryColor: Constants.kMain,
      ),
      home: FutureBuilder<bool>(
        future: _initializeApp(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          } else if (snapshot.hasError) {
            return Scaffold(
              body: Center(child: Text('Error: ${snapshot.error}')),
            );
          } else {
            return snapshot.data == true
                ? const LoginPage()
                : const LoginPage();
          }
        },
      ),
    );
  }

  Future<bool> _initializeApp() async {
    await Future.delayed(const Duration(seconds: 2));
    return true;
  }

  // static Future<void> logOut(BuildContext context) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   authTokenValue = null;
  //   userId = null;
  //   userDetails = null;

  //   await prefs.remove(Constants.authTokenKey);
  //   await prefs.remove(Constants.userIdKey);

  //   Navigator.of(context).pushAndRemoveUntil(
  //     MaterialPageRoute(builder: (_) => const LoginScreen()),
  //     (route) => false,
  //   );
  // }
}
