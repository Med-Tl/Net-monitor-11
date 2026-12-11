import 'package:flutter/material.dart';
import '../models/server_model.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Group 3: Retrieve ServerModel passed via Named Route arguments
    final server = ModalRoute.of(context)!.settings.arguments as ServerModel;

    final Color statusColor = server.status == 'online'
        ? Colors.green
        : (server.status == 'warning' ? Colors.orange : Colors.red);

    return Scaffold(
      appBar: AppBar(
        title: Text(server.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          server.ipAddress,
                          style: const TextStyle(
                            fontSize: 18,
                            fontFamily: 'monospace',
                          ),
                        ),
                        Chip(
                          label: Text(server.status.toUpperCase()),
                          backgroundColor: statusColor.withValues(alpha: 0.2),
                          labelStyle: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 32),
                    Text('CPU Load: ${server.cpuUsage.toStringAsFixed(1)}%'),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: server.cpuUsage / 100,
                      color: Colors.teal,
                      minHeight: 10,
                    ),
                    const SizedBox(height: 24),
                    Text('RAM Usage: ${server.ramUsage.toStringAsFixed(1)}%'),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: server.ramUsage / 100,
                      color: Colors.blueAccent,
                      minHeight: 10,
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Back to Dashboard'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
