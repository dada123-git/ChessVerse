/// Shop: Produkte, Käufe und Freischaltungen.
///
/// Fairness (verbindlich): kein Pay-to-win, keine Zufallsboxen, keine
/// Energie-Grenzen. Käufe schalten nur Optik, Unterstützung und künftige
/// Premium-Extras frei. Was heute gratis ist, bleibt gratis.
///
/// Bezahlt wird über ein [PurchaseBackend]. Bis zum Store-Start läuft der
/// [TestPurchaseBackend]: Es wird nichts abgebucht. Echte Käufe werden
/// später auf dem Server geprüft (supabase/017_shop.sql), nie nur im Gerät.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/l10n/strings.dart';
import '../storage/key_value_store.dart';

/// Art des Produkts.
enum ProductKind { subscription, pack, support }

/// Ein Produkt im Shop. Preise in Cent (EUR, inkl. MwSt.).
class ShopProduct {
  const ShopProduct({
    required this.id,
    required this.kind,
    required this.priceCents,
    required this.titleDe,
    required this.titleEn,
    required this.textDe,
    required this.textEn,
    this.months = 0,
    this.grants = const {},
  });

  final String id;
  final ProductKind kind;
  final int priceCents;
  final String titleDe, titleEn, textDe, textEn;

  /// Laufzeit bei Abos (Monate), sonst 0 = dauerhaft.
  final int months;

  /// Freischaltungen (z. B. 'pack_gala', 'supporter').
  final Set<String> grants;

  String get title => tx(titleDe, titleEn);
  String get text => tx(textDe, textEn);
  String get price => formatEuro(priceCents);
}

/// 3,99 € / € 3.99
String formatEuro(int cents) {
  final s = '${cents ~/ 100}${tx(',', '.')}${(cents % 100).toString().padLeft(2, '0')}';
  return tx('$s €', '€ $s');
}

/// Was Premium freischaltet (zusätzlich zu den eigenen grants).
const kPremiumGrants = {
  'premium',
  'pack_gala',
  'pack_jewel',
  'pack_court',
  'pack_nature',
  'pack_play',
  'pack_art',
  'pack_fantasy',
  'pack_legends',
  'pack_adventure',
  'supporter',
};

