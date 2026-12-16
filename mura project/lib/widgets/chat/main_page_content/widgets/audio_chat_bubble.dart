import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:audioplayers/audioplayers.dart';

class AudioPlayerChatBubble extends StatefulWidget {
  const AudioPlayerChatBubble(
      {super.key, required this.audioURL, 
      required this.isBlueBubble, 
      this.audioLength = 1});

  final String audioURL;
  final int audioLength;
  final bool isBlueBubble;

  @override
  State<AudioPlayerChatBubble> createState() => _AudioPlayerChatBubbleState();
}

class _AudioPlayerChatBubbleState extends State<AudioPlayerChatBubble> {
  late AudioPlayer _audioPlayer;

  bool get _isPlaying => _audioPlayer.state == PlayerState.playing;

  @override
  void initState() {
    _audioPlayer = AudioPlayer();
    _audioPlayer.setSource(UrlSource(widget.audioURL));
    _audioPlayer.setReleaseMode(ReleaseMode.stop);
    super.initState();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  String formatDuration(Duration duration) {
    int? hours = duration.inHours;
    int minutes = (duration.inMinutes % 60);
    int seconds = (duration.inSeconds % 60);

    String formattedDuration = '${_twoDigits(minutes)}:${_twoDigits(seconds)}';
    if (hours != 0) formattedDuration = "${_twoDigits(hours)}:$formattedDuration";

    return formattedDuration;
  }

  String _twoDigits(int n) => (n >= 10) ? '$n' : '0$n';

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        StreamBuilder<PlayerState>(
          stream: _audioPlayer.onPlayerStateChanged,
          builder: (context, snapshot) => TappableIcon(
            (_isPlaying) ? Icons.pause : Icons.play_arrow,
            size: 35,
            color: widget.isBlueBubble ? AppColors.white : AppColors.black,
            onTap: () async {
              if (_isPlaying) {
                await _audioPlayer.pause();
              } else{
                await _audioPlayer.resume();
              }
            },
          )),
        Expanded(
            child: StreamBuilder<Duration>(
          stream: _audioPlayer.onPositionChanged,
          initialData: Duration(),
          builder: (context, snapshot) => Padding(
            padding: const EdgeInsets.all(8.0),
            child: LinearProgressIndicator(value: (snapshot.data?.inSeconds ?? 0) / (widget.audioLength <= 0 ? 1 : widget.audioLength)),
          ),
        )),
        StreamBuilder<Duration>(
          stream: _audioPlayer.onPositionChanged,
          initialData: Duration(seconds: widget.audioLength),
          builder: (context, snapshot) {
            var data = snapshot.data;
            data = data ?? Duration(seconds: widget.audioLength);
            var duration = (data.inSeconds == 0) ? Duration(seconds: widget.audioLength) : data;
            return TextDisplay(
                text: formatDuration(duration),
                fontColor: widget.isBlueBubble ? FontColor.white : FontColor.black);
          },
        ),
        Space()
      ],
    );
  }
}
