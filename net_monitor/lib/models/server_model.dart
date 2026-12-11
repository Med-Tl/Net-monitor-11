class ServerModel {
  final String id;
  final String name;
  final String ipAddress;
  final String status;
  final double cpuUsage;
  final double ramUsage;
  final double temperature;

  ServerModel({
    required this.id,
    required this.name,
    required this.ipAddress,
    required this.status,
    required this.cpuUsage,
    required this.ramUsage,
    required this.temperature,
  });

  factory ServerModel.fromJson(Map<String, dynamic> json) {
    return ServerModel(
      id: json['id'].toString(),
      name: json['name'] ?? 'SRV-NODE',
      ipAddress: json['ipAddress'] ?? '192.168.1.10',
      status: json['status'] ?? 'online',
      cpuUsage: (json['cpuUsage'] as num?)?.toDouble() ?? 25.0,
      ramUsage: (json['ramUsage'] as num?)?.toDouble() ?? 40.0,
      temperature: (json['temperature'] as num?)?.toDouble() ?? 22.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'ipAddress': ipAddress,
      'status': status,
      'cpuUsage': cpuUsage,
      'ramUsage': ramUsage,
      'temperature': temperature,
    };
  }
}