const kShopProducts = <ShopProduct>[
  ShopProduct(
    id: 'premium_month',
    kind: ProductKind.subscription,
    priceCents: 399,
    months: 1,
    grants: kPremiumGrants,
    titleDe: 'Premium · Monat',
    titleEn: 'Premium · month',
    textDe: 'Alle Premium-Extras, alle Designpakete und das Unterstützer-Abzeichen. Monatlich kündbar.',
    textEn: 'All premium extras, all design packs and the supporter badge. Cancel monthly.',
  ),
  ShopProduct(
    id: 'premium_year',
    kind: ProductKind.subscription,
    priceCents: 2999,
    months: 12,
    grants: kPremiumGrants,
    titleDe: 'Premium · Jahr',
    titleEn: 'Premium · year',
    textDe: 'Wie Premium Monat, aber 37 % günstiger (2,50 € im Monat).',
    textEn: 'Like premium month, but 37 % cheaper (€ 2.50 a month).',
  ),
  ShopProduct(
    id: 'pack_court',
    kind: ProductKind.pack,
    priceCents: 199,
    grants: {'pack_court'},
    titleDe: 'Designpaket Königshof',
    titleEn: 'Royal court design pack',
    textDe: '4 Figurensätze (Regent, Art déco, Siegel, Ritterhof) und 3 Bretter (Nussbaum, Carrara, Pergament). Dauerhaft deins.',
    textEn: '4 piece sets (Regent, Art deco, Seal, Knights’ court) and 3 boards (Walnut, Carrara, Parchment). Yours forever.',
  ),
  ShopProduct(
    id: 'pack_nature',
    kind: ProductKind.pack,
    priceCents: 199,
    grants: {'pack_nature'},
    titleDe: 'Designpaket Natur & Edelstein',
    titleEn: 'Nature & gems design pack',
    textDe: '2 Figurensätze (Kristall, Edelholz) und 5 Bretter (Jade, Roségold, Sternennacht, Nordlicht, Gletscher). Dauerhaft deins.',
    textEn: '2 piece sets (Crystal, Fine wood) and 5 boards (Jade, Rose gold, Starry night, Northern lights, Glacier). Yours forever.',
  ),
  ShopProduct(
    id: 'pack_play',
    kind: ProductKind.pack,
    priceCents: 199,
    grants: {'pack_play'},
    titleDe: 'Designpaket Spaß & Neon',
    titleEn: 'Fun & neon design pack',
    textDe: '4 Figurensätze (Atelier, Neon, Pixel, Katzenhof) und 2 Bretter (Neonstadt, Lava). Dauerhaft deins.',
    textEn: '4 piece sets (Atelier, Neon, Pixel, Cat court) and 2 boards (Neon city, Lava). Yours forever.',
  ),
  ShopProduct(
    id: 'pack_art',
    kind: ProductKind.pack,
    priceCents: 199,
    grants: {'pack_art'},
    titleDe: 'Designpaket Kunstkammer',
    titleEn: 'Art cabinet design pack',
    textDe: '3 Figurensätze (Porzellan, Skizze, Buntglas) und 3 Bretter (Fliesen, Schiefertafel, Roter Samt). Dauerhaft deins.',
    textEn: '3 piece sets (Porcelain, Sketch, Stained glass) and 3 boards (Tiles, Slate, Red velvet). Yours forever.',
  ),
  ShopProduct(
    id: 'pack_fantasy',
    kind: ProductKind.pack,
    priceCents: 199,
    grants: {'pack_fantasy'},
    titleDe: 'Designpaket Weltraum & Naschwerk',
    titleEn: 'Space & sweets design pack',
    textDe: '3 Figurensätze (Weltraum, Zuckerbäcker, Roboter) und 3 Bretter (Galaxie, Zuckerguss, Platine). Dauerhaft deins.',
    textEn: '3 piece sets (Space, Confectioner, Robots) and 3 boards (Galaxy, Icing, Circuit board). Yours forever.',
  ),
  ShopProduct(
    id: 'pack_legends',
    kind: ProductKind.pack,
    priceCents: 199,
    grants: {'pack_legends'},
    titleDe: 'Designpaket Sagen & Legenden',
    titleEn: 'Myths & legends design pack',
    textDe: '3 Figurensätze (Wunderland, Olymp, Wikinger) und 3 Bretter (Spielkarten, Tempel, Fjord). Dauerhaft deins.',
    textEn: '3 piece sets (Wonderland, Olympus, Vikings) and 3 boards (Playing cards, Temple, Fjord). Yours forever.',
  ),
  ShopProduct(
    id: 'pack_adventure',
    kind: ProductKind.pack,
    priceCents: 199,
    grants: {'pack_adventure'},
    titleDe: 'Designpaket Abenteuer',
    titleEn: 'Adventure design pack',
    textDe: '3 Figurensätze (Raumflotte, Gruselschloss, Piratenbucht) und 3 Bretter (Sternenflug, Spuknacht, Karibik). Dauerhaft deins.',
    textEn: '3 piece sets (Star fleet, Haunted castle, Pirate cove) and 3 boards (Star flight, Spooky night, Caribbean). Yours forever.',
  ),
  ShopProduct(
    id: 'pack_gala',
    kind: ProductKind.pack,
    priceCents: 199,
    grants: {'pack_gala'},
    titleDe: 'Designpaket Gala',
    titleEn: 'Gala design pack',
    textDe: 'Bretter „Gala-Nacht“ und „Champagner“. Dauerhaft deins.',
    textEn: 'Boards “Gala night” and “Champagne”. Yours forever.',
  ),
  ShopProduct(
    id: 'pack_jewel',
    kind: ProductKind.pack,
    priceCents: 199,
    grants: {'pack_jewel'},
    titleDe: 'Designpaket Juwelen',
    titleEn: 'Jewel design pack',
    textDe: 'Bretter „Amethyst“ und „Obsidian“. Dauerhaft deins.',
    textEn: 'Boards “Amethyst” and “Obsidian”. Yours forever.',
  ),
  ShopProduct(
    id: 'pack_all',
    kind: ProductKind.pack,
    priceCents: 299,
    grants: {'pack_gala', 'pack_jewel'},
    titleDe: 'Doppelpaket Gala + Juwelen',
    titleEn: 'Gala + Jewel double pack',
    textDe: 'Gala und Juwelen zusammen – 1 € gespart.',
    textEn: 'Gala and Jewel together – save € 1.',
  ),
  ShopProduct(
    id: 'support_small',
    kind: ProductKind.support,
    priceCents: 99,
    grants: {'supporter'},
    titleDe: 'Ein Kaffee für ChessRegent',
    titleEn: 'A coffee for ChessRegent',
    textDe: 'Freiwillige Unterstützung. Du erhältst das Unterstützer-Abzeichen.',
    textEn: 'Voluntary support. You get the supporter badge.',
  ),
  ShopProduct(
    id: 'support_big',
    kind: ProductKind.support,
    priceCents: 499,
    grants: {'supporter'},
    titleDe: 'Großer Dank',
    titleEn: 'Big thanks',
    textDe: 'Freiwillige Unterstützung für die Weiterentwicklung.',
    textEn: 'Voluntary support for further development.',
  ),
];

