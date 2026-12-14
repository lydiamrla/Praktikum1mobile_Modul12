import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/auth_state.dart';
import '../cubits/book_cubit.dart';
import '../cubits/book_state.dart';
import '../cubits/loan_cubit.dart';
import '../models/user.dart';
import '../widgets/book_card.dart';
import '../widgets/info_view.dart';
import 'book_detail_page.dart';
import 'book_form_page.dart';
import 'loan_list_page.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tabIndex = 0;

  void _openLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  void _showProfile(BuildContext context, User user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.primary,
                child: Text(
                  user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              Text(user.name,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              Text(user.email,
                  style: const TextStyle(color: AppColors.textGrey)),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    context.read<AuthCubit>().logout();
                    context.read<LoanCubit>().clearLoans();
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Logout'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final user = authState.user;

        return Scaffold(
          // Tombol Tambah Buku hanya muncul setelah login
          floatingActionButton: (_tabIndex == 0 && user != null)
              ? FloatingActionButton.extended(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BookFormPage()),
                  ),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Tambah Buku'),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (idx) {
              setState(() => _tabIndex = idx);
              if (idx == 1 && user != null) {
                context.read<LoanCubit>().loadLoans();
              }
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book_rounded),
                label: 'Katalog Buku',
              ),
              NavigationDestination(
                icon: Icon(Icons.bookmark_border_rounded),
                selectedIcon: Icon(Icons.bookmark_rounded),
                label: 'Peminjaman',
              ),
            ],
          ),
          body: Column(
            children: [
              _buildHeader(context, authState),
              Expanded(
                child: _tabIndex == 0
                    ? _buildBookList(context)
                    : const LoanListPage(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, AuthState authState) {
    final topPadding = MediaQuery.of(context).padding.top;
    final user = authState.user;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, topPadding + 16, 24, 24),
      decoration: const BoxDecoration(
        gradient: AppColors.mainGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user == null ? 'Halo, Tamu' : 'Halo, ${user.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Perpustakaan Kampus SiPustaka',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          if (!authState.isChecking)
            user == null
                ? ElevatedButton.icon(
                    onPressed: () => _openLogin(context),
                    icon: const Icon(Icons.login_rounded, size: 18),
                    label: const Text('Login'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      shape: const StadiumBorder(),
                    ),
                  )
                : GestureDetector(
                    onTap: () => _showProfile(context, user),
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.white,
                      child: Text(
                        user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
        ],
      ),
    );
  }

  Widget _buildBookList(BuildContext context) {
    return BlocBuilder<BookCubit, BookState>(
      builder: (context, state) {
        final bookCubit = context.read<BookCubit>();

        if (state.isLoading && state.books.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.errorText != null && state.books.isEmpty) {
          return InfoView(
            icon: Icons.cloud_off_rounded,
            title: 'Oops, gagal terhubung',
            subtitle: state.errorText!,
            buttonText: 'Coba Lagi',
            onPressed: bookCubit.loadBooks,
          );
        }

        if (state.books.isEmpty) {
          return RefreshIndicator(
            onRefresh: bookCubit.loadBooks,
            child: ListView(
              children: const [
                SizedBox(height: 40),
                InfoView(
                  icon: Icons.menu_book_outlined,
                  title: 'Belum ada buku',
                  subtitle: 'Login untuk menambahkan koleksi buku baru.',
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: bookCubit.loadBooks,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            itemCount: state.books.length,
            itemBuilder: (context, index) {
              final book = state.books[index];
              return BookCard(
                book: book,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => BookDetailPage(book: book)),
                ),
              );
            },
          ),
        );
      },
    );
  }
}