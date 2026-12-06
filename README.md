# GC Market | أسعار الذهب والعملات

**GC Market** هو تطبيق مبني باستخدام Flutter لعرض أسعار الذهب والعملات، مع دعم السوق اليمني في عدن وصنعاء، وتوفير أدوات لتحويل العملات وحساب قيمة الذهب.

يهدف التطبيق إلى تسهيل متابعة أسعار الذهب والعملات من خلال واجهة تدعم اللغتين العربية والإنجليزية، مع خيارات تخصيص وتجربة استخدام مرنة.

> **تنويه:** المشروع في مرحلة التطوير. الأسعار المعروضة معلومات إرشادية وليست توصية مالية، وقد تختلف باختلاف مصدر البيانات ووقت التحديث.

## المميزات | Features

- عرض أسعار الذهب وتقدير قيمته بالعملات المدعومة.
- جلب أسعار الصرف العالمية وأسعار السوق اليمنية.
- إمكانية الاختيار بين سوق عدن وسوق صنعاء.
- اختيار العملة الأساسية.
- حاسبة لتحويل العملات وحساب قيمة الذهب.
- دعم اللغتين العربية والإنجليزية.
- الوضع الفاتح والداكن (Light & Dark Mode).
- حفظ الإعدادات والمفضلة محليًا.
- الاستفادة من البيانات المخزنة محليًا عند عدم توفر الاتصال بالإنترنت.
- تحديث الأسعار في الخلفية ومحاولة استخدام أكثر من مزود لبيانات الذهب عند تعذر أحد المصادر.
- التكامل مع خدمات Firebase، بما يشمل التحليلات والإعدادات البعيدة وFirestore والإشعارات والمصادقة المجهولة عند تفعيل إعداداتها.
- تكامل Google Mobile Ads، باستخدام وحدات إعلانية تجريبية في النسخة الحالية.

## التقنيات المستخدمة | Technologies

| التقنية | الاستخدام |
|---|---|
| Flutter & Dart | تطوير التطبيق |
| Provider | إدارة الحالة (State Management) |
| Dio | طلبات HTTP والتواصل مع مصادر البيانات |
| HTML Parser | تحليل بيانات صفحات الويب |
| Firebase | خدمات التطبيق السحابية |
| Shared Preferences | حفظ الإعدادات محليًا |
| SQLite (sqflite) | التخزين المحلي |
| fl_chart | الرسوم البيانية |
| Workmanager | المهام الخلفية |
| Local Notifications | الإشعارات المحلية |
| Google Mobile Ads | الإعلانات |
| Google Fonts | الخطوط |
| Flutter Localizations | دعم اللغات |

**إصدارات التطوير:** Flutter / Dart SDK `^3.8.1`

## بنية المشروع | Project Structure

```text
lib/
├── core/                 # الخدمات المشتركة
├── features/             # ميزات التطبيق
│   ├── gold/             # أسعار الذهب
│   ├── rates/            # أسعار العملات
│   ├── calculator/       # الحاسبة
│   ├── settings/         # الإعدادات
│   ├── ads/              # الإعلانات
│   └── onboarding/       # التعريف الأولي
├── services/             # الخدمات العامة
└── main.dart             # نقطة الدخول

assets/                   # الصور والأصول
android/                  # إعدادات Android
ios/                      # إعدادات iOS
web/                      # إعدادات Web
windows/                  # إعدادات Windows
test/                     # الاختبارات
```

## متطلبات التشغيل | Requirements

- Flutter SDK متوافق مع Dart 3.8.1 أو أحدث.
- Android Studio أو بيئة تطوير مناسبة للمنصة المستهدفة.
- مفاتيح API لمزودي الأسعار المطلوبين.
- إعداد مشروع Firebase عند الحاجة إلى خدمات Firebase.

## تشغيل المشروع محليًا | Getting Started

**1. استنساخ المستودع:**

```bash
git clone https://github.com/Nada-in-here/GC_market.git
cd GC_market
```

**2. تثبيت الاعتماديات:**

```bash
flutter pub get
```

**3. إعداد متغيرات البيئة:**

