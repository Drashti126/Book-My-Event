import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'dart:math';
import '../database/system_log_model.dart';
import '../database/database_keys.dart';

class SystemLogService {
  final Box<SystemLogModel> _logsBox = Hive.box<SystemLogModel>(DatabaseKeys.logsBox);

  List<SystemLogModel> get logs => _logsBox.values.toList().reversed.toList();

  void addLog(String message, String type) {
    final logId = 'LOG-${Random().nextInt(900000) + 100000}';
    final log = SystemLogModel(
      logId: logId,
      timestamp: DateTime.now(),
      message: message,
      type: type,
    );
    _logsBox.put(logId, log);
  }

  void clearLogs() {
    _logsBox.clear();
    addLog('System log console cleared successfully.', 'system');
  }
}

// Global Provider for SystemLogService
final systemLogServiceProvider = Provider<SystemLogService>((ref) {
  return SystemLogService();
});

// StateNotifier for reactive logs stream
class SystemLogsNotifier extends StateNotifier<List<SystemLogModel>> {
  final SystemLogService _service;

  SystemLogsNotifier(this._service) : super(_service.logs) {
    // Dynamically react to all NoSQL box inserts reactively!
    Hive.box<SystemLogModel>(DatabaseKeys.logsBox).watch().listen((event) {
      if (mounted) {
        state = _service.logs;
      }
    });
  }

  void addLog(String message, String type) {
    _service.addLog(message, type);
    // state will auto-refresh via the box listener above!
  }

  void clearLogs() {
    _service.clearLogs();
    // state will auto-refresh via the box listener above!
  }
}

final systemLogsProvider = StateNotifierProvider<SystemLogsNotifier, List<SystemLogModel>>((ref) {
  final service = ref.watch(systemLogServiceProvider);
  return SystemLogsNotifier(service);
});
