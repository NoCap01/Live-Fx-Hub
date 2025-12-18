import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/forex_provider.dart';
import '../services/websocket_service.dart';

class ConnectionStatusBar extends StatelessWidget {
  const ConnectionStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ForexProvider>(
      builder: (context, provider, child) {
        final status = provider.connectionStatus;

        Color backgroundColor;
        Color textColor;
        IconData icon;
        String text;

        switch (status) {
          case ConnectionStatus.connected:
            backgroundColor = Colors.green[700]!;
            textColor = Colors.white;
            icon = Icons.wifi;
            text = 'Connected - Live Data';
            break;
          case ConnectionStatus.connecting:
            backgroundColor = Colors.orange[700]!;
            textColor = Colors.white;
            icon = Icons.wifi_off;
            text = 'Connecting...';
            break;
          case ConnectionStatus.reconnecting:
            backgroundColor = Colors.orange[700]!;
            textColor = Colors.white;
            icon = Icons.refresh;
            text = 'Reconnecting...';
            break;
          case ConnectionStatus.disconnecting:
            backgroundColor = Colors.red[600]!;
            textColor = Colors.white;
            icon = Icons.wifi_off;
            text = 'Disconnecting...';
            break;
          case ConnectionStatus.disconnected:
            backgroundColor = Colors.red[700]!;
            textColor = Colors.white;
            icon = Icons.wifi_off;
            text = 'Disconnected';
            break;
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: backgroundColor,
          child: Row(
            children: [
              Icon(icon, color: textColor, size: 16),
              const SizedBox(width: 8),
              Text(
                text,
                style: TextStyle(
                  color: textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              if (status == ConnectionStatus.disconnected)
                GestureDetector(
                  onTap: provider.reconnectWebSocket,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Retry',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
