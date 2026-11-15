import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/providers/child_session_controller.dart';
import 'package:kinder_world/core/providers/gamification_provider.dart';
import 'package:kinder_world/core/repositories/gamification_repository.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/theme/theme_extensions.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';

enum RewardType { avatar, frame, badge, sticker, theme }

extension RewardTypeLabel on RewardType {
  String label(AppLocalizations l10n) {
    switch (this) {
      case RewardType.avatar:
        return l10n.rewardTypeAvatar;
      case RewardType.frame:
        return l10n.rewardTypeFrame;
      case RewardType.badge:
        return l10n.rewardTypeBadge;
      case RewardType.sticker:
        return l10n.rewardTypeSticker;
      case RewardType.theme:
        return l10n.rewardTypeTheme;
    }
  }

  String get typeEmoji {
    switch (this) {
      case RewardType.avatar:
        return '\u{1F464}';
      case RewardType.frame:
        return '\u{1F5BC}\u{FE0F}';
      case RewardType.badge:
        return '\u{1F3C5}';
      case RewardType.sticker:
        return '\u{2728}';
      case RewardType.theme:
        return '\u{1F3A8}';
    }
  }
}

class RewardItem {
  const RewardItem({
    required this.id,
    required this.name,
    required this.type,
    required this.price,
    required this.emoji,
    required this.color,
  });

  final String id;
  final String name;
  final RewardType type;
  final int price;
  final String emoji;
  final Color color;
}

const List<RewardItem> rewardCatalog = [
  RewardItem(
      id: 'av_robot',
      name: 'Robot',
      type: RewardType.avatar,
      price: 4,
      emoji: '\u{1F916}',
      color: Color(0xFF42A5F5)),
  RewardItem(
      id: 'av_unicorn',
      name: 'Unicorn',
      type: RewardType.avatar,
      price: 5,
      emoji: '\u{1F984}',
      color: Color(0xFFEC407A)),
  RewardItem(
      id: 'av_astronaut',
      name: 'Astronaut',
      type: RewardType.avatar,
      price: 6,
      emoji: '\u{1F9D1}\u{200D}\u{1F680}',
      color: Color(0xFF7E57C2)),
  RewardItem(
      id: 'av_dragon',
      name: 'Dragon',
      type: RewardType.avatar,
      price: 7,
      emoji: '\u{1F409}',
      color: Color(0xFFEF5350)),
  RewardItem(
      id: 'fr_rainbow',
      name: 'Rainbow',
      type: RewardType.frame,
      price: 3,
      emoji: '\u{1F308}',
      color: Color(0xFFFF7043)),
  RewardItem(
      id: 'fr_stars',
      name: 'Stars',
      type: RewardType.frame,
      price: 4,
      emoji: '\u{2B50}',
      color: Color(0xFFFFD700)),
  RewardItem(
      id: 'fr_flowers',
      name: 'Flowers',
      type: RewardType.frame,
      price: 3,
      emoji: '\u{1F338}',
      color: Color(0xFFE91E63)),
  RewardItem(
      id: 'bd_champion',
      name: 'Champion',
      type: RewardType.badge,
      price: 5,
      emoji: '\u{1F3C6}',
      color: Color(0xFFFFB300)),
  RewardItem(
      id: 'bd_star',
      name: 'Star',
      type: RewardType.badge,
      price: 2,
      emoji: '\u{1F31F}',
      color: Color(0xFFFDD835)),
  RewardItem(
      id: 'bd_rocket',
      name: 'Rocket',
      type: RewardType.badge,
      price: 4,
      emoji: '\u{1F680}',
      color: Color(0xFF26C6DA)),
  RewardItem(
      id: 'st_heart',
      name: 'Heart',
      type: RewardType.sticker,
      price: 2,
      emoji: '\u{2764}\u{FE0F}',
      color: Color(0xFFE53935)),
  RewardItem(
      id: 'st_fire',
      name: 'Fire',
      type: RewardType.sticker,
      price: 2,
      emoji: '\u{1F525}',
      color: Color(0xFFFF6D00)),
  RewardItem(
      id: 'st_lightning',
      name: 'Lightning',
      type: RewardType.sticker,
      price: 2,
      emoji: '\u{26A1}',
      color: Color(0xFFFFEA00)),
  RewardItem(
      id: 'st_diamond',
      name: 'Diamond',
      type: RewardType.sticker,
      price: 3,
      emoji: '\u{1F48E}',
      color: Color(0xFF00BCD4)),
  RewardItem(
      id: 'th_ocean',
      name: 'Ocean',
      type: RewardType.theme,
      price: 8,
      emoji: '\u{1F30A}',
      color: Color(0xFF1565C0)),
  RewardItem(
      id: 'th_forest',
      name: 'Forest',
      type: RewardType.theme,
      price: 8,
      emoji: '\u{1F332}',
      color: Color(0xFF2E7D32)),
  RewardItem(
      id: 'th_galaxy',
      name: 'Galaxy',
      type: RewardType.theme,
      price: 10,
      emoji: '\u{1F30C}',
      color: Color(0xFF4A148C)),
];

