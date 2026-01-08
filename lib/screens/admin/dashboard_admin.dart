import 'package:flutter/material.dart';
import 'admin_menu_page.dart';
import 'admin_order_page.dart';
import 'admin_qr_page.dart';

class DashboardAdmin extends StatefulWidget {
  const DashboardAdmin({super.key});

  @override
  State<DashboardAdmin> createState() => _DashboardAdminState();
}

class _DashboardAdminState extends State<DashboardAdmin> {
  int _selectedIndex = 0;

  // Daftar halaman
  final List<Widget> _pages = [
    const AdminOrderPage(), // Index 0
    const AdminMenuPage(),  // Index 1
    const AdminQrPage(),    // Index 2
  ];

  // Judul untuk AppBar
  final List<String> _titles = [
    "Daftar Pesanan Masuk",
    "Manajemen Menu",
    "Cetak QR Meja",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar di sini WAJIB ada agar tombol Sidebar (Tiga Garis) muncul
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      
      // Sidebar (Drawer)
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue[900]),
              child: const Text(
                "ADMIN PANEL\nARAH KOTA",
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_cart),
              title: const Text("Pesanan Masuk"),
              selected: _selectedIndex == 0,
              onTap: () {
                setState(() => _selectedIndex = 0);
                Navigator.pop(context); // Tutup drawer
              },
            ),
            ListTile(
              leading: const Icon(Icons.restaurant_menu),
              title: const Text("Kelola Menu"),
              selected: _selectedIndex == 1,
              onTap: () {
                setState(() => _selectedIndex = 1);
                Navigator.pop(context); // Tutup drawer
              },
            ),
            ListTile(
              leading: const Icon(Icons.qr_code),
              title: const Text("Cetak QR"),
              selected: _selectedIndex == 2,
              onTap: () {
                setState(() => _selectedIndex = 2);
                Navigator.pop(context); // Tutup drawer
              },
            ),
          ],
        ),
      ),
      
      // Menampilkan halaman yang dipilih
      body: _pages[_selectedIndex],
    );
  }
}