/// 7 Tage Premium gratis (einmalig). Kein Abo: endet von selbst, es wird
/// nichts abgebucht und nichts verlängert.
const kTrialDays = 7;
const kTrialProduct = ShopProduct(
  id: 'premium_trial',
  kind: ProductKind.subscription,
  priceCents: 0,
  grants: kPremiumGrants,
  titleDe: '7 Tage Premium gratis testen',
  titleEn: 'Try premium free for 7 days',
  textDe: 'Einmalig alle Premium-Extras ausprobieren. Endet von selbst, kein Abo, keine Kosten.',
  textEn: 'Try all premium extras once. Ends by itself, no subscription, no cost.',
);

ShopProduct? productById(String id) {
  if (id == kTrialProduct.id) return kTrialProduct;
  for (final p in kShopProducts) {
    if (p.id == id) return p;
  }
  return null;
}

/// Ein abgeschlossener Kauf.
class OwnedPurchase {
  const OwnedPurchase({
    required this.productId,
    required this.orderId,
    required this.date,
    this.expires,
    this.test = false,
  });

  final String productId;
  final String orderId;
  final DateTime date;
  final DateTime? expires;

  /// Testkauf (nichts abgebucht).
  final bool test;

  bool activeAt(DateTime now) => expires == null || now.isBefore(expires!);

  Map<String, Object?> toJson() => {
        'p': productId,
        'o': orderId,
        'd': date.toIso8601String(),
        if (expires != null) 'e': expires!.toIso8601String(),
        if (test) 't': true,
      };

  static OwnedPurchase? fromJson(Object? j) {
    if (j is! Map) return null;
    final p = j['p'], o = j['o'], d = DateTime.tryParse('${j['d']}');
    if (p is! String || o is! String || d == null) return null;
    return OwnedPurchase(
      productId: p,
      orderId: o,
      date: d,
      expires: j['e'] == null ? null : DateTime.tryParse('${j['e']}'),
      test: j['t'] == true,
    );
  }
}

enum PurchaseStatus { done, cancelled, failed }

class PurchaseResult {
  const PurchaseResult(this.status, [this.purchase, this.message]);
  final PurchaseStatus status;
  final OwnedPurchase? purchase;
  final String? message;
}

/// Zahlungsweg. Später: Google Play / App Store / Web-Zahlung.
abstract class PurchaseBackend {
  /// true = Testmodus, es wird nichts abgebucht.
  bool get isTest;
  Future<PurchaseResult> buy(ShopProduct product, DateTime now);

  /// Käufe vom Store/Server neu laden (z. B. neues Gerät).
  Future<List<OwnedPurchase>> restore();
}

/// Testmodus: Kauf klappt sofort, nichts wird abgebucht.
class TestPurchaseBackend implements PurchaseBackend {
  @override
  bool get isTest => true;

  @override
  Future<PurchaseResult> buy(ShopProduct product, DateTime now) async {
    DateTime? expires;
    if (product.months > 0) {
      expires = DateTime(now.year, now.month + product.months, now.day, now.hour, now.minute);
    }
    return PurchaseResult(
      PurchaseStatus.done,
      OwnedPurchase(
        productId: product.id,
        orderId: 'test-${product.id}-${now.microsecondsSinceEpoch}',
        date: now,
        expires: expires,
        test: true,
      ),
    );
  }

  @override
  Future<List<OwnedPurchase>> restore() async => const [];
}

class ShopService extends ChangeNotifier {
  ShopService(this._store, {PurchaseBackend? backend, DateTime Function()? clock})
      : backend = backend ?? TestPurchaseBackend(),
        _clock = clock ?? DateTime.now;

  static ShopService instance = ShopService(MemoryStore());
  static const key = 'chessverse.shop.v1';

  final KeyValueStore _store;
  final PurchaseBackend backend;
  final DateTime Function() _clock;
  final List<OwnedPurchase> _purchases = [];
  bool _busy = false;

  List<OwnedPurchase> get purchases => List.unmodifiable(_purchases);
  bool get busy => _busy;
  bool get testMode => backend.isTest;

