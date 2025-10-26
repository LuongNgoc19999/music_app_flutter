import 'dart:math';

import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:music_app_demo/data/model/Song.dart';

import 'audio_player_manager.dart';

class NowPlaying extends StatelessWidget {
  final Song playingSong;
  final List<Song> songs;

  const NowPlaying({super.key, required this.playingSong, required this.songs});

  @override
  Widget build(BuildContext context) {
    return NowPlayingPage(playingSong: playingSong, songs: songs);
  }
}

class NowPlayingPage extends StatefulWidget {
  const NowPlayingPage({
    super.key,
    required this.playingSong,
    required this.songs,
  });

  final Song playingSong;
  final List<Song> songs;

  @override
  State<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends State<NowPlayingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController imageAnimationController;
  late AudioPlayerManager audioPlayerManager;
  late int selectedItemIndex;
  late Song _song;
  double currentAnimationPosition = 0.0;
  bool isShuffle = false;
  late LoopMode loopMode;

  @override
  void initState() {
    super.initState();
    _song = widget.playingSong;
    loopMode = LoopMode.off;
    imageAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 12000),
    );
    audioPlayerManager = AudioPlayerManager();
    if (audioPlayerManager.songUrl.compareTo(_song.source) != 0) {
      audioPlayerManager.updateSongUrl(_song.source);
      audioPlayerManager.prepare(isNewSong: true);
    } else {
      audioPlayerManager.prepare(isNewSong: false );
    }
    selectedItemIndex = widget.songs.indexOf(widget.playingSong);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    const delta = 64;
    final ratius = (screenWidth - delta) / 2;
    // return Scaffold(body: Center(child: Text("NowPlaying")));
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text("Now playing"),
        trailing: IconButton(onPressed: () {}, icon: Icon(Icons.more_horiz)),
      ),
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_song.album),
              const SizedBox(height: 16),
              const Text("_ ___ _"),
              const SizedBox(height: 48),
              RotationTransition(
                turns: Tween(
                  begin: 0.0,
                  end: 1.0,
                ).animate(imageAnimationController),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(ratius),
                  child: FadeInImage.assetNetwork(
                    placeholder: 'assets/itunes.png',
                    image: _song.image,
                    width: screenWidth - delta,
                    height: screenWidth - delta,
                    imageErrorBuilder: (context, error, stackTrace) {
                      return Image.asset(
                        'assets/itunes.png',
                        width: screenWidth - delta,
                        height: screenWidth - delta,
                      );
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 64, bottom: 16),
                child: SizedBox(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.share_outlined),
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      Column(
                        children: [
                          Text(
                            _song.title,
                            style: Theme.of(context).textTheme.bodyMedium!
                                .copyWith(
                                  color: Theme.of(
                                    context,
                                  ).textTheme.bodyMedium!.color,
                                ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            _song.artist,
                            style: Theme.of(context).textTheme.bodyMedium!
                                .copyWith(
                                  color: Theme.of(
                                    context,
                                  ).textTheme.bodyMedium!.color,
                                ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.favorite_outline),
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(
                  top: 32,
                  left: 24,
                  right: 24,
                  bottom: 16,
                ),
                child: _progressBar(),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 24, right: 24),
                child: _mediaButtons(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // audioPlayerManager.dispose();
    imageAnimationController.dispose();
    super.dispose();
  }

  StreamBuilder<DurationState> _progressBar() {
    return StreamBuilder<DurationState>(
      stream: audioPlayerManager.durationState,
      builder: (context, snapshot) {
        final durationState = snapshot.data;
        final progress = durationState?.progress ?? Duration.zero;
        final buffered = durationState?.buffered ?? Duration.zero;
        final total = durationState?.total ?? Duration.zero;
        return ProgressBar(
          progress: progress,
          total: total,
          buffered: buffered,
          onSeek: audioPlayerManager.player.seek,
          barHeight: 5.0,
          barCapShape: BarCapShape.round,
          baseBarColor: Colors.grey.withOpacity(0.3),
          progressBarColor: Colors.deepPurple,
          bufferedBarColor: Colors.grey.withOpacity(0.3),
          thumbColor: Colors.deepPurple,
          thumbGlowColor: Colors.green.withOpacity(0.3),
          thumbRadius: 10.0,
        );
      },
    );
  }

  Widget _mediaButtons() {
    return SizedBox(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          MediaButtonControl(
            function: setShuffle,
            icon: Icons.shuffle,
            size: 24,
            color: getShuffleColor(),
          ),
          MediaButtonControl(
            function: setPrevSong,
            icon: Icons.skip_previous,
            size: 36,
            color: Colors.deepPurple,
          ),
          _playButton(),
          MediaButtonControl(
            function: setNextSong,
            icon: Icons.skip_next,
            size: 36,
            color: Colors.deepPurple,
          ),
          MediaButtonControl(
            function: setupRepeatOption,
            icon: repeatingIcon(),
            size: 24,
            color: getRepeatingIconColor(),
          ),
        ],
      ),
    );
  }

  void setupRepeatOption() {
    if (loopMode == LoopMode.off) {
      loopMode = LoopMode.one;
    } else if (loopMode == LoopMode.one) {
      loopMode = LoopMode.all;
    } else {
      loopMode = LoopMode.off;
    }
  }

  IconData repeatingIcon() {
    return switch (loopMode) {
      LoopMode.one => Icons.repeat_one,
      LoopMode.all => Icons.repeat_on,
      _ => Icons.repeat,
    };
  }

  Color? getRepeatingIconColor() {
    return loopMode == LoopMode.off ? Colors.deepPurple : Colors.grey;
  }

  void setShuffle() {
    setState(() {
      isShuffle = !isShuffle;
    });
  }

  Color? getShuffleColor() {
    return isShuffle ? Colors.grey : Colors.deepPurple;
  }

  void setNextSong() {
    if (isShuffle) {
      var random = Random();
      selectedItemIndex = random.nextInt(widget.songs.length);
    } else if (selectedItemIndex < widget.songs.length - 1) {
      ++selectedItemIndex;
    } else if (loopMode == LoopMode.all &&
        selectedItemIndex == widget.songs.length - 1) {
      selectedItemIndex = 0;
    }
    if (selectedItemIndex >= widget.songs.length) {
      selectedItemIndex = selectedItemIndex % widget.songs.length;
    }
    final nextSong = widget.songs[selectedItemIndex];
    audioPlayerManager.updateSongUrl(nextSong.source);
    resetRotationAnim();
    setState(() {
      _song = nextSong;
    });
  }

  void setPrevSong() {
    if (isShuffle) {
      var random = Random();
      selectedItemIndex = random.nextInt(widget.songs.length);
    } else if (selectedItemIndex > 0) {
      --selectedItemIndex;
    } else if (loopMode == LoopMode.all && selectedItemIndex == 0) {
      selectedItemIndex = widget.songs.length - 1;
    }
    if (selectedItemIndex < 0) {
      selectedItemIndex = (-1 * selectedItemIndex) % widget.songs.length;
    }
    final nextSong = widget.songs[selectedItemIndex];
    audioPlayerManager.updateSongUrl(nextSong.source);
    resetRotationAnim();
    setState(() {
      _song = nextSong;
    });
  }

  void playRotationAnim() {
    imageAnimationController.forward(from: currentAnimationPosition);
    imageAnimationController.repeat();
  }

  void pauseRotationAnim() {
    stopRotationAnim();
    currentAnimationPosition = imageAnimationController.value;
  }

  void stopRotationAnim() {
    imageAnimationController.stop();
  }

  void resetRotationAnim() {
    currentAnimationPosition = 0.0;
    imageAnimationController.value = currentAnimationPosition;
  }

  StreamBuilder<PlayerState> _playButton() {
    return StreamBuilder(
      stream: audioPlayerManager.player.playerStateStream,
      builder: (context, snapshot) {
        final playState = snapshot.data;
        final processingState = playState?.processingState;
        final playing = playState?.playing;
        if (processingState == ProcessingState.loading ||
            processingState == ProcessingState.buffering) {
          pauseRotationAnim();
          return Container(
            margin: EdgeInsets.all(8),
            width: 48,
            height: 48,
            child: const CircularProgressIndicator(),
          );
        } else if (playing != true) {
          return MediaButtonControl(
            function: () {
              audioPlayerManager.player.play();
            },
            icon: Icons.play_arrow,
            size: 48,
            color: null,
          );
        } else if (processingState != ProcessingState.completed) {
          playRotationAnim();
          return MediaButtonControl(
            function: () {
              audioPlayerManager.player.pause();
              pauseRotationAnim();
            },
            icon: Icons.pause,
            size: 48,
            color: null,
          );
        } else {
          if (processingState == ProcessingState.completed) {
            stopRotationAnim();
            resetRotationAnim();
          }
          return MediaButtonControl(
            function: () {
              audioPlayerManager.player.seek(Duration.zero);
              resetRotationAnim();
              playRotationAnim();
            },
            icon: Icons.replay,
            size: 48,
            color: null,
          );
        }
      },
    );
  }
}

class MediaButtonControl extends StatefulWidget {
  const MediaButtonControl({
    super.key,
    required this.function,
    required this.icon,
    required this.size,
    required this.color,
  });

  final void Function()? function;
  final IconData icon;
  final double? size;
  final Color? color;

  @override
  State<MediaButtonControl> createState() => _MediaButtonControlState();
}

class _MediaButtonControlState extends State<MediaButtonControl> {
  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: widget.function,
      icon: Icon(widget.icon),
      iconSize: widget.size,
      color: widget.color ?? Theme.of(context).colorScheme.primary,
    );
  }
}
