import 'package:hive/hive.dart';

part 'category.g.dart';

@HiveType(typeId: 0)
enum ExpenseCategory {
  @HiveField(0)
  green,

  @HiveField(1)
  yellow,

  @HiveField(2)
  red,
}