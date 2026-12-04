import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

enum OrderStatus {
  open,
  accepted,
  completed;

  String get label {
    switch (this) {
      case OrderStatus.open:
        return 'Terbuka';
      case OrderStatus.accepted:
        return 'Diambil';
      case OrderStatus.completed:
        return 'Selesai';
    }
  }

  Color get color {
    switch (this) {
      case OrderStatus.open:
        return const Color(0xFF047857);
      case OrderStatus.accepted:
        return const Color(0xFFB45309);
      case OrderStatus.completed:
        return const Color(0xFF4B5563);
    }
  }

  Color get backgroundColor {
    switch (this) {
      case OrderStatus.open:
        return const Color(0xFFECFDF5);
      case OrderStatus.accepted:
        return const Color(0xFFFEF3C7);
      case OrderStatus.completed:
        return const Color(0xFFF3F4F6);
    }
  }
}

class ErrandModel {
  final String id;
  final String item;
  final String pickup;
  final String dropoff;
  final int tip;
  final String requester;
  final String? requesterId;
  final String? runnerId;
  final String? runnerName;
  final OrderStatus status;
  final double distanceKm;
  final String category;
  final String? proofOfDeliveryPath;
  final double? latitude;
  final double? longitude;
  final double? dropoffLatitude;
  final double? dropoffLongitude;

  const ErrandModel({
    required this.id,
    required this.item,
    required this.pickup,
    required this.dropoff,
    required this.tip,
    required this.requester,
    this.requesterId,
    this.runnerId,
    this.runnerName,
    this.status = OrderStatus.open,
    this.distanceKm = 1.0,
    this.category = 'Kantin',
    this.proofOfDeliveryPath,
    this.latitude,
    this.longitude,
    this.dropoffLatitude,
    this.dropoffLongitude,
  });

  bool get hasPickupCoordinates => latitude != null && longitude != null;
  bool get hasDropoffCoordinates =>
      dropoffLatitude != null && dropoffLongitude != null;
  bool get hasAnyCoordinates => hasDropoffCoordinates || hasPickupCoordinates;

  String? get formattedPickupCoordinates => hasPickupCoordinates
      ? '${latitude!.toStringAsFixed(4)}, ${longitude!.toStringAsFixed(4)}'
      : null;

