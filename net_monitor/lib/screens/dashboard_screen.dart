import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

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

    // Group 3: DefaultTabController + TabBar + TabBarView
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('NetMonitor Dashboard'),
          actions: [
            // Atelier 03: Switch to simulate network outage & test local cache
            Row(
              children: [
                const Text('Simulate Offline', style: TextStyle(fontSize: 12)),
                Switch(
                  value: provider.simulateNetworkCut,
                  onChanged: (val) => provider.toggleNetworkCut(val),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh API',
              onPressed: () => provider.loadServers(),
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () => provider.logout(),
            ),
          ],
          bottom: TabBar(
            tabs: [
              const Tab(icon: Icon(Icons.dns), text: 'Servers'),
              Tab(
                icon: Badge(
                  label: Text('${provider.alerts.length}'),
                  child: const Icon(Icons.warning_amber),
                ),
                text: 'Alerts',
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            // Atelier 03: Visible banner when displaying cached offline data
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

    // Group 1 & Atelier 01: LayoutBuilder for responsive Mobile vs Tablet/Web grid
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth > 700;
        final int crossAxisCount = isWide ? 4 : 2;

        return RefreshIndicator(
          onRefresh: () => provider.loadServers(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: isWide ? 1.5 : 1.2,
                children: [
                  StatCard(
                    title: 'TOTAL NODES',
                    value: '${provider.servers.length}',
                    icon: Icons.dns,
                    color: Colors.teal,
                  ),
                  StatCard(
                    title: 'ACTIVE ALERTS',
                    value: '${provider.alerts.length}',
                    icon: Icons.notifications_active,
                    color: Colors.orange,
                  ),
                  StatCard(
                    title: 'AVG CPU LOAD',
                    value: '${avgCpu.toStringAsFixed(0)}%',
                    icon: Icons.memory,
                    color: Colors.purpleAccent,
                    progress: avgCpu / 100,
                  ),
                  StatCard(
                    title: 'AVG RAM USAGE',
                    value: '${avgRam.toStringAsFixed(0)}%',
                    icon: Icons.storage,
                    color: Colors.blueAccent,
                    progress: avgRam / 100,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Infrastructure Nodes (Tap to inspect)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...provider.servers.map((server) {
                final Color statusColor = server.status == 'online'
                    ? Colors.green
                    : (server.status == 'warning' ? Colors.orange : Colors.red);

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: statusColor.withValues(alpha: 0.2),
                      child: Icon(Icons.router, color: statusColor),
                    ),
                    title: Text(
                      server.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'IP: ${server.ipAddress}  •  CPU: ${server.cpuUsage.toInt()}%  •  RAM: ${server.ramUsage.toInt()}%',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    // Group 3: Named route navigation passing ServerModel argument
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/detail',
                        arguments: server,
                      );
                    },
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
      padding: const EdgeInsets.all(16),
      itemCount: provider.alerts.length,
      itemBuilder: (context, index) {
        final alert = provider.alerts[index];
        // Group 2: Dismissible swipe-to-delete gesture
        return Dismissible(
          key: ValueKey(alert),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            color: Colors.red,
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) => provider.dismissAlert(index),
          child: Card(
            child: ListTile(
              leading: const Icon(Icons.warning, color: Colors.orange),
              title: Text(alert),
              subtitle: const Text('Swipe left to acknowledge & dismiss'),
            ),
          ),
        );
      },
    );
  }
}
