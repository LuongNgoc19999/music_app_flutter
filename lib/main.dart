/**
 * thêm thư viện http: fluter pub add http -> pubspec.yaml
 * StatefulWidget: trạng thái có thể thay đổi, cú pháp tạo nhanh: stful
 * StatelessWidget: trạng thái ko thay đổi trong suốt vòng đời, cú pháp tạo nhanh: stless
 */
import 'package:flutter/material.dart';
import 'package:music_app_demo/data/repository/repository.dart';
import 'package:music_app_demo/ui/home/home.dart';

void main() => runApp(MusicApp());

void syncData() async {
  WidgetsFlutterBinding.ensureInitialized();
  var repository = DefaultRepository();
  var songs = await repository.loadData();
  if (songs != null) {
    for (var song in songs) {
      debugPrint(song.toString());
    }
  }
}
