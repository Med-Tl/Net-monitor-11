import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/server_model.dart';
import '../providers/app_provider.dart';
import '../widgets/telemetry_chart.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final initialServer =
        ModalRoute.of(context)!.settings.arguments as ServerModel;

    // Watch AppProvider so DetailScreen updates in real-time every 8 seconds!
    final provider = context.watch<AppProvider>();
    final server = provider.servers.firstWhere(
      (s) => s.id == initialServer.id,
      orElse: () => initialServer,
    );

    final Color statusColor = server.status == 'online'
        ? const Color(0xFFA3E635)
        : (server.status == 'warning' ? Colors.orange : Colors.red);

    // Generate realistic historical curve ending at current live CPU/RAM
    final rng = Random(server.id.hashCode);
    final cpuHistory = List<double>.generate(
      8,
      (i) => i == 7
          ? server.cpuUsage
          : (server.cpuUsage + rng.nextInt(24) - 12).clamp(8.0, 95.0),
    );
    final ramHistory = List<double>.generate(
      8,
      (i) => i == 7
          ? server.ramUsage
          : (server.ramUsage + rng.nextInt(16) - 8).clamp(15.0, 92.0),
    );

    return Scaffold(
      backgroundColor: const Color(0xFF0D0F12),
      appBar: AppBar(
        backgroundColor: const Color(0xFF14171A),
        title: Row(
          children: [
            Text(server.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: statusColor.withValues(alpha: 0.5)),
              ),
              child: Text(
                server.status.toUpperCase(),
                style: TextStyle(
                  color: statusColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth > 850;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: _buildMetricsPanel(server)),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: _buildNodeInfoPanel(server, statusColor)),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 4,
                        child: TelemetryChart(
                          cpuHistory: cpuHistory,
                          ramHistory: ramHistory,
                        ),
                      ),
                    ],
                  )
                else ...[
                  TelemetryChart(
                    cpuHistory: cpuHistory,
                    ramHistory: ramHistory,
                  ),
                  const SizedBox(height: 16),
                  _buildMetricsPanel(server),
                  const SizedBox(height: 16),
                  _buildNodeInfoPanel(server, statusColor),
                ],
                const SizedBox(height: 24),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back to Infrastructure Overview'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMetricsPanel(ServerModel server) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF14171A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Compute Load',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 18),
          _gaugeRow('CPU Usage', server.cpuUsage, const Color(0xFFA3E635)),
          const SizedBox(height: 18),
          _gaugeRow('RAM Allocation', server.ramUsage, const Color(0xFF38BDF8)),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Ambient Temp', style: TextStyle(color: Colors.grey)),
              Text(
                '${server.temperature.toStringAsFixed(1)} °C',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.amberAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _gaugeRow(String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
            Text(
              '${value.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: (value / 100).clamp(0.0, 1.0),
            color: color,
            backgroundColor: Colors.white10,
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildNodeInfoPanel(ServerModel server, Color statusColor) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF14171A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Node Specification',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _infoTile('Host ID', server.name),
          _infoTile('Private IPv4', server.ipAddress),
          _infoTile('Telemetry Source', 'Open-Meteo Live API'),
          _infoTile('Refresh Interval', '8 sec (Real-time)'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: statusColor, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'All network interfaces nominal',
                    style: TextStyle(color: statusColor, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}
