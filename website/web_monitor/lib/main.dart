// main.dart
import 'package:flutter/material.dart';
import 'dart:html' as html;
import "package:go_router/go_router.dart";
import 'login_page.dart';
import 'home_page.dart';
import 'website_history_page.dart';
import 'websites_page.dart';


void main() {
  // App başlanda token bar bolsa HomePage açylar, ýok bolsa LoginPage
  String? token = html.window.localStorage['token'];
  String? username = html.window.localStorage['username'];

  runApp(MyApp(
    initialToken: token,
    initialUsername: username ?? '',
  ));
}

class MyApp extends StatelessWidget {
  final String? initialToken;
  final String initialUsername;

  MyApp({this.initialToken, required this.initialUsername});

  @override
  Widget build(BuildContext context) {
    // =========================
    // GoRouter konfigurasiýasy
    // =========================
    final GoRouter _router = GoRouter(
      initialLocation: (initialToken != null) ? '/' : '/login',
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => LoginPage(),
        ),

        GoRoute(
          path: '/',
          builder: (context, state) => HomePage(username: initialUsername),
        ),


        GoRoute(
        path: '/websites',
        builder: (context, state) {
          final uname = state.queryParams['username'] ?? 'guest';
          return WebsitesPage(username: uname);
        },
      ),


        GoRoute(
          path: '/history',
          builder: (context, state) {
            final username = state.queryParams['username'] ?? initialUsername;
            return WebsiteHistoryPage(username: username);
          },
        ),
      ],
    );

    // =========================
    // MaterialApp.router bilen GoRouter-i ulanmaly
    // =========================
    return MaterialApp.router(
      routerConfig: _router,
      title: 'Web Checker App',
      debugShowCheckedModeBanner: false,
    );
  }
}