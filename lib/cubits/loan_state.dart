import '../models/loan.dart';

class LoanState {
  final List<Loan> loans;
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final String? message;

  const LoanState({
    this.loans = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.message,
  });

  LoanState copyWith({
    List<Loan>? loans,
    bool? isLoading,
    bool? isSaving,
    String? error,
    String? message,
  }) {
    return LoanState(
      loans: loans ?? this.loans,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: error,
      message: message,
    );
  }
}