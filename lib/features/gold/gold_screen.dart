import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../rates/rates_provider.dart';
import '../settings/settings_provider.dart';
import 'gold_provider.dart';

class GoldScreen extends StatefulWidget {
  const GoldScreen({super.key});

  @override
  State<GoldScreen> createState() => _GoldScreenState();
}

class _GoldScreenState extends State<GoldScreen> {
  bool _didInitialLoad = false;
  bool _isRefreshing = false;
  bool _isLoading = false;
  int _selectedGrams = 1;

  static const List<int> _gramOptions = [1, 5, 10, 20, 50, 100];
  static const double _ozToGram = 31.1034768;

  String _formatDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return "${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}";
  }

  Future<void> _refresh() async {
    setState(() => _isRefreshing = true);
    try {
      final settings = context.read<SettingsProvider>();
      final rates = context.read<RatesProvider>();
      await context.read<GoldProvider>().refresh(
            baseCurrency: settings.baseCurrency,
            ratesProvider: rates,
          );
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  Future<void> _applyBaseCurrencyChange({
    required SettingsProvider settings,
    required RatesProvider ratesProvider,
    required String currencyCode,
  }) async {
    final next = currencyCode.trim().toUpperCase();

    settings.setBaseCurrency(next);
    await ratesProvider.setBaseCurrency(next);

    if (next != 'YER' && settings.ratesSource != 'global') {
      setState(() => _isLoading = true);
      try {
        await settings.setRatesSource('global');
        await ratesProvider.setSourceFromSettings('global');
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }

    if (!mounted) return;
    await _refresh();
  }

  String _sourceLabel(SettingsProvider settings, String lang) {
    final s = settings.ratesSource;
    if (s == 'sanaa') return AppText.tr(lang, 'ratesSourceSanaa');
    if (s == 'aden') return AppText.tr(lang, 'ratesSourceAden');
    return AppText.tr(lang, 'global');
  }

  IconData _sourceIcon(SettingsProvider settings) {
    final s = settings.ratesSource;
    if (s == 'sanaa' || s == 'aden') return Icons.storefront;
    return Icons.public;
  }

  void _showSourcePicker(
    BuildContext context,
    SettingsProvider settings,
    String lang,
  ) {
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
              _buildSourceTile(context, settings, 'global', t('ratesSourceGlobalForex'), Icons.public),
              _buildSourceTile(context, settings, 'sanaa', t('ratesSourceSanaa'), Icons.account_balance),
              _buildSourceTile(
                context,
                settings,
                'aden',
                t('ratesSourceAden'),
                Icons.account_balance_outlined,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSourceTile(
    BuildContext context,
    SettingsProvider settings,
    String value,
    String label,
    IconData icon,
  ) {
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
      trailing: isSelected ? Icon(Icons.check_circle, color: colorScheme.primary) : null,
      onTap: () async {
        setState(() => _isLoading = true);
        try {
          await settings.setRatesSource(value);
          if (context.mounted) {
            await context.read<RatesProvider>().setSourceFromSettings(value);
            await _refresh();
            Navigator.pop(context);
          }
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }

  void _showCurrencyPicker(
    BuildContext context,
    SettingsProvider settings,
    String lang,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    String t(String key) => AppText.tr(lang, key);
    final currencies = settings.currencies;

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
                      final isSelected =
                          settings.baseCurrency.trim().toUpperCase() == currencyCode;

                      return ListTile(
                        leading: Text(c['flag'] ?? '', style: const TextStyle(fontSize: 24)),
                        title: Text(
                          '$currencyCode - ${AppText.currencyName(lang, currencyCode)}',
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        trailing:
                            isSelected ? Icon(Icons.check_circle, color: colorScheme.primary) : null,
                        onTap: () async {
                          setST(() {});
                          final ratesProvider = context.read<RatesProvider>();
                          await _applyBaseCurrencyChange(
                            settings: settings,
                            ratesProvider: ratesProvider,
                            currencyCode: currencyCode,
                          );
                          if (context.mounted) Navigator.pop(context);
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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitialLoad) return;
    _didInitialLoad = true;
    Future.microtask(_refresh);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final gold = context.watch<GoldProvider>();
    final cs = Theme.of(context).colorScheme;
    final lang = settings.languageCode;
    String t(String key) => AppText.tr(lang, key);
    final showYemenSource = settings.baseCurrency.trim().toUpperCase() == 'YER';

    final karatItems = <Map<String, dynamic>>[
      {
        'headline': '24K',
        'subtitle': t('pureGold'),
        'unitGrams': _selectedGrams.toDouble(),
        'pricePerGram': gold.p24,
      },
      {
        'headline': '22K',
        'subtitle': t('popularJewelry'),
        'unitGrams': _selectedGrams.toDouble(),
        'pricePerGram': gold.p22,
      },
      {
        'headline': '21K',
        'subtitle': t('commonMarkets'),
        'unitGrams': _selectedGrams.toDouble(),
        'pricePerGram': gold.p21,
      },
      {
        'headline': '18K',
        'subtitle': t('mixedAlloy'),
        'unitGrams': _selectedGrams.toDouble(),
        'pricePerGram': gold.p18,
      },
    ];

    final unitItems = <Map<String, dynamic>>[
      {
        'headline': t('goldPound'),
        'subtitle': t('goldPoundSpec'),
        'unitGrams': 8.0,
        'pricePerGram': gold.p21,
      },
      {
        'headline': t('goldOunce'),
        'subtitle': t('goldOunceSpec'),
        'unitGrams': _ozToGram,
        'pricePerGram': gold.p24,
      },
    ];

    return Scaffold(
      key: const ValueKey('gold_screen'),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [cs.primary, cs.primary.withOpacity(0.8)],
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
              child: const Icon(Icons.workspace_premium, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              t('goldPrices'),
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
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.access_time, color: Colors.white, size: 14),
                const SizedBox(width: 4),
                Text(
                  _formatDate(gold.lastUpdate).split(' ').last,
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
              onPressed: _isRefreshing ? null : _refresh,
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
            ),
          ),
        ],
        toolbarHeight: 80,
      ),
      body: Stack(
        children: [
          if (_isLoading || (gold.isLoading && !_isRefreshing))
            Center(child: CircularProgressIndicator(color: cs.primary))
          else
            RefreshIndicator(
              onRefresh: _refresh,
              color: cs.primary,
              backgroundColor: cs.surface,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _GoldHeaderCard(
                            title: t('goldSnapshot'),
                            subtitleLeft: '${t('lastUpdate')}: ${_formatDate(gold.lastUpdate)}',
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
                          _GoldControlsRow(
                            gramsLabel: t('grams'),
                            selectedGrams: _selectedGrams,
                            gramOptions: _gramOptions,
                            onSelectGram: (g) => setState(() => _selectedGrams = g),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final r = karatItems[index];
                          final pricePerGram = r['pricePerGram'] as double;
                          final unitGrams = r['unitGrams'] as double;
                          final total = pricePerGram * unitGrams;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _GoldRateCard(
                              headline: r['headline'] as String,
                              subtitle: r['subtitle'] as String,
                              value: total,
                              grams: unitGrams,
                              currencyCode: settings.baseCurrency.toUpperCase(),
                            ),
                          );
                        },
                        childCount: karatItems.length,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                      child: _GoldUnitsHeader(title: t('goldUnitsTitle')),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final r = unitItems[index];
                          final pricePerGram = r['pricePerGram'] as double;
                          final unitGrams = r['unitGrams'] as double;
                          final total = pricePerGram * unitGrams;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _GoldRateCard(
                              headline: r['headline'] as String,
                              subtitle: r['subtitle'] as String,
                              value: total,
                              grams: unitGrams,
                              currencyCode: settings.baseCurrency.toUpperCase(),
                            ),
                          );
                        },
                        childCount: unitItems.length,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                      child: _GoldNoteCard(text: t('goldNote')),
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

class _GoldHeaderCard extends StatelessWidget {
  final String title;
  final String subtitleLeft;
  final String chipText;
  final String sourceText;
  final IconData sourceIcon;
  final bool showSource;
  final VoidCallback onCurrencyTap;
  final VoidCallback onSourceTap;

  const _GoldHeaderCard({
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
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.goldGradientStart, AppColors.goldGradientEnd],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withOpacity(0.32),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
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
                  border: Border.all(color: Colors.white.withOpacity(0.45), width: 0.8),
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
                          color: cs.primary,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_drop_down, color: cs.secondary, size: 18),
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
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(sourceIcon, color: Colors.white, size: 16),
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

class _GoldControlsRow extends StatelessWidget {
  final String gramsLabel;
  final int selectedGrams;
  final List<int> gramOptions;
  final ValueChanged<int> onSelectGram;

  const _GoldControlsRow({
    required this.gramsLabel,
    required this.selectedGrams,
    required this.gramOptions,
    required this.onSelectGram,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final g in gramOptions) ...[
            _GramButton(
              label: '${g}g',
              isSelected: g == selectedGrams,
              onTap: () => onSelectGram(g),
            ),
            const SizedBox(width: 8),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.gold.withOpacity(0.24)),
            ),
            child: Text(
              '$gramsLabel: $selectedGrams',
              style: const TextStyle(
                color: Color(0xFF7A5800),
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldUnitsHeader extends StatelessWidget {
  final String title;

  const _GoldUnitsHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          color: cs.secondary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _GramButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _GramButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? cs.primary : cs.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.gold.withOpacity(0.4) : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : cs.primary,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _GoldRateCard extends StatelessWidget {
  final String headline;
  final String subtitle;
  final double value;
  final double grams;
  final String currencyCode;

  const _GoldRateCard({
    required this.headline,
    required this.subtitle,
    required this.value,
    required this.grams,
    required this.currencyCode,
  });

  String _formatGrams(double g) {
    if (g == g.roundToDouble()) return '${g.toInt()}';
    return g.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.gold.withOpacity(0.18),
                  AppColors.goldLight.withOpacity(0.12),
                ],
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.workspace_premium_rounded,
                color: Color(0xFF7A5800),
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                    color: cs.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: cs.onSurface.withOpacity(0.72),
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${_formatGrams(grams)}g',
                  style: TextStyle(
                    color: cs.onSurface.withOpacity(0.58),
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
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
                '${value.toStringAsFixed(2)} $currencyCode',
                style: TextStyle(
                  color: cs.primary,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${_formatGrams(grams)}g total',
                style: TextStyle(
                  color: cs.onSurface.withOpacity(0.5),
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GoldNoteCard extends StatelessWidget {
  final String text;

  const _GoldNoteCard({required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.gold.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, size: 18, color: Color(0xFF7A5800)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: cs.onSurface.withOpacity(0.78),
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
