import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _phoneController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedCurrency = 'YER';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تحويل أموال")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: "رقم هاتف المستلم", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "المبلغ", border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: _selectedCurrency,
                  items: const [
                    DropdownMenuItem(value: "YER", child: Text("يمني")),
                    DropdownMenuItem(value: "USD", child: Text("دولار")),
                    DropdownMenuItem(value: "SAR", child: Text("سعودي")),
                  ],
                  onChanged: (val) => setState(() => _selectedCurrency = val!),
                ),
              ],
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                       primary: Colors.blue,
              ),
              onPressed: () async {
                if (_phoneController.text.isEmpty || _amountController.text.isEmpty) return;
                
                String res = await Provider.of<AuthProvider>(context, listen: false)
                    .transferMoney(_phoneController.text, double.parse(_amountController.text), _selectedCurrency);
                
                if (res == "success") {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("تم التحويل بنجاح"), backgroundColor: Colors.green));
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res), backgroundColor: Colors.red));
                }
              },
              child: const Text("إرسال", style: TextStyle(color: Colors.white, fontSize: 18)),
            )
          ],
        ),
      ),
    );
  }
}