  String? get formattedDropoffCoordinates => hasDropoffCoordinates
      ? '${dropoffLatitude!.toStringAsFixed(4)}, ${dropoffLongitude!.toStringAsFixed(4)}'
      : null;
  String get formattedTip {
    if (tip <= 0) return 'Rp 0';
    final tipStr = tip.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < tipStr.length; i++) {
      if (i > 0 && (tipStr.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(tipStr[i]);
    }
    return 'Rp ${buffer.toString()}';
  }

  ErrandModel copyWith({
    String? id,
    String? item,
    String? pickup,
    String? dropoff,
    int? tip,
    String? requester,
    String? requesterId,
    String? runnerId,
    String? runnerName,
    OrderStatus? status,
    double? distanceKm,
    String? category,
    String? proofOfDeliveryPath,
    double? latitude,
    double? longitude,
    double? dropoffLatitude,
    double? dropoffLongitude,
  }) {
    return ErrandModel(
      id: id ?? this.id,
      item: item ?? this.item,
      pickup: pickup ?? this.pickup,
      dropoff: dropoff ?? this.dropoff,
      tip: tip ?? this.tip,
      requester: requester ?? this.requester,
      requesterId: requesterId ?? this.requesterId,
      runnerId: runnerId ?? this.runnerId,
      runnerName: runnerName ?? this.runnerName,
      status: status ?? this.status,
      distanceKm: distanceKm ?? this.distanceKm,
      category: category ?? this.category,
      proofOfDeliveryPath: proofOfDeliveryPath ?? this.proofOfDeliveryPath,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      dropoffLatitude: dropoffLatitude ?? this.dropoffLatitude,
      dropoffLongitude: dropoffLongitude ?? this.dropoffLongitude,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'item': item,
      'pickup': pickup,
      'dropoff': dropoff,
      'tip': tip,
      'requester': requester,
      if (requesterId != null) 'requesterId': requesterId,
      if (runnerId != null) 'runnerId': runnerId,
      if (runnerName != null) 'runnerName': runnerName,
      'status': status.name,
      'distanceKm': distanceKm,
      'category': category,
      if (proofOfDeliveryPath != null) 'proofOfDeliveryPath': proofOfDeliveryPath,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (dropoffLatitude != null) 'dropoffLatitude': dropoffLatitude,
      if (dropoffLongitude != null) 'dropoffLongitude': dropoffLongitude,
    };
  }

  Map<String, dynamic> toJson() => toMap();

  /// Strict JSON deserialization according to P6 API Contract specifications.
  /// Throws [FormatException] if any mandatory field is missing, null, or has an invalid type.
  factory ErrandModel.fromJson(Map<String, dynamic> json) {
    // Validate 'id': must be present and must be String or int
    if (!json.containsKey('id') || json['id'] == null) {
      throw const FormatException('Format id salah atau hilang');
    }
    final idRaw = json['id'];
    if (idRaw is! String && idRaw is! int) {
      throw const FormatException('Format id harus berupa string atau integer');
    }
    final idStr = idRaw.toString().trim();
    if (idStr.isEmpty) {
      throw const FormatException('Format id tidak boleh kosong');
    }

    // Validate 'item': must be non-empty String
    if (!json.containsKey('item') || json['item'] is! String) {
      throw const FormatException('Format item salah atau bukan string');
    }
    final itemStr = (json['item'] as String).trim();
    if (itemStr.isEmpty) {
      throw const FormatException('Format item tidak boleh kosong');
    }

    // Validate 'pickup': must be non-empty String
    if (!json.containsKey('pickup') || json['pickup'] is! String) {
      throw const FormatException('Format pickup salah atau bukan string');
    }
    final pickupStr = (json['pickup'] as String).trim();
    if (pickupStr.isEmpty) {
      throw const FormatException('Format pickup tidak boleh kosong');
    }

    // Validate 'dropoff': must be non-empty String
    if (!json.containsKey('dropoff') || json['dropoff'] is! String) {
      throw const FormatException('Format dropoff salah atau bukan string');
    }
    final dropoffStr = (json['dropoff'] as String).trim();
    if (dropoffStr.isEmpty) {
      throw const FormatException('Format dropoff tidak boleh kosong');
    }

    // Validate 'tip': must be a numeric integer/double >= 0
    if (!json.containsKey('tip') || json['tip'] is! num) {
      throw const FormatException('Format tip salah atau bukan angka');
    }
    final tipNum = (json['tip'] as num).toInt();
    if (tipNum < 0) {
      throw const FormatException('Format tip tidak boleh bernilai negatif');
    }

    // Validate 'requester': must be non-empty String
    if (!json.containsKey('requester') || json['requester'] is! String) {
      throw const FormatException('Format requester salah atau bukan string');
    }
    final requesterStr = (json['requester'] as String).trim();
    if (requesterStr.isEmpty) {
      throw const FormatException('Format requester tidak boleh kosong');
    }

    // Optional / Safe defaults: status, distanceKm, category
    final statusStr = json['status'] as String?;
    OrderStatus parsedStatus = OrderStatus.open;
    if (statusStr != null) {
      for (final s in OrderStatus.values) {
        if (s.name.toLowerCase() == statusStr.toLowerCase()) {
          parsedStatus = s;
          break;
        }
      }
    }

    final distanceRaw = json['distanceKm'];
    final double parsedDistance;
    if (distanceRaw is num) {
      parsedDistance = distanceRaw.toDouble();
    } else {
      parsedDistance = 1.0;
    }

    final categoryStr = json['category'] as String?;
    final parsedCategory = (categoryStr != null && categoryStr.isNotEmpty)
        ? categoryStr
        : 'Kantin';

    final podPath = json['proofOfDeliveryPath'] as String?;
    final lat = (json['latitude'] as num?)?.toDouble();
    final lng = (json['longitude'] as num?)?.toDouble();
    final dropoffLat = (json['dropoffLatitude'] as num?)?.toDouble();
    final dropoffLng = (json['dropoffLongitude'] as num?)?.toDouble();
    final requesterId = json['requesterId'] as String?;
    final runnerId = json['runnerId'] as String?;
    final runnerName = json['runnerName'] as String?;

    return ErrandModel(
      id: idStr,
      item: itemStr,
      pickup: pickupStr,
      dropoff: dropoffStr,
      tip: tipNum,
      requester: requesterStr,
      requesterId: requesterId,
      runnerId: runnerId,
      runnerName: runnerName,
      status: parsedStatus,
      distanceKm: parsedDistance,
      category: parsedCategory,
      proofOfDeliveryPath: podPath,
      latitude: lat,
      longitude: lng,
      dropoffLatitude: dropoffLat,
      dropoffLongitude: dropoffLng,
    );
  }
  factory ErrandModel.fromMap(Map<String, dynamic> map) {
    try {
      return ErrandModel.fromJson(map);
    } catch (_) {
      final statusStr = map['status'] as String?;
      OrderStatus parsedStatus = OrderStatus.open;
      if (statusStr != null) {
        for (final s in OrderStatus.values) {
          if (s.name == statusStr) {
            parsedStatus = s;
            break;
          }
        }
      }

      return ErrandModel(
        id: map['id']?.toString() ?? '',
        item: map['item'] as String? ?? '',
        pickup: map['pickup'] as String? ?? '',
        dropoff: map['dropoff'] as String? ?? '',
        tip: (map['tip'] as num?)?.toInt() ?? 0,
        requester: map['requester'] as String? ?? '',
        requesterId: map['requesterId'] as String?,
        runnerId: map['runnerId'] as String?,
        runnerName: map['runnerName'] as String?,
        status: parsedStatus,
        distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0.0,
        category: map['category'] as String? ?? 'Umum',
        proofOfDeliveryPath: map['proofOfDeliveryPath'] as String?,
        latitude: (map['latitude'] as num?)?.toDouble(),
        longitude: (map['longitude'] as num?)?.toDouble(),
        dropoffLatitude: (map['dropoffLatitude'] as num?)?.toDouble(),
        dropoffLongitude: (map['dropoffLongitude'] as num?)?.toDouble(),
      );
    }
  }

  @override
  String toString() {
    return 'ErrandModel(id: $id, item: $item, pickup: $pickup, dropoff: $dropoff, tip: $tip, requester: $requester, status: $status, distanceKm: $distanceKm, category: $category, proofOfDeliveryPath: $proofOfDeliveryPath, latitude: $latitude, longitude: $longitude, dropoffLatitude: $dropoffLatitude, dropoffLongitude: $dropoffLongitude)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ErrandModel &&
        other.id == id &&
        other.item == item &&
        other.pickup == pickup &&
        other.dropoff == dropoff &&
        other.tip == tip &&
        other.requester == requester &&
        other.status == status &&
        other.distanceKm == distanceKm &&
        other.category == category &&
        other.proofOfDeliveryPath == proofOfDeliveryPath &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.dropoffLatitude == dropoffLatitude &&
        other.dropoffLongitude == dropoffLongitude;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        item.hashCode ^
        pickup.hashCode ^
        dropoff.hashCode ^
        tip.hashCode ^
        requester.hashCode ^
        status.hashCode ^
        distanceKm.hashCode ^
        category.hashCode ^
        proofOfDeliveryPath.hashCode ^
        latitude.hashCode ^
        longitude.hashCode ^
        dropoffLatitude.hashCode ^
        dropoffLongitude.hashCode;
  }
}

/// Metadata visual & pencocokan tunggal untuk kategori titipan kampus.
class ErrandCategorySpec {
  final String key;
  final String label;
  final String quickTitle;
  final String quickSubtitle;
  final IconData icon;
  final Color foregroundColor;
  final Color backgroundColor;
  final Color borderColor;
  final List<Color> gradientColors;
  final List<String> keywords;

