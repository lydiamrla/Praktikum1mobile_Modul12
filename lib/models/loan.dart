import 'book.dart';
import 'user.dart';

class Loan {
  final int id;
  final int bookId;
  final int userId;
  final String tanggalPinjam;
  final String? tanggalKembali;
  final String status; // "Dipinjam" atau "Dikembalikan"
  final Book? book;    // opsional jika API menyertakan relasi book
  final User? user;    // opsional jika API menyertakan relasi user

  Loan({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.tanggalPinjam,
    this.tanggalKembali,
    required this.status,
    this.book,
    this.user,
  });

  factory Loan.fromJson(Map<String, dynamic> json) {
    return Loan(
      id: int.parse(json['id'].toString()),
      bookId: int.parse(json['book_id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      tanggalPinjam: json['tanggal_pinjam'] ?? '-',
      tanggalKembali: json['tanggal_kembali'],
      status: json['status'] ?? 'Dipinjam',
      book: json['book'] is Map<String, dynamic>
          ? Book.fromJson(json['book'])
          : null,
      user: json['user'] is Map<String, dynamic>
          ? User.fromJson(json['user'])
          : null,
    );
  }

  bool get isDipinjam => status.toLowerCase() == 'dipinjam';
}