import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';

class AuthProvider with ChangeNotifier {
  final String baseUrl = "http://192.168.8.174/wallet_api"; 
  
  Map<String, dynamic> _userData = {};
  Map<String, dynamic> get userData => _userData;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // 1. دالة تسجيل الدخول
  Future<bool> login(String phone, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      var response = await http.post(
        Uri.parse('$baseUrl/login.php'),
        body: jsonEncode({"phone": phone, "password": password}),
      );

      var data = jsonDecode(response.body);

      if (data['status'] == 'success' && data['data'] != null) {
        // تحويل البيانات لضمان عدم حدوث خطأ في النوع
        _userData = Map<String, dynamic>.from(data['data']);
        
        var box = Hive.box('userBox');
        await box.put('isLoggedIn', true);
        await box.put('userData', _userData);
        
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Login Error: $e");
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }

  // 2. دالة إنشاء حساب جديد
  Future<bool> register(String name, String phone, String password) async {
    try {
      var response = await http.post(
        Uri.parse('$baseUrl/register.php'),
        body: jsonEncode({
          "name": name, 
          "phone": phone, 
          "password": password
        }),
      );
      var data = jsonDecode(response.body);
      return data['status'] == 'success';
    } catch (e) {
      debugPrint("Register Error: $e");
      return false;
    }
  }

  // 3. دالة تحويل الأموال
  Future<String> transferMoney(String receiverPhone, double amount, String currency) async {
    try {
      var response = await http.post(
        Uri.parse('$baseUrl/transfer.php'),
        body: jsonEncode({
          "sender_id": _userData['id'],
          "receiver_phone": receiverPhone,
          "amount": amount,
          "currency": currency
        }),
      );
      var data = jsonDecode(response.body);
      return data['status'] == 'success' ? "success" : data['message'];
    } catch (e) {
      return "فشل الاتصال بالسيرفر";
    }
  }

  // 4. تحميل بيانات المستخدم (إصلاح الخطأ الأصفر Exception)
  void loadLocalUser() {
    var box = Hive.box('userBox');
    var data = box.get('userData');
    
    if (data != null) {
      _userData = Map<String, dynamic>.from(data);
      
      // نستخدم microtask لتجنب استدعاء notifyListeners أثناء بناء الواجهة
      Future.microtask(() {
        notifyListeners();
      });
    }
  }

  // 5. تسجيل الخروج
  void logout() {
    var box = Hive.box('userBox');
    box.clear();
    _userData = {};
    notifyListeners();
  }
  // دالة جلب سجل العمليات المضافة
List<dynamic> _transactionHistory = [];
List<dynamic> get transactionHistory => _transactionHistory;

Future<void> fetchTransactionHistory() async {
  _isLoading = true;
  notifyListeners(); // إظهار مؤشر التحميل

  try {
    var userId = _userData['id']; 
    if (userId == null) return;

    var response = await http.post(
      Uri.parse('$baseUrl/get_transaction.php'),
      body: jsonEncode({"user_id": userId}),
    );

    var data = jsonDecode(response.body);
    if (data['status'] == 'success') {
      _transactionHistory = data['data'];
    }
  } catch (e) {
    debugPrint("Fetch History Error: $e");
  } finally {
    _isLoading = false;
    notifyListeners(); // تحديث الشاشة بالبيانات الجديدة
  }
}
  
}