enum RewardRequestStatus { pending, approved, rejected }

class RewardRedemptionRequest {
  const RewardRedemptionRequest({
    required this.id,
    required this.childId,
    required this.itemId,
    required this.status,
    required this.requiresParentApproval,
    required this.requestedAt,
    this.resolvedAt,
  });

  final String id;
  final String childId;
  final String itemId;
  final RewardRequestStatus status;
  final bool requiresParentApproval;
  final DateTime requestedAt;
  final DateTime? resolvedAt;

  RewardRedemptionRequest copyWith({
    RewardRequestStatus? status,
    DateTime? resolvedAt,
  }) {
    return RewardRedemptionRequest(
      id: id,
      childId: childId,
      itemId: itemId,
      status: status ?? this.status,
      requiresParentApproval: requiresParentApproval,
      requestedAt: requestedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'child_id': childId,
        'item_id': itemId,
        'status': status.name,
        'requires_parent_approval': requiresParentApproval,
        'requested_at': requestedAt.toIso8601String(),
        'resolved_at': resolvedAt?.toIso8601String(),
      };

  factory RewardRedemptionRequest.fromJson(Map<String, dynamic> json) {
    return RewardRedemptionRequest(
      id: json['id']?.toString() ?? '',
      childId: json['child_id']?.toString() ?? '',
      itemId: json['item_id']?.toString() ?? '',
      status: RewardRequestStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => RewardRequestStatus.pending,
      ),
      requiresParentApproval: json['requires_parent_approval'] == true,
      requestedAt: DateTime.tryParse(json['requested_at']?.toString() ?? '') ??
          DateTime.now(),
      resolvedAt: DateTime.tryParse(json['resolved_at']?.toString() ?? ''),
    );
  }
}


class RewardStoreState {
  const RewardStoreState({
    required this.coins,
    required this.ownedIds,
    required this.equippedByType,
    required this.pendingRequests,
    required this.redemptionHistory,
  });

  final int coins;
  final Set<String> ownedIds;
  final Map<RewardType, String> equippedByType;
  final List<RewardRedemptionRequest> pendingRequests;
  final List<RewardRedemptionRequest> redemptionHistory;

  RewardStoreState copyWith({
    int? coins,
    Set<String>? ownedIds,
    Map<RewardType, String>? equippedByType,
    List<RewardRedemptionRequest>? pendingRequests,
    List<RewardRedemptionRequest>? redemptionHistory,
  }) {
    return RewardStoreState(
      coins: coins ?? this.coins,
      ownedIds: ownedIds ?? this.ownedIds,
      equippedByType: equippedByType ?? this.equippedByType,
      pendingRequests: pendingRequests ?? this.pendingRequests,
      redemptionHistory: redemptionHistory ?? this.redemptionHistory,
    );
  }
}

enum RewardRedeemOutcome { purchased, pendingApproval, failed }

enum RewardRedeemMessage {
  alreadyOwned,
  alreadyPending,
  requestSent,
  needMoreCoins,
  rewardRedeemed,
  requestNotFound,
  itemMissing,
  notEnoughCoinsApproval,
  itemApproved,
  requestRejected,
}

