import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(MusicPlayerApp());
}

class MusicPlayerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Music Player',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.grey[900],
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.deepPurple,
          elevation: 0,
        ),
      ),
      home: MusicPlayerHome(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MusicPlayerHome extends StatefulWidget {
  @override
  _MusicPlayerHomeState createState() => _MusicPlayerHomeState();
}

class _MusicPlayerHomeState extends State<MusicPlayerHome> {
  late AudioPlayer _audioPlayer;
  int _currentIndex = 0;
  bool _isPlaying = false;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;
  bool _isPlaylistVisible = false;


  final List<Map<String, String>> _playlist = [
    {
      'title': 'Blinding Lights',
      'artist': 'The Weeknd',
      'album': 'After Hours',
      'file': 'assets/audios/song1.mp3',
    },
    {
      'title': 'Shape of You',
      'artist': 'Ed Sheeran',
      'album': '÷',
      'file': 'assets/audios/song2.mp3',
    },
    {
      'title': 'Someone Like You',
      'artist': 'Adele',
      'album': '21',
      'file': 'assets/audios/song3.mp3',
    },
  ];

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    _audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });

    _audioPlayer.onPositionChanged.listen((Duration position) {
      if (mounted) {
        setState(() {
          _currentPosition = position;
        });
      }
    });

    _audioPlayer.onDurationChanged.listen((Duration duration) {
      if (mounted) {
        setState(() {
          _totalDuration = duration;
        });
      }
    });

    _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) {
        _nextSong();
      }
    });
  }

  Future<void> _play() async {
    try {
      String path = _playlist[_currentIndex]['file']!;
      await _audioPlayer.play(AssetSource(path.replaceAll('assets/', '')));
    } catch (e) {
      print('Lỗi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể phát bài hát. Kiểm tra file nhạc!')),
      );
    }
  }

  Future<void> _pause() async {
    await _audioPlayer.pause();
  }

  Future<void> _stop() async {
    await _audioPlayer.stop();
    setState(() {
      _currentPosition = Duration.zero;
    });
  }

  void _nextSong() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % _playlist.length;
      _currentPosition = Duration.zero;
      _totalDuration = Duration.zero;
    });
    _stop();
    _play();
  }

  void _previousSong() {
    setState(() {
      _currentIndex = (_currentIndex - 1 + _playlist.length) % _playlist.length;
      _currentPosition = Duration.zero;
      _totalDuration = Duration.zero;
    });
    _stop();
    _play();
  }


  void _selectSong(int index) {
    setState(() {
      _currentIndex = index;
      _currentPosition = Duration.zero;
      _totalDuration = Duration.zero;
      _isPlaylistVisible = false;
    });
    _stop();
    _play();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return '$twoDigitMinutes:$twoDigitSeconds';
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentSong = _playlist[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Music Player'),
        centerTitle: true,
      ),
      body: Column(
        children: [

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.deepPurple, Colors.purple.shade300],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.deepPurple.withOpacity(0.3),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        Icons.album,
                        size: 80,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ),
                  SizedBox(height: 30),


                  Text(
                    currentSong['album']!.toUpperCase(),
                    style: TextStyle(
                      fontSize: 14,
                      letterSpacing: 2,
                      color: Colors.deepPurple.shade200,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8),


                  Text(
                    currentSong['title']!,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 6),


                  Text(
                    currentSong['artist']!,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade400,
                    ),
                  ),
                  SizedBox(height: 30),


                  Column(
                    children: [
                      Slider(
                        value: _currentPosition.inSeconds.toDouble(),
                        max: _totalDuration.inSeconds.toDouble() > 0
                            ? _totalDuration.inSeconds.toDouble()
                            : 1.0,
                        activeColor: Colors.deepPurple,
                        inactiveColor: Colors.grey.shade700,
                        onChanged: (value) {
                          final newPosition = Duration(seconds: value.toInt());
                          _audioPlayer.seek(newPosition);
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDuration(_currentPosition),
                              style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                            ),
                            Text(
                              _formatDuration(_totalDuration),
                              style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),


                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildControlButton(
                        icon: Icons.skip_previous,
                        onPressed: _previousSong,
                      ),
                      SizedBox(width: 20),

                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Colors.deepPurple, Colors.deepPurple.shade700],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.deepPurple.withOpacity(0.5),
                              blurRadius: 15,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: FloatingActionButton(
                          onPressed: () {
                            if (_isPlaying) {
                              _pause();
                            } else {
                              _play();
                            }
                          },
                          child: Icon(
                            _isPlaying ? Icons.pause : Icons.play_arrow,
                            size: 35,
                          ),
                          elevation: 0,
                        ),
                      ),
                      SizedBox(width: 20),

                      _buildControlButton(
                        icon: Icons.skip_next,
                        onPressed: _nextSong,
                      ),
                      SizedBox(width: 20),

                      _buildControlButton(
                        icon: Icons.stop,
                        onPressed: _stop,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),


          Container(
            decoration: BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [

                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isPlaylistVisible = !_isPlaylistVisible;
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _isPlaylistVisible ? Icons.arrow_drop_down : Icons.arrow_drop_up,
                          color: Colors.white,
                          size: 32,
                        ),
                        SizedBox(width: 8),
                        Text(
                          _isPlaylistVisible ? 'Đóng danh sách' : 'Danh sách phát',
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),


                if (_isPlaylistVisible)
                  Container(
                    height: 250,
                    child: ListView.builder(
                      itemCount: _playlist.length,
                      itemBuilder: (context, index) {
                        final song = _playlist[index];
                        final isCurrent = index == _currentIndex;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isCurrent ? Colors.deepPurple : Colors.grey.shade700,
                            child: Icon(
                              Icons.music_note,
                              color: isCurrent ? Colors.white : Colors.grey.shade400,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            song['title']!,
                            style: TextStyle(
                              color: isCurrent ? Colors.deepPurple.shade200 : Colors.white,
                              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          subtitle: Text(
                            song['artist']!,
                            style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                          ),
                          trailing: isCurrent
                              ? Icon(Icons.play_circle, color: Colors.deepPurple.shade200)
                              : null,
                          onTap: () => _selectSong(index),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({required IconData icon, required VoidCallback onPressed}) {
    return CircleAvatar(
      radius: 30,
      backgroundColor: Colors.grey.shade800,
      child: IconButton(
        icon: Icon(icon, size: 28),
        color: Colors.white,
        onPressed: onPressed,
      ),
    );
  }
}