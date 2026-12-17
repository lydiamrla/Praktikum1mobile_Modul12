import 'package:flutter_bloc/flutter_bloc.dart';
import '../database/local_db.dart';
import '../services/api_service.dart';
import 'loan_state.dart';

class LoanCubit extends Cubit<LoanState> {
  final ApiService api;
  final LocalDb db;

  LoanCubit(this.api, {LocalDb? db})
      : db = db ?? LocalDb.instance,
        super(const LoanState());

  Future<void> loadLoans({bool silent = false}) async {
    // 1. Tampilkan dari SQLite dulu
    final localLoans = await db.getLoansLocal();
    emit(state.copyWith(
      loans: localLoans,
      isLoading: !silent && localLoans.isEmpty,
      error: null,
      message: null,
    ));

    // 2. Sinkronkan dengan API
    try {
      final serverLoans = await api.getLoans();
      await db.replaceLoans(serverLoans);
      emit(state.copyWith(loans: serverLoans, isLoading: false));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: localLoans.isEmpty ? e.toString() : null,
      ));
    }
  }

  Future<bool> borrowBook(int bookId) async {
    emit(state.copyWith(isSaving: true, error: null, message: null));
    try {
      final today = DateTime.now().toIso8601String().split('T').first;
      final loan = await api.createLoan(bookId: bookId, tanggalPinjam: today);
      await db.upsertLoan(loan);
      await loadLoans(silent: true);
      emit(state.copyWith(
        isSaving: false,
        message: 'Buku berhasil dipinjam',
      ));
      return true;
    } catch (e) {
      emit(state.copyWith(isSaving: false, error: e.toString()));
      return false;
    }
  }

  Future<bool> returnBook(int id) async {
    emit(state.copyWith(isSaving: true, error: null, message: null));
    try {
      final updated = await api.returnLoan(id);
      await db.upsertLoan(updated);
      await loadLoans(silent: true);
      emit(state.copyWith(
        isSaving: false,
        message: 'Buku berhasil dikembalikan',
      ));
      return true;
    } catch (e) {
      emit(state.copyWith(isSaving: false, error: e.toString()));
      return false;
    }
  }

  Future<bool> deleteLoan(int id) async {
    emit(state.copyWith(isSaving: true, error: null, message: null));
    try {
      await api.deleteLoan(id);
      await db.deleteLoanLocal(id);
      await loadLoans(silent: true);
      emit(state.copyWith(
        isSaving: false,
        message: 'Riwayat peminjaman dihapus',
      ));
      return true;
    } catch (e) {
      emit(state.copyWith(isSaving: false, error: e.toString()));
      return false;
    }
  }
}