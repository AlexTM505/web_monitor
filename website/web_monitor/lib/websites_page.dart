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

  bool asBool(dynamic value) => value == true;

  String asText(dynamic value) => value == null ? "" : value.toString();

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
      DataColumn(label: Text('Owner/Team')),
      DataColumn(label: Text('Environment')),
      DataColumn(label: Text('Region')),
      DataColumn(label: Text('Criticality')),
      DataColumn(label: Text('Ping')),
      DataColumn(label: Text('SSL')),
      DataColumn(label: Text('SSL ygtyýarly gurama')),
      DataColumn(label: Text('SSL alan möhleti')),
      DataColumn(label: Text('SSL dolýan möhleti')),
      DataColumn(label: Text('SSL galan gün')),
      DataColumn(label: Text('SSL hostname')),
      DataColumn(label: Text('HTTP status')),
      DataColumn(label: Text('HTTP latency(ms)')),
      DataColumn(label: Text('HTTP URL')),
      DataColumn(label: Text('Redirect sany')),
      DataColumn(label: Text('DNS A')),
      DataColumn(label: Text('DNS AAAA')),
      DataColumn(label: Text('DNS MX')),
      DataColumn(label: Text('DNS NS')),
      DataColumn(label: Text('DNS TTL')),
      DataColumn(label: Text('IP üýtgedimi')),
      DataColumn(label: Text('Açyk Portlar')),
      DataColumn(label: Text('Port hyzmatlary')),
      DataColumn(label: Text('Port banner')),
      DataColumn(label: Text('Täze açylan port')),
      DataColumn(label: Text('Ýapylan port')),
      DataColumn(label: Text('Soňky barlag geçirilen wagt')),
    ],
    rows: hosts.map((host) {
      final openPortsRaw = asText(host['open_ports']);
      return DataRow(
        cells: [
          DataCell(Text(
    asText(host['host']),
    style: TextStyle(
      fontWeight: FontWeight.bold,fontSize: 17,
    ),
  ),),
          DataCell(Text(asText(host['owner_team']))),
          DataCell(Text(asText(host['environment']))),
          DataCell(Text(asText(host['region']))),
          DataCell(Text(asText(host['criticality']))),
          DataCell(Icon(
            asBool(host['ping']) ? Icons.check_circle : Icons.cancel,
            color: asBool(host['ping']) ? Colors.green : Colors.red,
          )),
          DataCell(Icon(
            asBool(host['ssl_valid']) ? Icons.check_circle : Icons.cancel,
            color: asBool(host['ssl_valid']) ? Colors.green : Colors.red,
          )),
          DataCell(
            Tooltip(
              message: asText(host['ssl_issuer']),
              child: Container(
                width: 200,
                child: Text(
                  asText(host['ssl_issuer']),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          DataCell(Text(formatDate(asText(host['ssl_valid_from'])))),
          DataCell(Text(formatDate(asText(host['ssl_valid_until'])))),
          DataCell(Text(asText(host['ssl_days_left']))),
          DataCell(Icon(
            asBool(host['ssl_hostname_match']) ? Icons.check_circle : Icons.cancel,
            color: asBool(host['ssl_hostname_match']) ? Colors.green : Colors.red,
          )),
          DataCell(Text(asText(host['http_status']))),
          DataCell(Text(asText(host['http_latency_ms']))),
          DataCell(SizedBox(
            width: 220,
            child: Text(asText(host['http_url_checked']), overflow: TextOverflow.ellipsis),
          )),
          DataCell(Text(asText(host['http_redirect_count']))),
          DataCell(SizedBox(
            width: 180,
            child: Text(asText(host['dns_a_records']), overflow: TextOverflow.ellipsis),
          )),
          DataCell(SizedBox(
            width: 180,
            child: Text(asText(host['dns_aaaa_records']), overflow: TextOverflow.ellipsis),
          )),
          DataCell(SizedBox(
            width: 180,
            child: Text(asText(host['dns_mx_records']), overflow: TextOverflow.ellipsis),
          )),
          DataCell(SizedBox(
            width: 180,
            child: Text(asText(host['dns_ns_records']), overflow: TextOverflow.ellipsis),
          )),
          DataCell(Text(asText(host['dns_ttl']))),
          DataCell(Icon(
            asBool(host['dns_ip_changed']) ? Icons.warning_amber : Icons.check_circle,
            color: asBool(host['dns_ip_changed']) ? Colors.orange : Colors.green,
          )),
          DataCell(Wrap(
    spacing: 4,
    runSpacing: 4,
    children: openPortsRaw.isEmpty ? [] : openPortsRaw.split(',').map<Widget>((portStr) {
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
          DataCell(SizedBox(
            width: 220,
            child: Text(asText(host['open_port_services']), overflow: TextOverflow.ellipsis),
          )),
          DataCell(SizedBox(
            width: 260,
            child: Text(asText(host['open_port_banners']), overflow: TextOverflow.ellipsis),
          )),
          DataCell(Text(asText(host['port_diff_opened']))),
          DataCell(Text(asText(host['port_diff_closed']))),
          DataCell(Text(formatDate(asText(host['last_checked'])))),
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
