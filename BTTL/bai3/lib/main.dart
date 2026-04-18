import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_player/video_player.dart';

void main() {
  runApp(VideoRecorderApp());
}

class VideoRecorderApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Video Recorder & Playback',
      theme: ThemeData(primarySwatch: Colors.purple),
      home: VideoRecorderHome(),
    );
  }
}

class VideoRecorderHome extends StatefulWidget {
  @override
  _VideoRecorderHomeState createState() => _VideoRecorderHomeState();
}

class _VideoRecorderHomeState extends State<VideoRecorderHome> {
  VideoPlayerController? _controller;
  final ImagePicker _picker = ImagePicker();

  // Hàm xin quyền
  Future<void> _requestPermission(Permission permission) async {
    if (await permission.isDenied) {
      await permission.request();
    }
  }

  // Chọn video từ gallery
  Future<void> _pickVideoFromGallery() async {
    await _requestPermission(Permission.photos);
    final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
    if (video != null) {
      _initializeVideo(File(video.path));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không chọn video nào')),
      );
    }
  }

  // Quay video từ camera
  Future<void> _recordVideoFromCamera() async {
    await _requestPermission(Permission.camera);
    await _requestPermission(Permission.microphone);
    final XFile? video = await _picker.pickVideo(source: ImageSource.camera);
    if (video != null) {
      _initializeVideo(File(video.path));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không quay video nào')),
      );
    }
  }

  // Khởi tạo video
  void _initializeVideo(File videoFile) {
    _controller?.dispose();
    _controller = VideoPlayerController.file(videoFile)
      ..initialize().then((_) {
        setState(() {});
      });
  }

  // Play/Pause
  void _togglePlayPause() {
    setState(() {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
      } else {
        _controller!.play();
      }
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Bài 3: Video Recorder & Playback')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Khung hiển thị video
            Container(
              height: 300,
              width: double.infinity,
              color: Colors.black,
              child: _controller != null && _controller!.value.isInitialized
                  ? AspectRatio(
                aspectRatio: _controller!.value.aspectRatio,
                child: VideoPlayer(_controller!),
              )
                  : Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.video_library, size: 50, color: Colors.white54),
                    SizedBox(height: 10),
                    Text('Chưa có video', style: TextStyle(color: Colors.white54)),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            // Nút Play/Pause (chỉ hiện khi có video)
            if (_controller != null && _controller!.value.isInitialized)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(
                      _controller!.value.isPlaying ? Icons.pause : Icons.play_arrow,
                      size: 50,
                      color: Colors.purple,
                    ),
                    onPressed: _togglePlayPause,
                  ),
                ],
              ),

            SizedBox(height: 30),

            // Nút chọn video từ gallery
            ElevatedButton.icon(
              onPressed: _pickVideoFromGallery,
              icon: Icon(Icons.video_library),
              label: Text('Chọn video từ Gallery'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                minimumSize: Size(double.infinity, 50),
              ),
            ),
            SizedBox(height: 15),

            // Nút quay video từ camera
            ElevatedButton.icon(
              onPressed: _recordVideoFromCamera,
              icon: Icon(Icons.videocam),
              label: Text('Quay video từ Camera'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                minimumSize: Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}