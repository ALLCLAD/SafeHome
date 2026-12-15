import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/safe_card.dart';
import '../../domain/entities/system_status.dart';

/// État du serveur et télémesure de la connexion (latence, chiffrement).
class SystemTelemetryCard extends StatelessWidget {
  const SystemTelemetryCard({
    super.key,
    required this.status,
    required this.isRefreshing,
    required this.onRefresh,
  });

  final SystemStatus status;
  final bool isRefreshing;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final online = status.isOnline;
    return SafeCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: online ? AppColors.tertiaryContainer : AppColors.error,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  online
                      ? 'Serveur SafeHome en ligne • API opérationnelle'
                      : 'Serveur SafeHome dégradé',
                  style: AppTextStyles.bodyLg.copyWith(
                    color: AppColors.onBackground,
                  ),
                ),
              ),
              IconButton(
                onPressed: isRefreshing ? null : onRefresh,
                tooltip: 'Mesurer à nouveau',
                icon: isRefreshing
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Icons.refresh,
                        color: AppColors.primaryContainer,
                      ),
              ),
            ],
          ),
          const Divider(height: 28),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _MetricTile(
                    title: 'Installation',
                    value: status.mqttTopicPrefix ?? 'Inconnue',
                    footerIcon: online
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    footer: online ? 'Hub joignable' : 'Hub injoignable',
                    footerColor: online
                        ? AppColors.tertiaryContainer
                        : AppColors.error,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricTile(
                    title: 'Latence & Chiffrement',
                    value: '${status.latency.inMilliseconds} ms',
                    footerIcon: status.isSecureTransport
                        ? Icons.lock_outline
                        : Icons.lock_open_outlined,
                    footer: status.isSecureTransport
                        ? 'TLS actif'
                        : 'Non chiffré (dév.)',
                    footerColor: status.isSecureTransport
                        ? AppColors.primaryContainer
                        : AppColors.onWarningSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.title,
    required this.value,
    required this.footerIcon,
    required this.footer,
    required this.footerColor,
  });

  final String title;
  final String value;
  final IconData footerIcon;
  final String footer;
  final Color footerColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceContainerHigh),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.bodySm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyLg.copyWith(color: AppColors.onBackground),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(footerIcon, size: 16, color: footerColor),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  footer,
                  style: AppTextStyles.bodySm.copyWith(color: footerColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
