import 'package:hive/hive.dart';

part 'cellar_model.g.dart';

/// A wine in stock, imported read-only from the PLOC app (PLOC stays the source).
@HiveType(typeId: 28)
class CellarWine {
  @HiveField(0)
  String id;
  @HiveField(1)
  String name;
  @HiveField(2)
  String vintage;
  /// Rouge, Blanc, Rosé, Effervescent, Liquoreux, Muté, Orange (PLOC values)
  @HiveField(3)
  String color;
  @HiveField(4)
  int stock;
  @HiveField(5)
  String country;
  @HiveField(6)
  String region;
  @HiveField(7)
  String appellation;
  @HiveField(8)
  List<String> grapes;
  @HiveField(9)
  int? apogeeFrom;
  @HiveField(10)
  int? apogeeTo;
  @HiveField(11)
  String servingTemperature;
  /// "cellar name · row/column"
  @HiveField(12)
  List<String> locations;

  CellarWine({
    required this.id,
    required this.name,
    this.vintage = '',
    this.color = '',
    this.stock = 0,
    this.country = '',
    this.region = '',
    this.appellation = '',
    List<String>? grapes,
    this.apogeeFrom,
    this.apogeeTo,
    this.servingTemperature = '',
    List<String>? locations,
  }) : grapes = grapes ?? [],
       locations = locations ?? [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'vintage': vintage,
    'color': color,
    'stock': stock,
    'country': country,
    'region': region,
    'appellation': appellation,
    'grapes': grapes,
    'apogeeFrom': apogeeFrom,
    'apogeeTo': apogeeTo,
    'servingTemperature': servingTemperature,
    'locations': locations,
  };

  factory CellarWine.fromJson(Map<String, dynamic> data) => CellarWine(
    id: data['id'] as String,
    name: data['name'] as String? ?? '',
    vintage: data['vintage'] as String? ?? '',
    color: data['color'] as String? ?? '',
    stock: (data['stock'] as num?)?.toInt() ?? 0,
    country: data['country'] as String? ?? '',
    region: data['region'] as String? ?? '',
    appellation: data['appellation'] as String? ?? '',
    grapes: List<String>.from(data['grapes'] ?? const []),
    apogeeFrom: (data['apogeeFrom'] as num?)?.toInt(),
    apogeeTo: (data['apogeeTo'] as num?)?.toInt(),
    servingTemperature: data['servingTemperature'] as String? ?? '',
    locations: List<String>.from(data['locations'] ?? const []),
  );

  int? get vintageYear => int.tryParse(vintage);

  /// "2015", "Château X 2015"...
  String get label => vintage.isEmpty ? name : '$name $vintage';

  /// Names of the cellars holding this wine (PLOC locations "Cave · 3/5");
  /// [noCellar] when PLOC gave no location.
  Set<String> get cellars =>
      locations.isEmpty ? {noCellar} : {for (final l in locations) l.split(' · ').first.trim()};

  /// Pseudo cellar of the wines without location.
  static const String noCellar = '';
}

/// The user's cellar: private, replaced as a whole by each PLOC import.
@HiveType(typeId: 29)
class Cellar extends HiveObject {
  @HiveField(0)
  DateTime? importDate;
  @HiveField(1)
  List<CellarWine> wines;

  Cellar({this.importDate, List<CellarWine>? wines}) : wines = wines ?? [];
}
