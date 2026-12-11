import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/server_model.dart';
import '../providers/app_provider.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void _showCreateAlertDialog(BuildContext context, AppProvider provider) {
    if (provider.servers.isEmpty) return;

    ServerModel selectedServer = provider.servers.first;
    double selectedThreshold = 50.0;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF14171A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Colors.white12),
              ),
              title: const Row(
                children: [
                  Icon(Icons.add_alert, color: Color(0xFFA3E635)),
                  SizedBox(width: 10),
                  Text('Set Real-Time CPU Alert'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Datacenter Node:',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<ServerModel>(
                    initialValue: selectedServer,
                    dropdownColor: const Color(0xFF1E2227),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    items: provider.servers.map((srv) {
                      return DropdownMenuItem(
                        value: srv,
                        child: Text('${srv.name} (Current: ${srv.cpuUsage}%)'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedServer = val);
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Trigger when CPU hits:',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                      Text(
                        '${selectedThreshold.toInt()}%',
                        style: const TextStyle(
                          color: Color(0xFFA3E635),
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: selectedThreshold,
                    min: 10,
                    max: 95,
                    divisions: 17,
                    activeColor: const Color(0xFFA3E635),
                    label: '${selectedThreshold.toInt()}%',
                    onChanged: (val) {
                      setDialogState(() => selectedThreshold = val);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFA3E635),
                    foregroundColor: Colors.black,
                  ),
                  icon: const Icon(Icons.check),
                  label: const Text('Save Alert Rule'),
                  onPressed: () {
                    provider.addAlertRule(
                      server: selectedServer,
                      cpuThreshold: selectedThreshold,
                    );
                    Navigator.pop(ctx);
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final servers = provider.servers;

    final double avgCpu = servers.isEmpty
        ? 0
        : servers.map((s) => s.cpuUsage).reduce((a, b) => a + b) /
            servers.length;
    final double avgRam = servers.isEmpty
        ? 0
        : servers.map((s) => s.ramUsage).reduce((a, b) => a + b) /
            servers.length;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0F12),
        appBar: AppBar(
          backgroundColor: const Color(0xFF14171A),
          title: Row(
            children: [
              const Icon(Icons.hub, color: Color(0xFFA3E635)),
              const SizedBox(width: 10),
              const Text(
                'NetMonitor NOC',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 12),
              if (!provider.isOfflineMode)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFA3E635).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '● LIVE',
                    style: TextStyle(
                      color: Color(0xFFA3E635),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFA3E635),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: () => _showCreateAlertDialog(context, provider),
                icon: const Icon(Icons.add_alert, size: 18),
                label: const Text('New Alert', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            Row(
              children: [
                const Text('Simulate Offline', style: TextStyle(fontSize: 12)),
                Switch(
                  activeThumbColor: Colors.orange,
                  value: provider.simulateNetworkCut,
                  onChanged: (val) => provider.toggleNetworkCut(val),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh Telemetry',
              onPressed: () => provider.loadServers(),
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () => provider.logout(),
            ),
          ],
          bottom: TabBar(
            indicatorColor: const Color(0xFFA3E635),
            labelColor: const Color(0xFFA3E635),
            tabs: [
              const Tab(icon: Icon(Icons.dns), text: 'Datacenters'),
              Tab(
                icon: Badge(
                  label: Text('${provider.alerts.length}'),
                  child: const Icon(Icons.warning_amber),
                ),
                text: 'Security Alerts',
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            if (provider.isOfflineMode)
              Container(
                width: double.infinity,
                color: Colors.orange.shade900,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cloud_off, size: 18, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'OFFLINE MODE: Displaying locally cached server data',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildServersTab(context, provider, avgCpu, avgRam),
                  _buildAlertsTab(context, provider),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServersTab(
    BuildContext context,
    AppProvider provider,
    double avgCpu,
    double avgRam,
  ) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth > 750;
        final int crossAxisCount = isWide ? 4 : 2;

        return RefreshIndicator(
          onRefresh: () => provider.loadServers(),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: isWide ? 1.6 : 1.25,
                children: [
                  StatCard(
                    title: 'ACTIVE NODES',
                    value: '${provider.servers.length}',
                    icon: Icons.dns,
                    color: const Color(0xFFA3E635),
                  ),
                  StatCard(
                    title: 'OPEN ALERTS',
                    value: '${provider.alerts.length}',
                    icon: Icons.notifications_active,
                    color: Colors.orangeAccent,
                  ),
                  StatCard(
                    title: 'CLUSTER CPU',
                    value: '${avgCpu.toStringAsFixed(0)}%',
                    icon: Icons.memory,
                    color: const Color(0xFFA3E635),
                    progress: avgCpu / 100,
                  ),
                  StatCard(
                    title: 'CLUSTER RAM',
                    value: '${avgRam.toStringAsFixed(0)}%',
                    icon: Icons.storage,
                    color: const Color(0xFF38BDF8),
                    progress: avgRam / 100,
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Global Datacenters',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Tap a node for live telemetry chart',
                    style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...provider.servers.map((server) {
                final serverRules = provider.rulesForServer(server.id);
                final bool hasTriggeredRule = serverRules.any(
                  (r) => server.cpuUsage >= r.cpuThreshold,
                );
                final Color statusColor = hasTriggeredRule
                    ? Colors.redAccent
                    : (server.status == 'online'
                        ? const Color(0xFFA3E635)
                        : Colors.orange);

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14171A),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: hasTriggeredRule
                          ? Colors.redAccent.withValues(alpha: 0.7)
                          : Colors.white10,
                    ),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.router, color: statusColor),
                        ),
                        title: Row(
                          children: [
                            Text(
                              server.name,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${server.temperature.toStringAsFixed(1)}°C',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.amberAccent[200],
                              ),
                            ),
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            'IP: ${server.ipAddress}   •   CPU: ${server.cpuUsage}%   •   RAM: ${server.ramUsage}%',
                            style: TextStyle(color: Colors.grey[400], fontSize: 12),
                          ),
                        ),
                        trailing: const Icon(
                          Icons.analytics_outlined,
                          color: Color(0xFFA3E635),
                        ),
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/detail',
                            arguments: server,
                          );
                        },
                      ),
                      if (serverRules.isNotEmpty)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D0F12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: hasTriggeredRule
                                  ? Colors.redAccent.withValues(alpha: 0.5)
                                  : Colors.white12,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: serverRules.map((rule) {
                              final bool triggered =
                                  server.cpuUsage >= rule.cpuThreshold;
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              triggered
                                                  ? Icons.notifications_active
                                                  : Icons.notifications_none,
                                              size: 16,
                                              color: triggered
                                                  ? Colors.redAccent
                                                  : const Color(0xFFA3E635),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'CPU Alert Rule: > ${rule.cpuThreshold.toInt()}%  •  ${triggered ? "TRIGGERED!" : "Armed"}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: triggered
                                                    ? Colors.redAccent
                                                    : Colors.grey[300],
                                              ),
                                            ),
                                          ],
                                        ),
                                        InkWell(
                                          onTap: () =>
                                              provider.deleteAlertRule(rule.id),
                                          child: const Icon(
                                            Icons.close,
                                            size: 16,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (rule.triggeredLogs.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      ...rule.triggeredLogs.take(2).map(
                                            (log) => Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 24, top: 2),
                                              child: Text(
                                                log,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.orangeAccent,
                                                  fontFamily: 'monospace',
                                                ),
                                              ),
                                            ),
                                          ),
                                    ],
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlertsTab(BuildContext context, AppProvider provider) {
    if (provider.alerts.isEmpty) {
      return const Center(
        child: Text('All clear! No active security or system alerts.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: provider.alerts.length,
      itemBuilder: (context, index) {
        final alert = provider.alerts[index];
        return Dismissible(
          key: ValueKey('$alert-$index'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: Colors.red.shade800,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) => provider.dismissAlert(index),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF14171A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white10),
            ),
            child: ListTile(
              leading: const Icon(Icons.warning_amber, color: Colors.orangeAccent),
              title: Text(alert),
              subtitle: const Text('Swipe left to acknowledge & dismiss'),
            ),
          ),
        );
      },
    );
  }
}