class RewardRedeemResult {
  const RewardRedeemResult({
    required this.outcome,
    required this.message,
    this.itemId,
    this.price,
    this.currentCoins,
  });

  final RewardRedeemOutcome outcome;
  final RewardRedeemMessage message;
  final String? itemId;
  final int? price;
  final int? currentCoins;
}

class RewardStoreNotifier extends StateNotifier<RewardStoreState> {
  RewardStoreNotifier(this._box, this._childId, this._gamRepo, {this.onChanged})
      : super(const RewardStoreState(
          coins: 0,
          ownedIds: {},
          equippedByType: {},
          pendingRequests: [],
          redemptionHistory: [],
        )) {
    _load();
  }

  final Box _box;
  final String _childId;
  final GamificationRepository _gamRepo;

  /// Called after any local purchase/equip change is persisted, so the caller
  /// can back the new state up to the server (fire-and-forget).
  final void Function()? onChanged;

  String get _ownedKey => 'store_owned_$_childId';
  String get _equippedKey => 'store_equipped_$_childId';
  String get _historyRequestsKey => 'store_history_requests_$_childId';
  // No longer written by current code (parent-approval requests were
  // removed - pendingRequests is always empty below), but older app
  // versions persisted this key. Clear any leftover data on load so it
  // doesn't linger indefinitely in the Hive box.
  String get _legacyPendingRequestsKey => 'store_pending_requests_$_childId';

  Future<void> _load() async {
    if (_box.get(_legacyPendingRequestsKey) != null) {
      await _box.put(_legacyPendingRequestsKey, '[]');
    }

    final coins = await _gamRepo.getCoins(_childId);

    final ownedRaw = _box.get(_ownedKey, defaultValue: '[]') as String;
    final owned = (jsonDecode(ownedRaw) as List<dynamic>)
        .map((value) => value.toString())
        .toSet();

    final equippedRaw = _box.get(_equippedKey, defaultValue: '{}') as String;
    final equippedMap = jsonDecode(equippedRaw) as Map<String, dynamic>;
    final equipped = <RewardType, String>{};
    equippedMap.forEach((key, value) {
      final type = RewardType.values.firstWhere(
        (item) => item.name == key,
        orElse: () => RewardType.avatar,
      );
      equipped[type] = value.toString();
    });

    final historyRaw =
        _box.get(_historyRequestsKey, defaultValue: '[]') as String;
    final history = (jsonDecode(historyRaw) as List<dynamic>)
        .map((value) => RewardRedemptionRequest.fromJson(
            Map<String, dynamic>.from(value as Map)))
        .toList();

    state = RewardStoreState(
      coins: coins,
      ownedIds: owned,
      equippedByType: equipped,
      pendingRequests: const [],
      redemptionHistory: history,
    );
  }

  void _persist() {
    _box.put(_ownedKey, jsonEncode(state.ownedIds.toList()));

    final equipped = <String, String>{};
    state.equippedByType.forEach((key, value) {
      equipped[key.name] = value;
    });
    _box.put(_equippedKey, jsonEncode(equipped));

    _box.put(
      _historyRequestsKey,
      jsonEncode(
          state.redemptionHistory.map((request) => request.toJson()).toList()),
    );

    // Back the new purchase/equip/coin state up to the server.
    onChanged?.call();
  }

  /// Refreshes coin balance from the gamification repository.
  Future<void> syncCoinsFromRepo() async {
    final coins = await _gamRepo.getCoins(_childId);
    if (coins != state.coins) {
      state = state.copyWith(coins: coins);
    }
  }

  bool requiresParentApproval(RewardItem item) {
    return false;
  }

  bool hasPendingRequestForItem(String itemId) {
    return state.pendingRequests.any((request) => request.itemId == itemId);
  }

