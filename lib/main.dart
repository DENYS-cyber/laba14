import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab14 - Native + Camera',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const platform = MethodChannel('lab14/native_time');
  String _nativeTime = 'Натисніть "Отримати час"';
  File? _image;
  final ImagePicker _picker = ImagePicker();

  Future<void> _getNativeTime() async {
    try {
      final String result = await platform.invokeMethod<String>('getCurrentTime') ?? '---';
      setState(() {
        _nativeTime = result;
      });
    } on PlatformException catch (e) {
      setState(() {
        _nativeTime = "Помилка: ${e.message}";
      });
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
      if (photo == null) return;
      setState(() {
        _image = File(photo.path);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Помилка камери: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lab14 — Native + Camera'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Native time
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _nativeTime,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _getNativeTime,
                      child: const Text('Отримати час'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Camera
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _takePhoto,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Зробити фото'),
                ),
                const SizedBox(width: 12),
                if (_image != null)
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _image = null;
                      });
                    },
                    icon: const Icon(Icons.delete),
                    label: const Text('Очистити'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // Image preview
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _image == null
                    ? const Center(child: Text('Фото відсутнє. Натисніть "Зробити фото"'))
                    : Image.file(_image!, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
