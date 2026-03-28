import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'transfer_screen.dart';
import 'login_screen.dart';
import 'HistoryScreen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // تحميل البيانات المحفوظة
    Provider.of<AuthProvider>(context, listen: false).loadLocalUser();
  }

  @override
  Widget build(BuildContext context) {
    var user = Provider.of<AuthProvider>(context).userData;

    return Scaffold(
      appBar: AppBar(
        title: const Text("محفظتي"),
        backgroundColor: Colors.blue[800],
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () {
               Provider.of<AuthProvider>(context, listen: false).logout();
               Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // قسم الترحيب
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text("مرحباً، ${user['name'] ?? ''}", 
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),

            // البطاقات (Cards) للأرصدة
            SizedBox(
              height: 180,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                children: [
                  _buildBalanceCard("الريال اليمني", "${user['balance_yer']} YER", Color.fromARGB(255, 255, 212, 82)),
                  _buildBalanceCard("الدولار الأمريكي", "${user['balance_usd']} USD", Colors.green),
                  _buildBalanceCard("الريال السعودي", "${user['balance_sar']} SAR", Colors.orange),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Align(alignment: Alignment.centerRight, child: Text("الخدمات", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            ),

            // شبكة الخدمات (Grid)
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              children: [
                _buildServiceItem(Icons.send_to_mobile, "تحويل أموال", () {
                   Navigator.push(context, MaterialPageRoute(builder: (_) => const TransferScreen()));
                }),
                _buildServiceItem(Icons.phone_android, "رصيد جوال", () {}),
                _buildServiceItem(Icons.wifi, "إنترنت", () {}),
                _buildServiceItem(Icons.lightbulb, "كهرباء", () {}),
                _buildServiceItem(Icons.water_drop, "مياه", () {}),
_buildServiceItem(Icons.history, "سجل العمليات", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HistoryScreen()))),              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(String title, String amount, Color color) {
    return Container(
      width: 280,
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 18)),
          Text(amount, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
  Widget _buildServiceItem(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.blue[50],
            child: Icon(icon, size: 30, color: Colors.blue[800]),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}