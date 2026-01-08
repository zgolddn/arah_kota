import 'package:flutter/material.dart';
import '../../core/api_service.dart';
import '../../models/product.dart';

class AdminMenuPage extends StatefulWidget {
  const AdminMenuPage({super.key});

  @override
  State<AdminMenuPage> createState() => _AdminMenuPageState();
}

class _AdminMenuPageState extends State<AdminMenuPage> {
  List<Product> _menu = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  // Fungsi mengambil data terbaru dari server
  void _loadMenu() async {
    try {
      final data = await ApiService.fetchMenu();
      setState(() {
        _menu = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal memuat menu: $e")),
      );
    }
  }

  // DIALOG FORM (Digunakan untuk TAMBAH dan EDIT)
  void _showForm(Product? product) {
    final nameCtrl = TextEditingController(text: product?.name ?? "");
    final priceCtrl = TextEditingController(text: product?.price.toString() ?? "");
    final catCtrl = TextEditingController(text: product?.category ?? "");

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product == null ? "Tambah Menu Baru" : "Edit Menu"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Nama Menu", hintText: "Contoh: Es Teh Manis"),
              ),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(labelText: "Harga (Rp)", hintText: "Contoh: 5000"),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: catCtrl,
                decoration: const InputDecoration(labelText: "Kategori", hintText: "Makanan / Minuman"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("BATAL", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[900]),
            onPressed: () async {
              if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty) return;

              try {
                if (product == null) {
                  // Jika data baru (CREATE)
                  await ApiService.addProduct(
                    nameCtrl.text,
                    int.parse(priceCtrl.text),
                    catCtrl.text,
                  );
                } else {
                  // Jika edit data lama (UPDATE)
                  await ApiService.updateProduct(
                    product.id!,
                    nameCtrl.text,
                    int.parse(priceCtrl.text),
                    catCtrl.text,
                  );
                }
                if (!mounted) return;
                Navigator.pop(context);
                _loadMenu(); // Refresh daftar menu
              } catch (e) {
                debugPrint("Error Simpan: $e");
              }
            },
            child: const Text("SIMPAN", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // DIALOG KONFIRMASI HAPUS
  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Menu?"),
        content: const Text("Data yang dihapus tidak dapat dikembalikan."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("BATAL")),
          TextButton(
            onPressed: () async {
              await ApiService.deleteProduct(id);
              if (!mounted) return;
              Navigator.pop(context);
              _loadMenu();
            },
            child: const Text("HAPUS", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kelola Menu"),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _menu.isEmpty
              ? const Center(child: Text("Menu kosong. Klik + untuk menambah."))
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: _menu.length,
                  itemBuilder: (context, i) {
                    final p = _menu[i];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                      child: ListTile(
                        title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("Rp ${p.price} • ${p.category}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Tombol Edit
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showForm(p),
                            ),
                            // Tombol Hapus
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _confirmDelete(p.id!),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      // Tombol Floating untuk Tambah Menu
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(null),
        backgroundColor: Colors.blue[900],
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}