import 'package:flutter/material.dart';

import 'loadout.dart';

const displayFont = 'SairaExtraCondensed';
const bodyFont = 'Barlow';

TextStyle display(double size, {Color color = ink}) => TextStyle(
      fontFamily: displayFont,
      fontWeight: FontWeight.w800,
      fontSize: size,
      height: .92,
      color: color,
    );

TextStyle body(double size, {Color color = ink, bool strong = false}) =>
    TextStyle(
      fontFamily: bodyFont,
      fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
      fontSize: size,
      height: 1.5,
      color: color,
    );