  Future<RewardRedeemResult> redeemAsync(RewardItem item) async {
    if (state.ownedIds.contains(item.id)) {
      return const RewardRedeemResult(
        outcome: RewardRedeemOutcome.failed,
        message: RewardRedeemMessage.alreadyOwned,
      );
    }
    if (hasPendingRequestForItem(item.id)) {
      return const RewardRedeemResult(
        outcome: RewardRedeemOutcome.failed,
        message: RewardRedeemMessage.alreadyPending,
      );
    }

    if (state.coins < item.price) {
      return RewardRedeemResult(
        outcome: RewardRedeemOutcome.failed,
        message: RewardRedeemMessage.needMoreCoins,
        price: item.price,
        currentCoins: state.coins,
      );
    }

    final spent = await _gamRepo.spendCoins(_childId, item.price);
    if (!spent) {
      return RewardRedeemResult(
        outcome: RewardRedeemOutcome.failed,
        message: RewardRedeemMessage.needMoreCoins,
        price: item.price,
        currentCoins: state.coins,
      );
    }

    final completedRequest = RewardRedemptionRequest(
      id: '${DateTime.now().microsecondsSinceEpoch}_${item.id}',
      childId: _childId,
      itemId: item.id,
      status: RewardRequestStatus.approved,
      requiresParentApproval: false,
      requestedAt: DateTime.now(),
      resolvedAt: DateTime.now(),
    );

    state = state.copyWith(
      coins: state.coins - item.price,
      ownedIds: {...state.ownedIds, item.id},
      redemptionHistory: [...state.redemptionHistory, completedRequest],
    );
    _persist();
    return const RewardRedeemResult(
      outcome: RewardRedeemOutcome.purchased,
      message: RewardRedeemMessage.rewardRedeemed,
    );
  }

  // Keep sync version for backward compat (wraps async)
  RewardRedeemResult redeem(RewardItem item) {
    // Optimistic check before async — actual spend is async via redeemAsync
    if (state.coins < item.price) {
      return RewardRedeemResult(
        outcome: RewardRedeemOutcome.failed,
        message: RewardRedeemMessage.needMoreCoins,
        price: item.price,
        currentCoins: state.coins,
      );
    }
    if (state.ownedIds.contains(item.id)) {
      return const RewardRedeemResult(
        outcome: RewardRedeemOutcome.failed,
        message: RewardRedeemMessage.alreadyOwned,
      );
    }
    return const RewardRedeemResult(
      outcome: RewardRedeemOutcome.purchased,
      message: RewardRedeemMessage.rewardRedeemed,
    );
  }

  RewardRedeemResult approveRequest(String requestId) {
    final request =
        state.pendingRequests.where((row) => row.id == requestId).firstOrNull;
    if (request == null) {
      return const RewardRedeemResult(
        outcome: RewardRedeemOutcome.failed,
        message: RewardRedeemMessage.requestNotFound,
      );
    }

    final item =
        rewardCatalog.where((row) => row.id == request.itemId).firstOrNull;
    if (item == null) {
      return const RewardRedeemResult(
        outcome: RewardRedeemOutcome.failed,
        message: RewardRedeemMessage.itemMissing,
      );
    }

    if (state.coins < item.price) {
      return const RewardRedeemResult(
        outcome: RewardRedeemOutcome.failed,
        message: RewardRedeemMessage.notEnoughCoinsApproval,
      );
    }

    final pending = [...state.pendingRequests]
      ..removeWhere((row) => row.id == requestId);
    final approved = request.copyWith(
      status: RewardRequestStatus.approved,
      resolvedAt: DateTime.now(),
    );

    state = state.copyWith(
      coins: state.coins - item.price,
      ownedIds: {...state.ownedIds, item.id},
      pendingRequests: pending,
      redemptionHistory: [...state.redemptionHistory, approved],
    );
    _persist();
    return RewardRedeemResult(
      outcome: RewardRedeemOutcome.purchased,
      message: RewardRedeemMessage.itemApproved,
      itemId: item.id,
    );
  }

  RewardRedeemResult rejectRequest(String requestId) {
    final request =
        state.pendingRequests.where((row) => row.id == requestId).firstOrNull;
    if (request == null) {
      return const RewardRedeemResult(
        outcome: RewardRedeemOutcome.failed,
        message: RewardRedeemMessage.requestNotFound,
      );
    }

    final pending = [...state.pendingRequests]
      ..removeWhere((row) => row.id == requestId);
    final rejected = request.copyWith(
      status: RewardRequestStatus.rejected,
      resolvedAt: DateTime.now(),
    );

    state = state.copyWith(
      pendingRequests: pending,
      redemptionHistory: [...state.redemptionHistory, rejected],
    );
    _persist();
    return const RewardRedeemResult(
      outcome: RewardRedeemOutcome.purchased,
      message: RewardRedeemMessage.requestRejected,
    );
  }

