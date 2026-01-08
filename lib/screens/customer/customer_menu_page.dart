import 'package:flutter/material.dart';
import 'dart:async';
import '../../core/api_service.dart';
import '../../models/product.dart';

// --- 1. HALAMAN UTAMA MENU PELANGGAN ---
class CustomerMenuPage extends StatefulWidget {
  final String tableId;
  const CustomerMenuPage({super.key, required this.tableId});

  @override
  State<CustomerMenuPage> createState() => _CustomerMenuPageState();
}

class _CustomerMenuPageState extends State<CustomerMenuPage> {
  List<Product> menu = [];
  List<dynamic> _confirmedOrders = [];
  Map<int, int> cart = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    try {
      final m = await ApiService.fetchMenu();
      final all = await ApiService.fetchOrders();
      setState(() {
        menu = m;
        _confirmedOrders = all.where((o) => 
          o['table_number'].toString() == widget.tableId && 
          o['status'].toString() == 'Pending'
        ).toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  int get _totalNota => _confirmedOrders.fold(0, (sum, o) => sum + (o['total_price'] as int));
  
  int get _totalCart {
    int total = 0;
    cart.forEach((id, qty) {
      if (qty > 0) {
        final item = menu.firstWhere((p) => p.id == id);
        total += item.price * qty;
      }
    });
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Menu Meja ${widget.tableId}"),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                if (_confirmedOrders.isNotEmpty) _buildNotaWidget(),
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text("Tambah Pesanan:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                ...menu.map((p) => Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ListTile(
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("Rp ${p.price}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if ((cart[p.id] ?? 0) > 0)
                          IconButton(
                            icon: const Icon(Icons.remove_circle, color: Colors.red),
                            onPressed: () => setState(() => cart[p.id!] = cart[p.id]! - 1),
                          ),
                        if ((cart[p.id] ?? 0) > 0) Text("${cart[p.id]}"),
                        IconButton(
                          icon: const Icon(Icons.add_circle, color: Colors.green),
                          onPressed: () => setState(() => cart[p.id!] = (cart[p.id] ?? 0) + 1),
                        ),
                      ],
                    ),
                  ),
                )).toList(),
                const SizedBox(height: 100),
              ],
            ),
      bottomNavigationBar: _totalCart > 0
          ? Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[900], padding: const EdgeInsets.symmetric(vertical: 15)),
                onPressed: () async {
                  String items = cart.entries.where((e) => e.value > 0).map((e) => "${e.value}x ${menu.firstWhere((p) => p.id == e.key).name}").join(", ");
                  await ApiService.kirimPesanan(widget.tableId, items, _totalCart);
                  if (!mounted) return;
                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => SuccessOrderPage(tableId: widget.tableId)), (route) => false);
                },
                child: Text("KIRIM PESANAN - Rp $_totalCart", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          : null,
    );
  }

  Widget _buildNotaWidget() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.orangeAccent)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Nota Pesanan Aktif", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const Divider(),
          ..._confirmedOrders.map((o) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Expanded(child: Text(o['items'])), Text("Rp ${o['total_price']}")],
            ),
          )).toList(),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Total Tagihan Sementara:", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("Rp $_totalNota", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue)),
            ],
          ),
        ],
      ),
    );
  }
}

// --- 2. HALAMAN TUNGGU DENGAN NOTA ---
class SuccessOrderPage extends StatefulWidget {
  final String tableId;
  const SuccessOrderPage({super.key, required this.tableId});

  @override
  State<SuccessOrderPage> createState() => _SuccessOrderPageState();
}

class _SuccessOrderPageState extends State<SuccessOrderPage> {
  Timer? _timer;
  List<dynamic> _myOrders = [];

  @override
  void initState() {
    super.initState();
    _fetchCurrentOrders();
    _timer = Timer.periodic(const Duration(seconds: 5), (t) async {
      bool isCleared = await ApiService.isTableCleared(widget.tableId);
      if (isCleared) {
        _timer?.cancel();
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const FinalLogoutPage()), (route) => false);
      } else {
        _fetchCurrentOrders();
      }
    });
  }

  void _fetchCurrentOrders() async {
    try {
      final all = await ApiService.fetchOrders();
      if (!mounted) return;
      setState(() {
        _myOrders = all.where((o) => o['table_number'].toString() == widget.tableId && o['status'].toString() == 'Pending').toList();
      });
    } catch (e) { debugPrint("Error: $e"); }
  }

  int get _totalBayar => _myOrders.fold(0, (sum, o) => sum + (o['total_price'] as int));

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 60),
            const Icon(Icons.check_circle, size: 80, color: Colors.green),
            const Text("Pesanan Terkirim!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey[300]!)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("RINCIAN PESANAN SAYA", style: TextStyle(fontWeight: FontWeight.bold)),
                  const Divider(),
                  ..._myOrders.map((o) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: Text(o['items'])), Text("Rp ${o['total_price']}")]),
                  )).toList(),
                  const Divider(),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text("TOTAL:", style: TextStyle(fontWeight: FontWeight.bold)),
                    Text("Rp $_totalBayar", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
                  ]),
                ],
              ),
            ),
            const CircularProgressIndicator(),
            const SizedBox(height: 10),
            const Text("Menunggu konfirmasi kasir...", style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CustomerMenuPage(tableId: widget.tableId))),
              child: const Text("TAMBAH PESANAN LAIN"),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 3. HALAMAN AKHIR ---
class FinalLogoutPage extends StatelessWidget {
  const FinalLogoutPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restaurant, size: 80, color: Colors.blue),
            SizedBox(height: 20),
            Text("Terima Kasih!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text("Pembayaran telah diterima, Sesi selesai."),
          ],
        ),
      ),
    );
  }
}