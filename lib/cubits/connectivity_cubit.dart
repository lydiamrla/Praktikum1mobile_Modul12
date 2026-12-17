import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ConnectivityState {
  final bool isOnline;
  final bool wasOffline;

  const ConnectivityState({
    required this.isOnline,
    this.wasOffline = false,
  });
}

class ConnectivityCubit extends Cubit<ConnectivityState> {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _sub;

  ConnectivityCubit() : super(const ConnectivityState(isOnline: true)) {
    _init();
  }

  Future<void> _init() async {
    final results = await _connectivity.checkConnectivity();
    final online = _hasConnection(results);
    emit(ConnectivityState(isOnline: online, wasOffline: !online));

    _sub = _connectivity.onConnectivityChanged.listen((results) {
      final nowOnline = _hasConnection(results);
      final justReconnected = !state.isOnline && nowOnline;
      emit(ConnectivityState(
        isOnline: nowOnline,
        wasOffline: justReconnected ? true : !nowOnline,
      ));
    });
  }

  bool _hasConnection(List<ConnectivityResult> results) {
    return results.any((r) =>
        r == ConnectivityResult.wifi ||
        r == ConnectivityResult.mobile ||
        r == ConnectivityResult.ethernet);
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}