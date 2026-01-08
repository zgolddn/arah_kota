import 'package:flutter/material.dart';
import '../../core/api_service.dart';
import 'dart:async';

class AdminOrderPage extends StatefulWidget {
  const AdminOrderPage({super.key});

  @override
  State<AdminOrderPage> createState() => _AdminOrderPageState();
}

class _AdminOrderPageState extends State<AdminOrderPage> {
  List<dynamic> _orders = [];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
    // Auto-refresh setiap 5 detik agar pesanan baru muncul otomatis
    _timer = Timer.periodic(const Duration(seconds: 5), (t) => _fetchOrders());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchOrders() async {
    try {
      final data = await ApiService.fetchOrders();
      setState(() => _orders = data);
    } catch (e) {
      debugPrint("Error ambil data: $e");
    }
  }

  void _konfirmasiSelesai(int id) async {
    try {
      await ApiService.updateOrderStatus(id, 'Selesai');
      _fetchOrders(); // Refresh data setelah update
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pesanan Berhasil Diselesaikan!")),
      );
    } catch (e) {
      debugPrint("Gagal konfirmasi: $e");
    }
  }

  // Menghitung total pendapatan dari semua pesanan status 'Selesai'
  int _hitungTotalPendapatan() {
    return _orders
        .where((o) => o['status'].toString() == 'Selesai')
        .fold(0, (sum, o) => sum + (o['total_price'] as int));
  }

  // Mengelompokkan pendapatan berdasarkan nomor meja
  Map<String, int> _rekapPerMeja() {
    Map<String, int> rekap = {};
    for (var o in _orders.where((o) => o['status'] == 'Selesai')) {
      String meja = o['table_number'].toString();
      int harga = o['total_price'] as int;
      rekap[meja] = (rekap[meja] ?? 0) + harga;
    }
    return rekap;
  }

  @override
  Widget build(BuildContext context) {
    var rekapMeja = _rekapPerMeja();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Dashboard Admin arah_kota"),
          backgroundColor: Colors.blue[900],
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.orange,
            tabs: [
              Tab(icon: Icon(Icons.shopping_cart), text: "Pesanan Masuk"),
              Tab(icon: Icon(Icons.bar_chart), text: "Laporan"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: DAFTAR PESANAN
            _buildOrderList(),

            // TAB 2: LAPORAN PENDAPATAN
            _buildReportPage(rekapMeja),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderList() {
    return _orders.isEmpty
        ? const Center(child: Text("Belum ada pesanan masuk."))
        : ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: _orders.length,
            itemBuilder: (context, i) {
              final o = _orders[i];
              bool isSelesai = o['status'].toString() == 'Selesai';

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isSelesai ? Colors.green : Colors.orange,
                    child: Text(o['table_number'].toString(), style: const TextStyle(color: Colors.white)),
                  ),
                  title: Text(o['items'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Total: Rp ${o['total_price']}\nWaktu: ${o['created_at']}"),
                  trailing: isSelesai
                      ? const Icon(Icons.check_circle, color: Colors.green, size: 30)
                      : ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          onPressed: () => _konfirmasiSelesai(o['id']),
                          child: const Text("SELESAI", style: TextStyle(color: Colors.white)),
                        ),
                ),
              );
            },
          );
  }

  Widget _buildReportPage(Map<String, int> rekapMeja) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          color: Colors.blue[50],
          child: Column(
            children: [
              const Text("TOTAL PENDAPATAN KESELURUHAN", style: TextStyle(color: Colors.blueGrey)),
              Text("Rp ${_hitungTotalPendapatan()}", 
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blue)),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text("Rincian per Meja", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: ListView(
            children: rekapMeja.entries.map((e) => Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: ListTile(
                leading: const Icon(Icons.table_bar, color: Colors.blue),
                title: Text("Meja ${e.key}"),
                trailing: Text("Rp ${e.value}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
              ),
            )).toList(),
          ),
        )
      ],
    );
  }
}