انسخ ملف المثال:

Windows PowerShell:

```powershell
Copy-Item assets/.env.example assets/.env
```

macOS / Linux:

```bash
cp assets/.env.example assets/.env
```

ثم أضف مفاتيح API الخاصة بك إلى ملف `assets/.env` محليًا.

**مهم:** لا ترفع ملف `.env` أو أي مفاتيح حقيقية إلى GitHub. كما أن تضمين مفاتيح API داخل تطبيق الهاتف لا يجعلها آمنة؛ يمكن استخراجها من التطبيق. يوصى باستخدام Backend أو API Proxy لحماية المفاتيح قبل النشر العام.

**4. إعداد Firebase عند الحاجة:**

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

اتبع تعليمات FlutterFire لإعداد مشروع Firebase الخاص بك.

**5. تشغيل التطبيق:**

```bash
flutter run
```

## مصادر البيانات | Data Sources

يعتمد التطبيق على مجموعة من مصادر البيانات للحصول على أسعار الصرف وأسعار الذهب، بحسب توفر الخدمات وإعداداتها، ومنها:

- Twelve Data
- Gold API
- Financial Modeling Prep
- Alpha Vantage
- Metals.dev
- مصادر أسعار السوق اليمنية.

يجب مراجعة شروط الاستخدام وحدود الطلبات لكل مزود قبل استخدام التطبيق تجاريًا.

## الاختبارات | Testing

يمكن تنفيذ أوامر التحقق التالية:

```bash
flutter analyze
flutter test
```

ويُنصح باختبار التطبيق على جهاز حقيقي، والتحقق من:

- عرض الأسعار وتحديثها.
- أسواق عدن وصنعاء.
- اللغتين العربية والإنجليزية.
- الوضع الفاتح والداكن.
- عمل البيانات المخزنة عند انقطاع الإنترنت.
- معالجة أخطاء الاتصال ومصادر البيانات.

## ملاحظات أمنية | Security Notes

لا ترفع الملفات أو المعلومات الخاصة التالية إلى المستودع:

- `assets/.env`
- `android/key.properties`
- ملفات التوقيع `*.jks` و`*.keystore`
- كلمات المرور ومفاتيح API والرموز السرية.
- أي إعدادات خاصة ببيئة التطوير أو الإنتاج.

يجب التعامل مع إعدادات Firebase ومفاتيح الخدمات وفق قواعد الوصول والصلاحيات المناسبة. كما ينبغي عدم تضمين الأسرار في تطبيق الهاتف؛ استخدم خادمًا وسيطًا لحماية المفاتيح الحساسة.

## التحسينات المستقبلية | Future Improvements

- توسيع اختبارات Unit وWidget.
- تحسين بنية إدارة مصادر البيانات باستخدام Repository Pattern.
- توحيد تسجيل الأحداث والأخطاء باستخدام Logging System.
- تحسين معالجة أخطاء الاتصال ومصادر الأسعار.
- مراجعة الاعتماديات غير المستخدمة.
- إضافة Continuous Integration (CI) لفحص الكود والاختبارات والأسرار تلقائيًا.
- نقل مفاتيح مزودي البيانات الحساسة إلى Backend آمن.

## الترخيص | License

لم يتم تحديد ترخيص للمشروع حتى الآن. يجب إضافة ملف `LICENSE` قبل تحديد شروط إعادة استخدام الكود أو توزيعه.

---

# GC Market | Gold & Currency Prices

**GC Market** is a Flutter application designed to display gold and currency prices, with support for the Yemeni markets in Aden and Sana'a. It also provides currency conversion and gold value calculation tools.

The application aims to make tracking gold and currency prices easier through an interface that supports both Arabic and English, with flexible customization options.

> **Disclaimer:** This project is currently under development. Displayed prices are for informational purposes only and do not constitute financial advice. Prices may vary depending on the data source and update time.

## Features

