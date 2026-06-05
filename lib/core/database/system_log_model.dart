import 'package:hive/hive.dart';

class SystemLogModel {
  final String logId;
  final DateTime timestamp;
  final String message;
  final String type; // user, admin, sponsor, system

  SystemLogModel({
    required this.logId,
    required this.timestamp,
    required this.message,
    required this.type,
  });
}

// Custom Manual Hive TypeAdapter for SystemLogModel (TypeId: 4)
class SystemLogModelAdapter extends TypeAdapter<SystemLogModel> {
  @override
  final int typeId = 4;

  @override
  SystemLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SystemLogModel(
      logId: fields[0] as String,
      timestamp: fields[1] as DateTime,
      message: fields[2] as String,
      type: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, SystemLogModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.logId)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.message)
      ..writeByte(3)
      ..write(obj.type);
  }
}
