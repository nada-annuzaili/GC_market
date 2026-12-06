import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/localization/app_text.dart';
import '../../core/firebase/firebase_service.dart';
import '../rates/rates_provider.dart';
import '../settings/settings_provider.dart';

class RatesScreen extends StatefulWidget {
  const RatesScreen({super.key});

  @override
  State<RatesScreen> createState() => _RatesScreenState();
}

class _RatesScreenState extends State<RatesScreen> {
  final _search = TextEditingController();
  bool _isRefreshing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeScreen();
  }

  Future<void> _initializeScreen() async {
    try {
      FirebaseService.instance.logScreenView(screenName: 'RatesScreen');
      final settings = context.read<SettingsProvider>();
      final rates = context.read<RatesProvider>();
      await rates.loadCacheOnly();
      await rates.setSourceFromSettings(settings.ratesSource, fetch: false);
      unawaited(rates.fetchRates());
    } catch (e) {
      // ignore: avoid_print
      print('âŒ Error initializing RatesScreen: $e');
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return "${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}";
  }

  String _formatTime(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(d.hour)}:${two(d.minute)}";
  }

  String _sourceLabel(SettingsProvider settings, String lang) {
    final s = settings.ratesSource;
    if (s == "sanaa") return AppText.tr(lang, 'ratesSourceSanaa');
    if (s == "aden") return AppText.tr(lang, 'ratesSourceAden');
    return AppText.tr(lang, 'global');
  }

  IconData _sourceIcon(SettingsProvider settings) {
    final s = settings.ratesSource;
    if (s == "sanaa" || s == "aden") return Icons.storefront;
    return Icons.public;
  }

  Future<void> _onRefresh() async {
    setState(() => _isRefreshing = true);
    try {
      await context.read<RatesProvider>().refreshRates();
    } catch (e) {
      // ignore: avoid_print
      print('âŒ Refresh error: $e');
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  // âœ… Ø£Ù‡Ù… Ø¯Ø§Ù„Ø©: ØªØºÙŠÙ‘Ø± Ø§Ù„Ø¹Ù…Ù„Ø© Ø§Ù„Ø£Ø³Ø§Ø³ÙŠØ© + Ù„Ùˆ Ø§Ù„Ø¹Ù…Ù„Ø© Ù„ÙŠØ³Øª YER Ù†Ø­ÙˆÙ„ Ø§Ù„Ù…ØµØ¯Ø± ØªÙ„Ù‚Ø§Ø¦ÙŠÙ‹Ø§ Ø¥Ù„Ù‰ Global
  Future<void> _applyBaseCurrencyChange({
    required SettingsProvider settings,
    required RatesProvider ratesProvider,
    required String currencyCode,
  }) async {
    final next = currencyCode.trim().toUpperCase();

    // Ø­ÙØ¸ Ø§Ù„Ø¹Ù…Ù„Ø© Ø§Ù„Ø£Ø³Ø§Ø³ÙŠØ©
    settings.setBaseCurrency(next);
    await ratesProvider.setBaseCurrency(next);

    // âœ… Ø¥Ø°Ø§ Ø§Ø®ØªØ§Ø± Ø£ÙŠ Ø¹Ù…Ù„Ø© ØºÙŠØ± YER: Ø­ÙˆÙ‘Ù„ Ø§Ù„Ù…ØµØ¯Ø± ØªÙ„Ù‚Ø§Ø¦ÙŠÙ‹Ø§ Ø¥Ù„Ù‰ Ø¹Ø§Ù„Ù…ÙŠ
    if (next != 'YER' && settings.ratesSource != 'global') {
      setState(() => _isLoading = true);
      try {
        await settings.setRatesSource('global');
        await ratesProvider.setSourceFromSettings('global'); // Ù‡Ø°Ø§ ÙŠÙ†ÙØ° fetchRates()
      } catch (e) {
        // ignore: avoid_print
        print('âŒ Auto-switch to global failed: $e');
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _showSourcePicker(BuildContext context, SettingsProvider settings, String lang) {
    final colorScheme = Theme.of(context).colorScheme;
    String t(String key) => AppText.tr(lang, key);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setST) => Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('selectRatesSource'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 20),
              _buildSourceTile(context, settings, "global",
                  t('ratesSourceGlobalForex'), Icons.public),
              _buildSourceTile(context, settings, "sanaa",
                  t('ratesSourceSanaa'), Icons.account_balance),
              _buildSourceTile(context, settings, "aden",
                  t('ratesSourceAden'), Icons.account_balance_outlined),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSourceTile(BuildContext context, SettingsProvider settings,
      String value, String label, IconData icon) {
    final isSelected = settings.ratesSource == value;
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? colorScheme.primary : colorScheme.onSurface.withOpacity(0.6),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
          color: colorScheme.onSurface,
        ),
      ),
      trailing: isSelected
          ? Icon(Icons.check_circle, color: colorScheme.primary)
          : null,
      onTap: () async {
        setState(() => _isLoading = true);
        try {
          await settings.setRatesSource(value);
          if (context.mounted) {
            await context.read<RatesProvider>().setSourceFromSettings(value);
            Navigator.pop(context);
          }
        } catch (e) {
          // ignore: avoid_print
          print('âŒ Error changing source: $e');
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }

  void _showCurrencyPicker(BuildContext context, SettingsProvider settings, String lang) {
    final colorScheme = Theme.of(context).colorScheme;
    String t(String key) => AppText.tr(lang, key);
    final currencies = settings.currencies;

    if (currencies.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('noCurrenciesAvailable'))),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setST) => DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) => Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      t('selectBaseCurrency'),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: colorScheme.onSurface),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: currencies.length,
                    itemBuilder: (context, index) {
                      final c = currencies[index];
                      final currencyCode = (c['code'] ?? '').trim().toUpperCase();
                      final isSelected = settings.baseCurrency.trim().toUpperCase() == currencyCode;

                      return ListTile(
                        leading: Text(c['flag'] ?? '', style: const TextStyle(fontSize: 24)),
                        title: Text(
                          '$currencyCode - ${AppText.currencyName(lang, currencyCode)}',
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(Icons.check_circle, color: colorScheme.primary)
                            : null,
                        onTap: () async {
                          setST(() {});
                          try {
                            final ratesProvider = context.read<RatesProvider>();

                            await _applyBaseCurrencyChange(
                              settings: settings,
                              ratesProvider: ratesProvider,
                              currencyCode: currencyCode,
                            );

                            if (mounted) setState(() {});
                            if (context.mounted) Navigator.pop(context);
                          } catch (e) {
                            // ignore: avoid_print
                            print('âŒ Error changing currency: $e');
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(t('currencyChangeFailed')),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final ratesProvider = context.watch<RatesProvider>();
    final lang = settings.languageCode;
    String t(String key) => AppText.tr(lang, key);
    final colorScheme = Theme.of(context).colorScheme;

    // âœ… Ù†Ø¸Ù‡Ø± Ø®ÙŠØ§Ø± ØµÙ†Ø¹Ø§Ø¡/Ø¹Ø¯Ù† ÙÙ‚Ø· Ø¥Ø°Ø§ ÙƒØ§Ù†Øª Ø§Ù„Ø¹Ù…Ù„Ø© Ø§Ù„Ø£Ø³Ø§Ø³ÙŠØ© YER
    final showYemenSource = settings.baseCurrency.trim().toUpperCase() == 'YER';

    final List<Map<String, dynamic>> list;
    try {
      list = ratesProvider.getView(
        baseCurrency: settings.baseCurrency,
        query: _search.text,
        lang: lang,
      );
    } catch (e) {
      // ignore: avoid_print
      print('âŒ Error getting view: $e');
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: colorScheme.error),
              const SizedBox(height: 16),
              Text(
                t('error'),
                style: TextStyle(color: colorScheme.error, fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                t('noDataAvailable'),
                style: TextStyle(color: colorScheme.onSurface.withOpacity(0.6)),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _onRefresh,
                child: Text(t('tryAgain')),
              ),
            ],
          ),
        ),
      );
    }

    // ignore: avoid_print
    print('ðŸ“Š Building RatesScreen with ${list.length} items');

    return Scaffold(
      key: const ValueKey('rates_screen'),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.primary,
                colorScheme.primary.withOpacity(0.8),
              ],
            ),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gold.withOpacity(0.35), width: 0.8),
              ),
              child: const Icon(Icons.currency_exchange, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              t('exchangeRates'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 20,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.gold.withOpacity(0.24), width: 0.8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.access_time, color: AppColors.goldLight, size: 14),
                const SizedBox(width: 4),
                Text(
                  _formatTime(ratesProvider.lastUpdate),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.gold.withOpacity(0.28), width: 0.8),
            ),
            child: IconButton(
              tooltip: t('refresh'),
              onPressed: _isRefreshing ? null : _onRefresh,
              icon: _isRefreshing
                  ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
                  : const Icon(Icons.refresh, color: Colors.white),
              iconSize: 22,
            ),
          ),
        ],
        toolbarHeight: 80,
      ),
      body: Stack(
        children: [
          if (_isLoading || (ratesProvider.isLoading && !_isRefreshing))
            Center(
              child: CircularProgressIndicator(
                color: colorScheme.primary,
              ),
            )
          else
            RefreshIndicator(
              onRefresh: _onRefresh,
              color: colorScheme.primary,
              backgroundColor: colorScheme.surface,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _HeaderCard(
                            title: t('liveSnapshot'),
                            subtitleLeft: "${t('lastUpdate')}: ${_formatDate(ratesProvider.lastUpdate)}",
                            chipText: settings.baseCurrency.toUpperCase(),
                            sourceText: _sourceLabel(settings, lang),
                            sourceIcon: _sourceIcon(settings),
                            showSource: showYemenSource,
                            onCurrencyTap: () => _showCurrencyPicker(context, settings, lang),
                            onSourceTap: showYemenSource
                                ? () => _showSourcePicker(context, settings, lang)
                                : () {},
                          ),
                          const SizedBox(height: 12),
                          _SearchCard(
                            controller: _search,
                            hintText: t('searchHint'),
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: 12),
                          _ControlsRow(
                            baseLabel: "${t('base')}: ${settings.baseCurrency.toUpperCase()}",
                            countLabel: "${t('count')}: ${list.length}",
                            allLabel: t('all'),
                            favLabel: t('favorites'),
                            sortCodeLabel: t('sortCode'),
                            sortValueLabel: t('sortValue'),
                            filter: ratesProvider.filter,
                            sort: ratesProvider.sort,
                            onAll: () {
                              context.read<RatesProvider>().setFilter(RatesFilter.all);
                              setState(() {});
                            },
                            onFav: () {
                              context.read<RatesProvider>().setFilter(RatesFilter.favorites);
                              setState(() {});
                            },
                            onSort: (v) {
                              context.read<RatesProvider>().setSort(v);
                              setState(() {});
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (list.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyState(
                        text: lang == "ar" ? "Ù„Ø§ ØªÙˆØ¬Ø¯ Ù†ØªØ§Ø¦Ø¬" : "No results",
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                              (context, index) {
                            final r = list[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _RateCard(
                                key: ValueKey('rate_${r['code']}_$index'),
                                item: r,
                                onToggleFav: () async {
                                  final code = r['code'] as String;
                                  await context.read<RatesProvider>().toggleFav(code);
                                  if (mounted) setState(() {});
                                },
                              ),
                            );
                          },
                          childCount: list.length,
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final String title;
  final String subtitleLeft;
  final String chipText;
  final String sourceText;
  final IconData sourceIcon;
  final bool showSource;
  final VoidCallback onCurrencyTap;
  final VoidCallback onSourceTap;

  const _HeaderCard({
    required this.title,
    required this.subtitleLeft,
    required this.chipText,
    required this.sourceText,
    required this.sourceIcon,
    required this.showSource,
    required this.onCurrencyTap,
    required this.onSourceTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primary,
            colorScheme.primary.withOpacity(0.8),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: AppColors.gold.withOpacity(0.18), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.gold.withOpacity(0.35), width: 0.8),
                ),
                child: const Icon(Icons.currency_exchange, color: Colors.white, size: 24),
              ),
              InkWell(
                onTap: onCurrencyTap,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.gold.withOpacity(0.35), width: 0.8),
                  ),
                  child: Row(
                    children: [
                      Text(
                        chipText,
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_drop_down, color: colorScheme.secondary, size: 18),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitleLeft,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),

          if (showSource) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                InkWell(
                  onTap: onSourceTap,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.gold.withOpacity(0.24), width: 0.8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(sourceIcon, color: AppColors.goldLight, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          sourceText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.tune, color: Colors.white.withOpacity(0.7), size: 14),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SearchCard extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;

  const _SearchCard({
    required this.controller,
    required this.hintText,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withOpacity(0.12), width: 0.9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: TextStyle(color: colorScheme.onSurface),
        decoration: InputDecoration(
          prefixIcon: Icon(
            Icons.search_rounded,
            color: Color.lerp(colorScheme.primary, colorScheme.secondary, 0.35),
          ),
          hintText: hintText,
          hintStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.5)),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class _ControlsRow extends StatelessWidget {
  final String baseLabel;
  final String countLabel;
  final String allLabel;
  final String favLabel;
  final String sortCodeLabel;
  final String sortValueLabel;
  final RatesFilter filter;
  final RatesSort sort;
  final VoidCallback onAll;
  final VoidCallback onFav;
  final ValueChanged<RatesSort> onSort;

  const _ControlsRow({
    required this.baseLabel,
    required this.countLabel,
    required this.allLabel,
    required this.favLabel,
    required this.sortCodeLabel,
    required this.sortValueLabel,
    required this.filter,
    required this.sort,
    required this.onAll,
    required this.onFav,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: colorScheme.onSurface.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.gold.withOpacity(0.12), width: 0.8),
            ),
            child: Row(
              children: [
                Text(
                  baseLabel,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 1,
                  height: 16,
                  color: colorScheme.onSurface.withOpacity(0.2),
                ),
                const SizedBox(width: 12),
                Text(
                  countLabel,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _FilterButton(
            label: allLabel,
            isSelected: filter == RatesFilter.all,
            onTap: onAll,
          ),
          const SizedBox(width: 8),
          _FilterButton(
            label: favLabel,
            isSelected: filter == RatesFilter.favorites,
            onTap: onFav,
          ),
          const SizedBox(width: 8),
          _SortDropdown(
            value: sort,
            sortCodeLabel: sortCodeLabel,
            sortValueLabel: sortValueLabel,
            onChanged: onSort,
          ),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : colorScheme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.gold.withOpacity(0.34) : AppColors.gold.withOpacity(0.14),
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : colorScheme.primary,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _SortDropdown extends StatelessWidget {
  final RatesSort value;
  final String sortCodeLabel;
  final String sortValueLabel;
  final ValueChanged<RatesSort> onChanged;

  const _SortDropdown({
    required this.value,
    required this.sortCodeLabel,
    required this.sortValueLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold.withOpacity(0.12), width: 0.8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<RatesSort>(
          value: value,
          icon: Icon(Icons.sort_rounded, size: 18, color: colorScheme.primary),
          dropdownColor: colorScheme.surface,
          style: TextStyle(color: colorScheme.onSurface),
          items: [
            DropdownMenuItem(
              value: RatesSort.code,
              child: Text(
                sortCodeLabel,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
            DropdownMenuItem(
              value: RatesSort.value,
              child: Text(
                sortValueLabel,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _RateCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final Future<void> Function() onToggleFav;

  const _RateCard({
    super.key,
    required this.item,
    required this.onToggleFav,
  });

  void _showQuickConvert(
    BuildContext context,
    String fromCode,
    double rateToBase,
    String baseCode,
    String lang,
  ) {
    final controller = TextEditingController(text: "1");
    final colorScheme = Theme.of(context).colorScheme;
    String t(String key) => AppText.tr(lang, key);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setST) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 24,
          ),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "${t('quickConvert')}: $fromCode -> $baseCode",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setST(() {}),
                style: TextStyle(color: colorScheme.onSurface),
                decoration: InputDecoration(
                  labelText: "${t('amountIn')} $fromCode",
                  labelStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.6)),
                  filled: true,
                  fillColor: colorScheme.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      t('resultLabel'),
                      style: TextStyle(fontWeight: FontWeight.w700, color: colorScheme.primary),
                    ),
                    Text(
                      "${(double.tryParse(controller.text) ?? 0) * rateToBase} $baseCode",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<RatesProvider>();
    final settings = context.watch<SettingsProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final lang = settings.languageCode;
    String t(String key) => AppText.tr(lang, key);

    final code = (item['code'] as String).toUpperCase();
    final name = item['name'] as String;
    final value = (item['value'] as double);
    final unit = (item['unit'] as String).toUpperCase();

    final fav = p.isFav(code);
    final isBase = settings.baseCurrency.trim().toUpperCase() == code;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.gold.withOpacity(0.12),
          width: 0.85,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: AppColors.gold.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onLongPress: isBase
            ? null
            : () async {
          // âœ… Ù†ÙØ³ Ø§Ù„Ù…Ù†Ø·Ù‚: Ø¥Ø°Ø§ Ø¬Ø¹Ù„ Ø§Ù„Ù…Ø³ØªØ®Ø¯Ù… Ø¹Ù…Ù„Ø© ØºÙŠØ± YER Ø£Ø³Ø§Ø³ÙŠØ© Ù†Ø­ÙˆÙ„ Ø§Ù„Ù…ØµØ¯Ø± ØªÙ„Ù‚Ø§Ø¦ÙŠÙ‹Ø§ Ø¥Ù„Ù‰ Ø¹Ø§Ù„Ù…ÙŠ
          settings.setBaseCurrency(code);
          await context.read<RatesProvider>().setBaseCurrency(code);

          if (code != 'YER' && settings.ratesSource != 'global') {
            try {
              await settings.setRatesSource('global');
              await context.read<RatesProvider>().setSourceFromSettings('global');
            } catch (e) {
              // ignore: avoid_print
              print('âŒ Auto-switch to global failed (long press): $e');
            }
          }
        },
        borderRadius: BorderRadius.circular(20),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: isBase
                    ? colorScheme.primary
                    : Color.lerp(
                        colorScheme.primary.withOpacity(0.08),
                        AppColors.gold.withOpacity(0.14),
                        0.45,
                      ),
              ),
              child: Center(
                child: Text(
                  code.substring(0, 1),
                  style: TextStyle(
                    color: isBase ? Colors.white : AppColors.gold,
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            color: colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isBase)
                        Icon(Icons.check_circle, color: colorScheme.primary, size: 16),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    code,
                    style: TextStyle(
                      color: colorScheme.onSurface.withOpacity(0.6),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value.toStringAsFixed(value < 1 ? 4 : 2),
                  style: TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "$unit / 1",
                  style: TextStyle(
                    color: colorScheme.onSurface.withOpacity(0.5),
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, color: colorScheme.onSurface.withOpacity(0.5)),
              onSelected: (val) async {
                if (val == 'fav') {
                  await onToggleFav();
                } else if (val == 'base' && !isBase) {
                  settings.setBaseCurrency(code);
                  if (context.mounted) {
                    await context.read<RatesProvider>().setBaseCurrency(code);

                    // âœ… auto switch
                    if (code != 'YER' && settings.ratesSource != 'global') {
                      try {
                        await settings.setRatesSource('global');
                        await context.read<RatesProvider>().setSourceFromSettings('global');
                      } catch (e) {
                        // ignore: avoid_print
                        print('âŒ Auto-switch to global failed (menu): $e');
                      }
                    }
                  }
                } else if (val == 'calc') {
                  _showQuickConvert(context, code, value, unit, lang);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'calc',
                  child: Row(
                    children: [
                      Icon(Icons.calculate_outlined, size: 20, color: colorScheme.onSurface),
                      const SizedBox(width: 10),
                      Text(
                        t('quickConvert'),
                        style: TextStyle(color: colorScheme.onSurface),
                      ),
                    ],
                  ),
                ),
                if (!isBase)
                  PopupMenuItem(
                    value: 'base',
                    child: Row(
                      children: [
                        Icon(Icons.settings_suggest_outlined, size: 20, color: colorScheme.onSurface),
                      const SizedBox(width: 10),
                      Text(
                          t('setAsBase'),
                          style: TextStyle(color: colorScheme.onSurface),
                        ),
                      ],
                    ),
                  ),
                PopupMenuItem(
                  value: 'fav',
                  child: Row(
                    children: [
                      Icon(
                        fav ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                        size: 20,
                        color: fav ? AppColors.gold : colorScheme.onSurface,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        fav
                            ? t('removeFavorite')
                            : t('addToFavorite'),
                        style: TextStyle(color: colorScheme.onSurface),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String text;
  const _EmptyState({required this.text});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: colorScheme.onSurface.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            text,
            style: TextStyle(
              color: colorScheme.onSurface.withOpacity(0.6),
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
