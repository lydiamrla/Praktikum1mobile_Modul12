import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubits/auth_cubit.dart';
import 'cubits/auth_state.dart';
import 'cubits/book_cubit.dart';
import 'cubits/book_state.dart';
import 'cubits/connectivity_cubit.dart';
import 'cubits/loan_cubit.dart';
import 'cubits/loan_state.dart';
import 'cubits/theme_cubit.dart';
import 'pages/home_page.dart';
import 'services/api_service.dart';
import 'utils/helpers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp(api: ApiService()));
}

class MyApp extends StatelessWidget {
  final ApiService api;

  const MyApp({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()..loadTheme()),
        BlocProvider(create: (_) => ConnectivityCubit()),
        BlocProvider(create: (_) => AuthCubit(api)..checkLogin()),
        BlocProvider(create: (_) => BookCubit(api)..loadBooks()),
        BlocProvider(create: (_) => LoanCubit(api)),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'SiPustaka Offline-First',
            debugShowCheckedModeBanner: false,
            themeMode: themeMode,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.indigo,
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),
            home: MultiBlocListener(
              listeners: [
                // Sinkronisasi otomatis saat internet kembali tersambung
                BlocListener<ConnectivityCubit, ConnectivityState>(
                  listenWhen: (prev, curr) => !prev.isOnline && curr.isOnline,
                  listener: (context, state) {
                    showMessage('Kembali online! Menyinkronkan data...');
                    context.read<BookCubit>().loadBooks(silent: true);
                    if (context.read<AuthCubit>().state.isLoggedIn) {
                      context.read<LoanCubit>().loadLoans(silent: true);
                    }
                  },
                ),
                // Feedback Auth
                BlocListener<AuthCubit, AuthState>(
                  listener: (context, state) {
                    if (state.error != null) {
                      showMessage(state.error!, isError: true);
                    } else if (state.message != null) {
                      showMessage(state.message!);
                    }
                    if (state.isLoggedIn) {
                      context.read<LoanCubit>().loadLoans(silent: true);
                    }
                  },
                ),
                // Feedback Book
                BlocListener<BookCubit, BookState>(
                  listener: (context, state) {
                    if (state.error != null) {
                      showMessage(state.error!, isError: true);
                    } else if (state.message != null) {
                      showMessage(state.message!);
                    }
                  },
                ),
                // Feedback Loan
                BlocListener<LoanCubit, LoanState>(
                  listener: (context, state) {
                    if (state.error != null) {
                      showMessage(state.error!, isError: true);
                    } else if (state.message != null) {
                      showMessage(state.message!);
                    }
                  },
                ),
              ],
              child: const HomePage(),
            ),
          );
        },
      ),
    );
  }
}