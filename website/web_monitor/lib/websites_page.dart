// websites_page.dart
import 'package:flutter/material.dart';
import 'app_header.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'dart:html' as html; // browser ýapylanda durdurmak üçin
import 'package:intl/intl.dart';



class WebsitesPage extends StatefulWidget {
  final String username;  // <-- goşduk

  WebsitesPage({required this.username});  
  @override
  _WebsitesPageState createState() => _WebsitesPageState();
}

class _WebsitesPageState extends State<WebsitesPage> {

  String formatDate(String dateStr) {
  try {
    DateTime dt = DateTime.parse(dateStr);
    return DateFormat('dd MMM yyyy HH:mm').format(dt);
  } catch (e) {
    return dateStr;
  }
}


  final String backendUrl = "http://localhost:8000"; // Backend URL
  List hosts = [];
  bool loading = true;

  bool isAutoChecking = false;
  Timer? countdownTimer;
  int countdownSeconds = 180; // 3 minut = 180 sekund

  @override
  void initState() {
    super.initState();
    fetchHosts();

    // Browser ýapylanda backend scheduler durdur
    html.window.onBeforeUnload.listen((event) {
      stopScheduler();
    });
  }

  // Backend-dan hostlary alýan funksiýa
  Future<void> fetchHosts() async {
    try {
      final response = await http.get(Uri.parse('$backendUrl/hosts'));
      if (response.statusCode == 200) {
        setState(() {
          hosts = jsonDecode(response.body);
          loading = false; // Backend gutardy, DataTable görkezer
        });
      }
    } catch (e) {
      print("Error fetching hosts: $e");
      setState(() {
        loading = false;
      });
    }
  }

  // Backend scheduler başlaýar
  Future<void> startScheduler() async {
    try {
      final response = await http.post(Uri.parse('$backendUrl/scheduler/start'));
      if (response.statusCode == 200) {
        print("Scheduler started");
      }
    } catch (e) {
      print("Error starting scheduler: $e");
    }
  }

  // Backend scheduler durdur
  Future<void> stopScheduler() async {
    try {
      final response = await http.post(Uri.parse('$backendUrl/scheduler/stop'));
      if (response.statusCode == 200) {
        print("Scheduler stopped");
      }
    } catch (e) {
      print("Error stopping scheduler: $e");
    }
  }

  // Auto check başlaýan funksiýa
  void startAutoCheck() async {
    if (isAutoChecking) return;

    setState(() {
      isAutoChecking = true;
      // countdownSeconds = 180; // 3 minut
      loading = true;          // Backend barlag wagtynda "Barlag geçirilýär"
    });

    // Backend barlagyny geçir we gutaranyny garaş
    await startScheduler();
    await fetchHosts();

    setState(() {
      loading = false;         // Backend gutardy, DataTable görünýär
      countdownSeconds = 180;  // Täzeden 3 minutlyk countdown başlar
    });

    // Countdown timer backend gutarandan soň başlaýar
    countdownTimer = Timer.periodic(Duration(seconds: 1), (timer) async {
      if (countdownSeconds > 0) {
        setState(() {
          countdownSeconds--;
        });
      } else {
        // Countdown gutaranda backend barlagy geçir we UI täzelensin
        setState(() {
          loading = true;   // Backend barlag wagtynda "Barlag geçirilýär"
        });

        await startScheduler();
        await fetchHosts();

        setState(() {
          loading = false;
          countdownSeconds = 180;  // Täzeden 3 minut
        });
      }
    });
  }

  // Auto check durdurýan funksiýa
  void stopAutoCheck() {
    countdownTimer?.cancel();

    setState(() {
      isAutoChecking = false;
      countdownSeconds = 180;
      loading = false;
    });

    stopScheduler(); // Backend scheduler durdur
  }

  String formatCountdown(int seconds) {
    int min = seconds ~/ 60;
    int sec = seconds % 60;
    return "${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}";
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    stopScheduler(); // Sahypa ýapylanda backend scheduler durdur
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    
      body: Column(
        children: [
          AppHeader(username: widget.username, currentPage: "Awtomatik Web Barlagy"),

          
          // Start / Stop düwmeler + countdown
          // Start / Stop düwmeler
Padding(
  padding: EdgeInsets.all(16),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      ElevatedButton.icon(
        onPressed: startAutoCheck,
        icon: Icon(Icons.play_arrow),
        label: Text("Start"),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
      SizedBox(width: 20),
      if (isAutoChecking)
        ElevatedButton.icon(
          onPressed: stopAutoCheck,
          icon: Icon(Icons.stop),
          label: Text("Stop"),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
      SizedBox(width: 20),
      Text(
        isAutoChecking
            ? "Indiki barlag wagty: ${formatCountdown(countdownSeconds)}"
            : "Awtomatiki barlag durdy",
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ],
  ),
),

// DataTable bilen status indicator
Expanded(
  child: loading
      ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text(
                "Barlag geçirilýär...",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        )
     : SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: DataTable(
    columnSpacing: 70, // Sutun aralygy
    headingRowColor: MaterialStateProperty.all(Colors.blue[100]),
    headingTextStyle: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
    dividerThickness: 2, // Setir arasy çyzgy
    columns: [
      DataColumn(label: Text('Host')),
      DataColumn(label: Text('Ping')),
      DataColumn(label: Text('SSL')),
      DataColumn(label: Text('SSL ygtyýarly gurama')),
      DataColumn(label: Text('SSL alan möhleti')),
      DataColumn(label: Text('SSL dolýan möhleti')),
      DataColumn(label: Text('Açyk Portlar')),
      DataColumn(label: Text('Soňky barlag geçirilen wagt')),
    ],
    rows: hosts.map((host) {
      return DataRow(
        cells: [
          DataCell(Text(
    host['host'] ?? "",
    style: TextStyle(
      fontWeight: FontWeight.bold,fontSize: 17,
    ),
  ),),
          DataCell(Icon(
            host['ping'] ? Icons.check_circle : Icons.cancel,
            color: host['ping'] ? Colors.green : Colors.red,
          )),
          DataCell(Icon(
            host['ssl_valid'] ? Icons.check_circle : Icons.cancel,
            color: host['ssl_valid'] ? Colors.green : Colors.red,
          )),
          DataCell(
            Tooltip(
              message: host['ssl_issuer'] ?? "",
              child: Container(
                width: 200,
                child: Text(
                  host['ssl_issuer'] ?? "",
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          DataCell(Text(formatDate(host['ssl_valid_from'] ?? ""))),
          DataCell(Text(formatDate(host['ssl_valid_until'] ?? ""))),
          DataCell(Wrap(
    spacing: 4,
    runSpacing: 4,
    children: (host['open_ports'] ?? "").split(',').map<Widget>((portStr) {
      int port = int.tryParse(portStr) ?? 0;

      // Port reňkini kesgitlemek
      Color color;
      if ([22, 23, 445, 3389].contains(port)) {
        color = Colors.red;       // has howply portlar
      } else if ([21, 25, 69, 135, 139, 1433].contains(port)) {
        color = Colors.orange;    // orta howply portlar
      } else {
        color = Colors.green;     // sagdyn portlar (80,443)
      }

      return Container(
        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          port.toString(),
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      );
    }).toList(),
  ),),
          DataCell(Text(formatDate(host['last_checked'] ?? ""))),
        ],
      );
    }).toList(),
  ),
)
),
        ],
      ),
    );
  }
}