  void equip(RewardItem item) {
    if (!state.ownedIds.contains(item.id)) return;
    final equipped = Map<RewardType, String>.from(state.equippedByType);
    equipped[item.type] = item.id;
    state = state.copyWith(equippedByType: equipped);
    _persist();
  }

  void unequip(RewardType type) {
    final equipped = Map<RewardType, String>.from(state.equippedByType);
    equipped.remove(type);
    state = state.copyWith(equippedByType: equipped);
    _persist();
  }
}

final rewardStoreProvider =
    StateNotifierProvider.autoDispose<RewardStoreNotifier, RewardStoreState>(
        (ref) {
  final box = ref.watch(gamificationBoxProvider);
  final child = ref.watch(currentChildProvider);
  final gamRepo = ref.watch(gamificationRepositoryProvider);
  final childId = child?.id ?? 'guest';

  return RewardStoreNotifier(
    box,
    childId,
    gamRepo,
    onChanged: () => unawaited(
      ref.read(clientStateSyncServiceProvider).push(childId),
    ),
  );
});

class RewardStoreScreen extends ConsumerStatefulWidget {
  const RewardStoreScreen({super.key});

  @override
  ConsumerState<RewardStoreScreen> createState() => _RewardStoreScreenState();
}

class _RewardStoreScreenState extends ConsumerState<RewardStoreScreen> {
  RewardType? _filter;
  final Set<String> _redeeming = <String>{};

