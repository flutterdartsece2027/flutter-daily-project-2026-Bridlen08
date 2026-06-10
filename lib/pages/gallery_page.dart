import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> with TickerProviderStateMixin {
  final List<XFile> _images = [];
  final ImagePicker _picker = ImagePicker();

  // Animation Controllers
  late AnimationController _controller1; // For Tween
  late AnimationController _controller2; // For Curved
  late AnimationController _controller3; // For Controller-only

  late Animation<double> _tweenAnimation;
  late Animation<double> _curvedAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Tween Animation Setup
    _controller1 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _tweenAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(_controller1);

    // 2. Curved Animation Setup
    _controller2 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _curvedAnimation = CurvedAnimation(
      parent: _controller2,
      curve: Curves.elasticIn,
    );

    // 3. AnimationController Setup
    _controller3 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();
    _controller3.dispose();
    super.dispose();
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
                  if (photo != null) {
                    setState(() {
                      _images.add(photo);
                    });
                    _showSnackBar("Image Added");
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery (Multiple)'),
                onTap: () async {
                  Navigator.pop(context);
                  final List<XFile> selectedImages = await _picker.pickMultiImage();
                  if (selectedImages.isNotEmpty) {
                    setState(() {
                      _images.addAll(selectedImages);
                    });
                    _showSnackBar("${selectedImages.length} Images Added");
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.blueAccent,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
    _showSnackBar("Image Deleted");
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        title: const Text("Gallery & Animations", style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Section (Half of the page)
            SizedBox(
              height: size.height * 0.45,
              child: Row(
                children: [
                  // Main Image Container
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
                      ),
                      child: _images.isEmpty
                          ? const Center(child: Text("No Images Selected", style: TextStyle(color: Colors.grey)))
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                return _images.length == 1
                                    ? Stack(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(20),
                                            child: Image.file(
                                              File(_images[0].path),
                                              width: double.infinity,
                                              height: double.infinity,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                          Positioned(
                                            top: 10,
                                            right: 10,
                                            child: GestureDetector(
                                              onTap: () => _removeImage(0),
                                              child: const CircleAvatar(
                                                radius: 15,
                                                backgroundColor: Colors.red,
                                                child: Icon(Icons.close, color: Colors.white, size: 20),
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    : Stack(
                                        children: List.generate(_images.length, (index) {
                                          return Positioned(
                                            left: index * (constraints.maxWidth * 0.1),
                                            top: index * (constraints.maxHeight * 0.05),
                                            child: Stack(
                                              children: [
                                                Container(
                                                  width: constraints.maxWidth * 0.7,
                                                  height: constraints.maxHeight * 0.8,
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(15),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.black.withValues(alpha: 0.2),
                                                        blurRadius: 10,
                                                        spreadRadius: 2,
                                                      )
                                                    ],
                                                  ),
                                                  child: ClipRRect(
                                                    borderRadius: BorderRadius.circular(15),
                                                    child: Image.file(
                                                      File(_images[index].path),
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                ),
                                                Positioned(
                                                  top: 5,
                                                  right: 5,
                                                  child: GestureDetector(
                                                    onTap: () => _removeImage(index),
                                                    child: const CircleAvatar(
                                                      radius: 12,
                                                      backgroundColor: Colors.red,
                                                      child: Icon(Icons.close, color: Colors.white, size: 15),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }),
                                      );
                              },
                            ),
                    ),
                  ),
                  // Image Button on the right
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: ElevatedButton(
                      onPressed: _showImagePickerOptions,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        shape: const CircleBorder(),
                        padding: const EdgeInsets.all(20),
                      ),
                      child: const Icon(Icons.add_a_photo, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(thickness: 2),

            // Bottom Section (Three Animation Containers)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const Text("Animations Showcase", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // 1. Tween Animation Container
                      Column(
                        children: [
                          ScaleTransition(
                            scale: _tweenAnimation,
                            child: Container(
                              height: 80,
                              width: 80,
                              decoration: BoxDecoration(
                                color: Colors.orangeAccent,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Center(child: Text("Tween", style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text("Pulse"),
                        ],
                      ),

                      // 2. Curved Animation Container
                      Column(
                        children: [
                          SlideTransition(
                            position: Tween<Offset>(begin: const Offset(0, 0), end: const Offset(0, -0.3)).animate(_curvedAnimation),
                            child: Container(
                              height: 80,
                              width: 80,
                              decoration: BoxDecoration(
                                color: Colors.purpleAccent,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Center(child: Text("Curved", style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text("Elastic"),
                        ],
                      ),

                      // 3. AnimationController (Rotation)
                      Column(
                        children: [
                          RotationTransition(
                            turns: _controller3,
                            child: Container(
                              height: 80,
                              width: 80,
                              decoration: BoxDecoration(
                                color: Colors.greenAccent,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Center(child: Text("Controller", style: TextStyle(color: Colors.white, fontSize: 10))),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text("Rotate"),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
