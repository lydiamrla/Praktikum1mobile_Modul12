import 'book.dart';
import 'user.dart';

class Loan {
  final int id;
  final int bookId;
  final int userId;
  final String tanggalPinjam;
  final String? tanggalKembali;
  final String status;
  final String? bookTitle;
  final String? userName;
  final Book? book;
  final User? user;

  Loan({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.tanggalPinjam,
    this.tanggalKembali,
    required this.status,
    this.bookTitle,
    this.userName,
    this.book,
    this.user,
  });

  factory Loan.fromJson(Map<String, dynamic> json) {
    final bookObj =
        json['book'] is Map<String, dynamic> ? Book.fromJson(json['book']) : null;
    final userObj =
        json['user'] is Map<String, dynamic> ? User.fromJson(json['user']) : null;
    return Loan(
      id: int.parse(json['id'].toString()),
      bookId: int.parse(json['book_id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      tanggalPinjam: json['tanggal_pinjam'] ?? '',
      tanggalKembali: json['tanggal_kembali'],
      status: json['status'] ?? 'Dipinjam',
      bookTitle: bookObj?.judul ?? json['book_title'],
      userName: userObj?.name ?? json['user_name'],
      book: bookObj,
      user: userObj,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'book_id': bookId,
      'user_id': userId,
      'tanggal_pinjam': tanggalPinjam,
      'tanggal_kembali': tanggalKembali,
      'status': status,
      'book_title': book?.judul ?? bookTitle,
      'user_name': user?.name ?? userName,
    };
  }

  factory Loan.fromMap(Map<String, dynamic> map) {
    return Loan(
      id: int.parse(map['id'].toString()),
      bookId: int.parse(map['book_id'].toString()),
      userId: int.parse(map['user_id'].toString()),
      tanggalPinjam: map['tanggal_pinjam'] ?? '',
      tanggalKembali: map['tanggal_kembali'],
      status: map['status'] ?? 'Dipinjam',
      bookTitle: map['book_title'],
      userName: map['user_name'],
    );
  }
}