import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:typed_data';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PhotoZa Local',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.dark,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  File? _imageFileForMobile;
  Uint8List? _imageBytesForWeb;
  String _caption = "Upload an image to see the caption here.";
  bool _isLoading = false;

  final String apiUrl = "http://127.0.2.1:5000/generate_caption";

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickAndProcessImage() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _isLoading = true;
        _caption = "Generating caption...";
      });

      if (kIsWeb) {
        _imageBytesForWeb = await pickedFile.readAsBytes();
      } else {
        _imageFileForMobile = File(pickedFile.path);
      }
      setState(() {});

      await _uploadImageToApi(pickedFile);
    }
  }

  Future<void> _uploadImageToApi(XFile imageFile) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse(apiUrl));

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          await imageFile.readAsBytes(),
          filename: imageFile.name,
        ),
      );

      var response = await request.send();

      if (response.statusCode == 200) {
        final respStr = await response.stream.bytesToString();
        final data = json.decode(respStr);
        setState(() {
          _caption = data['caption'];
        });
      } else {
        final respStr = await response.stream.bytesToString();
        setState(() {
          _caption = "Error: ${response.statusCode}\nResponse: $respStr";
        });
      }
    } catch (e) {
      setState(() {
        _caption = "Error occurred: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ye check karega ki image select hui hai ya nahi.
    final bool imageSelected =
        kIsWeb ? _imageBytesForWeb != null : _imageFileForMobile != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Local AI Captioner'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: !imageSelected
                    ? const Center(child: Text('No image selected.'))
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: kIsWeb
                            ? Image.memory(_imageBytesForWeb!,
                                fit: BoxFit.cover)
                            : Image.file(_imageFileForMobile!,
                                fit: BoxFit.cover),
                      ),
              ),
              const SizedBox(height: 20),
              _isLoading
                  ? const CircularProgressIndicator()
                  : Text(
                      _caption,
                      style: const TextStyle(fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pickAndProcessImage,
        tooltip: 'Pick Image',
        child: const Icon(Icons.add_a_photo),
      ),
    );
  }
}
