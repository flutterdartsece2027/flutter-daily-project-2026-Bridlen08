import 'dart:io';
import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:flut_app/pages/gallery_page.dart';

class CrudPage extends StatefulWidget {
  const CrudPage({super.key});

  @override
  State<CrudPage> createState() => _CrudPageState();
}

class _CrudPageState extends State<CrudPage>
    with SingleTickerProviderStateMixin {
  final CollectionReference tourists =
      FirebaseFirestore.instance.collection('tourists');

  void showTouristDialog({
    String? docId,
    Map<String, dynamic>? currentData,
  }) {
    TextEditingController placeController = TextEditingController();
    TextEditingController descController = TextEditingController();
    String fullPhoneNumber = "";
    String imagePath = "";

    if (currentData != null) {
      placeController.text = currentData['place'] ?? "";
      descController.text = currentData['description'] ?? "";
      fullPhoneNumber = currentData['phone'] ?? "";
      imagePath = currentData['image'] ?? "";
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    docId == null ? "Add Tourist Place" : "Edit Tourist Place",
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          builder: (context) {
                            return SizedBox(
                              height: 180,
                              child: Column(
                                children: [
                                  const SizedBox(height: 20),
                                  const Text(
                                    "Choose Image",
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 25),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Column(
                                        children: [
                                          CircleAvatar(
                                            radius: 30,
                                            child: IconButton(
                                              icon:
                                                  const Icon(Icons.camera_alt),
                                              onPressed: () async {
                                                Navigator.pop(context);
                                                final XFile? photo =
                                                    await ImagePicker()
                                                        .pickImage(
                                                  source: ImageSource.camera,
                                                  imageQuality: 80,
                                                );
                                                if (photo != null) {
                                                  setDialogState(() {
                                                    imagePath = photo.path;
                                                  });
                                                }
                                              },
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          const Text("Camera"),
                                        ],
                                      ),
                                      Column(
                                        children: [
                                          CircleAvatar(
                                            radius: 30,
                                            child: IconButton(
                                              icon: const Icon(Icons.photo),
                                              onPressed: () async {
                                                Navigator.pop(context);
                                                final XFile? photo =
                                                    await ImagePicker()
                                                        .pickImage(
                                                  source: ImageSource.gallery,
                                                  imageQuality: 80,
                                                );
                                                if (photo != null) {
                                                  setDialogState(() {
                                                    imagePath = photo.path;
                                                  });
                                                }
                                              },
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          const Text("Gallery"),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                      child: Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: imagePath.isEmpty
                            ? const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo, size: 50),
                                  SizedBox(height: 10),
                                  Text("Tap to Add Photo"),
                                ],
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.file(
                                  File(imagePath),
                                  fit: BoxFit.cover,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: placeController,
                      decoration: InputDecoration(
                        labelText: "Place Name",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: descController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: "Description",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    IntlPhoneField(
                      initialValue: currentData != null
                          ? (currentData['phone']?.startsWith('+91') == true
                              ? currentData['phone']?.substring(3)
                              : currentData['phone'])
                          : '',
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      initialCountryCode: 'IN',
                      onChanged: (phone) {
                        fullPhoneNumber = phone.completeNumber;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    if (placeController.text.isEmpty ||
                        descController.text.isEmpty ||
                        fullPhoneNumber.isEmpty ||
                        imagePath.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          backgroundColor: Colors.red,
                          content: Text("All fields are required"),
                        ),
                      );
                      return;
                    }

                    Map<String, dynamic> data = {
                      "place": placeController.text,
                      "description": descController.text,
                      "phone": fullPhoneNumber,
                      "image": imagePath,
                      "timestamp": FieldValue.serverTimestamp(),
                    };

                    if (docId == null) {
                      await tourists.add(data);
                    } else {
                      await tourists.doc(docId).update(data);
                    }

                    if (!context.mounted) return;
                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Colors.green,
                        content: Text("Saved to Firebase Successfully"),
                      ),
                    );
                  },
                  child: const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> deleteData(String docId, String placeName) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning, color: Colors.red),
              SizedBox(width: 10),
              Text("Delete Place"),
            ],
          ),
          content: Text("Are you sure you want to delete '$placeName' ?"),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade300,
                foregroundColor: Colors.black,
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                await tourists.doc(docId).delete();
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Colors.red,
                    content: Text("Deleted from Firebase Successfully"),
                  ),
                );
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not launch action")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        title: const Text(
          "Tourist Places (Firebase)",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const GalleryPage(),
                ),
              );
            },
            icon: const Icon(Icons.arrow_forward, color: Colors.white),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: tourists.orderBy('timestamp', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Something went wrong"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Lottie.asset(
                    'assets/animations/empty.json',
                    width: 220,
                    height: 220,
                    repeat: true,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "No Places in Cloud Yet!",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Add places to see Firebase in action",
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final DocumentSnapshot doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final String docId = doc.id;

              return Card(
                margin: const EdgeInsets.all(10),
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(15)),
                      child: Stack(
                        children: [
                          Image.file(
                            File(data['image']!),
                            height: 220,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              height: 220,
                              color: Colors.grey[300],
                              child: const Icon(Icons.broken_image, size: 50),
                            ),
                          ),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.5),
                                shape: BoxShape.circle,
                              ),
                              child: PopupMenuButton<String>(
                                icon: const Icon(Icons.more_vert,
                                    color: Colors.white),
                                onSelected: (value) {
                                  String phone = data['phone'] ?? "";
                                  if (phone.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              "No phone number provided")),
                                    );
                                    return;
                                  }
                                  if (!phone.startsWith('+')) {
                                    phone = "+91$phone";
                                  }
                                  switch (value) {
                                    case 'Call':
                                      _launchUrl("tel:$phone");
                                      break;
                                    case 'Message':
                                      _launchUrl("sms:$phone");
                                      break;
                                    case 'WhatsApp':
                                      String cleanPhone = phone.replaceAll(
                                          RegExp(r'[^\d+]'), '');
                                      _launchUrl("https://wa.me/$cleanPhone");
                                      break;
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'Call',
                                    child: ListTile(
                                      leading:
                                          Icon(Icons.call, color: Colors.green),
                                      title: Text("Call"),
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'Message',
                                    child: ListTile(
                                      leading: Icon(Icons.message,
                                          color: Colors.blue),
                                      title: Text("Message"),
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'WhatsApp',
                                    child: ListTile(
                                      leading: FaIcon(FontAwesomeIcons.whatsapp,
                                          color: Colors.green),
                                      title: Text("WhatsApp"),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          Text(
                            data['place']!,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            data['description'] ?? "",
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              ElevatedButton.icon(
                                onPressed: () {
                                  showTouristDialog(
                                    docId: docId,
                                    currentData: data,
                                  );
                                },
                                icon: const Icon(Icons.edit),
                                label: const Text("Edit"),
                              ),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                onPressed: () {
                                  deleteData(docId, data['place']);
                                },
                                icon: const Icon(Icons.delete),
                                label: const Text("Delete"),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: () => showTouristDialog(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
