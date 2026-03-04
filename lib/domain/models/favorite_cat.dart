import 'package:hive/hive.dart';

part 'favorite_cat.g.dart';

@HiveType(typeId: 0)
class FavoriteCat extends HiveObject {
  @HiveField(0)
  late String imageId;

  @HiveField(1)
  late String url;

  @HiveField(2)
  String? name;

  @HiveField(3)
  late DateTime createdAt;
}
