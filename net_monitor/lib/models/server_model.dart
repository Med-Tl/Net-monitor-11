class ServerModel {
  final String id;
  final String name;
  final String ipAddress;
  final String status; // 'online', 'warning', 'offline'
  final double cpuUsage;
  final double ramUsage;

  ServerModel({
    required this.id,
    required this.name,
    required this.ipAddress,
    required this.status,
    required this.cpuUsage,
    required this.ramUsage,
  });

  // Group 4: Factory constructor to parse JSON from REST API
  factory ServerModel.fromJson(Map<String, dynamic> json) {
    final int idNum = json['id'] ?? 1;
    // Generate realistic server metrics from API data
    final double cpu = ((idNum * 17) % 85 + 10).toDouble();
    final double ram = ((idNum * 23) % 80 + 15).toDouble();
    final String status = cpu > 80
        ? 'warning'
        : (idNum % 5 == 0 ? 'offline' : 'online');

    return ServerModel(
      id: idNum.toString(),
      name: 'SRV-${json['username'] ?? 'NODE-$idNum'}'.toUpperCase(),
      ipAddress: '192.168.1.${10 + idNum}',
      status: status,
      cpuUsage: cpu,
      ramUsage: ram,
    );
  }

  // Convert back to JSON for offline local storage
  Map<String, dynamic> toJson() {
    return {
      'id': int.tryParse(id) ?? 1,
      'username': name.replaceFirst('SRV-', ''),
      'ipAddress': ipAddress,
      'status': status,
      'cpuUsage': cpuUsage,
      'ramUsage': ramUsage,
    };
  }
}
