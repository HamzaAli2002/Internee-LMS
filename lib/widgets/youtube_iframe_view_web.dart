// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter

import 'dart:html' as html;
import 'package:flutter/material.dart';

final Set<String> _registeredViews = {};

Widget createYoutubeIframe(String videoId) {
  final viewId = 'youtube-iframe-$videoId';
  if (!_registeredViews.contains(viewId)) {
    // ignore: undefined_identifier
    platformViewRegistry.registerViewFactory(viewId, (int viewId) {
      final iframe = html.IFrameElement()
        ..width = '100%'
        ..height = '100%'
        ..src = 'https://www.youtube.com/embed/$videoId?rel=0&playsinline=1'
        ..style.border = 'none'
        ..allow = 'autoplay; encrypted-media'
        ..allowFullscreen = true;
      return iframe;
    });
    _registeredViews.add(viewId);
  }
  return HtmlElementView(viewType: viewId);
}
