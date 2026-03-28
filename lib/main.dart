import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

// استيراد الملفات الخاصة بك (تأكد من صحة أسماء المجلدات)
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/register_screen.dart';
import 'screens/transfer_screen.dart';

void main() async {
  // ضمان تهيئة بيئة فلاتر قبل تشغيل أي كود غير متزامن
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة Hive (قاعدة البيانات المحلية)
  await Hive.initFlutter();
  
  // فتح الصندوق لتخزين بيانات المستخدم
  // ملاحظة: هذا الاسم 'userBox' يجب أن يكون موحداً في كل مكان استخدمناه
  await Hive.openBox('userBox');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // التحقق من حالة تسجيل الدخول المحفوظة
    var box = Hive.box('userBox');
    bool isLoggedIn = box.get('isLoggedIn', defaultValue: false);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..loadLocalUser()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false, // إخفاء شريط Debug المائل
        title: 'CashPocket',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          scaffoldBackgroundColor: Colors.grey[100],
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: true,
          ),
        ),
        home: isLoggedIn ? const HomeScreen() : const LoginScreen(),
        
        // تعريف المسارات (Routes) للتنقل السهل
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/home': (context) => const HomeScreen(),
          '/transfer': (context) => const TransferScreen(),
        },
      ),
    );
  }
}