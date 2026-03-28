import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("إنشاء حساب جديد")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "الاسم الكامل", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: "رقم الهاتف", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _passController,
                obscureText: true,
                decoration: const InputDecoration(labelText: "كلمة المرور", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 30),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                       primary: Colors.blue,
                      ),
                      onPressed: () async {
                        if (_nameController.text.isEmpty || 
                            _phoneController.text.isEmpty || 
                            _passController.text.isEmpty) return;

                        setState(() => _isLoading = true);
                        
                        // استدعاء دالة التسجيل من البروفايدر
                        bool success = await Provider.of<AuthProvider>(context, listen: false).register(
                          _nameController.text,
                          _phoneController.text,
                          _passController.text,
                        );

                        setState(() => _isLoading = false);

                        if (success && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("تم إنشاء الحساب! قم بتسجيل الدخول الآن"), backgroundColor: Colors.green),
                          );
                          Navigator.pop(context); // العودة لشاشة تسجيل الدخول
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("فشل إنشاء الحساب، ربما الرقم مسجل مسبقاً"), backgroundColor: Colors.red),
                          );
                        }
                      },
                      child: const Text("إنشاء حساب", style: TextStyle(color: Colors.white, fontSize: 18)),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}