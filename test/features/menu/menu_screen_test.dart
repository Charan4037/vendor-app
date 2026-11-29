import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart' show ConfigModel;
import 'package:sixam_mart_store/features/auth/domain/models/module_permission_model.dart';
import 'package:sixam_mart_store/features/menu/screens/menu_screen.dart';
import 'package:sixam_mart_store/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_store/features/language/controllers/language_controller.dart';
import 'package:sixam_mart_store/features/language/domain/models/language_model.dart';
import 'package:sixam_mart_store/features/language/domain/services/language_service_interface.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_icons.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_card_widget.dart';
import 'package:sixam_mart_store/features/notification/controllers/notification_controller.dart';
import 'package:sixam_mart_store/features/notification/domain/services/notification_service_interface.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart';
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/theme/dark_theme.dart';
import 'package:sixam_mart_store/theme/light_theme.dart';

class _FakeProfileService implements ProfileServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
class _FakeSplashService implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
class _FakeLanguageService implements LanguageServiceInterface {
  @override
  Locale getLocaleFromSharedPref() => const Locale('en', 'US');
  @override
  int setSelectedLanguageIndex(List<LanguageModel> languages, Locale locale) => 0;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
class _FakeNotificationService implements NotificationServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ModulePermissionModel _perm({bool all = true, bool storeSetup = true}) => ModulePermissionModel(
  item: all, addon: all, category: all, campaign: all, coupon: all, banner: all, advertisement: all, advertisementList: all,
  deliveryman: all, deliverymanList: all, walletMethod: all, expenseReport: all, disbursementReport: all, vatReport: all,
  storeSetup: all && storeSetup, businessPlan: all, reviews: all, chat: all, reels: all,
);

Store _store({String name = 'Royal chicken', String? phone = '+91 96385 69809', String? email = 'aman@gmail.com',
  String? address = 'RR7V+HR6, Bailhongal, Karnataka 591102, India', bool itemSection = true, bool? active = true,
  String businessModel = 'commission'}) => Store(
  name: name, phone: phone, email: email, address: address, itemSection: itemSection, selfDeliverySystem: 1, active: active,
  storeBusinessModel: businessModel, module: Module(moduleType: 'food', moduleName: 'Food'),
);

class _FakeProfileController extends ProfileController {
  _FakeProfileController(this._store, this._permission) : super(profileServiceInterface: _FakeProfileService());
  final Store? _store;
  final ModulePermissionModel? _permission;
  @override
  ProfileModel? get profileModel => _store == null ? null : ProfileModel(stores: _store);
  @override
  ModulePermissionModel? get modulePermission => _permission;
}

class _FakeSplashController extends SplashController {
  _FakeSplashController() : super(splashServiceInterface: _FakeSplashService());
  @override
  ConfigModel? get configModel => ConfigModel(disbursementType: 'automated');
}

Future<void> _pump(WidgetTester tester, {Store? store, ModulePermissionModel? permission, bool dark = false, Size size = const Size(393, 2800), double textScale = 1, bool withLanguage = false}) async {
  Get.reset();
  if(withLanguage) {
    Get.put<LocalizationController>(LocalizationController(languageServiceInterface: _FakeLanguageService()));
  }
  Get.put<SplashController>(_FakeSplashController());
  Get.put<NotificationController>(NotificationController(notificationServiceInterface: _FakeNotificationService()));
  Get.put<ProfileController>(_FakeProfileController(store, permission));
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(GetMaterialApp(
    theme: dark ? dark_() : light,
    builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(textScale)), child: child!),
    home: const MenuScreen(),
  ));
  await tester.pump();
}

ThemeData dark_() => dark;

/// The open / closed switch: the only Semantics node in the page that carries a "toggled" state.
Finder _switch() => find.byWidgetPredicate((w) => w is Semantics && w.properties.toggled != null);

