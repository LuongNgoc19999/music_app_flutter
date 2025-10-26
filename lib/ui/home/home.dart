import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:music_app_demo/ui/discovery/discovery.dart';
import 'package:music_app_demo/ui/home/view_model.dart';
import 'package:music_app_demo/ui/now_playing/audio_player_manager.dart';
import 'package:music_app_demo/ui/setting/setting.dart';
import 'package:music_app_demo/ui/user/user.dart';

import '../../data/model/Song.dart';
import '../now_playing/playing.dart';

class MusicApp extends StatelessWidget {
  const MusicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "MusicApp",
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
        useMaterial3: true,
      ),
      home: MusicHomePage(),
    );
  }
}

class MusicHomePage extends StatefulWidget {
  const MusicHomePage({super.key});

  @override
  State<MusicHomePage> createState() => _MusicHomePageState();
}

class _MusicHomePageState extends State<MusicHomePage> {
  @override
  Widget build(BuildContext context) {
    final List<Widget> tabs = [
      const HomeTab(),
      const DiscoveryTab(),
      const AccountTab(),
      const SettingTab(),
    ];

    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(middle: Text("Music App")),
      child: CupertinoTabScaffold(
        tabBar: CupertinoTabBar(
          backgroundColor: Theme.of(context).colorScheme.onInverseSurface,
          items: [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.album), label: "Album"),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Account"),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: "Setting",
            ),
          ],
        ),
        tabBuilder: (BuildContext context, int index) {
          return tabs[index];
        },
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomeTabPage();
  }
}

class HomeTabPage extends StatefulWidget {
  const HomeTabPage({super.key});

  @override
  State<HomeTabPage> createState() => _HomeTabPageState();
}

class _HomeTabPageState extends State<HomeTabPage> {
  List<Song> songList = [];
  late MusicAppViewModel viewModel;

  @override
  void initState() {
    viewModel = MusicAppViewModel();
    viewModel.loadSong();
    observeData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: getBody());
  }

  @override
  void dispose() {
    viewModel.songStream.close(); //giải phóng bộ nhớ
    AudioPlayerManager().dispose();
    super.dispose();
  }

  Widget getBody() {
    bool showLoadingDialog = songList.isEmpty;
    if (showLoadingDialog) {
      return getProgressBar();
    } else {
      return getListView();
    }
  }

  Widget getProgressBar() {
    return Center(child: CircularProgressIndicator());
  }

  Widget getListView() {
    return ListView.separated(
      itemBuilder: (context, position) {
        return getRow(position);
      },
      separatorBuilder: (context, position) {
        return const Divider(
          //line
          color: Colors.grey, //màu
          thickness: 1, // độ dày
          indent: 24, //cách bên trái
          endIndent: 24, //cách bên phải
        );
      },
      itemCount: songList.length,
      shrinkWrap: true,
    );
  }

  Widget getRow(int index) {
    return SongItemSection(song: songList[index], parent: this);
  }

  void observeData() {
    viewModel.songStream.stream.listen((songs) {
      setState(() {
        songList.addAll(songs);
      });
    });
  }

  void showBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 400,
            color: Colors.green,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center, //căn giữa dọc
                mainAxisSize: MainAxisSize.min, //kích thước min
                children: [
                  const Text('Model Bottom Sheet'),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close Bottom Sheet'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void navigate(Song song) {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (context) {
          return NowPlaying(songs: songList, playingSong: song);
        },
      ),
    );
  }
}

class SongItemSection extends StatelessWidget {
  SongItemSection({required this.song, required this.parent});

  final _HomeTabPageState parent;
  final Song song;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 24, right: 8),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: FadeInImage.assetNetwork(
          placeholder: 'assets/itunes.png',
          image: song.image,
          imageErrorBuilder: (context, error, stackTrace) {
            return Image.asset('assets/itunes.png', width: 48, height: 48);
          },
          width: 48,
          height: 48,
        ),
      ),
      title: Text(song.title),
      subtitle: Text(song.artist),
      trailing: IconButton(
        onPressed: () {
          parent.showBottomSheet();
        },
        icon: const Icon(Icons.more_horiz),
      ),
      onTap: () {
        parent.navigate(song);
      },
    );
  }
}
