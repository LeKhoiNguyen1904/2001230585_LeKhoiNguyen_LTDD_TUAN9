import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_player/video_player.dart';

class MediaPickerHome extends StatefulWidget {
  @override
  _MediaPickerHomeState createState() => _MediaPickerHomeState();
}

class _MediaPickerHomeState extends State<MediaPickerHome> {
  File? _mediaFile;
  VideoPlayerController? _videoController;
  final ImagePicker _picker = ImagePicker();

  // Hàm xin quyền
  Future<void> _requestPermission(Permission permission) async {
    if (await permission.isDenied) {
      await permission.request();
    }
  }

  // Chọn ảnh/video từ gallery
  Future<void> _pickMedia(ImageSource source, bool isVideo) async {
    if (isVideo) {
      await _requestPermission(Permission.storage);
    } else {
      await _requestPermission(Permission.photos);
    }

    XFile? pickedFile;
    if (isVideo) {
      pickedFile = await _picker.pickVideo(source: source);
    } else {
      pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1080,
      );
    }

    if (pickedFile != null) {
      setState(() {
        _mediaFile = File(pickedFile!.path);

        // Nếu là video thì khởi tạo controller
        if (_mediaFile!.path.endsWith('.mp4')) {
          _videoController?.dispose();
          _videoController = VideoPlayerController.file(_mediaFile!)
            ..initialize().then((_) {
              setState(() {});
              _videoController!.play();
            });
        } else {
          _videoController?.dispose();
          _videoController = null;
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không chọn file nào')),
      );
    }
  }

  // Chụp ảnh/quay video từ camera
  Future<void> _captureMedia(bool isVideo) async {
    await _requestPermission(Permission.camera);
    if (isVideo) {
      await _requestPermission(Permission.microphone);
    }

    XFile? capturedFile;
    if (isVideo) {
      capturedFile = await _picker.pickVideo(source: ImageSource.camera);
    } else {
      capturedFile = await _picker.pickImage(source: ImageSource.camera);
    }

    if (capturedFile != null) {
      setState(() {
        _mediaFile = File(capturedFile!.path);
        if (isVideo) {
          _videoController?.dispose();
          _videoController = VideoPlayerController.file(_mediaFile!)
            ..initialize().then((_) {
              setState(() {});
              _videoController!.play();
            });
        } else {
          _videoController?.dispose();
          _videoController = null;
        }
      });
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Bài tập 1: Media Picker')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Hiển thị ảnh hoặc video
            Container(
              height: 300,
              width: double.infinity,
              color: Colors.grey[200],
              child: _mediaFile == null
                  ? Center(child: Text('Chưa chọn ảnh hoặc video'))
                  : _videoController != null && _videoController!.value.isInitialized
                  ? AspectRatio(
                aspectRatio: _videoController!.value.aspectRatio,
                child: VideoPlayer(_videoController!),
              )
                  : Image.file(_mediaFile!, fit: BoxFit.cover),
            ),
            SizedBox(height: 20),

            // Các nút chức năng
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _pickMedia(ImageSource.gallery, false),
                  icon: Icon(Icons.photo_library),
                  label: Text('Gallery Ảnh'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _captureMedia(false),
                  icon: Icon(Icons.camera_alt),
                  label: Text('Camera Ảnh'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _pickMedia(ImageSource.gallery, true),
                  icon: Icon(Icons.video_library),
                  label: Text('Gallery Video'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _captureMedia(true),
                  icon: Icon(Icons.videocam),
                  label: Text('Camera Video'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}