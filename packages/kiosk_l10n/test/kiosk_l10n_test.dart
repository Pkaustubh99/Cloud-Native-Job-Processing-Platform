import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';

void main() {
  test('Hindi PHQ-9 items are localized', () {
    final hi = lookupKioskLocalizations(const Locale('hi'));
    expect(hi.phq9Items.length, 9);
    expect(hi.phq9Items.first, contains('रुचि'));
    expect(hi.likertNotAtAll, 'बिल्कुल नहीं');
  });

  test('English GAD-7 items are localized', () {
    final en = lookupKioskLocalizations(const Locale('en'));
    expect(en.gad7Items.length, 7);
    expect(en.gad7Items.first, contains('nervous'));
  });
}
