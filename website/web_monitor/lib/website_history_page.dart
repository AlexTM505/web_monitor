// website_history_page.dart
import 'package:flutter/material.dart';
import 'app_header.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';

// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';
// import 'package:pdf/pdf.dart';
import 'dart:html' as html;



class WebsiteHistoryPage extends StatefulWidget {
  final String username;

  WebsiteHistoryPage({required this.username});

  @override
  _WebsiteHistoryPageState createState() => _WebsiteHistoryPageState();
}

class _WebsiteHistoryPageState extends State<WebsiteHistoryPage> {
  final String backendUrl = "http://localhost:8000"; // Backend URL
  List history = [];
  bool loading = true;
  DateTime? selectedDate;
  int rowsPerPage = 14;
  TextEditingController hostController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    try {
      final response = await http.get(Uri.parse('$backendUrl/hosts/history'));
      if (response.statusCode == 200) {
        setState(() {
          history = jsonDecode(response.body);
          loading = false;
        });
      } else {
        setState(() {
          loading = false;
        });
        print("Error fetching history: ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        loading = false;
      });
      print("Error fetching history: $e");
    }
  }












  // Web-de EXE download üçin funksya


Future<void> exportCSV() async {
  if (filteredHistory.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Eksport üçin maglumat ýok")),
    );
    return;
  }

  final headers = [
    "No.",
    "Host",
    "Owner/Team",
    "Environment",
    "Region",
    "Criticality",
    "Ping",
    "SSL",
    "SSL Issuer",
    "Valid From",
    "Valid Until",
    "SSL Days Left",
    "SSL Hostname Match",
    "HTTP Status",
    "HTTP Latency(ms)",
    "HTTP URL",
    "HTTP Redirect Count",
    "DNS A",
    "DNS AAAA",
    "DNS MX",
    "DNS NS",
    "DNS TTL",
    "DNS IP Changed",
    "Open Ports",
    "Open Port Services",
    "Open Port Banners",
    "Port Diff Opened",
    "Port Diff Closed",
    "Last Checked"
  ];

  String csvEscape(String text) {
    if (text.contains('" ')) {
      // Içindäki " belgilerini iki gezek goý
      text = text.replaceAll('       ',        '  ');
    }
    // Içine , bar bolsa, ýa-da " bar bolsa, bütinini "..." içine al
    if (text.contains(',     ') ||  text.contains('" ')   ||   text.contains('       \n')) {
      return '" $text" ';
    }
    return text;
  }

  // CSV row-lary
  final rows = filteredHistory.asMap().entries.map((entry) {
    final i = entry.key;
    final row = entry.value;

    String openPorts;
    if (row['open_ports'] == null) {
      openPorts = '';
    } else if (row['open_ports'] is List) {
      openPorts = (row['open_ports'] as List).join(', ');
    } else {
      openPorts = row['open_ports'].toString();
    }

    return [
      (i + 1).toString(),
      row['host'] ?? '',
      row['owner_team'] ?? '',
      row['environment'] ?? '',
      row['region'] ?? '',
      row['criticality'] ?? '',
      (row['ping'] ?? false) ? 'OK' : 'FAIL',
      (row['ssl_valid'] ?? false) ? 'VALID' : 'INVALID',
      row['ssl_issuer'] ?? '',
      row['ssl_valid_from'] ?? '',
      row['ssl_valid_until'] ?? '',
      (row['ssl_days_left'] ?? '').toString(),
      (row['ssl_hostname_match'] ?? false) ? 'YES' : 'NO',
      (row['http_status'] ?? '').toString(),
      (row['http_latency_ms'] ?? '').toString(),
      row['http_url_checked'] ?? '',
      (row['http_redirect_count'] ?? '').toString(),
      row['dns_a_records'] ?? '',
      row['dns_aaaa_records'] ?? '',
      row['dns_mx_records'] ?? '',
      row['dns_ns_records'] ?? '',
      (row['dns_ttl'] ?? '').toString(),
      (row['dns_ip_changed'] ?? false) ? 'YES' : 'NO',
      openPorts,
      row['open_port_services'] ?? '',
      row['open_port_banners'] ?? '',
      row['port_diff_opened'] ?? '',
      row['port_diff_closed'] ?? '',
      row['last_checked'] ?? '',
    ].map((e) => csvEscape(e)).join(',');
  }).toList();

  final csvData = ([headers.map(csvEscape).join(',')] + rows).join('\n');

  // Web-de  exe göçürmek
  final blob = html.Blob([csvData            ], 'text/csv');
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: url)
    ..setAttribute("download", "web_history.csv")
    ..click();
  html.Url.revokeObjectUrl(url);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text("CSV eksport tamamlandy")),
  );
}







