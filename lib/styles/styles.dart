import 'package:flutter/material.dart';

class TextStyles {
  static double _scaledFontSize(BuildContext context, double baseSize) {
    final textScaler = MediaQuery.of(context).textScaler;
    return textScaler.scale(baseSize);
  }

  static TextStyle buttonText(BuildContext context) => TextStyle(
    fontFamily: 'IBMPlexSansCondensed',
    fontWeight: FontWeight.w900,
    fontStyle: FontStyle.normal,
    fontSize: _scaledFontSize(context, 16),
    height: 1.0,
    letterSpacing: 0.0,
    color: const Color.fromARGB(255, 255, 255, 255),
  );
  static TextStyle name(BuildContext context) => TextStyle(
    fontFamily: 'IBMPlexSansCondensed',
    fontWeight: FontWeight.w900,
    fontStyle: FontStyle.normal,
    fontSize: _scaledFontSize(context, 16),
    height: 1.0,
    letterSpacing: 0.0,
    color: const Color.fromARGB(255, 0, 0, 0),
  );

  static TextStyle sms(BuildContext context) => TextStyle(
    fontFamily: 'IBMPlexSansCondensed',
    fontWeight: FontWeight.w900,
    fontStyle: FontStyle.normal,
    fontSize: _scaledFontSize(context, 16),
    height: 1.0,
    letterSpacing: 0.0,
    color: const Color.fromARGB(255, 255, 255, 255),
  );

  static TextStyle appBar(BuildContext context) => TextStyle(
    fontFamily: 'IBMPlexSansCondensed',
    fontWeight: FontWeight.w900,
    fontStyle: FontStyle.normal,
    fontSize: _scaledFontSize(context, 16),
    height: 1.0,
    letterSpacing: 0.0,
    color: const Color.fromARGB(255, 0, 0, 0),
  );
}
