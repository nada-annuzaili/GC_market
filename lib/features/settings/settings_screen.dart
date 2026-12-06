// path: lib/features/settings/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../rates/rates_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/localization/app_text.dart';
import 'settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showLanguagePicker(
    BuildContext context,
    SettingsProvider settings,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final languages = AppText.supportedLanguages;
    String t(String key) => AppText.tr(settings.languageCode, key);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('language'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: languages.length,
                  itemBuilder: (context, index) {
                    final lang = languages[index];
                    final isSelected = settings.languageCode == lang['code'];
                    return ListTile(
                      leading: Text(
                        lang['flag'] ?? '',
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text(
                        lang['name'] ?? '',
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.w900 : FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(Icons.check_circle, color: colorScheme.primary)
                          : null,
                      onTap: () {
                        settings.setLanguage(lang['code']!);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCurrencyPicker(
    BuildContext context,
    SettingsProvider settings,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final currencies = settings.currencies;
    String t(String key) => AppText.tr(settings.languageCode, key);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('selectBaseCurrency'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: currencies.length,
                  itemBuilder: (context, index) {
                    final c = currencies[index];
                    final currencyCode = c['code'] ?? '';
                    final isSelected = settings.baseCurrency == currencyCode;
                    return ListTile(
                      leading: Text(
                        c['flag'] ?? '',
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text(
                        '$currencyCode - ${AppText.currencyName(settings.languageCode, currencyCode)}',
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.w900 : FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(Icons.check_circle, color: colorScheme.primary)
                          : null,
                      onTap: () {
                        settings.setBaseCurrency(currencyCode);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRatesSourcePicker(
    BuildContext context,
    SettingsProvider settings,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    String t(String key) => AppText.tr(settings.languageCode, key);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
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
            const SizedBox(height: 16),
            ListTile(
              leading: Icon(Icons.public, color: colorScheme.primary),
              title: Text(t('global')),
              trailing: settings.ratesSource == 'global'
                  ? Icon(Icons.check_circle, color: colorScheme.primary)
                  : null,
              onTap: () async {
                final navigator = Navigator.of(context);
                final ratesProvider = context.read<RatesProvider>();
                await settings.setRatesSource('global');
                await ratesProvider.setSourceFromSettings('global');
                if (context.mounted) navigator.pop();
              },
            ),
            ListTile(
              leading: Icon(Icons.storefront, color: colorScheme.primary),
              title: Text(t('ratesSourceSanaa')),
              trailing: settings.ratesSource == 'sanaa'
                  ? Icon(Icons.check_circle, color: colorScheme.primary)
                  : null,
              onTap: () async {
                final navigator = Navigator.of(context);
                final ratesProvider = context.read<RatesProvider>();
                await settings.setRatesSource('sanaa');
                await ratesProvider.setSourceFromSettings('sanaa');
                if (context.mounted) navigator.pop();
              },
            ),
            ListTile(
              leading: Icon(Icons.storefront_outlined, color: colorScheme.primary),
              title: Text(t('ratesSourceAden')),
              trailing: settings.ratesSource == 'aden'
                  ? Icon(Icons.check_circle, color: colorScheme.primary)
                  : null,
              onTap: () async {
                final navigator = Navigator.of(context);
                final ratesProvider = context.read<RatesProvider>();
                await settings.setRatesSource('aden');
                await ratesProvider.setSourceFromSettings('aden');
                if (context.mounted) navigator.pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _confirmClearCache(BuildContext context, String lang) async {
    String t(String key) => AppText.tr(lang, key);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('clearCache')),
        content: Text(t('clearCacheConfirmMessage')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(t('confirm')),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    String t(String key) => AppText.tr(settings.languageCode, key);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [colorScheme.primary, colorScheme.primary.withOpacity(0.8)],
            ),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
          ),
        ),
        title: Text(
          t('settings'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
        toolbarHeight: 80,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            _HeaderCard(
              title: t('appPreferences'),
              subtitle: t('customize'),
              icon: Icons.tune,
            ),
            const SizedBox(height: 20),
            _SectionTitle(title: t('general')),
            const SizedBox(height: 10),
            _SettingCard(
              child: _SwitchRow(
                icon: Icons.dark_mode_rounded,
                title: t('darkMode'),
                subtitle: t('darkModeSub'),
                value: settings.darkMode,
                onChanged: (v) => settings.setDarkMode(v),
              ),
            ),
            _SettingCard(
              child: InkWell(
                onTap: () => _showLanguagePicker(context, settings),
                borderRadius: BorderRadius.circular(20),
                child: Builder(
                  builder: (context) {
                    final currentLang = AppText.supportedLanguages.firstWhere(
                      (lang) => lang['code'] == settings.languageCode,
                      orElse: () => {'name': 'English', 'flag': 'US'},
                    );
                    return Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.language_rounded,
                            color: colorScheme.primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t('language'),
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              Text(
                                "${currentLang['flag']} ${currentLang['name']}",
                                style: TextStyle(
                                  color: colorScheme.onSurface.withOpacity(0.6),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: colorScheme.onSurface.withOpacity(0.4),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            _SettingCard(
              child: InkWell(
                onTap: () => _showCurrencyPicker(context, settings),
                borderRadius: BorderRadius.circular(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.attach_money_rounded,
                        color: colorScheme.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t('baseCurrency'),
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            settings.baseCurrency,
                            style: TextStyle(
                              color: colorScheme.onSurface.withOpacity(0.6),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: colorScheme.onSurface.withOpacity(0.4),
                    ),
                  ],
                ),
              ),
            ),
            if (settings.baseCurrency.toUpperCase() == 'YER')
              _SettingCard(
                child: InkWell(
                  onTap: () => _showRatesSourcePicker(context, settings),
                  borderRadius: BorderRadius.circular(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.public_rounded,
                          color: colorScheme.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t('selectRatesSource'),
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              settings.ratesSource == 'sanaa'
                                  ? t('ratesSourceSanaa')
                                  : settings.ratesSource == 'aden'
                                      ? t('ratesSourceAden')
                                      : t('global'),
                              style: TextStyle(
                                color: colorScheme.onSurface.withOpacity(0.6),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: colorScheme.onSurface.withOpacity(0.4),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 10),
            _SectionTitle(title: t('advancedSection')),
            const SizedBox(height: 10),
            _SettingCard(
              child: _SwitchRow(
                icon: Icons.cloud_done_outlined,
                title: t('offlineCache'),
                subtitle: t('offlineCacheSub'),
                value: settings.offlineCache,
                onChanged: (v) => settings.setOfflineCache(v),
              ),
            ),
            const SizedBox(height: 10),
            _SectionTitle(title: t('notifications')),
            const SizedBox(height: 10),
            _SettingCard(
              child: _SwitchRow(
                icon: Icons.notifications_active_outlined,
                title: t('pushNotifications'),
                subtitle: t('marketUpdates'),
                value: settings.pushNotifications,
                onChanged: (v) => settings.setPushNotifications(v),
              ),
            ),
            _SettingCard(
              child: _SwitchRow(
                icon: Icons.alarm_rounded,
                title: t('dailySummary'),
                subtitle: "${t('goldPrices')} / ${t('exchangeRates')}",
                value: settings.dailyReminderEnabled,
                onChanged: (v) => settings.setDailyReminder(v),
              ),
            ),
            const SizedBox(height: 18),
            _SectionTitle(title: t('maintenance')),
            const SizedBox(height: 10),
            _DangerCard(
              title: t('clearCache'),
              subtitle: t('clearCacheSub'),
              icon: Icons.delete_outline,
              buttonText: t('clear'),
              onPressed: () async {
                final confirmed =
                    await _confirmClearCache(context, settings.languageCode);
                if (!confirmed) return;
                await settings.clearCache();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t('cacheCleared'))),
                  );
                }
              },
            ),
            const SizedBox(height: 18),
            _SectionTitle(title: t('developersTitle')),
            const SizedBox(height: 10),
            _SettingCard(
              child: _DeveloperInfoRow(
                name: t('developer1'),
                icon: Icons.engineering_rounded,
              ),
            ),
            _SettingCard(
              child: _DeveloperInfoRow(
                name: t('developer2'),
                icon: Icons.code_rounded,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _HeaderCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colorScheme.primary, colorScheme.primary.withOpacity(0.8)],
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.gold.withOpacity(0.35),
                width: 0.8,
              ),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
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

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8, top: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          color: colorScheme.secondary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingCard extends StatelessWidget {
  final Widget child;

  const _SettingCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: colorScheme.primary, size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.6),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeColor: colorScheme.primary,
        ),
      ],
    );
  }
}

class _DangerCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String buttonText;
  final VoidCallback onPressed;

  const _DangerCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.error.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.error, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    color: AppColors.error,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: AppColors.error.withOpacity(0.7),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: AppColors.error.withOpacity(0.2)),
              ),
            ),
            child: Text(
              buttonText,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeveloperInfoRow extends StatelessWidget {
  final String name;
  final IconData icon;

  const _DeveloperInfoRow({
    required this.name,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.gold.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.gold.withOpacity(0.28),
              width: 0.8,
            ),
          ),
          child: Icon(icon, color: AppColors.gold, size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            name,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 15,
              color: colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
