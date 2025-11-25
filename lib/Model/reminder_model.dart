import 'package:hive/hive.dart';

part 'reminder_model.g.dart'; // Required for code generation

@HiveType(typeId: 0)
class Reminder extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String description;

  @HiveField(2)
  DateTime dateTime;

  @HiveField(3)
  String image;

  @HiveField(4)
  String repeatDays;

  @HiveField(5)
  String maintime;

  Reminder({
    required this.title,
    required this.description,
    required this.dateTime,
    required this.image,
    required this.repeatDays,
    required this.maintime,
  });
}