// senani dusnukli gornusde gorkezmek

  String formatDate(String dateStr) {
    try {
      DateTime dt = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy HH:mm').format(dt);
    } catch (e) {
      return dateStr;
    }
  }

  // Gün saýlamak
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2023, 1, 1),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  // Filtrlenen history: saýlanan gün + host
  List get filteredHistory {
    return history.where((h) {
      try {
        DateTime dt = DateTime.parse(h['last_checked'] ?? '');
        bool matchDate = selectedDate == null
            ? true
            : dt.year == selectedDate!.year &&
                dt.month == selectedDate!.month &&
                dt.day == selectedDate!.day;
        bool matchHost = hostController.text.isEmpty
            ? true
            : (h['host'] ?? '')
                .toLowerCase()
                .contains(hostController.text.toLowerCase());
        return matchDate && matchHost;
      } catch (e) {
        return false;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppHeader(username: widget.username, currentPage: "Web barlag taryhy"),
          // =========================
          // Header
          // =========================

          // =========================
          // Date picker + host filter
          // =========================
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
               Container(
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(12),
    gradient: LinearGradient(
      colors: [Colors.blue, Colors.blueAccent],
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.blue.withOpacity(0.3),
        blurRadius: 6,
        offset: Offset(0, 3),
      ),
    ],
  ),
  child: ElevatedButton.icon(
    onPressed: _pickDate,
    icon: Icon(Icons.calendar_today, size: 18),
    label: Text(
      selectedDate == null
          ? "Gün saýlaň"
          : DateFormat('dd MMM yyyy').format(selectedDate!),
      style: TextStyle(fontWeight: FontWeight.bold),
    ),
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.transparent,
      shadowColor: Colors.transparent,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  ),
),
                SizedBox(width: 16),
               
               Container(
  width: 250,
  height: 40,
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black12,
        blurRadius: 12,
        offset: Offset(0, 2),
      ),
    ],
  ),
  child: TextField(
    controller: hostController,
    onChanged: (_) => setState(() {}),
    decoration: InputDecoration(
      hintText: "Host gözle...",
      prefixIcon: Icon(Icons.search, color: Colors.grey),
      suffixIcon: hostController.text.isNotEmpty
          ? IconButton(
              icon: Icon(Icons.clear),
              onPressed: () {
                hostController.clear();
                setState(() {});
              },
            )
          : null,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: EdgeInsets.symmetric(vertical: 12),
    ),
  ),
),
                SizedBox(width: 10),
                Text(
  "History filtrlemek",
  style: TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.grey[800],
    letterSpacing: 0.5,
  ),
),
Spacer(),

        ElevatedButton.icon(
  onPressed: exportCSV,
  icon: Icon(Icons.download),
  label: Text("Çap et Exe file"),
  style: ElevatedButton.styleFrom(
    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
  ),
)        



              ],
            ),
          ),

          // =========================
          // Paginated DataTable
          // =========================
          Expanded(
            child: loading
                ? Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Container(
                      // width: 1400,
                      width: MediaQuery.of(context).size.width,
                      child: PaginatedDataTable(
                        // header: Text(
                        //   "Website History",
                        //   style: TextStyle(fontWeight: FontWeight.bold),
                        // ),
                        rowsPerPage: 14,
                        availableRowsPerPage: [10, 14, 20, 50],
                        // onRowsPerPageChanged: (value) {
                        //   setState(() {
                        //     rowsPerPage = value!;
                        //   });
                        // },
                        columnSpacing: 30,
                        
                        showCheckboxColumn: false,
                        columns: [
                          DataColumn(label: Text('No.')),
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
                        source: HistoryDataSource(filteredHistory),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// =========================
// DataTable Source
// =========================
class HistoryDataSource extends DataTableSource {
  final List history;
  HistoryDataSource(this.history);

  String formatDate(String dateStr) {
    try {
      DateTime dt = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy HH:mm').format(dt);
    } catch (e) {
      return dateStr;
    }
  }

  @override
  DataRow getRow(int index) {
    if (index >= history.length) return DataRow(cells: []);
    // if (index >= history.length) return null;
    final h = history[index];
    bool asBool(dynamic value) => value == true;
    String asText(dynamic value) => value == null ? "" : value.toString();

    // Open ports decoration
    List<Widget> portWidgets =
        (h['open_ports'] ?? "").split(',').map<Widget>((portStr) {
      int port = int.tryParse(portStr) ?? 0;
      Color color;
      if ([22, 23, 445, 3389].contains(port)) {
        color = Colors.red;
      } else if ([21, 25, 69, 135, 139, 1433].contains(port)) {
        color = Colors.orange;
      } else {
        color = Colors.green;
      }
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        margin: EdgeInsets.only(right: 2, bottom: 2),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          port.toString(),
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
        ),
      );
    }).toList();

    return DataRow(cells: [
      DataCell(Text('${index + 1}')), // Tertip No.
      DataCell(
          Text(asText(h['host']), style: TextStyle(fontWeight: FontWeight.bold))),
      DataCell(Text(asText(h['owner_team']))),
      DataCell(Text(asText(h['environment']))),
      DataCell(Text(asText(h['region']))),
      DataCell(Text(asText(h['criticality']))),
      DataCell(Icon(asBool(h['ping']) ? Icons.check_circle : Icons.cancel,
          color: asBool(h['ping']) ? Colors.green : Colors.red)),
      DataCell(Icon(asBool(h['ssl_valid']) ? Icons.check_circle : Icons.cancel,
          color: asBool(h['ssl_valid']) ? Colors.green : Colors.red)),
      DataCell(
        Tooltip(
          message: asText(h['ssl_issuer']),
          child: Container(
              width: 200,
              child:
                  Text(asText(h['ssl_issuer']), overflow: TextOverflow.ellipsis)),
        ),
      ),
      DataCell(Text(formatDate(asText(h['ssl_valid_from'])))),
      DataCell(Text(formatDate(asText(h['ssl_valid_until'])))),
      DataCell(Text(asText(h['ssl_days_left']))),
      DataCell(Icon(
          asBool(h['ssl_hostname_match']) ? Icons.check_circle : Icons.cancel,
          color: asBool(h['ssl_hostname_match']) ? Colors.green : Colors.red)),
      DataCell(Text(asText(h['http_status']))),
      DataCell(Text(asText(h['http_latency_ms']))),
      DataCell(SizedBox(
          width: 220,
          child: Text(asText(h['http_url_checked']),
              overflow: TextOverflow.ellipsis))),
      DataCell(Text(asText(h['http_redirect_count']))),
      DataCell(SizedBox(
          width: 180,
          child: Text(asText(h['dns_a_records']), overflow: TextOverflow.ellipsis))),
      DataCell(SizedBox(
          width: 180,
          child:
              Text(asText(h['dns_aaaa_records']), overflow: TextOverflow.ellipsis))),
      DataCell(SizedBox(
          width: 180,
          child: Text(asText(h['dns_mx_records']), overflow: TextOverflow.ellipsis))),
      DataCell(SizedBox(
          width: 180,
          child: Text(asText(h['dns_ns_records']), overflow: TextOverflow.ellipsis))),
      DataCell(Text(asText(h['dns_ttl']))),
      DataCell(Icon(
          asBool(h['dns_ip_changed']) ? Icons.warning_amber : Icons.check_circle,
          color: asBool(h['dns_ip_changed']) ? Colors.orange : Colors.green)),
      DataCell(Wrap(children: portWidgets)),
      DataCell(SizedBox(
          width: 220,
          child:
              Text(asText(h['open_port_services']), overflow: TextOverflow.ellipsis))),
      DataCell(SizedBox(
          width: 260,
          child: Text(asText(h['open_port_banners']),
              overflow: TextOverflow.ellipsis))),
      DataCell(Text(asText(h['port_diff_opened']))),
      DataCell(Text(asText(h['port_diff_closed']))),
      DataCell(Text(formatDate(asText(h['last_checked'])))),
    ]);
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => history.length;

  @override
  int get selectedRowCount => 0;
}
