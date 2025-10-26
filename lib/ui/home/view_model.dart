import 'dart:async';

import 'package:music_app_demo/data/model/Song.dart';
import 'package:music_app_demo/data/repository/repository.dart';

class MusicAppViewModel {
  StreamController<List<Song>> songStream = StreamController();

  void loadSong() {
    final repository = DefaultRepository();
    repository.loadData().then((value) => songStream.add(value!));
  }
}
