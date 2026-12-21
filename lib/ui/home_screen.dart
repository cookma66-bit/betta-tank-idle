import 'package:material_ui/material_ui.dart';

import '../ads/ad_service.dart';
import '../game/fish_species.dart';
import '../game/game_state.dart';
import '../l10n/strings.dart';
import 'aquarium_view.dart';

class HomeScreen extends StatefulWidget {
  final GameState game;
  const HomeScreen({super.key, required this.game});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _feedBurst = 0;
  bool _offlineShown = false;

  GameState get game => widget.game;
  AppStrings get s => AppStrings(Localizations.localeOf(context));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeOffline());
  }

  Future<void> _maybeOffline() async {
    if (_offlineShown || game.pendingOfflineCoins < 10) return;
    _offlineShown = true;
    final amount = game.pendingOfflineCoins;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(s.offlineTitle),
        content: Text(s.offlineText(formatCoins(amount))),
        actions: [
          TextButton(
            onPressed: () {
              game.claimOffline();
              Navigator.pop(ctx);
            },
            child: Text(s.claim),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.play_circle_fill),
            label: Text(s.doubleWithAd),
            onPressed: () async {
              final ok = await AdService.instance.showRewarded();
              if (!ctx.mounted) return;
              if (ok) {
                game.claimOffline(doubled: true);
                Navigator.pop(ctx);
                _snackDemoIfNeeded();
              } else {
                _snack(s.adNotReady);
              }
            },
          ),
        ],
      ),
    );
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _snackDemoIfNeeded() {
    if (AdService.instance.isDemoMode) _snack(s.adDemoNote);
  }

  Future<void> _extraFood() async {
    final ok = await AdService.instance.showRewarded();
    if (!mounted) return;
    if (ok) {
      game.activateBoost(const Duration(minutes: 5));
      setState(() => _feedBurst++);
      _snackDemoIfNeeded();
    } else {
      _snack(s.adNotReady);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(s.appTitle),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                tooltip: s.settings,
                onPressed: _openSettings,
              ),
            ],
          ),
          body: Column(
            children: [
              _topBar(),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFF0E4D6B),
                          width: 3,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: AquariumView(
                        fishCounts: game.fishCounts,
                        decorOwned: game.decorOwned,
                        tankLevel: game.tankLevel,
                        feedBurst: _feedBurst,
                      ),
                    ),
                  ),
                ),
              ),
              if (game.boostActive)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Chip(
                    avatar: const Icon(Icons.favorite, size: 18),
                    label: Text(
                      '${s.happinessActive} (${game.boostRemaining.inMinutes}:${(game.boostRemaining.inSeconds % 60).toString().padLeft(2, '0')})',
                    ),
                  ),
                ),
              _actionBar(),
              const SizedBox(height: 14),
            ],
          ),
        );
      },
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          const Icon(Icons.monetization_on, color: Color(0xFFE8A317)),
          const SizedBox(width: 6),
          Text(
            formatCoins(game.coins),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(width: 10),
          Text(
            '+${formatCoins(game.incomePerSecond)}${s.perSecond}',
            style: TextStyle(color: Colors.teal.shade700),
          ),
          const Spacer(),
          const Icon(Icons.set_meal, size: 20),
          const SizedBox(width: 4),
          Text('${game.totalFish}'),
          const SizedBox(width: 12),
          Text(s.tankLevel(game.tankLevel)),
        ],
      ),
    );
  }

  Widget _actionBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: FilledButton.icon(
                  onPressed: game.feedReady
                      ? () {
                          final bonus = game.feed();
                          if (bonus > 0) {
                            setState(() => _feedBurst++);
                          }
                        }
                      : null,
                  icon: const Icon(Icons.restaurant),
                  label: Text(game.feedReady ? s.feed : s.feedCooldown),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: _extraFood,
                  icon: const Icon(Icons.play_circle_fill),
                  label: Text(
                    s.extraFoodAd,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _navButton(Icons.storefront, s.shop, _openShop)),
              const SizedBox(width: 8),
              Expanded(
                child: _navButton(
                  Icons.emoji_events,
                  s.quests,
                  _openQuests,
                  badge: kQuests.any(
                    (q) =>
                        !game.questsClaimed.contains(q.id) &&
                        game.questProgress(q) >= q.target,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _navButton(
                  Icons.card_giftcard,
                  s.daily,
                  _openDaily,
                  badge: game.dailyAvailable,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _navButton(
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool badge = false,
  }) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Badge(isLabelVisible: badge, child: Icon(icon)),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }

  // ---------- Shop ----------
  void _openShop() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => ListenableBuilder(
        listenable: game,
        builder: (ctx, _) => SafeArea(
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.78,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                Row(
                  children: [
                    Text(s.shop, style: Theme.of(ctx).textTheme.headlineSmall),
                    const Spacer(),
                    const Icon(Icons.monetization_on, color: Color(0xFFE8A317)),
                    const SizedBox(width: 4),
                    Text(formatCoins(game.coins)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(s.fishSection, style: Theme.of(ctx).textTheme.titleMedium),
                for (final sp in kSpecies) _fishTile(ctx, sp),
                const SizedBox(height: 16),
                Text(
                  s.upgradesSection,
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
                _tankTile(ctx),
                for (final d in kDecor) _decorTile(ctx, d),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      // Natürliche Pause -> seltenes Interstitial (mit Cooldown).
      AdService.instance.maybeShowInterstitial();
    });
  }

  Widget _fishTile(BuildContext ctx, FishSpecies sp) {
    final owned = game.fishCounts[sp.id] ?? 0;
    final cost = sp.costFor(owned);
    final afford = game.coins >= cost;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: sp.body,
          child: Icon(Icons.set_meal, color: sp.accent),
        ),
        title: Text('${s.speciesName(sp.id)}  ·  ${s.owned}: $owned'),
        subtitle: Text(
          '${s.speciesDesc(sp.id)}\n${s.incomeEach}: +${formatCoins(sp.incomePerSecond)}${s.perSecond}',
        ),
        isThreeLine: true,
        trailing: FilledButton(
          onPressed: afford
              ? () {
                  if (!game.buyFish(sp)) _snack(s.notEnough);
                }
              : null,
          child: Text(
            '${s.buy}\n${formatCoins(cost)}',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _tankTile(BuildContext ctx) {
    final cost = game.tankUpgradeCost();
    final maxed = game.tankLevel >= 10;
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFF2E8FB8),
          child: Icon(Icons.water, color: Colors.white),
        ),
        title: Text(s.tankUpgrade),
        subtitle: Text('${s.tankLevel(game.tankLevel)} · ${s.tankBonus(25)}'),
        trailing: maxed
            ? Text(s.maxLevel)
            : FilledButton(
                onPressed: game.coins >= cost
                    ? () {
                        if (!game.buyTankUpgrade()) _snack(s.notEnough);
                      }
                    : null,
                child: Text(
                  '${s.buy}\n${formatCoins(cost)}',
                  textAlign: TextAlign.center,
                ),
              ),
      ),
    );
  }

  Widget _decorTile(BuildContext ctx, DecorItem d) {
    final owned = game.decorOwned.contains(d.id);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF2E9E6B),
          child: Icon(switch (d.id) {
            'castle' => Icons.castle,
            'coral' => Icons.spa,
            'treasure' => Icons.diamond,
            _ => Icons.eco,
          }, color: Colors.white),
        ),
        title: Text(s.decorName(d.id)),
        subtitle: Text(s.decorDesc(d.id)),
        trailing: owned
            ? const Icon(Icons.check_circle, color: Colors.green)
            : FilledButton(
                onPressed: game.coins >= d.cost
                    ? () {
                        if (!game.buyDecor(d)) _snack(s.notEnough);
                      }
                    : null,
                child: Text(
                  '${s.buy}\n${formatCoins(d.cost)}',
                  textAlign: TextAlign.center,
                ),
              ),
      ),
    );
  }

  // ---------- Quests ----------
  void _openQuests() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListenableBuilder(
        listenable: game,
        builder: (ctx, _) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Text(s.quests, style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: 8),
              for (final q in kQuests) _questTile(ctx, q),
            ],
          ),
        ),
      ),
    );
  }

  Widget _questTile(BuildContext ctx, Quest q) {
    final progress = game.questProgress(q);
    final done = progress >= q.target;
    final claimed = game.questsClaimed.contains(q.id);
    final label = switch (q.id) {
      'feed' => s.questFeed,
      'fish' => s.questFish,
      'coins' => s.questCoins,
      'tank' => s.questTank,
      _ => q.id,
    };
    return Card(
      child: ListTile(
        leading: Icon(
          claimed
              ? Icons.check_circle
              : done
              ? Icons.emoji_events
              : Icons.flag_outlined,
          color: claimed ? Colors.green : null,
        ),
        title: Text(label),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(
              value: (progress / q.target).clamp(0.0, 1.0),
            ),
            const SizedBox(height: 4),
            Text(
              '${formatCoins(progress.toDouble())} / ${formatCoins(q.target.toDouble())} · ${s.reward}: ${formatCoins(q.reward)}',
            ),
          ],
        ),
        trailing: claimed
            ? Text(s.claimed)
            : FilledButton(
                onPressed: done ? () => game.claimQuest(q) : null,
                child: Text(s.claim),
              ),
      ),
    );
  }

  // ---------- Tagesbelohnung ----------
  void _openDaily() {
    showDialog<void>(
      context: context,
      builder: (ctx) => ListenableBuilder(
        listenable: game,
        builder: (ctx, _) => AlertDialog(
          title: Text(s.daily),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.card_giftcard,
                size: 56,
                color: Color(0xFFE8A317),
              ),
              const SizedBox(height: 12),
              Text(game.dailyAvailable ? s.dailyReady : s.dailyClaimedToday),
              const SizedBox(height: 6),
              Text(s.dailyStreak(game.dailyStreak)),
              const SizedBox(height: 6),
              Text(
                '+${formatCoins(game.dailyReward)} ${s.coins}',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(s.close),
            ),
            FilledButton(
              onPressed: game.dailyAvailable
                  ? () {
                      game.claimDaily();
                      Navigator.pop(ctx);
                    }
                  : null,
              child: Text(s.claim),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Einstellungen ----------
  void _openSettings() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.settings, style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(s.language),
              const SizedBox(height: 6),
              SegmentedButton<String?>(
                segments: const [
                  ButtonSegment(value: null, label: Text('System')),
                  ButtonSegment(value: 'de', label: Text('Deutsch')),
                  ButtonSegment(value: 'en', label: Text('English')),
                ],
                selected: {game.languageOverride},
                onSelectionChanged: (sel) {
                  game.setLanguage(sel.first);
                  Navigator.pop(ctx);
                },
              ),
              const SizedBox(height: 16),
              Text(s.privacyNote),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.delete_outline),
                label: Text(s.resetProgress),
                onPressed: () async {
                  final sure = await showDialog<bool>(
                    context: ctx,
                    builder: (dctx) => AlertDialog(
                      title: Text(s.resetProgress),
                      content: Text(s.resetConfirm),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dctx, false),
                          child: Text(s.cancel),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(dctx, true),
                          child: Text(s.reset),
                        ),
                      ],
                    ),
                  );
                  if (sure == true) {
                    await game.resetAll();
                    if (ctx.mounted) Navigator.pop(ctx);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
