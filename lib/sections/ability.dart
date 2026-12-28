import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Four small demos of things Yesra has built or shipped, played on the
/// contact card in the hero.
enum Ability {
  redesign(
    'C',
    'Redesign',
    Icons.palette_outlined,
    LogicalKeyboardKey.keyC,
    'I redesigned Connct’s entire UI. This one recolours the whole site.',
  ),
  scan(
    'Q',
    'Scan',
    Icons.document_scanner_outlined,
    LogicalKeyboardKey.keyQ,
    'The card scanner I built reads a business card and adds the person as a connection.',
  ),
  addContacts(
    'E',
    'Import',
    Icons.contacts_outlined,
    LogicalKeyboardKey.keyE,
    'Phone book import brings your device contacts straight into Connct.',
  ),
  publish(
    'X',
    'Publish',
    Icons.shop_outlined,
    LogicalKeyboardKey.keyX,
    'Valozone, my wallpaper app, is live on Google Play.',
  );

  const Ability(this.keyLabel, this.label, this.icon, this.key, this.caption);

  final String keyLabel;
  final String label;
  final IconData icon;
  final LogicalKeyboardKey key;
  final String caption;
}