  @override
  Widget build(BuildContext context) {
    final storeState = ref.watch(rewardStoreProvider);
    final l10n = AppLocalizations.of(context)!;

    final items = _filter == null
        ? rewardCatalog
        : rewardCatalog.where((item) => item.type == _filter).toList();

    final equippedItems = rewardCatalog
        .where((item) => storeState.equippedByType[item.type] == item.id)
        .toList();

    return ChildSkyPage(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: ChildPageHeader(
              title: l10n.rewardStoreTitle,
              trailing: _CoinPill(
                coins: storeState.coins,
                label: l10n.rewardStoreCoinsLabel,
              ),
            ),
          ),
          if (equippedItems.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: _EquippedStrip(equippedItems: equippedItems),
            ),
          SizedBox(
            height: 64,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 10),
              children: [
                _FilterChip(
                  label: l10n.rewardStoreFilterAll,
                  icon: Icons.apps_rounded,
                  selected: _filter == null,
                  onTap: () => setState(() => _filter = null),
                ),
                for (final type in RewardType.values)
                  _FilterChip(
                    label: type.label(l10n),
                    emoji: type.typeEmoji,
                    selected: _filter == type,
                    onTap: () => setState(() => _filter = type),
                  ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              // Two cards per row on a phone, more on a wide screen
              // instead of two stretched ones.
              gridDelegate:
                  const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 256,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final owned = storeState.ownedIds.contains(item.id);
                final equipped =
                    storeState.equippedByType[item.type] == item.id;
                final pending = storeState.pendingRequests
                    .any((row) => row.itemId == item.id);
                return _StoreItemCard(
                  item: item,
                  owned: owned,
                  equipped: equipped,
                  pendingApproval: pending,
                  coins: storeState.coins,
                  onAction: () =>
                      _handleAction(item, owned, equipped, pending),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleAction(
      RewardItem item, bool owned, bool equipped, bool pending) async {
    final l10n = AppLocalizations.of(context)!;
    if (pending) {
      _snack(l10n.rewardStoreWaitingForParentApproval, success: false);
      return;
    }
    if (owned && equipped) {
      ref.read(rewardStoreProvider.notifier).unequip(item.type);
      _snack(
        l10n.rewardStoreItemUnequipped(l10n.rewardItemName(item.id)),
        success: false,
      );
      return;
    }
    if (owned) {
      ref.read(rewardStoreProvider.notifier).equip(item);
      _snack(l10n.rewardStoreItemEquipped(l10n.rewardItemName(item.id)));
      return;
    }

    // A second tap while the purchase is running must not spend coins twice.
    if (!_redeeming.add(item.id)) return;
    final RewardRedeemResult result;
    try {
      result = await ref.read(rewardStoreProvider.notifier).redeemAsync(item);
    } finally {
      _redeeming.remove(item.id);
    }
    if (!mounted) return;
    switch (result.outcome) {
      case RewardRedeemOutcome.purchased:
        _snack(_resolveResultMessage(result));
        break;
      case RewardRedeemOutcome.pendingApproval:
        _snack(_resolveResultMessage(result));
        break;
      case RewardRedeemOutcome.failed:
        _snack(_resolveResultMessage(result), success: false);
        break;
    }
  }

  String _resolveResultMessage(RewardRedeemResult result) {
    final l10n = AppLocalizations.of(context)!;
    switch (result.message) {
      case RewardRedeemMessage.alreadyOwned:
        return l10n.rewardStoreAlreadyOwned;
      case RewardRedeemMessage.alreadyPending:
        return l10n.rewardStoreAlreadyPending;
      case RewardRedeemMessage.requestSent:
        return l10n.rewardStoreRequestSent;
      case RewardRedeemMessage.needMoreCoins:
        return l10n.rewardStoreNeedMoreCoinsMessage(
          result.price ?? 0,
          result.currentCoins ?? 0,
        );
      case RewardRedeemMessage.rewardRedeemed:
        return l10n.rewardStoreRewardRedeemed;
      case RewardRedeemMessage.requestNotFound:
        return l10n.rewardStoreRequestNotFound;
      case RewardRedeemMessage.itemMissing:
        return l10n.rewardStoreItemMissing;
      case RewardRedeemMessage.notEnoughCoinsApproval:
        return l10n.rewardStoreNotEnoughCoinsApproval;
      case RewardRedeemMessage.itemApproved:
        return l10n.rewardStoreItemApproved(
          l10n.rewardItemName(result.itemId ?? ''),
        );
      case RewardRedeemMessage.requestRejected:
        return l10n.rewardStoreRequestRejected;
    }
  }

  void _snack(String message, {bool success = true}) {
    if (!mounted) return;
    final theme = Theme.of(context);
    final background =
        success ? context.childTheme.success : theme.colorScheme.error;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: _readableOn(background),
          ),
        ),
        backgroundColor: background,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// A drawn coin, so it looks the same on every device (no emoji font needed).
class _Coin extends StatelessWidget {
  const _Coin({this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: ChildPalette.sun.fill,
        shape: BoxShape.circle,
        border: Border.all(color: ChildPalette.sun.edge, width: size * 0.09),
      ),
      child: Icon(
        Icons.star_rounded,
        size: size * 0.62,
        color: ChildPalette.sun.edge,
      ),
    );
  }
}

/// How many coins the child has: dark number on a card, readable in both
/// themes.
class _CoinPill extends StatelessWidget {
  const _CoinPill({required this.coins, required this.label});

  final int coins;
  final String label;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Semantics(
      label: '$label: $coins',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: ChildPalette.card(brightness),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: ChildPalette.sun.edge, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _Coin(),
            const SizedBox(width: 6),
            AnimatedSwitcher(
              duration: reduceMotionOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Text(
                '$coins',
                key: ValueKey(coins),
                style: AppFonts.childHeading(
                  TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: ChildPalette.text(brightness),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EquippedStrip extends StatelessWidget {
  const _EquippedStrip({required this.equippedItems});

  final List<RewardItem> equippedItems;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    return Container(
      decoration: BoxDecoration(
        color: ChildPalette.card(brightness),
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Text(
            '${l10n.rewardStoreEquippedLabel}:',
            style: TextStyle(
              color: ChildPalette.text(brightness),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final item in equippedItems)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: item.color.withValuesCompat(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${item.emoji} ${l10n.rewardItemName(item.id)}',
                          style: TextStyle(
                            color: ChildPalette.text(brightness),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.emoji,
    this.icon,
  });

  final String label;

  /// One of the two: the emoji of a type, or an icon for "all".
  final String? emoji;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final foreground =
        selected ? ChildPalette.violet.onFill : ChildPalette.text(brightness);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        onTap: onTap,
        excludeSemantics: true,
        child: Material(
          color:
              selected ? ChildPalette.violet.fill : ChildPalette.card(brightness),
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null)
                    Icon(icon, size: 18, color: foreground)
                  else if (emoji != null)
                    Text(emoji!, style: const TextStyle(fontSize: 15)),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StoreItemCard extends StatelessWidget {
  const _StoreItemCard({
    required this.item,
    required this.owned,
    required this.equipped,
    required this.pendingApproval,
    required this.coins,
    required this.onAction,
  });

  final RewardItem item;
  final bool owned;
  final bool equipped;
  final bool pendingApproval;
  final int coins;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final canAfford = coins >= item.price;
    final card = ChildPalette.card(brightness);
    final active = owned || canAfford;

    // The card has a fixed height, so very large text is capped instead of
    // overflowing it.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Container(
        decoration: BoxDecoration(
          // An owned item is lightly tinted with its own colour.
          color: owned
              ? Color.alphaBlend(item.color.withValuesCompat(alpha: 0.10), card)
              : card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: equipped
                ? item.color
                : owned
                    ? item.color.withValuesCompat(alpha: 0.5)
                    : ChildPalette.cardEdge(brightness),
            width: equipped ? 2.5 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: equipped
                  ? item.color.withValuesCompat(alpha: 0.35)
                  : colors.shadow.withValuesCompat(alpha: 0.06),
              blurRadius: equipped ? 12 : 8,
              offset: Offset(0, equipped ? 4 : 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ExcludeSemantics(
                  child: Text(item.type.typeEmoji,
                      style: const TextStyle(fontSize: 14)),
                ),
                if (owned)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: equipped
                          ? item.color
                          : ChildPalette.cardEdge(brightness),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      equipped ? Icons.check_rounded : Icons.star_rounded,
                      size: 14,
                      color: equipped
                          ? _readableOn(item.color)
                          : ChildPalette.text(brightness),
                    ),
                  ),
              ],
            ),
            // The equipped item is a little bigger.
            AnimatedScale(
              scale: equipped ? 1.12 : 1.0,
              duration: reduceMotionOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 300),
              child: ExcludeSemantics(
                child: Text(item.emoji, style: const TextStyle(fontSize: 46)),
              ),
            ),
            Text(
              l10n.rewardItemName(item.id),
              // The kind is only shown as an emoji, so it is read out here.
              semanticsLabel:
                  '${l10n.rewardItemName(item.id)}, ${item.type.label(l10n)}',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.childHeading(
                TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: ChildPalette.text(brightness),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: active
                    ? context.childTheme.success.withValuesCompat(alpha: 0.16)
                    : colors.error.withValuesCompat(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _Coin(size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${item.price}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      // A price the child cannot pay yet stands out.
                      color:
                          active ? ChildPalette.text(brightness) : colors.error,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: pendingApproval ? null : onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      active ? item.color : colors.surfaceContainerHighest,
                  foregroundColor:
                      active ? _readableOn(item.color) : colors.onSurfaceVariant,
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: owned ? 2 : 0,
                ),
                // A long label shrinks to one line instead of making the
                // button taller.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _actionLabel(l10n, canAfford),
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _actionLabel(AppLocalizations l10n, bool canAfford) {
    if (pendingApproval) return l10n.rewardStorePendingAction;
    if (owned && equipped) return l10n.rewardStoreUnequipAction;
    if (owned) return l10n.rewardStoreEquipAction;
    if (!canAfford) return l10n.rewardStoreNeedMoreCoinsAction;
    return l10n.rewardStoreRedeemAction;
  }
}

/// White or near-black text, whichever reads better on [background]. The
/// shared `onColor` leans to white, which is too faint on the light blue,
/// pink and orange item colours.
Color _readableOn(Color background) {
  const dark = Color(0xFF111827);
  final l = background.computeLuminance();
  final onWhite = 1.05 / (l + 0.05);
  final onDark = (l + 0.05) / (dark.computeLuminance() + 0.05);
  return onWhite >= onDark ? Colors.white : dark;
}
