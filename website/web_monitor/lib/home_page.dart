// home_page.dart
import 'package:flutter/material.dart';
import 'app_header.dart';
// import 'dart:html' as html;
import 'package:http/http.dart' as http;
import 'dart:convert';
import "package:go_router/go_router.dart";
// import 'websites_page.dart';
// import 'website_history_page.dart';
// import 'login_page.dart';

class HomePage extends StatefulWidget {
  final String username;

  HomePage({required this.username});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final String backendUrl = "http://localhost:8000"; // backend URL
  TextEditingController hostController = TextEditingController();

  List hosts = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchHosts();
  }

  // =========================
  // Backend-den hostlary almak
  // =========================
  Future<void> fetchHosts() async {
    try {
      final response = await http.get(Uri.parse('$backendUrl/hosts'));
      if (response.statusCode == 200) {
        setState(() {
          hosts = jsonDecode(response.body);
          loading = false;
        });
      }
    } catch (e) {
      print("Error fetching hosts: $e");
      setState(() {
        loading = false;
      });
    }
  }

  // =========================
  // Host goşmak
  // =========================
  Future<void> addHost(String host) async {
    if (host.isEmpty) return;

    final response = await http.post(
      Uri.parse('$backendUrl/hosts'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"host": host}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Host added successfully")),
      );
      fetchHosts();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error adding host")),
      );
    }
  }

  // =========================
  // Host pozmak
  // =========================
  Future<void> deleteHost(int hostId) async {
    final response = await http.delete(
      Uri.parse('$backendUrl/hosts/$hostId'),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Host deleted")),
      );
      fetchHosts();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting host")),
      );
    }
  }

  // =========================
  // Add Host dialog
  // =========================
 void showAddHostDialog() {
  hostController.clear();
  showDialog(
    context: context,
    builder: (context) {
      String? errorText; // Ýalňyşlyk ýazgyy üçin
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text("Website goşmak"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: hostController,
                  decoration: InputDecoration(
                    hintText: "example.com",
                    errorText: errorText, // ⬅ dialog içinde gyzyl hatarly ýazgy
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () {
                  String host = hostController.text.trim();
                  if (isValidHost(host)) {
                    addHost(host);
                    Navigator.pop(context);
                  } else {
                    setState(() {
                      errorText = "Ýalňyş website formaty!"; // dialog içinde görkezmek
                    });
                  }
                },
                child: Text("Add"),
              ),
            ],
          );
        },
      );
    },
  );
}

// Regex bilen domen barlagy
bool isValidHost(String host) {
  final regex = RegExp(
    r'^(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,}$',
    caseSensitive: false,
  );
  return regex.hasMatch(host);
}

// =========================
// Delete Host with confirmation
// =========================
  void confirmDeleteHost(int hostId, String hostName) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Host öçürmek"),
          content: Text("Siz hahykatdanam öçürmek isleýäňizmi '$hostName'?"),
          actions: [
            TextButton(
              onPressed: () => context.pop(),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                context.pop(); // Dialogy ýap
                await deleteHost(hostId); // Hakykatdan poz
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  // =========================
  // Host list widget
  // =========================
  Widget hostListWidget() {
    if (loading) return CircularProgressIndicator();

    return Expanded(
      child: ListView.builder(
        itemCount: hosts.length,
        itemBuilder: (context, index) {
          final host = hosts[index];
          return Card(
            margin: EdgeInsets.symmetric(vertical: 4, horizontal: 16),
            child: ListTile(
              leading: Text(
                "${index + 1}.", // tertip nomur
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              title: Text(
                host['host'],
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: IconButton(
                icon: Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  confirmDeleteHost(host['id'], host['host']); // Delete dialogy
                },
              ),
            ),
          );
        },
      ),
    );
  }

  // =========================
  // UI build
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppHeader(username: widget.username, currentPage: "Home"),
        
          // =========================
          // Buttons + Add Host
          // =========================
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Add Host düwmesi
                ElevatedButton.icon(
                  onPressed: showAddHostDialog,
                  icon: Icon(Icons.add, color: Colors.white),
                  label: Text(
                    "Host goşmak",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    backgroundColor: Colors.green, // ýaşyl, pozitive action
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                ),

                SizedBox(width: 16),

                // Websites düwmesi
                ElevatedButton.icon(
                  onPressed: () {
                    context.go('/websites?username=${widget.username}');
                  },
                  icon: Icon(Icons.public, color: Colors.white),
                  label: Text("Auto host",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 5,
                  ),
                ),

                SizedBox(width: 16),

                // Website History düwmesi

                ElevatedButton.icon(
                  onPressed: () {
                    // GoRouter bilen geçmek, username parametri bilen
                    context.go('/history?username=${widget.username}');
                  },
                  icon: Icon(Icons.history, color: Colors.white),
                  label: Text(
                    "History",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    backgroundColor: Colors.orange, // warning/action
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                ),
              ],
            ),
          ),

          // =========================
          // Host list
          // =========================
          hostListWidget(),
        ],
      ),
    );
  }
}
