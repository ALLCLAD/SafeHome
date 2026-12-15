import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/feedback_state.dart';
import '../../../../core/widgets/safe_home_header.dart';
import '../providers/profile_notifiers.dart';
import '../widgets/audit_entry_tile.dart';

/// Historique complet des accès et déclenchements.
class AuditLogScreen extends ConsumerWidget {
  const AuditLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(auditLogProvider);
    final notifier = ref.read(auditLogProvider.notifier);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SafeHomeHeader(
              leading: TextButton.icon(
                onPressed: () => context.go(AppRoutes.profile),
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                label: Text('Profil', style: AppTextStyles.labelLg),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: notifier.refresh,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Journal d\'Audit',
                              style: AppTextStyles.headlineXlMobile.copyWith(
                                color: AppColors.onBackground,
                              ),
                            ),
                            Text(
                              'Historique immuable des accès et déclenchements',
                              style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (entries.valueOrNull case final list?
                        when list.isNotEmpty)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                        sliver: SliverList.separated(
                          itemCount: list.length,
                          separatorBuilder: (_, _) => const Divider(),
                          itemBuilder: (context, index) =>
                              AuditEntryTile(entry: list[index]),
                        ),
                      )
                    else
                      SliverToBoxAdapter(
                        child: AsyncValueView(
                          value: entries,
                          onRetry: notifier.refresh,
                          errorTitle: 'Journal indisponible',
                          data: (_) => const FeedbackState.empty(
                            icon: Icons.receipt_long_outlined,
                            title: 'Journal vide',
                            message:
                                'Aucune action enregistrée pour le moment.',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