  Future<void> load() async {
    try {
      final raw = await _store.read(key);
      if (raw == null) return;
      final j = jsonDecode(raw);
      if (j is Map && j['purchases'] is List) {
        _purchases
          ..clear()
          ..addAll((j['purchases'] as List).map(OwnedPurchase.fromJson).whereType<OwnedPurchase>());
      }
    } catch (_) {
      // Kaputte Daten: Shop startet leer, App läuft weiter.
    }
    notifyListeners();
  }

  Future<void> _save() => _store.write(
        key,
        jsonEncode({'purchases': [for (final p in _purchases) p.toJson()]}),
      );

  /// Aktive Freischaltungen.
  Set<String> get grants {
    final now = _clock();
    final out = <String>{..._serverGrants};
    for (final p in _purchases) {
      final prod = productById(p.productId);
      if (prod != null && p.activeAt(now)) out.addAll(prod.grants);
    }
    return out;
  }

  /// Freischaltungen vom Server (geschenktes Premium, Besitzer-Konto).
  Set<String> _serverGrants = const {};

  void setServerGrants(Set<String> g) {
    if (setEquals(g, _serverGrants)) return;
    _serverGrants = Set.unmodifiable(g);
    notifyListeners();
  }

  /// Besitzer-Konto (alles frei, darf Premium verschenken).
  bool get owner => grants.contains('owner');

  bool get premium => grants.contains('premium');
  bool get supporter => grants.contains('supporter');

  /// null = gratis.
  bool owns(String? grant) => grant == null || grants.contains(grant);

  /// Aktives Abo mit spätestem Ablauf.
  OwnedPurchase? get activeSubscription {
    final now = _clock();
    OwnedPurchase? best;
    for (final p in _purchases) {
      if (p.expires == null || !p.activeAt(now)) continue;
      if (best == null || p.expires!.isAfter(best.expires!)) best = p;
    }
    return best;
  }

  /// Gratis-Test schon benutzt? (Später prüft das der Store je Konto.)
  bool get trialUsed => _purchases.any((p) => p.productId == kTrialProduct.id);

  /// Gratis-Test anbieten: noch nie benutzt und gerade kein Premium.
  bool get trialAvailable => !premium && !trialUsed;

  /// Läuft Premium gerade nur über den Gratis-Test?
  bool get onTrial => activeSubscription?.productId == kTrialProduct.id;

  /// Startet die 7 Tage. false = nicht (mehr) möglich.
  Future<bool> startTrial() async {
    if (!trialAvailable) return false;
    final now = _clock();
    _purchases.add(OwnedPurchase(
      productId: kTrialProduct.id,
      orderId: 'trial-${now.microsecondsSinceEpoch}',
      date: now,
      expires: now.add(const Duration(days: kTrialDays)),
      test: testMode,
    ));
    notifyListeners();
    await _save();
    return true;
  }

  /// Schon gekauft und noch aktiv? (Spenden gehen immer wieder.)
  bool isOwned(ShopProduct p) {
    if (p.kind == ProductKind.support) return false;
    // Während des Gratis-Tests darf man Premium schon kaufen.
    if (p.kind == ProductKind.subscription) return premium && !onTrial;
    return p.grants.every(grants.contains);
  }

  Future<PurchaseResult> buy(ShopProduct product) async {
    if (_busy) return const PurchaseResult(PurchaseStatus.failed);
    if (isOwned(product)) {
      return PurchaseResult(PurchaseStatus.failed, null,
          tx('Hast du schon.', 'You already own this.'));
    }
    _busy = true;
    notifyListeners();
    try {
      final r = await backend.buy(product, _clock());
      if (r.status == PurchaseStatus.done && r.purchase != null) {
        _purchases.add(r.purchase!);
        await _save();
      }
      return r;
    } catch (e) {
      return PurchaseResult(PurchaseStatus.failed, null, '$e');
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Käufe vom Store holen und zusammenführen (nach orderId).
  Future<int> restore() async {
    final list = await backend.restore();
    var added = 0;
    for (final p in list) {
      if (_purchases.any((x) => x.orderId == p.orderId)) continue;
      _purchases.add(p);
      added++;
    }
    if (added > 0) await _save();
    notifyListeners();
    return added;
  }

  /// Nur Testkäufe löschen (zum Ausprobieren).
  Future<void> clearTestPurchases() async {
    _purchases.removeWhere((p) => p.test);
    await _save();
    notifyListeners();
  }
}
