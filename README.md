<div dir="rtl">

# Mi5G Score

<img src="branding/icon-squircle-512.png" width="110" alt="أيقونة التطبيق"/>

[![أحدث إصدار](https://img.shields.io/github/v/release/al3nkboot/live_score?label=Release&color=14998E)](https://github.com/al3nkboot/live_score/releases/latest)
[![دعم](https://img.shields.io/badge/PayPal-Midroid5G-00457C?logo=paypal&logoColor=white)](https://paypal.me/Midroid5G)
[![إكس](https://img.shields.io/badge/X-%40midroid5G-000000?logo=x&logoColor=white)](https://x.com/midroid5G)

تطبيق لمتابعة مباريات كرة القدم: النتائج المباشرة، ومباريات اليوم، وترتيب الدوريات، والتشكيلات والأحداث والإحصائيات، بالعربية والإنجليزية.

## ما يفعله

- يعرض مباريات اليوم مقسّمة حسب الدوري، ومعه بطاقة للمتابعة في الأعلى.
- يحدّث النتيجة والدقيقة تلقائياً أثناء المباراة.
- يتابع أي فريق أو دوري بنجمة، فتظهر مبارياته أولاً.
- يعرض ترتيب الدوري كاملاً مع الفوز والتعادل والخسارة والأهداف والنقاط.
- تفاصيل المباراة: التشكيل والأحداث وتوزيع الكرة والإحصائيات والمواجهات السابقة.
- صفحة لكل فريق ولكل لاعب.
- بحث عن الدوريات، وأخبار مع تبويبات، وواجهة داكنة وإنجليزية وأخرى عربية.

## الشاشات

<p align="center">
  <img src="test/golden/goldens/tab_matches.png" width="22%" alt="المباريات"/>
  <img src="test/golden/goldens/tab_news.png" width="22%" alt="الأخبار"/>
  <img src="test/golden/goldens/tab_leagues.png" width="22%" alt="الدوريات"/>
  <img src="test/golden/goldens/tab_following.png" width="22%" alt="المتابعة"/>
</p>

## التحميل

نسخة موقّعة من صفحة الإصدارات: [أحدث إصدار](https://github.com/al3nkboot/live_score/releases/latest)

حزمة التطبيق مختلفة عن نسخة التطبيق القديم، فتُثبَّت بجانبه بلا تعارض.

## لماذا خفيف

بلا إعلانات، بلا حساب، وبلا تتبع. لا يطلب الموقع ولا الكاميرا ولا جهات الاتصال، بل الشبكة وإشعارات المباريات وخدمة تعمل في الخلفية لتحديث النتائج.

## للبناء

يحتاج إصدار فلاتر حديث وإصدار جافا ٢١:

```bash
flutter pub get
flutter test
flutter build apk --release --target-platform android-arm64
```

ويحتاج حزمة تطوير أندرويد إصدار ٣٦. تفاصيل الأدوات والفخاخ التي واجهناها في [docs/BUILD-NOTES.md](docs/BUILD-NOTES.md).

للتوقيع، ضع ملف `android/key.properties` بمفاتيحك خارج المستودع:

```properties
storeFile=/path/to/release.jks
storePassword=...
keyAlias=...
keyPassword=...
```

وإن لم يوجد، يُبنى التطبيق بمفتاح تجريبي بدل أن يفشل — مناسب للتجربة لا للنشر.

## نسخة الويب

للتطبيق نسخة تعمل في المتصفح، وتحتاج وسيطاً لأن خدمة البيانات لا تسمح بالنداء من المتصفح مباشرة. وسيط صغير موجود في مجلد `live-score-proxy-2`، والنسخة الحالية تستخدم الوسيط المنشور للمشروع الأصلي:

```
https://live-score-proxy-2.radyhaggag50.workers.dev
```

ولو نشرت وسيطك الخاص، غيّر العنوان عند البناء:

```bash
flutter run -d chrome --dart-define=WEB_API_PROXY_BASE_URL=https://your-proxy
```

## المصدر والترخيص

هذا التطبيق نسخة معدّلة من مشروع مفتوح المصدر بترخيص حُرّ، وحقوق المؤلف الأصلي محفوظة في ملف الترخيص.

<div dir="ltr">

Fork of [Live Score](https://github.com/radyhaggag/live_score) by **Rady Haggag** (MIT). Renamed and repackaged as Mi5G Score in 2.2.0, with the match-day interface rebuilt since.

</div>

بيانات المباريات تأتي من خدمة إحصاءات عامة. الأسماء والشعارات ملك لأصحابها.

## الدعم

إن أفادك التطبيق وتريد دعم استمراره مجاناً وبلا إعلانات:

- باي بال: [paypal.me/Midroid5G](https://paypal.me/Midroid5G)
- إكس: [@midroid5G](https://x.com/midroid5G)

</div>
