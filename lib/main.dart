import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseKey = String.fromEnvironment('SUPABASE_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final configured =
      supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;

  if (configured) {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseKey,
    );
  }

  runApp(NexoApp(configured: configured));
}

class NexoApp extends StatelessWidget {
  final bool configured;

  const NexoApp({super.key, required this.configured});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NEXO CASH',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF090812),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF9147FF),
          secondary: Color(0xFFB58AFF),
        ),
      ),
      home: configured
          ? const AuthScreen()
          : const Scaffold(
              body: Center(
                child: Text(
                  'NEXO CASH\nيحتاج إعداد الاتصال بقاعدة البيانات',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20),
                ),
              ),
            ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();

  bool isLogin = true;
  bool loading = false;

  Future<void> submit() async {
    if (email.text.trim().isEmpty ||
        password.text.isEmpty ||
        (!isLogin && name.text.trim().isEmpty)) {
      message('يرجى ملء جميع الحقول');
      return;
    }

    setState(() => loading = true);

    try {
      final auth = Supabase.instance.client.auth;

      if (isLogin) {
        await auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text,
        );
        message('تم تسجيل الدخول بنجاح');
      } else {
        await auth.signUp(
          email: email.text.trim(),
          password: password.text,
          data: {'full_name': name.text.trim()},
        );
        message('تم إنشاء الحساب. تحقق من بريدك الإلكتروني إذا طُلب منك ذلك.');
      }
    } on AuthException catch (e) {
      message(e.message);
    } catch (e) {
      message('حدث خطأ، حاول مرة أخرى');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Column(
              children: [
                const Icon(
                  Icons.account_balance_wallet,
                  size: 75,
                  color: Color(0xFF9147FF),
                ),
                const SizedBox(height: 15),
                const Text(
                  'NEXO CASH',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const Text(
                  'Connect. Earn. Grow.',
                  style: TextStyle(color: Colors.white54),
                ),
                const SizedBox(height: 35),
                Text(
                  isLogin ? 'مرحباً بعودتك' : 'إنشاء حساب جديد',
                  style: const TextStyle(fontSize: 23),
                ),
                const SizedBox(height: 25),
                if (!isLogin)
                  field(name, 'الاسم الكامل', Icons.person),
                field(email, 'البريد الإلكتروني', Icons.email),
                field(
                  password,
                  'كلمة المرور',
                  Icons.lock,
                  secret: true,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: loading ? null : submit,
                    child: loading
                        ? const CircularProgressIndicator()
                        : Text(isLogin ? 'تسجيل الدخول' : 'إنشاء الحساب'),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => isLogin = !isLogin);
                  },
                  child: Text(
                    isLogin
                        ? 'ليس لديك حساب؟ أنشئ حساباً'
                        : 'لديك حساب؟ سجل الدخول',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget field(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool secret = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        obscureText: secret,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFF9147FF)),
          hintText: hint,
          filled: true,
          fillColor: const Color(0xFF171323),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
