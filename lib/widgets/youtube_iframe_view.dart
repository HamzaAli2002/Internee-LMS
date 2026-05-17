import 'package:flutter/material.dart';
import 'youtube_iframe_view_stub.dart'
    if (dart.library.html) 'youtube_iframe_view_web.dart';

class YoutubeIframeView extends StatelessWidget {
  final String videoId;
  const YoutubeIframeView({super.key, required this.videoId});

  @override
  Widget build(BuildContext context) {
    return createYoutubeIframe(videoId);
  }
}
