enum CallType { scam, promo, robocall, unknown, safe }

class BlockedCall {
  final String id;
  final String number;
  final String label;
  final CallType type;
  final DateTime timestamp;

  BlockedCall({
    required this.id,
    required this.number,
    required this.label,
    required this.type,
    required this.timestamp,
  });

  factory BlockedCall.fromNativeJson(Map<dynamic, dynamic> json) {
    final ts = (json['timestamp'] as int?) ?? DateTime.now().millisecondsSinceEpoch;
    final num = (json['number'] ?? '').toString();
    return BlockedCall(
      id: '${ts}_$num',
      number: num,
      label: (json['label'] ?? 'Unknown').toString(),
      type: _parseType(json['type']),
      timestamp: DateTime.fromMillisecondsSinceEpoch(ts),
    );
  }

  factory BlockedCall.fromJson(Map<String, dynamic> json) {
    final ts = (json['timestamp'] as int?) ?? DateTime.now().millisecondsSinceEpoch;
    return BlockedCall(
      id: json['id']?.toString() ?? '${ts}_${json['number']}',
      number: (json['number'] ?? '').toString(),
      label: (json['label'] ?? 'Unknown').toString(),
      type: _parseType(json['type']),
      timestamp: DateTime.fromMillisecondsSinceEpoch(ts),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'label': label,
        'type': type.name.toUpperCase(),
        'timestamp': timestamp.millisecondsSinceEpoch,
      };

  static CallType _parseType(dynamic t) {
    switch ((t ?? '').toString().toUpperCase()) {
      case 'SCAM': return CallType.scam;
      case 'PROMO': return CallType.promo;
      case 'ROBOCALL': return CallType.robocall;
      case 'UNKNOWN': return CallType.unknown;
      default: return CallType.safe;
    }
  }

  String get typeLabel {
    switch (type) {
      case CallType.scam: return 'Scam';
      case CallType.promo: return 'Promo';
      case CallType.robocall: return 'Robocall';
      case CallType.unknown: return 'Unknown';
      case CallType.safe: return 'Safe';
    }
  }
}
