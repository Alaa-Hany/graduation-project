import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_subscription_models.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/core/widgets/material_compat.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:kinder_world/features/admin/shared/admin_filter_bar.dart';
import 'package:kinder_world/features/admin/shared/admin_labels.dart';
import 'package:kinder_world/features/admin/shared/admin_permission_placeholder.dart';
import 'package:kinder_world/features/admin/shared/admin_state_widgets.dart';
import 'package:kinder_world/features/admin/shared/admin_table_widgets.dart';
import 'package:kinder_world/features/admin/users/admin_user_badges.dart';

class AdminSubscriptionsScreen extends ConsumerStatefulWidget {
  const AdminSubscriptionsScreen({super.key});

  @override
  ConsumerState<AdminSubscriptionsScreen> createState() =>
      _AdminSubscriptionsScreenState();
}

class _AdminSubscriptionsScreenState
    extends ConsumerState<AdminSubscriptionsScreen> {
  bool _loading = true;
  bool _detailLoading = false;
  String? _error;
  String? _detailError;
  List<AdminSubscriptionRecord> _items = const [];
  Map<String, dynamic> _pagination = const {};
  AdminSubscriptionRecord? _selected;
  String _search = '';
  String _status = '';
  String _plan = '';
  int _page = 1;
  bool _compact = false;

  final _searchController = TextEditingController();
  final _detailsKey = GlobalKey();

  // Buttons take the theme's full width; let them keep their own size.
  static final _naturalSize =
      ButtonStyle(minimumSize: WidgetStateProperty.all(const Size(0, 44)));

  List<DropdownMenuItem<String>> _planItems(AppLocalizations l10n) => [
        DropdownMenuItem(value: 'FREE', child: Text(l10n.adminPlanFree)),
        DropdownMenuItem(value: 'PREMIUM', child: Text(l10n.adminPlanPremium)),
        DropdownMenuItem(
            value: 'FAMILY_PLUS', child: Text(l10n.adminPlanFamilyPlus)),
      ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _describeError(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final detail = data['detail'];
        if (detail is String && detail.trim().isNotEmpty) return detail;
        if (detail is Map) {
          final message = detail['message'];
          if (message is String && message.trim().isNotEmpty) return message;
          final code = detail['code'];
          if (code is String && code.trim().isNotEmpty) return code;
        }
      }
      return error.message ?? error.toString();
    }
    return error.toString();
  }

  Future<void> _load({int? selectId}) async {
    setState(() {
      _loading = true;
      _error = null;
      _detailError = null;
    });
    try {
      final repository = ref.read(adminManagementRepositoryProvider);
      final response = await repository.fetchSubscriptions(
        search: _search,
        status: _status,
        plan: _plan,
        page: _page,
      );
      AdminSubscriptionRecord? selected;
      final targetId = selectId ?? _selected?.id;
      if (targetId != null) {
        for (final item in response.items) {
          if (item.id == targetId) {
            selected = item;
            break;
          }
        }
      }
      selected ??= response.items.isNotEmpty ? response.items.first : null;
      if (!mounted) return;
      setState(() {
        _items = response.items;
        _pagination = response.pagination;
        _selected = selected;
        _loading = false;
        _detailLoading = false;
      });
      if (selected != null) {
        await _selectSubscription(selected.id, quiet: true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
        _detailLoading = false;
      });
    }
  }

  Future<void> _selectSubscription(int subscriptionId,
      {bool quiet = false}) async {
    final placeholder = _items.cast<AdminSubscriptionRecord?>().firstWhere(
          (item) => item?.id == subscriptionId,
          orElse: () => _selected,
        );
    if (mounted) {
      setState(() {
        _selected = placeholder;
        _detailLoading = true;
        _detailError = null;
        _error = quiet ? _error : null;
      });
    }
    try {
      final detail = await ref
          .read(adminManagementRepositoryProvider)
          .fetchSubscriptionDetail(subscriptionId);
      if (!mounted) return;
      setState(() {
        _selected = detail;
        _detailLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _detailError = e.toString();
        _detailLoading = false;
      });
    }
  }

  /// On a phone the details sit under the list, so bring them into view.
  Future<void> _openSubscription(int subscriptionId) async {
    await _selectSubscription(subscriptionId);
    if (!mounted || !_compact) return;
    final target = _detailsKey.currentContext;
    if (target != null && target.mounted) {
      await Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _overridePlan() async {
    final l10n = AppLocalizations.of(context)!;
    final subscription = _selected;
    if (subscription == null) return;
    String plan = subscription.plan;
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
              title: Text(l10n.adminSubscriptionsOverrideTitle),
              content: DropdownButtonFormFieldCompat<String>(
                initialValue: plan,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: _planItems(l10n),
                onChanged: (value) =>
                    setDialogState(() => plan = value ?? 'FREE'),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(l10n.save),
                ),
              ],
            ),
          ),
        ) ??
        false;
    if (!confirmed) return;
    try {
      await ref
          .read(adminManagementRepositoryProvider)
          .overrideSubscriptionPlan(subscription.id, plan);
      if (!mounted) return;
      await _load(selectId: subscription.id);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              l10n.adminSubscriptionsActionFailedMessage(_describeError(e))),
        ),
      );
    }
  }

  Future<void> _cancelSubscription() async {
    final l10n = AppLocalizations.of(context)!;
    final subscription = _selected;
    if (subscription == null) return;
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.adminSubscriptionsCancelTitle),
            content: Text(l10n.adminSubscriptionsCancelConfirm),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l10n.cancel)),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.adminSubscriptionsCancelAction),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;
    try {
      await ref
          .read(adminManagementRepositoryProvider)
          .cancelSubscription(subscription.id);
      if (!mounted) return;
      await _load(selectId: subscription.id);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              l10n.adminSubscriptionsActionFailedMessage(_describeError(e))),
        ),
      );
    }
  }

  Future<void> _refundSubscription() async {
    final l10n = AppLocalizations.of(context)!;
    final subscription = _selected;
    if (subscription == null) return;
    try {
      final message = await ref
          .read(adminManagementRepositoryProvider)
          .refundSubscription(subscription.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(message.isEmpty
                ? l10n.adminSubscriptionsRefundNotSupported
                : message)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              l10n.adminSubscriptionsActionFailedMessage(_describeError(e))),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.watch(currentAdminProvider);
    if (!(admin?.hasPermission('admin.subscription.view') ?? false)) {
      return const AdminPermissionPlaceholder();
    }
    final canOverride =
        admin?.hasPermission('admin.subscription.override') ?? false;

    return LayoutBuilder(
      builder: (context, constraints) {
        _compact = constraints.maxWidth < 760;
        // On a phone the bar stacks its fields; let each take the bar's width.
        final searchWidth = _compact ? double.infinity : 260.0;
        final fieldWidth = _compact ? double.infinity : 200.0;
        final fieldDecoration = InputDecoration(
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        );
        return SingleChildScrollView(
          padding: EdgeInsets.all(_compact ? 16 : 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminPageHeader(
                    title: l10n.adminSubscriptionsTitle,
                    subtitle: l10n.adminSubscriptionsSubtitle,
                    actions: [
                      OutlinedButton.icon(
                        onPressed: _loading ? null : _load,
                        style: _naturalSize,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(l10n.adminRefreshTooltip),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  AdminFilterBar(
                    children: [
                      SizedBox(
                        width: searchWidth,
                        child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          decoration: fieldDecoration.copyWith(
                            hintText: l10n.adminSubscriptionsSearchLabel,
                            prefixIcon:
                                const Icon(Icons.search_rounded, size: 20),
                          ),
                          onSubmitted: (value) {
                            setState(() {
                              _search = value.trim();
                              _page = 1;
                            });
                            _load();
                          },
                        ),
                      ),
                      SizedBox(
                        width: fieldWidth,
                        child: DropdownButtonFormFieldCompat<String>(
                          initialValue: _status,
                          isExpanded: true,
                          isDense: true,
                          decoration: fieldDecoration.copyWith(
                            labelText: l10n.adminSubscriptionsStatusFilter,
                          ),
                          items: [
                            DropdownMenuItem(
                                value: '',
                                child: Text(l10n.adminSubscriptionsStatusAll)),
                            DropdownMenuItem(
                                value: 'active',
                                child:
                                    Text(l10n.adminSubscriptionsStatusActive)),
                            DropdownMenuItem(
                                value: 'free',
                                child: Text(l10n.adminSubscriptionsStatusFree)),
                            DropdownMenuItem(
                                value: 'disabled',
                                child: Text(
                                    l10n.adminSubscriptionsStatusDisabled)),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _status = value ?? '';
                              _page = 1;
                            });
                            _load();
                          },
                        ),
                      ),
                      SizedBox(
                        width: fieldWidth,
                        child: DropdownButtonFormFieldCompat<String>(
                          initialValue: _plan,
                          isExpanded: true,
                          isDense: true,
                          decoration: fieldDecoration.copyWith(
                            labelText: l10n.adminSubscriptionsPlanFilter,
                          ),
                          items: [
                            DropdownMenuItem(
                                value: '',
                                child: Text(l10n.adminSubscriptionsPlanAll)),
                            ..._planItems(l10n),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _plan = value ?? '';
                              _page = 1;
                            });
                            _load();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_loading)
                    const AdminLoadingState()
                  else if (_error != null)
                    AdminErrorState(message: _error!, onRetry: _load)
                  else if (_items.isEmpty)
                    AdminEmptyState(
                      message: l10n.adminSubscriptionsNoItems,
                      icon: Icons.subscriptions_outlined,
                    )
                  else if (constraints.maxWidth >= 900)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: _buildList(l10n)),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 6,
                          child: _buildDetail(context, l10n, canOverride),
                        ),
                      ],
                    )
                  else ...[
                    _buildList(l10n),
                    const SizedBox(height: 16),
                    _buildDetail(context, l10n, canOverride),
                  ],
                  if (!_loading && _error == null && _items.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    AdminPaginationBar(
                      summary: l10n.adminPaginationSummary(
                        (_pagination['page'] as int?) ?? _page,
                        (_pagination['total_pages'] as int?) ?? 1,
                        (_pagination['total'] as int?) ?? _items.length,
                      ),
                      hasPrevious:
                          (_pagination['has_previous'] as bool?) ?? false,
                      hasNext: (_pagination['has_next'] as bool?) ?? false,
                      previousLabel: l10n.adminPaginationPrevious,
                      nextLabel: l10n.adminPaginationNext,
                      onPrevious: () {
                        setState(() => _page -= 1);
                        _load();
                      },
                      onNext: () {
                        setState(() => _page += 1);
                        _load();
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildList(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, item) in _items.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          _SubscriptionRow(
            item: item,
            selected: _selected?.id == item.id,
            onTap: () => _openSubscription(item.id),
          ),
        ],
      ],
    );
  }

  Widget _buildDetail(
      BuildContext context, AppLocalizations l10n, bool canOverride) {
    final item = _selected;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final Widget body;
    if (item == null) {
      body = AdminEmptyState(
        message: l10n.adminSubscriptionsNoSelection,
        icon: Icons.subscriptions_outlined,
      );
    } else if (_detailLoading) {
      body = const AdminLoadingState(padding: EdgeInsets.all(24));
    } else if (_detailError != null) {
      body = AdminErrorState(
        message: _detailError!,
        onRetry: () => _selectSubscription(item.id),
      );
    } else {
      final life = item.lifecycle;
      final status = _effectiveStatus(item);
      final endsAt = life.cancelAt ?? life.expiresAt;
      final renews = life.willRenew && life.cancelAt == null;
      final paid = life.lastPaymentStatus != 'not_applicable';
      final features = [
        for (final entry in item.features.entries)
          if (entry.value == true ||
              entry.value.toString().toLowerCase() == 'true')
            _featureLabel(entry.key, l10n),
      ];
      final hasHistory = item.recentEvents.isNotEmpty ||
          item.billingHistory.isNotEmpty ||
          item.paymentAttempts.isNotEmpty;
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _Avatar(name: item.name, email: item.email, radius: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name.trim().isNotEmpty ? item.name : item.email,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    if (item.name.trim().isNotEmpty)
                      Text(
                        item.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AdminUserPlanPill(plan: item.plan),
              // "Free" already reads on the plan pill.
              if (status != 'free') _StatusPill(status: status),
            ],
          ),
          const SizedBox(height: 16),
          _InfoGrid(entries: [
            (
              l10n.adminSubscriptionsChildrenMetric,
              l10n.adminSubscriptionsChildrenCount(item.childCount),
            ),
            (
              l10n.adminSubscriptionsPaymentMethodsMetric,
              '${item.paymentMethodCount}',
            ),
            if (life.startedAt != null)
              (
                l10n.adminSubscriptionsStartedAt,
                adminDateLabel(context, life.startedAt!, withTime: false),
              ),
            if (endsAt != null)
              (
                renews
                    ? l10n.adminSubscriptionsRenewsOn
                    : l10n.adminSubscriptionsEndsOn,
                adminDateLabel(context, endsAt, withTime: false),
              ),
            if (paid)
              (
                l10n.adminSubscriptionsLastPayment,
                _paymentStatusLabel(life.lastPaymentStatus, l10n),
              ),
            if (paid)
              (
                l10n.adminSubscriptionsProvider,
                _sourceLabel(life.provider, l10n),
              ),
            if (item.createdAt != null)
              (
                l10n.adminSubscriptionsMemberSince,
                adminDateLabel(context, item.createdAt!, withTime: false),
              ),
          ]),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: canOverride ? _overridePlan : null,
                style: _naturalSize,
                icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                label: Text(l10n.adminSubscriptionsOverrideAction),
              ),
              OutlinedButton.icon(
                onPressed: canOverride ? _refundSubscription : null,
                style: _naturalSize,
                icon: const Icon(Icons.undo_rounded, size: 18),
                label: Text(l10n.adminSubscriptionsRefundAction),
              ),
              TextButton.icon(
                onPressed: canOverride ? _cancelSubscription : null,
                style: _naturalSize.merge(
                  TextButton.styleFrom(foregroundColor: scheme.error),
                ),
                icon: const Icon(Icons.cancel_outlined, size: 18),
                label: Text(l10n.adminSubscriptionsCancelAction),
              ),
            ],
          ),
          if (features.isNotEmpty) ...[
            const SizedBox(height: 20),
            _SectionTitle(title: l10n.adminSubscriptionsFeaturesTitle),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final feature in features)
                  AdminUserPill(
                    icon: Icons.check_circle_rounded,
                    label: feature,
                    foreground: scheme.primary,
                    background: scheme.primary.withValuesCompat(alpha: 0.1),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          if (!hasHistory)
            Text(
              l10n.adminSubscriptionsHistoryEmpty,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          if (item.recentEvents.isNotEmpty)
            _HistorySection(
              title: l10n.adminSubscriptionsHistoryEvents,
              count: item.historySummary.eventCount,
              entries: [
                for (final event in item.recentEvents.take(8))
                  _HistoryEntry(
                    title: _eventLabel(event.eventType, l10n),
                    detail: _planChange(
                        context, event.previousPlanId, event.planId, l10n),
                    status: _sourceLabel(event.source, l10n),
                    date: event.occurredAt,
                  ),
              ],
            ),
          if (item.billingHistory.isNotEmpty)
            _HistorySection(
              title: l10n.adminSubscriptionsHistoryBilling,
              count: item.historySummary.billingTransactionCount,
              entries: [
                for (final entry in item.billingHistory.take(8))
                  _HistoryEntry(
                    title: entry.transactionType == 'refund'
                        ? l10n.adminSubscriptionsEventRefunded
                        : l10n.adminSubscriptionsCharge,
                    detail: adminPlanLabel(entry.planId, l10n),
                    amount: _formatAmount(entry.amountCents, entry.currency),
                    status: _paymentStatusLabel(entry.status, l10n),
                    failed: entry.status == 'failed',
                    date: entry.effectiveAt,
                  ),
              ],
            ),
          if (item.paymentAttempts.isNotEmpty)
            _HistorySection(
              title: l10n.adminSubscriptionsHistoryAttempts,
              count: item.historySummary.paymentAttemptCount,
              entries: [
                for (final entry in item.paymentAttempts.take(8))
                  _HistoryEntry(
                    title: entry.attemptType == 'renewal'
                        ? l10n.adminSubscriptionsEventRenewed
                        : l10n.adminSubscriptionsCharge,
                    detail: adminPlanLabel(entry.planId, l10n),
                    amount: _formatAmount(entry.amountCents, entry.currency),
                    status: _paymentStatusLabel(entry.status, l10n),
                    failed: entry.status == 'failed',
                    date: entry.completedAt ?? entry.requestedAt,
                  ),
              ],
            ),
        ],
      );
    }
    return Container(
      key: _detailsKey,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: body,
    );
  }

  static String _formatAmount(int amountCents, String currency) {
    // Western digits and a symbol in both languages, like the rest of admin.
    return NumberFormat.simpleCurrency(
      locale: 'en',
      name: currency.toUpperCase(),
    ).format(amountCents / 100);
  }

  /// "Free → Premium", with the arrow following the reading direction.
  String _planChange(
      BuildContext context, String? from, String to, AppLocalizations l10n) {
    final target = adminPlanLabel(to, l10n);
    if (from == null || from.toUpperCase() == to.toUpperCase()) return target;
    final arrow = Directionality.of(context) == TextDirection.rtl ? '←' : '→';
    return '${adminPlanLabel(from, l10n)} $arrow $target';
  }

  String _eventLabel(String type, AppLocalizations l10n) {
    switch (type) {
      case 'renewal':
        return l10n.adminSubscriptionsEventRenewed;
      case 'upgraded':
      case 'select':
      case 'subscription_updated':
        return l10n.adminSubscriptionsEventPlanChanged;
      case 'checkout_completed':
        return l10n.adminSubscriptionsEventSubscribed;
      case 'cancel_requested':
      case 'subscription_canceled':
      case 'access_revoked':
        return l10n.adminSubscriptionsStatusCanceled;
      case 'payment_failed':
      case 'checkout_failed':
      case 'checkout_payment_failed':
      case 'checkout_expired':
      case 'activation_failed':
      case 'failure':
        return l10n.adminSubscriptionsEventPaymentFailed;
      case 'refund':
        return l10n.adminSubscriptionsEventRefunded;
      case 'refund_failed':
        return l10n.adminSubscriptionsEventRefundFailed;
      default:
        return l10n.adminSubscriptionsEventOther;
    }
  }

  String _paymentStatusLabel(String status, AppLocalizations l10n) {
    switch (status) {
      case 'succeeded':
        return l10n.adminSubscriptionsPaymentSucceeded;
      case 'failed':
        return l10n.adminSubscriptionsPaymentFailed;
      case 'pending':
        return l10n.adminSubscriptionsPaymentPending;
      case 'canceled':
        return l10n.adminSubscriptionsStatusCanceled;
      case 'action_required':
        return l10n.adminSubscriptionsPaymentActionRequired;
      case 'not_applicable':
        return l10n.adminSubscriptionsPaymentNone;
      default:
        return status;
    }
  }

  String _sourceLabel(String source, AppLocalizations l10n) {
    if (source.startsWith('admin')) return l10n.adminSubscriptionsByAdmin;
    switch (source) {
      case 'stripe':
        return 'Stripe';
      case 'internal':
        return l10n.adminSubscriptionsProviderInternal;
      default:
        return source;
    }
  }

  String _featureLabel(String key, AppLocalizations l10n) {
    switch (key) {
      case 'basic_reports':
        return l10n.adminSubscriptionsFeatureBasicReports;
      case 'basic_notifications':
        return l10n.adminSubscriptionsFeatureNotifications;
      case 'basic_parental_controls':
        return l10n.adminSubscriptionsFeatureParentalControls;
      case 'advanced_reports':
        return l10n.adminSubscriptionsFeatureAdvancedReports;
      case 'ai_insights':
        return l10n.adminSubscriptionsFeatureAiInsights;
      case 'smart_notifications':
        return l10n.adminSubscriptionsFeatureSmartNotifications;
      case 'offline_downloads':
        return l10n.adminSubscriptionsFeatureOffline;
      case 'multiple_children':
        return l10n.adminSubscriptionsFeatureUnlimitedChildren;
      case 'family_dashboard':
        return l10n.adminSubscriptionsFeatureFamilyDashboard;
      case 'priority_support':
        return l10n.adminSubscriptionsFeaturePrioritySupport;
      default:
        return key.replaceAll('_', ' ');
    }
  }
}

