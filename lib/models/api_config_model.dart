class ApiConfig {
  final String id;
  final String name;
  final String description;
  final String keyName;
  final String currentKey;
  final String? baseUrl;
  final bool isActive;
  final DateTime lastUpdated;
  final List<String> usedInFiles;

  ApiConfig({
    required this.id,
    required this.name,
    required this.description,
    required this.keyName,
    required this.currentKey,
    this.baseUrl,
    required this.isActive,
    required this.lastUpdated,
    required this.usedInFiles,
  });

  factory ApiConfig.fromJson(Map<String, dynamic> json) {
    return ApiConfig(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      keyName: json['keyName'],
      currentKey: json['currentKey'],
      baseUrl: json['baseUrl'],
      isActive: json['isActive'],
      lastUpdated: DateTime.parse(json['lastUpdated']),
      usedInFiles: List<String>.from(json['usedInFiles'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'keyName': keyName,
      'currentKey': currentKey,
      'baseUrl': baseUrl,
      'isActive': isActive,
      'lastUpdated': lastUpdated.toIso8601String(),
      'usedInFiles': usedInFiles,
    };
  }

  ApiConfig copyWith({
    String? id,
    String? name,
    String? description,
    String? keyName,
    String? currentKey,
    String? baseUrl,
    bool? isActive,
    DateTime? lastUpdated,
    List<String>? usedInFiles,
  }) {
    return ApiConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      keyName: keyName ?? this.keyName,
      currentKey: currentKey ?? this.currentKey,
      baseUrl: baseUrl ?? this.baseUrl,
      isActive: isActive ?? this.isActive,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      usedInFiles: usedInFiles ?? this.usedInFiles,
    );
  }
}

class ApiUsageStats {
  final String apiId;
  final int totalCalls;
  final int successfulCalls;
  final int failedCalls;
  final DateTime lastUsed;
  final double averageResponseTime;

  ApiUsageStats({
    required this.apiId,
    required this.totalCalls,
    required this.successfulCalls,
    required this.failedCalls,
    required this.lastUsed,
    required this.averageResponseTime,
  });

  factory ApiUsageStats.fromJson(Map<String, dynamic> json) {
    return ApiUsageStats(
      apiId: json['apiId'],
      totalCalls: json['totalCalls'],
      successfulCalls: json['successfulCalls'],
      failedCalls: json['failedCalls'],
      lastUsed: DateTime.parse(json['lastUsed']),
      averageResponseTime: json['averageResponseTime'].toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'apiId': apiId,
      'totalCalls': totalCalls,
      'successfulCalls': successfulCalls,
      'failedCalls': failedCalls,
      'lastUsed': lastUsed.toIso8601String(),
      'averageResponseTime': averageResponseTime,
    };
  }
}

