import 'package:flutter/material.dart';
import 'screens/admin/dashboard_admin.dart'; // Impor Dashboard, bukan Menu Page langsung
import 'screens/customer/customer_menu_page.dart';

void main() {
  runApp(const ArahKotaApp());
}

class ArahKotaApp extends StatelessWidget {
  const ArahKotaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'arah_kota',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true, 
        colorSchemeSeed: Colors.blue
      ),
      onGenerateRoute: (settings) {
        final Uri uri = Uri.parse(settings.name ?? '/');
        
        // Rute untuk Pelanggan (Scan QR)
        if (uri.path == '/order') {
          String? tableId = uri.queryParameters['table'];
          return MaterialPageRoute(
            builder: (_) => CustomerMenuPage(tableId: tableId ?? "0"),
          );
        }
        
        // Rute default untuk Admin (Masuk ke Dashboard agar ada Sidebar)
        return MaterialPageRoute(builder: (_) => const DashboardAdmin());
      },
      // HALAMAN UTAMA: Harus DashboardAdmin agar Sidebar/Drawer muncul
      home: const DashboardAdmin(),
    );
  }
}