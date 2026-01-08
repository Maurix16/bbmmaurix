import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import 'package:audioplayers/audioplayers.dart';
import 'main.dart';

class UserPage extends StatefulWidget {
  const UserPage({super.key});

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  List<String> _registeredNumbers = []; // Simulasi database nomor lain
  String _myNumber = "";

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Load nomor saya dan daftar nomor lain yang terdaftar di HP ini
  Future<void> _loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    
    // Anggap saja kita menyimpan nomor yang sedang login saat ini (perlu ditambah di main.dart saat login)
    setState(() {
      _myNumber = prefs.getString('current_user') ?? "User";
      
      // Mengambil semua key (nomor hp) yang ada di SharedPreferences
      // Kita filter agar nomor kita sendiri tidak muncul di daftar kontak tujuan
      _registeredNumbers = prefs.getKeys()
          .where((key) => key != 'role' && key != 'current_user' && key != _myNumber)
          .toList();
    });
  }

  void _playTingSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/ting.mp3'));
    } catch (e) {
      print("Suara tidak ditemukan, pastikan file ada di assets");
    }
  }

  // Fungsi Simulasi Kirim Pesan ke Nomor Lain
  void _showSendMessageSheet(BuildContext context) {
    String? selectedRecipient;
    final TextEditingController _messageController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1A1A),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 20, left: 20, right: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Kirim Pesan (Simulasi)", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            
            // Dropdown untuk pilih nomor tujuan dari "database"
            DropdownButtonFormField<String>(
              dropdownColor: Colors.grey[900],
              decoration: const InputDecoration(labelText: "Pilih Nomor Tujuan", labelStyle: TextStyle(color: Colors.green)),
              items: _registeredNumbers.map((num) => DropdownMenuItem(value: num, child: Text(num))).toList(),
              onChanged: (val) => selectedRecipient = val,
            ),
            
            const SizedBox(height: 15),
            TextField(
              controller: _messageController,
              decoration: const InputDecoration(hintText: "Tulis pesan...", hintStyle: TextStyle(color: Colors.grey)),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () async {
                if (selectedRecipient != null && _messageController.text.isNotEmpty) {
                  _playTingSound();
                  if (await Vibration.hasVibrator() ?? false) Vibration.vibrate(duration: 100);
                  
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Pesan terkirim ke $selectedRecipient: ${_messageController.text}")),
                  );
                }
              },
              child: const Text("KIRIM PING!", style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text("BBM Messenger"),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: () => _logout(context))
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        child: const Icon(Icons.message, color: Colors.white),
        onPressed: () => _showSendMessageSheet(context),
      ),
      body: Column(
        children: [
          // Banner Profil
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)])),
            child: Row(
              children: [
                const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, color: Colors.green)),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Saya: $_myNumber", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    const Text("Status: Connected", style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                )
              ],
            ),
          ),
          
          // Daftar Chat Simulasi
          Expanded(
            child: _registeredNumbers.isEmpty 
              ? const Center(child: Text("Belum ada nomor lain yang terdaftar.\nSilahkan logout dan daftar nomor baru.", textAlign: TextAlign.center))
              : ListView.builder(
                  itemCount: _registeredNumbers.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(_registeredNumbers[index], style: const TextStyle(color: Colors.white)),
                      subtitle: const Text("Klik ikon pesan untuk mengirim PING!"),
                      trailing: const Text("D", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('role');
    await prefs.remove('current_user');
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginPage()));
  }
}