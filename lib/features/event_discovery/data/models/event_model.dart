import 'package:hive/hive.dart';

// ==================== TICKET TIER MODEL ====================
class TicketTier {
  final String name; // VIP, Standard, Couple Pass
  final double price;
  final int totalSeats;
  int bookedSeats; // dynamic mutable field inside the runtime model

  TicketTier({
    required this.name,
    required this.price,
    required this.totalSeats,
    this.bookedSeats = 0,
  });

  int get remainingSeats => totalSeats - bookedSeats;

  // JSON serialization helpers
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'totalSeats': totalSeats,
      'bookedSeats': bookedSeats,
    };
  }

  factory TicketTier.fromMap(Map<dynamic, dynamic> map) {
    return TicketTier(
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      totalSeats: (map['totalSeats'] as num).toInt(),
      bookedSeats: (map['bookedSeats'] as num).toInt(),
    );
  }
}

// Custom Manual Hive TypeAdapter for TicketTier (TypeId: 1)
class TicketTierAdapter extends TypeAdapter<TicketTier> {
  @override
  final int typeId = 1;

  @override
  TicketTier read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TicketTier(
      name: fields[0] as String,
      price: fields[1] as double,
      totalSeats: fields[2] as int,
      bookedSeats: fields[3] as int,
    );
  }

  @override
  void write(BinaryWriter writer, TicketTier obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.price)
      ..writeByte(2)
      ..write(obj.totalSeats)
      ..writeByte(3)
      ..write(obj.bookedSeats);
  }
}

// ==================== EVENT MODEL ====================
class EventModel {
  final String id;
  final String title;
  final String category; // Music, Comedy, Tech, Sports
  final String description;
  final String bannerUrl;
  final String venue;
  final DateTime date;
  final String time;
  final List<TicketTier> ticketTiers;
  final List<String> speakers;
  final List<String> galleryUrls;
  bool isTrending;
  bool isSponsored;
  String? sponsorCompany;
  int sponsorReach;
  int sponsorClicks;

  EventModel({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.bannerUrl,
    required this.venue,
    required this.date,
    required this.time,
    required this.ticketTiers,
    required this.speakers,
    required this.galleryUrls,
    this.isTrending = false,
    this.isSponsored = false,
    this.sponsorCompany,
    this.sponsorReach = 0,
    this.sponsorClicks = 0,
  });

  // dynamic helper to check if event date has passed
  bool get isPastEvent {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final eventDate = DateTime(date.year, date.month, date.day);
    return eventDate.isBefore(today);
  }

  // JSON serialization helpers
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'description': description,
      'bannerUrl': bannerUrl,
      'venue': venue,
      'date': date.millisecondsSinceEpoch,
      'time': time,
      'ticketTiers': ticketTiers.map((x) => x.toMap()).toList(),
      'speakers': speakers,
      'galleryUrls': galleryUrls,
      'isTrending': isTrending,
      'isSponsored': isSponsored,
      'sponsorCompany': sponsorCompany,
      'sponsorReach': sponsorReach,
      'sponsorClicks': sponsorClicks,
    };
  }

  factory EventModel.fromMap(Map<dynamic, dynamic> map) {
    return EventModel(
      id: map['id'] as String,
      title: map['title'] as String,
      category: map['category'] as String,
      description: map['description'] as String,
      bannerUrl: map['bannerUrl'] as String,
      venue: map['venue'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      time: map['time'] as String,
      ticketTiers: (map['ticketTiers'] as List<dynamic>)
          .map((x) => TicketTier.fromMap(x as Map<dynamic, dynamic>))
          .toList(),
      speakers: List<String>.from(map['speakers'] as List<dynamic>),
      galleryUrls: List<String>.from(map['galleryUrls'] as List<dynamic>),
      isTrending: map['isTrending'] as bool? ?? false,
      isSponsored: map['isSponsored'] as bool? ?? false,
      sponsorCompany: map['sponsorCompany'] as String?,
      sponsorReach: (map['sponsorReach'] as num? ?? 0).toInt(),
      sponsorClicks: (map['sponsorClicks'] as num? ?? 0).toInt(),
    );
  }
}

// Custom Manual Hive TypeAdapter for EventModel (TypeId: 0)
class EventModelAdapter extends TypeAdapter<EventModel> {
  @override
  final int typeId = 0;

  @override
  EventModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EventModel(
      id: fields[0] as String,
      title: fields[1] as String,
      category: fields[2] as String,
      description: fields[3] as String,
      bannerUrl: fields[4] as String,
      venue: fields[5] as String,
      date: fields[6] as DateTime,
      time: fields[7] as String,
      ticketTiers: (fields[8] as List).cast<TicketTier>(),
      speakers: (fields[9] as List).cast<String>(),
      galleryUrls: (fields[10] as List).cast<String>(),
      isTrending: fields[11] as bool? ?? false,
      isSponsored: fields[12] as bool? ?? false,
      sponsorCompany: fields[13] as String?,
      sponsorReach: (fields[14] as num? ?? 0).toInt(),
      sponsorClicks: (fields[15] as num? ?? 0).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, EventModel obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.bannerUrl)
      ..writeByte(5)
      ..write(obj.venue)
      ..writeByte(6)
      ..write(obj.date)
      ..writeByte(7)
      ..write(obj.time)
      ..writeByte(8)
      ..write(obj.ticketTiers)
      ..writeByte(9)
      ..write(obj.speakers)
      ..writeByte(10)
      ..write(obj.galleryUrls)
      ..writeByte(11)
      ..write(obj.isTrending)
      ..writeByte(12)
      ..write(obj.isSponsored)
      ..writeByte(13)
      ..write(obj.sponsorCompany)
      ..writeByte(14)
      ..write(obj.sponsorReach)
      ..writeByte(15)
      ..write(obj.sponsorClicks);
  }
}
