/// Represents a SNI/Payload host entry parsed from the decrypted `data.json`.
class HostModel {
  const HostModel({
    required this.name,
    required this.sni,
    required this.type,
    this.category = '',
  });

  final String name;
  final String sni;
  final String type;
  final String category;

  /// Uppercase protocol badge label displayed on host cards.
  String get badgeLabel => type.trim().toUpperCase();

  /// Human-readable group/provider label derived from the `data.json` category.
  String get categoryTitle {
    switch (category) {
      case 'etisalat_line':
        return 'Etisalat Line';
      case 'vodafone_line':
        return 'Vodafone Line';
      case 'orange_line':
        return 'Orange Line';
      case 'etisalat_router':
        return 'Etisalat Router';
      case 'vodafone_router':
        return 'WE & Vodafone Router';
      case 'orange_router':
        return 'Orange Router';
      case 'esim':
        return 'eSIM';
      case 'international':
        return 'International';
      default:
        return category;
    }
  }

  factory HostModel.fromJson(
    Map<String, dynamic> json, {
    String category = '',
  }) {
    return HostModel(
      name: (json['name'] ?? '').toString(),
      sni: (json['sni'] ?? '').toString(),
      type: (json['type'] ?? 'sni').toString(),
      category: category,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'sni': sni,
      'type': type,
      'category': category,
    };
  }

  @override
  String toString() {
    return 'HostModel(name: $name, type: $type, category: $category)';
  }
}
