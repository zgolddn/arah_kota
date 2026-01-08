import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  // IP Laptop Anda (Pastikan HP dan Laptop di WiFi yang sama)
  static const String baseUrl = "http://192.168.1.11:3000/api";

  // ==========================================================
  // 1. MANAJEMEN MENU (CRUD - Create, Read, Update, Delete)
  // ==========================================================

  // Ambil semua daftar menu
  static Future<List<Product>> fetchMenu() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/menu'));
      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception("Gagal memuat menu");
      }
    } catch (e) {
      rethrow;
    }
  }

  // Tambah menu baru
  static Future<void> addProduct(String name, int price, String category) async {
    try {
      await http.post(
        Uri.parse('$baseUrl/menu'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'price': price,
          'category': category,
        }),
      );
    } catch (e) {
      rethrow;
    }
  }

  // Edit/Update menu yang sudah ada
  static Future<void> updateProduct(int id, String name, int price, String category) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/menu/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'price': price,
          'category': category,
        }),
      );
      if (response.statusCode != 200) throw Exception("Gagal update menu");
    } catch (e) {
      rethrow;
    }
  }

  // Hapus menu
  static Future<void> deleteProduct(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/menu/$id'));
      if (response.statusCode != 200) throw Exception("Gagal hapus menu");
    } catch (e) {
      rethrow;
    }
  }

  // ==========================================================
  // 2. MANAJEMEN PESANAN (Orders)
  // ==========================================================

  // Kirim pesanan (Akan otomatis APPEND jika meja sudah ada pesanan pending)
  static Future<void> kirimPesanan(String tableNumber, String items, int totalPrice) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/pesan'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'table_number': tableNumber,
          'items': items,
          'total_price': totalPrice,
        }),
      );
      if (response.statusCode != 200) throw Exception("Gagal mengirim pesanan");
    } catch (e) {
      rethrow;
    }
  }

  // Ambil histori semua pesanan (Untuk Dashboard Admin)
  static Future<List<dynamic>> fetchOrders() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/orders'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Gagal mengambil histori pesanan");
      }
    } catch (e) {
      rethrow;
    }
  }

  // Update status pesanan (Tombol SELESAI di Dashboard Admin)
  static Future<void> updateOrderStatus(int id, String status) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/orders/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': status}),
      );
      if (response.statusCode != 200) throw Exception("Gagal update status");
    } catch (e) {
      rethrow;
    }
  }

  // ==========================================================
  // 3. FITUR AUTO-LOGOUT
  // ==========================================================

  // Cek apakah meja masih memiliki pesanan pending
  static Future<bool> isTableCleared(String tableId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/check-table/$tableId'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['isCleared']; // Mengembalikan true jika sudah lunas/selesai
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}