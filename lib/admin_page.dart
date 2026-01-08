import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  Future<void> _logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!context.mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text("BBM Admin", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => _logout(context),
          )
        ],
      ),
      body: Column(
        children: [
          // Bar Status Profil Admin
          Container(
            padding: const EdgeInsets.all(15),
            color: const Color(0xFF00A9E0),
            child: Row(
              children: [
                const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, color: Colors.blue)),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text("Admin Center", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    Text("PIN: 2B05ADMIN", style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          // Daftar Chat
          Expanded(
            child: ListView(
              children: [
                _buildChatTile("User 1", "Laporan harian sudah siap bos", "10:30", "R"),
                _buildChatTile("Support IT", "Server sedang maintenance", "09:15", "D"),
                _buildChatTile("HRD", "Ada jadwal interview jam 2", "Yesterday", "P"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatTile(String name, String msg, String time, String status) {
    return ListTile(
      leading: Container(
        width: 50, height: 50,
        decoration: BoxDecoration(color: Colors.grey[800], borderRadius: BorderRadius.circular(5)),
        child: const Icon(Icons.person, color: Colors.white),
      ),
      title: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      subtitle: Text(msg, style: const TextStyle(color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(time, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: status == 'R' ? Colors.blue : Colors.grey[700], shape: BoxShape.circle),
            child: Text(status, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}