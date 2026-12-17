import '../config/api_config.dart';

class Book {
  final int id;
  final String judul;
  final String penulis;
  final String penerbit;
  final int tahunTerbit;
  final int stok;
  final String? coverUrl;
  final DateTime? updatedAt;

  Book({
    required this.id,
    required this.judul,
    required this.penulis,
    required this.penerbit,
    required this.tahunTerbit,
    required this.stok,
    this.coverUrl,
    this.updatedAt,
  });

  String? get imageUrl {
    if (coverUrl == null || coverUrl!.isEmpty) return null;
    final baseHost = ApiConfig.baseUrl.replaceAll('/api', '');
    final normalized = coverUrl!
        .replaceFirst('http://127.0.0.1:8000', baseHost)
        .replaceFirst('http://localhost:8000', baseHost);
    final v = updatedAt?.millisecondsSinceEpoch ?? 0;
    return v > 0 ? '$normalized?v=$v' : normalized;
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: int.parse(json['id'].toString()),
      judul: json['judul'] ?? '',
      penulis: json['penulis'] ?? '',
      penerbit: json['penerbit'] ?? '',
      tahunTerbit: int.tryParse(json['tahun_terbit'].toString()) ?? 0,
      stok: int.tryParse(json['stok'].toString()) ?? 0,
      coverUrl: json['cover_url'],
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '')?.toLocal(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'penulis': penulis,
      'penerbit': penerbit,
      'tahun_terbit': tahunTerbit,
      'stok': stok,
      'cover_url': coverUrl,
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: int.parse(map['id'].toString()),
      judul: map['judul'] ?? '',
      penulis: map['penulis'] ?? '',
      penerbit: map['penerbit'] ?? '',
      tahunTerbit: int.tryParse(map['tahun_terbit'].toString()) ?? 0,
      stok: int.tryParse(map['stok'].toString()) ?? 0,
      coverUrl: map['cover_url'],
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'])
          : null,
    );
  }
}