import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  
  Future<List<dynamic>> fetchTransactions() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final String userId = auth.userData['id'].toString();

    try {
      final response = await http.post(
        Uri.parse("${auth.baseUrl}/get_transaction.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"user_id": userId}),
      );

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        if (res['status'] == 'success') return res['data'];
      }
      return [];
    } catch (e) {
      debugPrint("Error: $e");
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final myId = Provider.of<AuthProvider>(context, listen: false).userData['id'].toString();

    return Scaffold(
      appBar: AppBar(
        title: const Text("سجل العمليات"),
        backgroundColor: const Color(0xFF1A237E), // لون متناسق مع تطبيقات المحافظ
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: fetchTransactions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("لا توجد عمليات مسجلة"));
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final tx = snapshot.data![index];
              // تحديد إذا كانت العملية إرسال أم استقبال بناءً على sender_id
              bool isOutgoing = tx['sender_id'].toString() == myId;

              return Card(
                elevation: 1,
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isOutgoing ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                    child: Icon(
                      isOutgoing ? Icons.arrow_upward : Icons.arrow_downward,
                      color: isOutgoing ? Colors.red : Colors.green,
                    ),
                  ),
                  title: Text(
                    isOutgoing ? "تحويل صادر" : "حوالة واردة",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("${tx['created_at']}"),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "${isOutgoing ? '-' : '+'}${tx['amount']}",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isOutgoing ? Colors.red : Colors.green,
                        ),
                      ),
                      Text(tx['currency'] ?? "YER", style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}