  const ErrandCategorySpec({
    required this.key,
    required this.label,
    required this.quickTitle,
    required this.quickSubtitle,
    required this.icon,
    required this.foregroundColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.gradientColors,
    required this.keywords,
  });

  static const ErrandCategorySpec otherSpec = ErrandCategorySpec(
    key: 'Lainnya',
    label: 'Lainnya',
    quickTitle: 'Titip Lainnya',
    quickSubtitle: 'Kebutuhan Umum',
    icon: PhosphorIconsBold.shoppingBagOpen,
    foregroundColor: Color(0xFF334155),
    backgroundColor: Color(0xFFF1F5F9),
    borderColor: Color(0xFFCBD5E1),
    gradientColors: [
      Color(0xFFFAFAFC),
      Color(0xFFF1F5F9),
      Color(0xFFE2E8F0),
    ],
    keywords: ['lainnya', 'umum'],
  );

  static const List<ErrandCategorySpec> presets = [
    ErrandCategorySpec(
      key: 'Kantin',
      label: 'Kantin',
      quickTitle: 'Titip Makanan',
      quickSubtitle: 'Kantin & Warung',
      icon: PhosphorIconsBold.forkKnife,
      foregroundColor: Color(0xFFC2410C),
      backgroundColor: Color(0xFFFFF7ED),
      borderColor: Color(0xFFFDBA74),
      gradientColors: [
        Color(0xFFFFFAF5),
        Color(0xFFFFEDD5),
        Color(0xFFFED7AA),
      ],
      keywords: ['kantin', 'makan', 'ayam', 'nasi', 'warung', 'kuliner'],
    ),
    ErrandCategorySpec(
      key: 'ATK',
      label: 'ATK',
      quickTitle: 'Titip ATK/Print',
      quickSubtitle: 'Fotokopi Kampus',
      icon: PhosphorIconsBold.fileText,
      foregroundColor: Color(0xFF3730A3),
      backgroundColor: Color(0xFFEEF2FF),
      borderColor: Color(0xFFA5B4FC),
      gradientColors: [
        Color(0xFFF6F7FF),
        Color(0xFFE0E7FF),
        Color(0xFFC7D2FE),
      ],
      keywords: ['atk', 'dokumen', 'print', 'fotokopi', 'koperasi', 'laporan', 'jilid'],
    ),
    ErrandCategorySpec(
      key: 'Kafe',
      label: 'Kafe',
      quickTitle: 'Kopi/Minuman',
      quickSubtitle: 'Kedai & Kafe',
      icon: PhosphorIconsBold.coffee,
      foregroundColor: Color(0xFF92400E),
      backgroundColor: Color(0xFFFEF3C7),
      borderColor: Color(0xFFFCD34D),
      gradientColors: [
        Color(0xFFFFFBF2),
        Color(0xFFFEF3C7),
        Color(0xFFFDE68A),
      ],
      keywords: ['kafe', 'minuman', 'kopi', 'macchiato', 'teh', 'boba'],
    ),
    ErrandCategorySpec(
      key: 'Belanja',
      label: 'Belanja',
      quickTitle: 'Belanja Mart',
      quickSubtitle: 'Minimarket & Harian',
      icon: PhosphorIconsBold.shoppingCart,
      foregroundColor: Color(0xFF047857),
      backgroundColor: Color(0xFFECFDF5),
      borderColor: Color(0xFF6EE7B7),
      gradientColors: [
        Color(0xFFF2FDF8),
        Color(0xFFD1FAE5),
        Color(0xFFA7F3D0),
      ],
      keywords: ['belanja', 'mart', 'minimarket', 'toko', 'galon', 'snack'],
    ),
    ErrandCategorySpec(
      key: 'Obat',
      label: 'Obat',
      quickTitle: 'Bantuan Obat',
      quickSubtitle: 'Apotek & Klinik',
      icon: PhosphorIconsBold.firstAidKit,
      foregroundColor: Color(0xFFBE123C),
      backgroundColor: Color(0xFFFFF1F2),
      borderColor: Color(0xFFFDA4AF),
      gradientColors: [
        Color(0xFFFFF5F6),
        Color(0xFFFFE4E6),
        Color(0xFFFECDD3),
      ],
      keywords: ['obat', 'apotek', 'klinik', 'kesehatan', 'vitamin'],
    ),
    ErrandCategorySpec(
      key: 'Logistik',
      label: 'Logistik',
      quickTitle: 'Ambil Paket',
      quickSubtitle: 'Pos & Asrama',
      icon: PhosphorIconsBold.package,
      foregroundColor: Color(0xFF6D28D9),
      backgroundColor: Color(0xFFF5F3FF),
      borderColor: Color(0xFFC4B5FD),
      gradientColors: [
        Color(0xFFFAF8FF),
        Color(0xFFEDE9FE),
        Color(0xFFDDD6FE),
      ],
      keywords: ['logistik', 'paket', 'kurir', 'pos', 'satpam', 'kiriman'],
    ),
    ErrandCategorySpec(
      key: 'Elektronik',
      label: 'Elektronik',
      quickTitle: 'Kabel/Gadget',
      quickSubtitle: 'Aksesori & Lab',
      icon: PhosphorIconsBold.laptop,
      foregroundColor: Color(0xFF0369A1),
      backgroundColor: Color(0xFFF0F9FF),
      borderColor: Color(0xFF7DD3FC),
      gradientColors: [
        Color(0xFFF4FAFF),
        Color(0xFFE0F2FE),
        Color(0xFFBAE6FD),
      ],
      keywords: ['elektronik', 'kabel', 'charger', 'adapter', 'gadget', 'pointer'],
    ),
    ErrandCategorySpec(
      key: 'Laundry',
      label: 'Laundry',
      quickTitle: 'Ambil Laundry',
      quickSubtitle: 'Kos & Asrama',
      icon: PhosphorIconsBold.washingMachine,
      foregroundColor: Color(0xFF0F766E),
      backgroundColor: Color(0xFFF0FDFA),
      borderColor: Color(0xFF5EEAD4),
      gradientColors: [
        Color(0xFFF3FEFC),
        Color(0xFFCCFBF1),
        Color(0xFF99F6E4),
      ],
      keywords: ['laundry', 'cucian', 'setrika'],
    ),
  ];

  static const List<String> selectableCategories = [
    'Kantin',
    'ATK',
    'Kafe',
    'Belanja',
    'Obat',
    'Logistik',
    'Elektronik',
    'Laundry',
    'Lainnya',
  ];

  static const List<String> filterCategories = [
    'Semua',
    ...selectableCategories,
  ];

  static ErrandCategorySpec resolve(String rawCategory) {
    final lower = rawCategory.trim().toLowerCase();
    for (final spec in presets) {
      if (spec.key.toLowerCase() == lower) {
        return spec;
      }
    }
    for (final spec in presets) {
      if (spec.keywords.any((kw) => lower.contains(kw))) {
        return spec;
      }
    }
    return otherSpec;
  }

  static bool matchesFilter(ErrandModel errand, String filterCategory) {
    if (filterCategory == 'Semua') return true;
    final resolved = resolve(errand.category);
    if (resolved.key == filterCategory) return true;
    if (resolved.key == otherSpec.key && filterCategory != otherSpec.key) {
      final target = resolve(filterCategory);
      final searchSpace = '${errand.item} ${errand.pickup}'.toLowerCase();
      return target.keywords.any((kw) => searchSpace.contains(kw));
    }
    return false;
  }
}
