import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'; // Still needed for VideoPlayer
import 'package:video_player/video_player.dart';
import 'package:web_video_player/web_video_player.dart';

class CupertinoNetworkVideoPlayer extends StatefulWidget {
  const CupertinoNetworkVideoPlayer({Key? key}) : super(key: key);

  @override
  State<CupertinoNetworkVideoPlayer> createState() =>
      _CupertinoNetworkVideoPlayerState();
}

class _CupertinoNetworkVideoPlayerState
    extends State<CupertinoNetworkVideoPlayer> {
  late VideoPlayerController _controller;
  bool _isBuffering = true;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(
        Uri.parse(
          'https://cdn.shopify.com/videos/c/o/v/59a2f0a8afb54dff98744e59839895ef.mp4',
        ),
      )
      ..initialize().then((_) {
        setState(() {
          _isBuffering = false;
        });
        _controller.play();
        _controller.setLooping(true);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      _controller.value.isPlaying ? _controller.pause() : _controller.play();
    });
  }

  @override
  Widget build(BuildContext context) {
    // return _isBuffering
    //     ? const CupertinoActivityIndicator()
    //     : AspectRatio(
    //       aspectRatio: _controller.value.aspectRatio,
    //       child: VideoPlayer(_controller),
    //     );
    return Center(
      child:
          _isBuffering
              ? const CupertinoActivityIndicator()
              // : AspectRatio(
              //   aspectRatio: _controller.value.aspectRatio,
              //   child: VideoPlayer(_controller),
              // ),
              // );
              : Stack(
                alignment: Alignment.center,
                children: [
                  AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: VideoPlayer(_controller),
                  ),
                  Positioned(
                    bottom: 20,
                    child: CupertinoButton(
                      padding: const EdgeInsets.all(10),
                      color: CupertinoColors.activeBlue,
                      borderRadius: BorderRadius.circular(30),
                      onPressed: _togglePlayPause,
                      child: Icon(
                        _controller.value.isPlaying
                            ? CupertinoIcons.pause_fill
                            : CupertinoIcons.play_fill,
                        color: CupertinoColors.white,
                        size: 30,
                      ),
                    ),
                  ),
                ],
              ),
    );
  }
}
