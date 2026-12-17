import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/book_cubit.dart';
import '../cubits/loan_cubit.dart';
import '../cubits/loan_state.dart';
import '../widgets/info_view.dart';

class LoanListPage extends StatelessWidget {
  const LoanListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<AuthCubit>().state.user;

    if (currentUser == null) {
      return const InfoView(
        icon: Icons.lock_outline_rounded,
        title: 'Login Diperlukan',
        subtitle: 'Silakan login terlebih dahulu untuk melihat daftar peminjaman.',
      );
    }

    return BlocBuilder<LoanCubit, LoanState>(
      builder: (context, state) {
        final loanCubit = context.read<LoanCubit>();

        if (state.isLoading && state.loans.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.error != null && state.loans.isEmpty) {
          return InfoView(
            icon: Icons.cloud_off_rounded,
            title: 'Gagal Memuat Peminjaman',
            subtitle: state.error!,
            buttonText: 'Coba Lagi',
            onPressed: loanCubit.loadLoans,
          );
        }

        if (state.loans.isEmpty) {
          return RefreshIndicator(
            onRefresh: loanCubit.loadLoans,
            child: ListView(
              children: const [
                SizedBox(height: 60),
                InfoView(
                  icon: Icons.bookmark_border_rounded,
                  title: 'Belum Ada Peminjaman',
                  subtitle: 'Pilih buku di tab Katalog untuk mulai meminjam.',
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: loanCubit.loadLoans,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            itemCount: state.loans.length,
            itemBuilder: (context, index) {
              final loan = state.loans[index];
              final isMine = loan.userId == currentUser.id;
              final isDipinjam = loan.status.toLowerCase() == 'dipinjam';
              final bookTitle =
                  loan.book?.judul ?? 'Buku #${loan.bookId}';

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            bookTitle,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: (isDipinjam
                                    ? AppColors.warning
                                    : AppColors.success)
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            loan.status,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isDipinjam
                                  ? AppColors.warning
                                  : AppColors.success,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Pinjam: ${loan.tanggalPinjam}',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textGrey)),
                    Text('Kembali: ${loan.tanggalKembali ?? "-"}',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textGrey)),
                    if (!isMine)
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          'Peminjaman milik pengguna lain',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.danger),
                        ),
                      ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (isDipinjam)
                          TextButton.icon(
                            onPressed: () async {
                              final ok = await loanCubit.returnBook(loan.id);
                              if (ok && context.mounted) {
                                context.read<BookCubit>().loadBooks();
                              }
                            },
                            icon: const Icon(Icons.assignment_turned_in_rounded,
                                size: 18),
                            label: const Text('Kembalikan'),
                          ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                              foregroundColor: AppColors.danger),
                          onPressed: () async {
                            final ok = await loanCubit.deleteLoan(loan.id);
                            if (ok && context.mounted) {
                              context.read<BookCubit>().loadBooks();
                            }
                          },
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 18),
                          label: const Text('Hapus'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}