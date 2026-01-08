import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class AdminQrPage extends StatefulWidget {
  const AdminQrPage({super.key});

  @override
  State<AdminQrPage> createState() => _AdminQrPageState();
}

class _AdminQrPageState extends State<AdminQrPage> {
  final TextEditingController _tableController = TextEditingController(text: "1");
  // GANTI dengan IP Laptop Anda yang muncul di terminal node server.js
  String ipAddress = "192.168.1.11"; 

  @override
  Widget build(BuildContext context) {
    // Port 5000 adalah port Flutter Web kita
    String qrUrl = "http://$ipAddress:5000/#/order?table=${_tableController.text}";

    return Scaffold(
      appBar: AppBar(title: const Text("Generate QR Meja")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: _tableController,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Masukkan Nomor Meja"),
                onChanged: (val) => setState(() {}),
              ),
              const SizedBox(height: 30),
              QrImageView(
                data: qrUrl,
                version: QrVersions.auto,
                size: 250.0,
              ),
              const SizedBox(height: 20),
              Text("Link: $qrUrl", style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text("MEJA ${_tableController.text}", 
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}