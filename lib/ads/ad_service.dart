// Plattform-Weiche: Auf Android/iOS echte AdMob-Ads,
// auf Web/Desktop ein Demo-Stub (keine Ads, Belohnung wird
// im Prototyp trotzdem gewährt und als Demo markiert).
export 'ad_service_stub.dart' if (dart.library.io) 'ad_service_mobile.dart';
