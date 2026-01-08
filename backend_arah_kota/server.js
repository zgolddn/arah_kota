const express = require('express');
const sqlite3 = require('sqlite3').verbose();
const bodyParser = require('body-parser');
const cors = require('cors');

const app = express();
const PORT = 3000;

// Middleware agar backend bisa menerima JSON dan bisa diakses dari HP (Cross-Origin)
app.use(cors());
app.use(bodyParser.json());

// 1. Inisialisasi Database SQLite
const db = new sqlite3.Database('./arah_kota.db', (err) => {
    if (err) {
        console.error("Gagal koneksi database:", err.message);
    } else {
        console.log("Database arah_kota.db siap digunakan.");
    }
});

// 2. Membuat Tabel
db.serialize(() => {
    // Tabel Produk (Menu)
    db.run(`CREATE TABLE IF NOT EXISTS products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        price INTEGER,
        category TEXT
    )`);

    // Tabel Pesanan (Orders)
    db.run(`CREATE TABLE IF NOT EXISTS orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        table_number TEXT,
        items TEXT,
        total_price INTEGER,
        status TEXT DEFAULT 'Pending',
        created_at DATETIME DEFAULT (DATETIME('now', 'localtime'))
    )`);
});

// --- API UNTUK MANAJEMEN MENU (CRUD) ---

// Ambil semua menu
app.get('/api/menu', (req, res) => {
    db.all("SELECT * FROM products", [], (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json(rows);
    });
});

// Tambah menu baru
app.post('/api/menu', (req, res) => {
    const { name, price, category } = req.body;
    db.run("INSERT INTO products (name, price, category) VALUES (?, ?, ?)", 
    [name, price, category], function(err) {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ id: this.lastID });
    });
});

// Edit menu (Update)
app.put('/api/menu/:id', (req, res) => {
    const { name, price, category } = req.body;
    db.run("UPDATE products SET name = ?, price = ?, category = ? WHERE id = ?", 
    [name, price, category, req.params.id], function(err) {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ message: "Menu diperbarui" });
    });
});

// Hapus menu (Delete)
app.delete('/api/menu/:id', (req, res) => {
    db.run("DELETE FROM products WHERE id = ?", [req.params.id], function(err) {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ message: "Menu dihapus" });
    });
});

// --- API UNTUK PESANAN (LOGIKA APPEND ORDER) ---

app.post('/api/pesan', (req, res) => {
    const { table_number, items, total_price } = req.body;

    // Cek apakah meja tersebut memiliki pesanan yang masih 'Pending'
    const checkQuery = "SELECT * FROM orders WHERE table_number = ? AND status = 'Pending'";
    
    db.get(checkQuery, [table_number], (err, row) => {
        if (err) return res.status(500).json({ error: err.message });

        if (row) {
            // JIKA ADA: Tambahkan teks ke bawah (Append) dan jumlahkan harga
            const updatedItems = row.items + "\n--- TAMBAH PESANAN ---\n" + items;
            const updatedTotal = row.total_price + total_price;
            
            const updateQuery = "UPDATE orders SET items = ?, total_price = ? WHERE id = ?";
            db.run(updateQuery, [updatedItems, updatedTotal, row.id], function(err) {
                if (err) return res.status(500).json({ error: err.message });
                res.json({ message: "Item ditambahkan", id: row.id });
            });
        } else {
            // JIKA TIDAK ADA: Buat baris pesanan baru
            const insertQuery = "INSERT INTO orders (table_number, items, total_price) VALUES (?, ?, ?)";
            db.run(insertQuery, [table_number, items, total_price], function(err) {
                if (err) return res.status(500).json({ error: err.message });
                res.json({ message: "Pesanan awal dibuat", id: this.lastID });
            });
        }
    });
});

// Ambil semua histori pesanan (Dashboard Admin)
app.get('/api/orders', (req, res) => {
    db.all("SELECT * FROM orders ORDER BY id DESC", [], (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json(rows);
    });
});

// Update status pesanan (Konfirmasi Selesai/Lunas)
app.patch('/api/orders/:id', (req, res) => {
    const { status } = req.body;
    db.run("UPDATE orders SET status = ? WHERE id = ?", [status, req.params.id], function(err) {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ message: "Status diperbarui" });
    });
});

// Cek apakah meja sudah lunas (Untuk Auto-Logout Pelanggan)
app.get('/api/check-table/:tableId', (req, res) => {
    const query = "SELECT COUNT(*) as count FROM orders WHERE table_number = ? AND status = 'Pending'";
    db.get(query, [req.params.tableId], (err, row) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ isCleared: row.count === 0 });
    });
});

// Menjalankan Server
app.listen(PORT, '0.0.0.0', () => {
    console.log(`-----------------------------------------`);
    console.log(`Backend arah_kota AKTIF`);
    console.log(`URL API: http://192.168.1.11:${PORT}/api`);
    console.log(`Logika: Append Order & Full CRUD Menu`);
    console.log(`-----------------------------------------`);
});