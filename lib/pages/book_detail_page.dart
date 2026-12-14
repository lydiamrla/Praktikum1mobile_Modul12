import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/book_cubit.dart';
import '../cubits/book_state.dart';
import '../cubits/loan_cubit.dart';
import '../models/book.dart';
import '../utils/helpers.dart';
import '../widgets/gradient_button.dart';
import 'book_form_page.dart';

class BookDetailPage extends StatelessWidget {
  final Book book;

  const BookDetailPage({super.key, required this.book});

  Future<void> _confirmDelete(BuildContext context, Book current) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.delete_forever_rounded,
            color: AppColors.danger, size: 48),
        title: const Text('Hapus Buku?'),
        content: Text('"${current.judul}" akan dihapus permanen.',
            textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true || !context.mounted) return;
    final success = await context.read<BookCubit>().deleteBook(current.id);
    if (success && context.mounted) Navigator.pop(context);
  }

  Future<void> _showBorrowDialog(BuildContext context, Book current) async {
    final now = DateTime.now();
    final pinjamStr = now.toIso8601String().split('T').first;
    final kembaliStr =
        now.add(const Duration(days: 7)).toIso8601String().split('T').first;

    final pinjamCtrl = TextEditingController(text: pinjamStr);
    final kembaliCtrl = TextEditingController(text: kembaliStr);

    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Pinjam Buku'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Meminjam "${current.judul}"'),
            const SizedBox(height: 16),
            TextField(
              controller: pinjamCtrl,
              decoration: const InputDecoration(
                labelText: 'Tanggal Pinjam (YYYY-MM-DD)',
                prefixIcon: Icon(Icons.date_range_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: kembaliCtrl,
              decoration: const InputDecoration(
                labelText: 'Tanggal Kembali (YYYY-MM-DD)',
                prefixIcon: Icon(Icons.event_available_rounded),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Konfirmasi Pinjam'),
          ),
        ],
      ),
    );

    if (yakin != true || !context.mounted) return;

    final success = await context.read<LoanCubit>().borrowBook(
          bookId: current.id,
          tanggalPinjam: pinjamCtrl.text.trim(),
          tanggalKembali: kembaliCtrl.text.trim(),
        );

    if (success && context.mounted) {
      context.read<BookCubit>().loadBooks(); // Perbarui stok buku
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookCubit, BookState>(
      builder: (context, state) {
        final current = state.books.firstWhere(
          (b) => b.id == book.id,
          orElse: () => book,
        );
        final isLoggedIn = context.watch<AuthCubit>().state.isLoggedIn;

        return Scaffold(
          body: Column(
            children: [
              _buildHeader(context, current, isLoggedIn),
              if (state.isSaving) const LinearProgressIndicator(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      context.read<BookCubit>().loadBookDetail(current.id),
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (current.hasCover) ...[
                        GestureDetector(
                          onTap: () => openUrl(current.coverUrl!),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.network(
                              current.imageUrl,
                              height: 260,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const SizedBox(
                                height: 120,
                                child: Center(
                                  child: Icon(Icons.broken_image_rounded,
                                      size: 48, color: AppColors.textGrey),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: TextButton.icon(
                            onPressed: () => openUrl(current.coverUrl!),
                            icon: const Icon(Icons.open_in_new_rounded, size: 18),
                            label: const Text('Buka Sampul di Browser'),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          children: [
                            _infoRow('Penulis', current.penulis),
                            const Divider(height: 24),
                            _infoRow('Penerbit', current.penerbit),
                            const Divider(height: 24),
                            _infoRow('Tahun Terbit', '${current.tahunTerbit}'),
                            const Divider(height: 24),
                            _infoRow('Stok Tersedia', '${current.stok} eksemplar'),
                          ],
                        ),
                      ),
                      if (isLoggedIn) ...[
                        const SizedBox(height: 24),
                        GradientButton(
                          text: current.stok > 0
                              ? 'Pinjam Buku Ini'
                              : 'Stok Buku Habis',
                          icon: Icons.bookmark_add_rounded,
                          onPressed: current.stok > 0
                              ? () => _showBorrowDialog(context, current)
                              : () => showMessage('Stok buku sedang habis',
                                  isError: true),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, Book current, bool isLoggedIn) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(12, topPadding + 8, 12, 24),
      decoration: const BoxDecoration(
        gradient: AppColors.mainGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              const Spacer(),
              // Tambah, ubah, dan hapus buku hanya muncul setelah login
              if (isLoggedIn) ...[
                IconButton(
                  icon: const Icon(Icons.edit_rounded, color: Colors.white),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => BookFormPage(book: current)),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_rounded, color: Colors.white),
                  onPressed: () => _confirmDelete(context, current),
                ),
              ],
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              current.judul,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textGrey)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: AppColors.textDark),
          ),
        ),
      ],
    );
  }
}