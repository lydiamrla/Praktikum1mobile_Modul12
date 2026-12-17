import '../models/book.dart';

class BookState {
  final List<Book> books;
  final Book? selectedBook;
  final bool isLoading;
  final bool isSaving;
  final String? lastSync;
  final String? error;
  final String? message;

  const BookState({
    this.books = const [],
    this.selectedBook,
    this.isLoading = false,
    this.isSaving = false,
    this.lastSync,
    this.error,
    this.message,
  });

  BookState copyWith({
    List<Book>? books,
    Book? selectedBook,
    bool? isLoading,
    bool? isSaving,
    String? lastSync,
    String? error,
    String? message,
  }) {
    return BookState(
      books: books ?? this.books,
      selectedBook: selectedBook ?? this.selectedBook,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      lastSync: lastSync ?? this.lastSync,
      error: error,
      message: message,
    );
  }
}