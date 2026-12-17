import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/book.dart';
import '../models/loan.dart';
import '../models/user.dart';

class LocalDb {
  LocalDb._();
  static final LocalDb instance = LocalDb._();
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'sipustaka_offline.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE session (
            id INTEGER PRIMARY KEY,
            token TEXT,
            user_id INTEGER,
            name TEXT,
            email TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE books (
            id INTEGER PRIMARY KEY,
            judul TEXT,
            penulis TEXT,
            penerbit TEXT,
            tahun_terbit INTEGER,
            stok INTEGER,
            cover_url TEXT,
            updated_at TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE loans (
            id INTEGER PRIMARY KEY,
            book_id INTEGER,
            user_id INTEGER,
            tanggal_pinjam TEXT,
            tanggal_kembali TEXT,
            status TEXT,
            book_title TEXT,
            user_name TEXT
          )
        ''');
      },
    );
    return _db!;
  }

  // --- SESSION ---
  Future<void> saveSession(String token, User user) async {
    final db = await database;
    await db.insert(
      'session',
      {
        'id': 1,
        'token': token,
        'user_id': user.id,
        'name': user.name,
        'email': user.email,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getSession() async {
    final db = await database;
    final rows = await db.query('session', where: 'id = 1');
    return rows.isNotEmpty ? rows.first : null;
  }

  Future<String?> getToken() async {
    final s = await getSession();
    return s?['token'] as String?;
  }

  Future<void> clearSession() async {
    final db = await database;
    await db.delete('session');
  }

  // --- SETTINGS (TEMA & WAKTU SINKRONISASI) ---
  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final rows = await db.query('settings', where: 'key = ?', whereArgs: [key]);
    return rows.isNotEmpty ? rows.first['value'] as String? : null;
  }

  // --- BOOKS ---
  Future<void> replaceBooks(List<Book> books) async {
    final db = await database;
    final batch = db.batch();
    batch.delete('books');
    for (final b in books) {
      batch.insert('books', b.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<void> upsertBook(Book book) async {
    final db = await database;
    await db.insert('books', book.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteBookLocal(int id) async {
    final db = await database;
    await db.delete('books', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Book>> getBooksLocal() async {
    final db = await database;
    final rows = await db.query('books', orderBy: 'id DESC');
    return rows.map((e) => Book.fromMap(e)).toList();
  }

  Future<Book?> getBookLocal(int id) async {
    final db = await database;
    final rows = await db.query('books', where: 'id = ?', whereArgs: [id]);
    return rows.isNotEmpty ? Book.fromMap(rows.first) : null;
  }

  // --- LOANS ---
  Future<void> replaceLoans(List<Loan> loans) async {
    final db = await database;
    final batch = db.batch();
    batch.delete('loans');
    for (final l in loans) {
      batch.insert('loans', l.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<void> upsertLoan(Loan loan) async {
    final db = await database;
    await db.insert('loans', loan.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteLoanLocal(int id) async {
    final db = await database;
    await db.delete('loans', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Loan>> getLoansLocal() async {
    final db = await database;
    final rows = await db.query('loans', orderBy: 'id DESC');
    return rows.map((e) => Loan.fromMap(e)).toList();
  }
}