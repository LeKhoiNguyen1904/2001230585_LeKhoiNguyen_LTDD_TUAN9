import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(SimpleAudioPlayer());
}

class SimpleAudioPlayer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Audio Player',
      theme: ThemeData(primarySwatch: Colors.orange),
      home: AudioPlayerHome(),
    );
  }
}

class AudioPlayerHome extends StatefulWidget {
  @override
  _AudioPlayerHomeState createState() => _AudioPlayerHomeState();
}

class _AudioPlayerHomeState extends State<AudioPlayerHome> {
  late AudioPlayer _audioPlayer;
  int _currentIndex = 0;
  bool _isPlaying = false;

  // Danh sách file nhạc
  final List<String> _songs = [
    'assets/audios/song1.mp3',
    'assets/audios/song2.mp3',
    'assets/audios/song3.mp3',
  ];

  // Tên bài hát hiển thị
  final List<String> _songTitles = [
    'Bài hát 1',
    'Bài hát 2',
    'Bài hát 3',
  ];

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    // Lắng nghe trạng thái phát (để cập nhật icon Play/Pause)
    _audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
      setState(() {
        _isPlaying = state == PlayerState.playing;
      });
    });

    // Tự động chuyển bài khi bài hát kết thúc
    _audioPlayer.onPlayerComplete.listen((event) {
      _nextSong();
    });
  }

  // Phát nhạc
  Future<void> _play() async {
    await _audioPlayer.play(AssetSource(_songs[_currentIndex].replaceAll('assets/', '')));
  }

  // Tạm dừng
  Future<void> _pause() async {
    await _audioPlayer.pause();
  }

  // Dừng hẳn
  Future<void> _stop() async {
    await _audioPlayer.stop();
  }

  // Bài tiếp theo
  void _nextSong() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % _songs.length;
    });
    _stop();
    _play();
  }

  // Bài trước
  void _previousSong() {
    setState(() {
      _currentIndex = (_currentIndex - 1 + _songs.length) % _songs.length;
    });
    _stop();
    _play();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bài 4: Audio Player'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Hiển thị icon nhạc và tên bài hát
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Column(
                  children: [
                    Icon(
                      Icons.music_note,
                      size: 80,
                      color: Colors.orange,
                    ),
                    SizedBox(height: 20),
                    Text(
                      _songTitles[_currentIndex],
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      _isPlaying ? 'Đang phát...' : 'Tạm dừng',
                      style: TextStyle(
                        fontSize: 14,
                        color: _isPlaying ? Colors.green : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 50),

            // Các nút điều khiển
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Previous
                FloatingActionButton(
                  heroTag: 'prev',
                  onPressed: _previousSong,
                  child: Icon(Icons.skip_previous, size: 30),
                ),
                SizedBox(width: 20),

                // Play/Pause
                FloatingActionButton(
                  heroTag: 'play',
                  onPressed: () {
                    if (_isPlaying) {
                      _pause();
                    } else {
                      _play();
                    }
                  },
                  child: Icon(
                    _isPlaying ? Icons.pause : Icons.play_arrow,
                    size: 40,
                  ),
                ),
                SizedBox(width: 20),

                // Stop
                FloatingActionButton(
                  heroTag: 'stop',
                  onPressed: _stop,
                  child: Icon(Icons.stop, size: 30),
                ),
                SizedBox(width: 20),

                // Next
                FloatingActionButton(
                  heroTag: 'next',
                  onPressed: _nextSong,
                  child: Icon(Icons.skip_next, size: 30),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}