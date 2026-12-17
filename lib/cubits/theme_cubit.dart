import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../database/local_db.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  final LocalDb db;

  ThemeCubit({LocalDb? db})
      : db = db ?? LocalDb.instance,
        super(ThemeMode.light);

  Future<void> loadTheme() async {
    final value = await db.getSetting('theme_mode');
    if (value == 'dark') {
      emit(ThemeMode.dark);
    } else {
      emit(ThemeMode.light);
    }
  }

  Future<void> toggleTheme() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await db.setSetting('theme_mode', next == ThemeMode.dark ? 'dark' : 'light');
    emit(next);
  }
}