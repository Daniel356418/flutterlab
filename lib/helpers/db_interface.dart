import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/booking.dart';
import 'database_helper.dart';

class DBInterface {
  static final DBInterface instance = DBInterface._internal();
  DBInterface._internal();

  bool isWeb = kIsWeb;
  Box? hiveBox;

  Future<void> init() async {
    if (isWeb) {
      await Hive.initFlutter();
      hiveBox = await Hive.openBox('bookingBox');
    } else {
      await DatabaseHelper.instance.database;
    }
  }

  Future<void> insertBooking(Booking booking) async {
    if (isWeb) {
      await hiveBox!.add(booking.toMap());
    } else {
      await DatabaseHelper.instance.insertBooking(booking);
    }
  }

  Future<List<Booking>> getAllBookings() async {
    if (isWeb) {
      return hiveBox!.values
          .map((e) => Booking.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      return await DatabaseHelper.instance.getAllBookings();
    }
  }

  Future<void> deleteBooking(int id) async {
    if (isWeb) {
      final key = hiveBox!.keys.elementAt(id);
      await hiveBox!.delete(key);
    } else {
      await DatabaseHelper.instance.deleteBooking(id);
    }
  }
}
