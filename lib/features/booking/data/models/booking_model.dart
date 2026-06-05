import 'package:hive/hive.dart';

class BookingModel {
  final String bookingId; // BME-XXXXX
  final String eventId;
  final String eventTitle;
  final String userName;
  final String userEmail;
  final String tierName;
  final int quantity;
  final double totalPrice;
  final DateTime bookingDate;
  final String qrData;

  BookingModel({
    required this.bookingId,
    required this.eventId,
    required this.eventTitle,
    required this.userName,
    required this.userEmail,
    required this.tierName,
    required this.quantity,
    required this.totalPrice,
    required this.bookingDate,
    required this.qrData,
  });

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'eventId': eventId,
      'eventTitle': eventTitle,
      'userName': userName,
      'userEmail': userEmail,
      'tierName': tierName,
      'quantity': quantity,
      'totalPrice': totalPrice,
      'bookingDate': bookingDate.millisecondsSinceEpoch,
      'qrData': qrData,
    };
  }

  factory BookingModel.fromMap(Map<dynamic, dynamic> map) {
    return BookingModel(
      bookingId: map['bookingId'] as String,
      eventId: map['eventId'] as String,
      eventTitle: map['eventTitle'] as String,
      userName: map['userName'] as String,
      userEmail: map['userEmail'] as String,
      tierName: map['tierName'] as String,
      quantity: (map['quantity'] as num).toInt(),
      totalPrice: (map['totalPrice'] as num).toDouble(),
      bookingDate: DateTime.fromMillisecondsSinceEpoch(map['bookingDate'] as int),
      qrData: map['qrData'] as String,
    );
  }
}

// Custom Manual Hive TypeAdapter for BookingModel (TypeId: 2)
class BookingModelAdapter extends TypeAdapter<BookingModel> {
  @override
  final int typeId = 2;

  @override
  BookingModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BookingModel(
      bookingId: fields[0] as String,
      eventId: fields[1] as String,
      eventTitle: fields[2] as String,
      userName: fields[3] as String,
      userEmail: fields[4] as String,
      tierName: fields[5] as String,
      quantity: fields[6] as int,
      totalPrice: fields[7] as double,
      bookingDate: fields[8] as DateTime,
      qrData: fields[9] as String,
    );
  }

  @override
  void write(BinaryWriter writer, BookingModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.bookingId)
      ..writeByte(1)
      ..write(obj.eventId)
      ..writeByte(2)
      ..write(obj.eventTitle)
      ..writeByte(3)
      ..write(obj.userName)
      ..writeByte(4)
      ..write(obj.userEmail)
      ..writeByte(5)
      ..write(obj.tierName)
      ..writeByte(6)
      ..write(obj.quantity)
      ..writeByte(7)
      ..write(obj.totalPrice)
      ..writeByte(8)
      ..write(obj.bookingDate)
      ..writeByte(9)
      ..write(obj.qrData);
  }
}
