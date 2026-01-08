import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'admin_page.dart';
import 'user_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? role = prefs.getString('role');
  runApp(MyApp(initialRole: role));
}

class MyApp extends StatelessWidget {
  final String? initialRole;
  const MyApp({super.key, this.initialRole});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF00A9E0),
        scaffoldBackgroundColor: Colors.black,
      ),
      home: initialRole == 'admin'
          ? const AdminPage()
          : (initialRole == 'user' ? const UserPage() : const LoginPage()),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isRegisterMode = false; // Flag untuk pindah ke tampilan daftar

  // Fungsi untuk Registrasi (Simpan ke SharedPreferences)
  Future<void> _register() async {
    if (_phoneController.text.isEmpty || _passwordController.text.isEmpty) {
      _showSnackBar("Nomor dan Password tidak boleh kosong");
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    // Simpan password dengan key nomor telepon
    await prefs.setString(_phoneController.text, _passwordController.text);

    _showSnackBar("Registrasi Berhasil! Silahkan Login.");
    setState(() => _isRegisterMode = false);
  }

  // Fungsi untuk Login
  Future<void> _login(String role) async {
    String phone = _phoneController.text;
    String pass = _passwordController.text;

    // Logika Admin (Static)
    if (role == 'admin' && phone == 'admin' && pass == '12345') {
      _navigateTo(const AdminPage(), 'admin');
      return;
    }

    // Logika User (Cek Database SharedPreferences)
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedPassword = prefs.getString(phone);

    if (role == 'user' && savedPassword != null && savedPassword == pass) {
      _navigateTo(const UserPage(), 'user');
    } else {
      _showSnackBar("Nomor Telepon atau Password salah!");
    }
  }

  void _navigateTo(Widget page, String role) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('role', role);

    // TAMBAHKAN INI: Simpan nomor yang sedang login agar UserPage tahu siapa "Saya"
    await prefs.setString('current_user', _phoneController.text);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 80),
          child: Column(
            children: [
              // Logo BBM
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFF00A9E0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.chat_bubble,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _isRegisterMode ? "DAFTAR BBM" : "BBM",
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 40),

              // Input Nomor Telepon
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Nomor Telepon / User ID",
                  filled: true,
                  fillColor: Colors.grey[900],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // Input Password
              TextField(
                controller: _passwordController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Password",
                  filled: true,
                  fillColor: Colors.grey[900],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              if (!_isRegisterMode) ...[
                // Tombol Login User
                _buildButton(
                  "SIGN IN AS USER",
                  const Color(0xFF00A9E0),
                  () => _login('user'),
                ),
                const SizedBox(height: 10),
                // Tombol Login Admin
                _buildButton(
                  "SIGN IN AS ADMIN",
                  Colors.redAccent,
                  () => _login('admin'),
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () => setState(() => _isRegisterMode = true),
                  child: const Text(
                    "Belum punya akun? Daftar disini",
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ] else ...[
                // Tombol Register
                _buildButton("BUAT AKUN BARU", Colors.green, _register),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => setState(() => _isRegisterMode = false),
                  child: const Text(
                    "Sudah punya akun? Masuk",
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton(String text, Color color, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
