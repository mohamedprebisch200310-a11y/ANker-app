class AnkerAssets {
  static const String basePath = 'assets/images/anker/';
  static const String loginBanner = '${basePath}login_banner.jpg';

  static const String logo = '${basePath}photo_10_2026-12-08_21-17-32.jpg';
  static const String aboutSetup = '${basePath}photo_9_2026-12-08_21-17-32.jpg';
  static const String charger140W = '${basePath}photo_8_2026-12-08_21-17-32.jpg';
  static const String powerBank165W = '${basePath}photo_5_2026-12-08_21-17-32.jpg';
  static const String earbudsP30i = '${basePath}photo_11_2026-12-08_21-17-32.jpg';
  static const String headphonesSpace = '${basePath}photo_7_2026-12-08_21-17-32.jpg';
  static const String speakerSoundcore = '${basePath}photo_1_2026-12-08_21-17-32.jpg';
  static const String solixStation = '${basePath}photo_3_2026-12-08_21-17-32.jpg';
  static const String magGoBank = '${basePath}photo_4_2026-12-08_21-17-32.jpg';
  static const String nanoCharger = '${basePath}photo_13_2026-12-08_21-17-32.jpg';
  static const String adapterPowerIQ = '${basePath}photo_6_2026-12-08_21-17-32.jpg';
  static const String carCharger = '${basePath}photo_2_2026-12-08_21-17-32.jpg';
  static const String braidedCables = '${basePath}photo_12_2026-12-08_21-17-32.jpg';
  static const String usbHub = '${basePath}usb-hub.png';

  static const Map<String, String> imageLabels = {
    charger140W: 'شاحن Anker 140W GaN',
    powerBank165W: 'باور بانك Anker 165W',
    earbudsP30i: 'سماعات Soundcore P30i',
    headphonesSpace: 'سماعات رأس Soundcore',
    speakerSoundcore: 'مكبر صوت Soundcore',
    solixStation: 'محطة طاقة Anker SOLIX',
    magGoBank: 'باور بانك MagGo اللاسلكي',
    nanoCharger: 'شاحن Anker Nano USB-C',
    adapterPowerIQ: 'محول جداري PowerIQ 3.0',
    carCharger: 'شاحن سيارة 3 منافذ',
    braidedCables: 'كيبلات Anker مضفرة',
    usbHub: 'موزع Anker 7-in-1 USB-C',
    aboutSetup: 'طقم Soundcore المتكامل',
    loginBanner: 'بانر تسجيل الدخول Anker',
    logo: 'شعار Soundcore / Anker',
  };

  /// صور فيها خلفية تصوير كاملة: تُعرض بملء البطاقة.
  /// باقي الصور خلفيتها بيضاء فتُعرض كاملة فوق اللون الرمادي.
  static const Set<String> photoImages = {
    powerBank165W,
    speakerSoundcore,
    magGoBank,
    adapterPowerIQ,
    aboutSetup,
    loginBanner,
  };

  /// صور خلفيتها بيضاء لكن الكيبل فيها مقصوص عند الحافة، فتملأ البطاقة أيضاً.
  static const Set<String> edgeImages = {braidedCables, carCharger, nanoCharger};

  static List<String> get allImages => imageLabels.keys.toList();
}