- Display gold prices and estimate their value in supported currencies.
- Retrieve global exchange rates and Yemeni market rates.
- Switch between Aden and Sana'a markets.
- Select a base currency.
- Currency conversion and gold value calculator.
- Arabic and English language support.
- Light and Dark modes.
- Local storage for user preferences and favorites.
- Access locally cached data when an internet connection is unavailable.
- Background updates and fallback between multiple gold price providers.
- Firebase integration, including Analytics, Remote Config, Cloud Firestore, Messaging, and anonymous authentication when configured.
- Google Mobile Ads integration using test ad units in the current version.

## Technologies

| Technology | Purpose |
|---|---|
| Flutter & Dart | Application development |
| Provider | State management |
| Dio | HTTP requests and API communication |
| HTML Parser | Web page data parsing |
| Firebase | Cloud services |
| Shared Preferences | Local preferences storage |
| SQLite (sqflite) | Local database |
| fl_chart | Charts and visualization |
| Workmanager | Background tasks |
| Local Notifications | Notifications |
| Google Mobile Ads | Advertising |
| Google Fonts | Typography |
| Flutter Localizations | Localization |

**Development SDK:** Flutter / Dart SDK `^3.8.1`

## Project Structure

```text
lib/
├── core/                 # Shared services
├── features/             # Application features
│   ├── gold/             # Gold prices
│   ├── rates/             # Currency rates
│   ├── calculator/       # Calculator
│   ├── settings/         # Settings
│   ├── ads/              # Advertising
│   └── onboarding/       # Onboarding
├── services/             # General application services
└── main.dart             # Application entry point

assets/                   # Images and assets
android/                  # Android configuration
ios/                      # iOS configuration
web/                      # Web configuration
windows/                  # Windows configuration
test/                     # Tests
```

## Requirements

- Flutter SDK compatible with Dart 3.8.1 or later.
- Android Studio or a suitable development environment for the target platform.
- API keys for the required price providers.
- A Firebase project when Firebase services are needed.

## Getting Started

**1. Clone the repository:**

```bash
git clone https://github.com/Nada-in-here/GC_market.git
cd GC_market
```

**2. Install dependencies:**

```bash
flutter pub get
```

**3. Configure environment variables:**

Copy the example environment file:

Windows PowerShell:

```powershell
Copy-Item assets/.env.example assets/.env
```

macOS / Linux:

```bash
cp assets/.env.example assets/.env
```

Then add your own API keys to `assets/.env`.

**Important:** Never commit `.env` files or real API keys to GitHub. API keys embedded in a mobile application can be extracted. A secure Backend or API Proxy is recommended before public distribution.

**4. Configure Firebase if required:**

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Follow the FlutterFire instructions to configure your Firebase project.

**5. Run the application:**

```bash
flutter run
```

## Data Sources

The application uses multiple providers for exchange rates and gold prices, depending on service availability and configuration, including:

- Twelve Data
- Gold API
- Financial Modeling Prep
- Alpha Vantage
- Metals.dev
- Yemeni market price sources.

Review each provider's terms of service and request limits before commercial use.

## Testing

Run the following commands:

```bash
flutter analyze
flutter test
```

It is recommended to test the application on a physical device and verify:

- Price retrieval and updates.
- Aden and Sana'a market selection.
- Arabic and English localization.
- Light and Dark modes.
- Cached data availability when offline.
- Network and data provider error handling.

## Security Notes

Do not commit private files or sensitive information, including:

- `assets/.env`
- `android/key.properties`
- Signing files (`*.jks`, `*.keystore`)
- Passwords, API keys, and secret tokens.
- Environment-specific private configuration.

Firebase configuration and service credentials should be handled with appropriate access controls. Sensitive API keys should not be embedded in mobile applications; use a secure backend to protect them.

## Future Improvements

- Expand Unit and Widget test coverage.
- Improve data provider architecture using the Repository Pattern.
- Introduce a unified logging and error handling system.
- Improve network and data source error handling.
- Review and remove unused dependencies.
- Add Continuous Integration (CI) for automated code analysis, testing, and secret scanning.
- Move sensitive provider credentials to a secure backend.

## License

No license has been specified for this project yet. Add a `LICENSE` file before defining the terms for code reuse or distribution.
