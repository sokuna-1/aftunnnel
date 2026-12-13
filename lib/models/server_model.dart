/// Represents a VPN server entry parsed from the decrypted `data.json`.
class ServerModel {
  const ServerModel({
    required this.name,
    required this.host,
    required this.port,
    required this.protocol,
    required this.flag,
    this.category = '',
    this.user,
    this.pass,
    this.path,
    this.uuid,
    this.pingMs,
  });

  final String name;
  final String host;
  final String port;
  final String protocol;
  final String flag;
  final String category;
  final String? user;
  final String? pass;
  final String? path;
  final String? uuid;
  final int? pingMs;

  int get portInt => int.tryParse(port) ?? 443;

  /// Converts two-letter country code from `data.json` into a Unicode flag emoji.
  String get flagEmoji {
    final normalized = flag.trim().toLowerCase();
    final code = normalized == 'uk' ? 'gb' : normalized;
    if (code.length != 2) return '🌐';
    const base = 0x1F1E6;
    final first = code.codeUnitAt(0) - 97;
    final second = code.codeUnitAt(1) - 97;
    if (first < 0 || first > 25 || second < 0 || second > 25) return '🌐';
    return String.fromCharCodes([base + first, base + second]);
  }

  ServerModel copyWith({
    String? name,
    String? host,
    String? port,
    String? protocol,
    String? flag,
    String? category,
    String? user,
    String? pass,
    String? path,
    String? uuid,
    int? pingMs,
  }) {
    return ServerModel(
      name: name ?? this.name,
      host: host ?? this.host,
      port: port ?? this.port,
      protocol: protocol ?? this.protocol,
      flag: flag ?? this.flag,
      category: category ?? this.category,
      user: user ?? this.user,
      pass: pass ?? this.pass,
      path: path ?? this.path,
      uuid: uuid ?? this.uuid,
      pingMs: pingMs ?? this.pingMs,
    );
  }

  factory ServerModel.fromJson(
    Map<String, dynamic> json, {
    String category = '',
  }) {
    return ServerModel(
      name: (json['name'] ?? '').toString(),
      host: (json['host'] ?? '').toString(),
      port: (json['port'] ?? '443').toString(),
      protocol: (json['protocol'] ?? '').toString(),
      flag: (json['flag'] ?? '').toString(),
      category: category,
      user: json['user']?.toString(),
      pass: json['pass']?.toString(),
      path: json['path']?.toString(),
      uuid: json['uuid']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'host': host,
      'port': port,
      'protocol': protocol,
      'flag': flag,
      'category': category,
      if (user != null) 'user': user,
      if (pass != null) 'pass': pass,
      if (path != null) 'path': path,
      if (uuid != null) 'uuid': uuid,
    };
  }

  @override
  String toString() {
    return 'ServerModel(name: $name, protocol: $protocol, flag: $flag, port: $port, category: $category)';
  }
}
