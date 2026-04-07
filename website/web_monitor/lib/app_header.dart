// app_header.dart
import 'package:flutter/material.dart';
import 'dart:html' as html;
// import 'login_page.dart';
import 'package:go_router/go_router.dart';

class AppHeader extends StatefulWidget implements PreferredSizeWidget {

  final String username;
  final String currentPage;

  const AppHeader({
    super.key,
    required this.username,
    required this.currentPage,
  });




  // final String currentPage;
  // const AppHeader({super.key, required this.currentPage});

  @override
  State<AppHeader> createState() => _AppHeaderState();

  @override
  Size get preferredSize => Size.fromHeight(80);
}

class _AppHeaderState extends State<AppHeader> {
  String username = '';

  @override
  void initState() {
    super.initState();
    // localStorage-dan birinji gezek alýarys
    username = html.window.localStorage['username'] ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      color: Colors.blue,
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(widget.currentPage, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          Spacer(),
          Icon(Icons.person, color: Colors.white, size: 30),
          SizedBox(width: 10),
          Text(username, style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(width: 10),
          PopupMenuButton<String>(
            icon: Icon(Icons.arrow_drop_down, color: Colors.white),
            onSelected: (value) {
              if (value == 'logout') {
                html.window.localStorage.remove('token');
                html.window.localStorage.remove('username');
                context.go('/login');
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 10),
                    Text("Logout", style: TextStyle(fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

