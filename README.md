# GC Market | أسعار الذهب والعملات

**GC Market** هو تطبيق مبني باستخدام Flutter لعرض أسعار الذهب والعملات، مع دعم السوق اليمني في عدن وصنعاء، وتوفير أدوات لتحويل العملات وحساب قيمة الذهب.

يهدف التطبيق إلى تسهيل متابعة أسعار الذهب والعملات من خلال واجهة تدعم اللغتين العربية والإنجليزية، مع خيارات تخصيص وتجربة استخدام مرنة.

> **تنويه:** المشروع في مرحلة التطوير. الأسعار المعروضة معلومات إرشادية وليست توصية مالية، وقد تختلف باختلاف مصدر البيانات ووقت التحديث.
<h2 align="center">App Screenshots</h2>

<p align="center">
  <img src="screenshots/1.png" width="220" alt="Screenshot 1">
  <img src="screenshots/2.png" width="220" alt="Screenshot 2">
  <img src="screenshots/العملات.png" width="220" alt="Currencies">
</p>

<p align="center">
  <img src="screenshots/الذهب.png" width="220" alt="Gold Prices">
  <img src="screenshots/الحاسبة.png" width="220" alt="Calculator">
  <img src="screenshots/الإعدادات.png" width="220" alt="Settings">
</p>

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
| Firebase | الخدمات السحابية |
| Shared Preferences | حفظ الإعدادات محليًا |
| SQLite (sqflite) | التخزين المحلي |
| fl_chart | الرسوم البيانية |
| Workmanager | المهام الخلفية |
| Local Notifications | الإشعارات المحلية |
| Google Mobile Ads | الإعلانات |
| Google Fonts | الخطوط |
| Flutter Localizations | دعم اللغات |

**إصدار SDK:** Flutter / Dart SDK `^3.8.1`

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
- مشروع Firebase خاص بك عند الحاجة إلى خدمات Firebase.

## تشغيل المشروع محليًا | Getting Started

**1. استنساخ المستودع | Clone the repository**

```bash
git clone https://github.com/Nada-in-here/GC_market.git
cd GC_market
```

**2. تثبيت الاعتماديات | Install dependencies**

```bash
flutter pub get
```

**3. إعداد متغيرات البيئة | Configure environment variables**

انسخ ملف المثال لإنشاء ملف الإعدادات المحلي.

Windows PowerShell:

```powershell
Copy-Item assets/.env.example assets/.env
```

macOS / Linux:

```bash
cp assets/.env.example assets/.env
```

ثم أضف مفاتيح API الخاصة بك إلى ملف `assets/.env`.

> **Security Considerations | اعتبارات أمنية:** 
يجب عدم تضمين مفاتيح API أو بيانات الاعتماد الحساسة في المستودع. ينبغي إدارة الإعدادات السرية محليًا أو عبر خدمات خلفية آمنة، مع تطبيق قواعد الوصول المناسبة لخدمات Firebase.

**4. إعداد Firebase عند الحاجة | Configure Firebase if required**

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

اتبع تعليمات FlutterFire لإعداد مشروع Firebase الخاص بك.

**5. تشغيل التطبيق | Run the application**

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

The application uses multiple data providers for exchange rates and gold prices, depending on service availability and configuration, including Twelve Data, Gold API, Financial Modeling Prep, Alpha Vantage, Metals.dev, and Yemeni market price sources.

Please review each provider's terms of service and API usage limits before commercial use.

## الاختبارات | Testing

يمكن تنفيذ أوامر التحقق التالية:

```bash
flutter analyze
flutter test
```

ويُنصح باختبار التطبيق على جهاز حقيقي، والتحقق من:

- عرض الأسعار وتحديثها.
- الاختيار بين سوق عدن وصنعاء.
- اللغتين العربية والإنجليزية.
- الوضع الفاتح والداكن.
- توفر البيانات المخزنة عند انقطاع الإنترنت.
- معالجة أخطاء الاتصال ومصادر البيانات.

The following checks are recommended:

- Price retrieval and updates.
- Aden and Sana'a market selection.
- Arabic and English localization.
- Light and Dark modes.
- Cached data availability when offline.
- Network and data provider error handling.

## ملاحظات أمنية | Security Notes

لا ترفع الملفات أو المعلومات الخاصة التالية إلى المستودع:

- `assets/.env`
- `android/key.properties`
- ملفات التوقيع `*.jks` و`*.keystore`
- كلمات المرور ومفاتيح API والرموز السرية.
- إعدادات Firebase الخاصة التي لا ينبغي نشرها.

يجب التعامل مع إعدادات Firebase ومفاتيح الخدمات وفق قواعد الوصول والصلاحيات المناسبة. كما ينبغي عدم تضمين مفاتيح API الحساسة داخل تطبيق الهاتف، ويوصى باستخدام خادم وسيط لحمايتها.

Do not commit private files or sensitive information, including:

- `assets/.env`
- `android/key.properties`
- Signing files (`*.jks`, `*.keystore`)
- Passwords, API keys, and secret tokens.
- Private Firebase configuration files.

Firebase services and API credentials should be protected using appropriate access controls. Sensitive API keys should not be embedded in mobile applications; a secure backend is recommended.

## التحسينات المستقبلية | Future Improvements

- توسيع اختبارات Unit وWidget.
- تحسين بنية إدارة مصادر البيانات باستخدام Repository Pattern.
- توحيد تسجيل الأحداث والأخطاء باستخدام Logging System.
- تحسين معالجة أخطاء الاتصال ومصادر الأسعار.
- مراجعة الاعتماديات غير المستخدمة.
- إضافة Continuous Integration (CI) لفحص الكود والاختبارات والأسرار تلقائيًا.
- نقل مفاتيح مزودي البيانات الحساسة إلى Backend آمن.

Planned improvements include:

- Expanding Unit and Widget test coverage.
- Improving data provider architecture using the Repository Pattern.
- Introducing a unified logging and error handling system.
- Improving network and data source error handling.
- Reviewing unused dependencies.
- Adding Continuous Integration (CI) for automated code analysis, testing, and secret scanning.
- Moving sensitive provider credentials to a secure backend.

## حقوق الملكية | Copyright

© 2026 Nada Annuzaili. All Rights Reserved.

هذا المشروع وكافة الأكواد والملفات المضمنة فيه مملوكة لصاحبة المشروع. يُنشر المستودع لأغراض العرض والتوثيق المهني فقط، ولا يُمنح بموجبه إذن عام لنسخ الكود أو تعديله أو إعادة توزيعه أو استخدامه تجاريًا دون موافقة مسبقة من صاحبة الحقوق.

This project and its source code are the intellectual property of Nada Annuzaili. The repository is published for portfolio and documentation purposes only. No permission is granted to copy, modify, redistribute, or commercially use the code without prior authorization.



