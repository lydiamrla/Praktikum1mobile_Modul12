import 'package:flutter_bloc/flutter_bloc.dart';
import '../database/local_db.dart';
import '../models/upload_file.dart';
import '../services/api_service.dart';
import 'book_state.dart';

class BookCubit extends Cubit<BookState> {
  final ApiService api;
  final LocalDb db;

  BookCubit(this.api, {LocalDb? db})
      : db = db ?? LocalDb.instance,
        super(const BookState());

  String _formatNow() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final ss = now.second.toString().padLeft(2, '0');
    return '${now.day}/${now.month}/${now.year} $hh:$mm:$ss';
  }

  Future<void> loadBooks({bool silent = false}) async {
    // 1. Tampilkan data dari SQLite terlebih dahulu
    final localBooks = await db.getBooksLocal();
    final savedSync = await db.getSetting('last_sync_books');
    emit(state.copyWith(
      books: localBooks,
      lastSync: savedSync,
      isLoading: !silent && localBooks.isEmpty,
      error: null,
      message: null,
    ));

    // 2. Sinkronkan dengan REST API Laravel
    try {
      final serverBooks = await api.getBooks();
      await db.replaceBooks(serverBooks);
      final nowText = _formatNow();
      await db.setSetting('last_sync_books', nowText);
      emit(state.copyWith(
        books: serverBooks,
        lastSync: nowText,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: localBooks.isEmpty ? e.toString() : null,
      ));
    }
  }

  Future<void> loadBookDetail(int id) async {
    final local = await db.getBookLocal(id);
    if (local != null) {
      emit(state.copyWith(selectedBook: local, isLoading: false, error: null));
    } else {
      emit(state.copyWith(isLoading: true, error: null));
    }

    try {
      final fresh = await api.getBook(id);
      await db.upsertBook(fresh);
      emit(state.copyWith(selectedBook: fresh, isLoading: false));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: local == null ? e.toString() : null,
      ));
    }
  }

  Future<bool> createBook({
    required String judul,
    required String penulis,
    required String penerbit,
    required String tahunTerbit,
    required String stok,
    UploadFile? cover,
  }) async {
    emit(state.copyWith(isSaving: true, error: null, message: null));
    try {
      final created = await api.createBook(
        judul: judul,
        penulis: penulis,
        penerbit: penerbit,
        tahunTerbit: tahunTerbit,
        stok: stok,
        cover: cover,
      );
      await db.upsertBook(created);
      await loadBooks(silent: true);
      emit(state.copyWith(
        isSaving: false,
        message: 'Buku berhasil ditambahkan',
      ));
      return true;
    } catch (e) {
      emit(state.copyWith(isSaving: false, error: e.toString()));
      return false;
    }
  }

  Future<bool> updateBook({
    required int id,
    required String judul,
    required String penulis,
    required String penerbit,
    required String tahunTerbit,
    required String stok,
    UploadFile? cover,
    bool removeCover = false,
  }) async {
    emit(state.copyWith(isSaving: true, error: null, message: null));
    try {
      final updated = await api.updateBook(
        id: id,
        judul: judul,
        penulis: penulis,
        penerbit: penerbit,
        tahunTerbit: tahunTerbit,
        stok: stok,
        cover: cover,
        removeCover: removeCover,
      );
      await db.upsertBook(updated);
      await loadBooks(silent: true);
      emit(state.copyWith(
        selectedBook: updated,
        isSaving: false,
        message: 'Buku berhasil diperbarui',
      ));
      return true;
    } catch (e) {
      emit(state.copyWith(isSaving: false, error: e.toString()));
      return false;
    }
  }

  Future<bool> deleteBook(int id) async {
    emit(state.copyWith(isSaving: true, error: null, message: null));
    try {
      await api.deleteBook(id);
      await db.deleteBookLocal(id);
      await loadBooks(silent: true);
      emit(state.copyWith(
        isSaving: false,
        message: 'Buku berhasil dihapus',
      ));
      return true;
    } catch (e) {
      emit(state.copyWith(isSaving: false, error: e.toString()));
      return false;
    }
  }
}