/// A disabled account reads "Disabled" whatever its billing state.
String _effectiveStatus(AdminSubscriptionRecord item) {
  final status = item.status.trim().toLowerCase();
  if (!item.isActive && (status == 'active' || status == 'free')) {
    return 'disabled';
  }
  return status;
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, required this.email, this.radius = 20});

  final String name;
  final String email;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final source = name.trim().isNotEmpty ? name.trim() : email;
    final initial = source.isEmpty ? '?' : source.characters.first;
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      child: Text(
        initial.toUpperCase(),
        style: TextStyle(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.75,
        ),
      ),
    );
  }
}

class _SubscriptionRow extends StatelessWidget {
  const _SubscriptionRow({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AdminSubscriptionRecord item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final hasName = item.name.trim().isNotEmpty;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? scheme.primaryContainer.withValuesCompat(alpha: 0.45)
            : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Avatar(name: item.name, email: item.email),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasName ? item.name : item.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      if (hasName)
                        Text(
                          item.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              theme.textTheme.bodySmall?.copyWith(color: muted),
                        ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          AdminUserPlanPill(plan: item.plan),
                          if (_effectiveStatus(item) != 'free')
                            _StatusPill(status: _effectiveStatus(item)),
                          Padding(
                            padding: const EdgeInsetsDirectional.only(start: 4),
                            child: Text(
                              l10n.adminSubscriptionsChildrenCount(
                                  item.childCount),
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: muted),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final (String label, Color tone, IconData icon) = switch (status) {
      'active' => (
          l10n.adminSubscriptionsStatusActive,
          scheme.primary,
          Icons.check_circle_rounded,
        ),
      'free' => (
          l10n.adminSubscriptionsStatusFree,
          scheme.onSurfaceVariant,
          Icons.card_membership_rounded,
        ),
      'past_due' => (
          l10n.adminSubscriptionsStatusPastDue,
          scheme.error,
          Icons.error_outline_rounded,
        ),
      'canceled' => (
          l10n.adminSubscriptionsStatusCanceled,
          scheme.outline,
          Icons.cancel_outlined,
        ),
      'expired' => (
          l10n.adminSubscriptionsStatusExpired,
          scheme.outline,
          Icons.history_toggle_off_rounded,
        ),
      'pending_activation' => (
          l10n.adminSubscriptionsStatusPending,
          scheme.tertiary,
          Icons.hourglass_top_rounded,
        ),
      'disabled' => (
          l10n.adminSubscriptionsStatusDisabled,
          scheme.error,
          Icons.block_rounded,
        ),
      _ => (status, scheme.outline, Icons.info_outline_rounded),
    };
    return AdminUserPill(
      icon: icon,
      label: label,
      foreground: tone,
      background: tone.withValuesCompat(alpha: 0.12),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.count});

  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Flexible(
          child: Text(
            title,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        if (count != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$count',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Labelled facts, two per row when there is room.
class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.entries});

  final List<(String, String)> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(builder: (context, constraints) {
      const gap = 12.0;
      final columns = constraints.maxWidth >= 300 ? 2 : 1;
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: 12,
        children: [
          for (final (label, value) in entries)
            SizedBox(
              width: width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }
}

class _HistorySection extends StatelessWidget {
  const _HistorySection({
    required this.title,
    required this.count,
    required this.entries,
  });

  final String title;
  final int count;
  final List<Widget> entries;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(
            title: title,
            count: count > entries.length ? count : entries.length,
          ),
          const SizedBox(height: 10),
          ...entries,
        ],
      ),
    );
  }
}

class _HistoryEntry extends StatelessWidget {
  const _HistoryEntry({
    required this.title,
    required this.detail,
    required this.status,
    this.amount,
    this.failed = false,
    this.date,
  });

  final String title;
  final String detail;
  final String status;
  final String? amount;
  final bool failed;
  final String? date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValuesCompat(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (amount != null) ...[
                const SizedBox(width: 8),
                Text(
                  amount!,
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 2,
            children: [
              Text(
                detail,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              Text('•',
                  style: theme.textTheme.bodySmall?.copyWith(color: muted)),
              Text(
                status,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: failed ? scheme.error : muted,
                  fontWeight: failed ? FontWeight.w700 : null,
                ),
              ),
              if (date != null) ...[
                Text('•',
                    style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                Text(
                  adminDateLabel(context, date!),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
