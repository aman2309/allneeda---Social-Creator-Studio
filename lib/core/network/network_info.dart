import 'package:connectivity_plus/connectivity_plus.dart';

/// Network connectivity checker
abstract class NetworkInfo {
  Future<bool> get isConnected;
}

/// NetworkInfo implementation using connectivity_plus
class NetworkInfoImpl implements NetworkInfo {
  NetworkInfoImpl(this._connectivity);

  final Connectivity _connectivity;

  @override
  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }
}

