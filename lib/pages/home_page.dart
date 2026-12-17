import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/auth_state.dart';
import '../cubits/book_cubit.dart';
import '../cubits/book_state.dart';
import '../cubits/connectivity_cubit.dart';
import '../cubits/loan_cubit.dart';
import '../cubits/theme_cubit.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? Colors.grey.shade900 : Colors.white,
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
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                user.email,
                style: const TextStyle(color: AppColors.textGrey),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    context.read<AuthCubit>().logout();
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
              _buildConnectivityBanner(),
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
      padding: EdgeInsets.fromLTRB(24, topPadding + 16, 16, 20),
      decoration: const BoxDecoration(
        gradient: AppColors.mainGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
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
          // Tombol Mode Terang / Gelap (disimpan ke SQLite)
          BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, mode) {
              final isDark = mode == ThemeMode.dark;
              return IconButton(
                tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  color: Colors.white,
                ),
                onPressed: () => context.read<ThemeCubit>().toggleTheme(),
              );
            },
          ),
          const SizedBox(width: 4),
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

  Widget _buildConnectivityBanner() {
    return BlocBuilder<ConnectivityCubit, ConnectivityState>(
      builder: (context, conn) {
        final lastSync = context.select((BookCubit c) => c.state.lastSync);
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: conn.isOnline
                ? Colors.green.shade700
                : Colors.orange.shade800,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                conn.isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  conn.isOnline
                      ? 'Online • Sinkron terakhir: ${lastSync ?? "Belum ada"}'
                      : 'Offline (Data SQLite) • Sinkron terakhir: ${lastSync ?? "-"}',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBookList(BuildContext context) {
    return BlocBuilder<BookCubit, BookState>(
      builder: (context, state) {
        final bookCubit = context.read<BookCubit>();

        if (state.isLoading && state.books.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.error != null && state.books.isEmpty) {
          return InfoView(
            icon: Icons.cloud_off_rounded,
            title: 'Oops, gagal terhubung',
            subtitle: state.error!,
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
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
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