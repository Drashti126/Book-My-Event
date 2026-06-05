import 'package:hive/hive.dart';

class SponsorshipBidModel {
  final String bidId;
  final String eventId;
  final String eventTitle;
  final String sponsorName;
  final double bidAmount;
  String status; // Pending, Approved, Rejected (mutable on admin action)
  final DateTime bidDate;

  SponsorshipBidModel({
    required this.bidId,
    required this.eventId,
    required this.eventTitle,
    required this.sponsorName,
    required this.bidAmount,
    this.status = 'Pending',
    required this.bidDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'bidId': bidId,
      'eventId': eventId,
      'eventTitle': eventTitle,
      'sponsorName': sponsorName,
      'bidAmount': bidAmount,
      'status': status,
      'bidDate': bidDate.millisecondsSinceEpoch,
    };
  }

  factory SponsorshipBidModel.fromMap(Map<dynamic, dynamic> map) {
    return SponsorshipBidModel(
      bidId: map['bidId'] as String,
      eventId: map['eventId'] as String,
      eventTitle: map['eventTitle'] as String,
      sponsorName: map['sponsorName'] as String,
      bidAmount: (map['bidAmount'] as num).toDouble(),
      status: map['status'] as String? ?? 'Pending',
      bidDate: DateTime.fromMillisecondsSinceEpoch(map['bidDate'] as int),
    );
  }
}

// Custom Manual Hive TypeAdapter for SponsorshipBidModel (TypeId: 3)
class SponsorshipBidModelAdapter extends TypeAdapter<SponsorshipBidModel> {
  @override
  final int typeId = 3;

  @override
  SponsorshipBidModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SponsorshipBidModel(
      bidId: fields[0] as String,
      eventId: fields[1] as String,
      eventTitle: fields[2] as String,
      sponsorName: fields[3] as String,
      bidAmount: fields[4] as double,
      status: fields[5] as String? ?? 'Pending',
      bidDate: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SponsorshipBidModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.bidId)
      ..writeByte(1)
      ..write(obj.eventId)
      ..writeByte(2)
      ..write(obj.eventTitle)
      ..writeByte(3)
      ..write(obj.sponsorName)
      ..writeByte(4)
      ..write(obj.bidAmount)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.bidDate);
  }
}