void main() {
  group('Profile page fits every size and theme', () {
    for (final Size size in const [Size(320, 2800), Size(393, 2800), Size(768, 2800), Size(1280, 2800)]) {
      for (final bool dark in [false, true]) {
        testWidgets('${size.width.toInt()} dark=$dark (text x1.5, long store details)', (tester) async {
          await _pump(tester, store: _store(name: 'The Royal Chicken Kitchen & Biryani House Premium Outlet Karnataka'), permission: _perm(), dark: dark, size: size, textScale: 1.5);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('what the page shows', () {
    testWidgets('profile card: name, type, address, phone and email', (tester) async {
      await _pump(tester, store: _store(), permission: _perm());
      expect(find.text('Royal chicken'), findsOneWidget);
      expect(find.text('Food'), findsOneWidget);
      expect(find.textContaining('Bailhongal'), findsOneWidget);
      expect(find.text('+91 96385 69809'), findsOneWidget);
      expect(find.text('aman@gmail.com'), findsOneWidget);
      expect(find.text('RC'), findsOneWidget); // no photo: initials
    });

    testWidgets('missing contact details are simply left out', (tester) async {
      await _pump(tester, store: _store(phone: null, email: '', address: null), permission: _perm());
      expect(find.text('Royal chicken'), findsOneWidget);
      expect(find.text('+91 96385 69809'), findsNothing);
      expect(find.text('aman@gmail.com'), findsNothing);
    });

    testWidgets('a vendor with every permission sees the plan card, all four lists and Log out', (tester) async {
      await _pump(tester, store: _store(), permission: _perm());
      for (final String key in ['MENU_CATALOG', 'MENU_MARKETING', 'MENU_OPERATIONS', 'MENU_ACCOUNT']) {
        expect(find.text(key), findsOneWidget, reason: key);
      }
      for (final String key in ['all_items', 'pending_item', 'categories', 'addons', 'banner', 'advertisements', 'campaign',
        'bogo_offer', 'happy_hour', 'coupon', 'store_config', 'delivery_man', 'reviews', 'conversation',
        'reports', 'disbursement', 'edit_profile', 'language', 'settings', 'privacy_policy', 'terms_condition', 'logout']) {
        expect(find.text(key), findsOneWidget, reason: key);
      }
      // the business plan is its own card now, not a list row
      expect(find.text('my_business_plan'), findsOneWidget);
      expect(find.text('commission_based'), findsOneWidget);
    });

    testWidgets('the lists come in this order: Catalog, Operations, Marketing, Account', (tester) async {
      await _pump(tester, store: _store(), permission: _perm());
      double top(String title) => tester.getTopLeft(find.text(title)).dy;
      expect(top('MENU_CATALOG'), lessThan(top('MENU_OPERATIONS')));
      expect(top('MENU_OPERATIONS'), lessThan(top('MENU_MARKETING')));
      expect(top('MENU_MARKETING'), lessThan(top('MENU_ACCOUNT')));
    });

    testWidgets('permissions hide entries and empty lists', (tester) async {
      await _pump(tester, store: _store(), permission: _perm(all: false));
      expect(find.text('all_items'), findsNothing);
      expect(find.text('MENU_CATALOG'), findsNothing);
      expect(find.text('delivery_man'), findsNothing);
      expect(find.text('my_business_plan'), findsNothing);
      expect(find.text('MENU_MARKETING'), findsOneWidget); // bogo / happy hour need no permission
      expect(find.text('language'), findsOneWidget);
      expect(find.text('logout'), findsOneWidget);
    });

    testWidgets('an item section blocked by admin shows a lock', (tester) async {
      await _pump(tester, store: _store(itemSection: false), permission: _perm());
      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
    });

    testWidgets('profile still loading: a spinner, no crash', (tester) async {
      await _pump(tester, store: null, permission: null);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('open / closed switch', () {
    testWidgets('an open store reads "Open for orders" with the switch on', (tester) async {
      await _pump(tester, store: _store(active: true), permission: _perm());
      expect(find.text('store_open_for_orders'), findsOneWidget);
      expect(find.text('store_closed'), findsNothing);
      expect(_switch(), findsOneWidget);
      expect(tester.widget<Semantics>(_switch()).properties.toggled, isTrue);
    });

    testWidgets('a closed store reads "Closed"', (tester) async {
      await _pump(tester, store: _store(active: false), permission: _perm());
      expect(find.text('store_closed'), findsOneWidget);
      expect(find.text('store_closed_hint'), findsOneWidget);
    });

    testWidgets('tapping the switch asks before changing anything', (tester) async {
      await _pump(tester, store: _store(active: true), permission: _perm());
      await tester.tap(_switch());
      // not drawn: the existing confirmation dialog looks up several unrelated controllers
      expect(Get.isDialogOpen ?? false, isTrue);
    });

    testWidgets('without store-setup permission there is no switch', (tester) async {
      await _pump(tester, store: _store(active: true), permission: _perm(storeSetup: false));
      expect(find.text('store_open_for_orders'), findsOneWidget);
      expect(_switch(), findsNothing);
    });
  });

  group('profile card is never cut off', () {
    for (final Size size in const [Size(320, 2800), Size(393, 2800), Size(1280, 2800)]) {
      testWidgets('photo, camera badge and the edit button are fully inside the card at ${size.width.toInt()}', (tester) async {
        await _pump(tester, store: _store(), permission: _perm(), size: size);

        final Rect card = tester.getRect(find.byType(ProfileCardWidget));
        final Rect banner = tester.getRect(find.descendant(of: find.byType(ProfileCardWidget), matching: find.byType(Stack)).first); // banner + photo area
        final Rect avatar = tester.getRect(find.byWidgetPredicate((w) => w is SizedBox && w.height == 88 && w.width == 88));
        final Rect camera = tester.getRect(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'edit'));
        final Rect pill = tester.getRect(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'edit_store'));

        // the photo and its camera badge sit inside the banner area, nothing is cut at its bottom
        expect(avatar.bottom, lessThanOrEqualTo(banner.bottom), reason: 'photo sticks out below the banner area');
        expect(camera.bottom, lessThanOrEqualTo(avatar.bottom + 0.5), reason: 'camera badge sticks out below the photo');
        expect(camera.right, lessThanOrEqualTo(avatar.right + 0.5), reason: 'camera badge sticks out to the right of the photo');
        // the green banner spans the whole card (inside its 1px border), not just the photo's width
        expect(banner.width, closeTo(card.width - 2, 0.5));
        // the photo is centred on the card
        expect(avatar.center.dx, closeTo(card.center.dx, 1));
        // the edit button is centred, fully inside the card and shows its whole label
        expect(pill.center.dx, closeTo(card.center.dx, 1));
        expect(pill.left, greaterThanOrEqualTo(card.left));
        expect(pill.right, lessThanOrEqualTo(card.right));
        expect(find.text('edit_store'), findsOneWidget);
      });
    }
  });

  group('plan card text', () {
    test('commission store', () {
      Get.reset();
      expect(MenuScreen.planSubtitle(_store(), null), 'commission_based');
    });

    test('subscription store: plan name and renewal date', () {
      Get.reset();
      final Subscription subscription = Subscription(expiryDate: '2026-12-12 00:00:00', package: Package(packageName: 'Premium'));
      expect(MenuScreen.planSubtitle(_store(businessModel: 'subscription'), subscription), 'Premium · plan_renews_on');
    });

    test('canceled subscription says it ends, not renews', () {
      Get.reset();
      final Subscription subscription = Subscription(expiryDate: '2026-12-12 00:00:00', isCanceled: true, package: Package(packageName: 'Premium'));
      expect(MenuScreen.planSubtitle(_store(businessModel: 'subscription'), subscription), 'Premium · plan_ends_on');
    });
  });

  test('no `Ink` background inside the scrolling Home / Menu cards (it lags behind the text while scrolling)', () {
    final RegExp ink = RegExp(r'Ink\(');
    final List<String> files = [
      ...Directory('lib/features/menu/widgets').listSync().whereType<File>().map((f) => f.path),
      'lib/features/menu/screens/menu_screen.dart',
      ...Directory('lib/features/home/widgets').listSync().whereType<File>().map((f) => f.path),
      'lib/features/home/screens/home_screen.dart',
    ];
    for (final String path in files) {
      expect(ink.hasMatch(File(path).readAsStringSync()), isFalse, reason: '$path uses Ink(...)');
    }
  });

  group('editing', () {
    testWidgets('the card has a restaurant / store edit button; the personal profile edit is its own Account row', (tester) async {
      await _pump(tester, store: _store(), permission: _perm());
      expect(find.text('edit_store'), findsOneWidget);
      expect(find.text('edit_profile'), findsOneWidget);
    });

    testWidgets('without store-setup permission: no store edit button, but the vendor can still edit their own profile', (tester) async {
      await _pump(tester, store: _store(), permission: _perm(storeSetup: false));
      expect(find.text('edit_store'), findsNothing);
      expect(find.text('edit_profile'), findsOneWidget);
    });
  });

  group('card alignment', () {
    testWidgets('phone and email share one icon column and one text column, under the status box', (tester) async {
      await _pump(tester, store: _store(), permission: _perm());

      Rect icon(String shapes) => tester.getRect(find.byWidgetPredicate((w) => w is StrokeIconWidget && w.shapes == shapes));
      final Rect phone = icon(ProfileIcons.phone);
      final Rect mail = icon(ProfileIcons.mail);
      expect(phone.left, closeTo(mail.left, 0.5));

      final double phoneText = tester.getTopLeft(find.text('+91 96385 69809')).dx;
      final double emailText = tester.getTopLeft(find.text('aman@gmail.com')).dx;
      expect(phoneText, closeTo(emailText, 0.5));

      // the status box and the detail icons start at the same inner left edge (icons are centred in a 22px box)
      final double statusBox = tester.getTopLeft(find.ancestor(of: find.text('store_open_for_orders'), matching: find.byType(AnimatedContainer)).first).dx;
      expect(phone.left, closeTo(statusBox + 2, 0.5));
    });

    testWidgets('the name and store type are centred on the card as one group', (tester) async {
      // a short name: the test font makes every letter as wide as it is tall, so a long one would (rightly) wrap
      await _pump(tester, store: _store(name: 'Rio'), permission: _perm());
      final Rect card = tester.getRect(find.byType(ProfileCardWidget));
      final Rect name = tester.getRect(find.text('Rio'));
      final Rect type = tester.getRect(find.text('Food'));
      final double groupLeft = name.left;
      final double groupRight = type.right + 9; // chip padding 8 + border 1
      expect(groupLeft - card.left, closeTo(card.right - groupRight, 2));
    });

    testWidgets('the address is shown once, directly below the name, centred, and above the edit button', (tester) async {
      await _pump(tester, store: _store(name: 'Rio', address: 'Main Road'), permission: _perm());
      expect(find.text('Main Road'), findsOneWidget); // not repeated in the contact list

      final Rect card = tester.getRect(find.byType(ProfileCardWidget));
      final Rect name = tester.getRect(find.text('Rio'));
      final Rect address = tester.getRect(find.text('Main Road'));
      final Rect editButton = tester.getRect(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'edit_store'));
      expect(address.top, greaterThanOrEqualTo(name.bottom));       // below the name ...
      expect(address.top - name.bottom, lessThan(20));              // ... right below it
      expect(address.bottom, lessThanOrEqualTo(editButton.top));    // and above the button
      expect(address.center.dx, closeTo(card.center.dx, 1));        // centred on the card
    });

    testWidgets('no address: nothing is drawn for it', (tester) async {
      await _pump(tester, store: _store(address: null), permission: _perm());
      expect(find.textContaining('Bailhongal'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('alignment', () {
    testWidgets('every arrow ends at the same right edge, and the language value sits just left of its arrow', (tester) async {
      await _pump(tester, store: _store(), permission: _perm(), withLanguage: true);

      final List<Rect> arrows = tester.widgetList<StrokeIconWidget>(find.byWidgetPredicate((w) => w is StrokeIconWidget && w.shapes == ProfileIcons.chevron))
          .map((w) => tester.getRect(find.byWidget(w))).toList();
      expect(arrows.length, greaterThan(5));
      for (final Rect arrow in arrows) {
        expect(arrow.right, closeTo(arrows.first.right, 0.5), reason: 'an arrow is not at the common right edge');
      }

      final Rect value = tester.getRect(find.text('English'));
      final Rect languageRow = tester.getRect(find.ancestor(of: find.text('language'), matching: find.byType(InkWell)).first);
      final Rect languageArrow = arrows.firstWhere((a) => a.center.dy > languageRow.top && a.center.dy < languageRow.bottom);
      expect(value.right, lessThan(languageArrow.left));
      expect(languageArrow.left - value.right, lessThan(20), reason: 'the value should sit right next to its arrow, not half-way across the row');
    });
  });

  group('scrolling', () {
    testWidgets('cards and their text move together, by the same distance', (tester) async {
      await _pump(tester, store: _store(), permission: _perm(), size: const Size(393, 700));
      final Finder card = find.byType(ProfileCardWidget);
      final Finder name = find.text('Royal chicken');
      final Finder statusText = find.text('store_open_for_orders');
      final double cardTop = tester.getTopLeft(card).dy;
      final double nameTop = tester.getTopLeft(name).dy;
      final double statusTop = tester.getTopLeft(statusText).dy;

      await tester.drag(find.byType(ListView), const Offset(0, -120));
      await tester.pump();

      final double cardMoved = cardTop - tester.getTopLeft(card).dy;
      final double nameMoved = nameTop - tester.getTopLeft(name).dy;
      final double statusMoved = statusTop - tester.getTopLeft(statusText).dy;
      expect(cardMoved, greaterThan(50)); // it really scrolled
      expect(nameMoved, closeTo(cardMoved, 0.5));
      expect(statusMoved, closeTo(cardMoved, 0.5));
    });
  });

  group('status bar', () {
    testWidgets('the page starts below the status bar, so scrolled content never overlaps the clock / battery', (tester) async {
      await _pump(tester, store: _store(), permission: _perm(), size: const Size(393, 700));
      tester.view.viewPadding = const FakeViewPadding(top: 40);
      addTearDown(tester.view.resetViewPadding);
      await tester.pump();
      expect(tester.getTopLeft(find.byType(ListView)).dy, 40);

      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pump();
      expect(tester.getTopLeft(find.byType(ListView)).dy, 40);
      expect(tester.takeException(), isNull);
    });
  });
}
