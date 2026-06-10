import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  bool _isSending = false;
  List<Map<String, dynamic>> _localHistory = [];

  @override
  void initState() {
    super.initState();
    _loadLocalHistory();
  }

  // Load history from SharedPreferences
  Future<void> _loadLocalHistory() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? historyString = prefs.getString('feedback_history');
    if (historyString != null) {
      setState(() {
        _localHistory = List<Map<String, dynamic>>.from(jsonDecode(historyString));
      });
    }
  }

  // Save to SharedPreferences
  Future<void> _saveToLocal(String title, String message) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> newItem = {
      'title': title,
      'message': message,
      'date': DateTime.now().toString(),
    };
    
    _localHistory.insert(0, newItem); // Add to the top
    await prefs.setString('feedback_history', jsonEncode(_localHistory));
    setState(() {});
  }

  Future<void> _submitFeedback() async {
    if (_titleController.text.isEmpty || _messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields"), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSending = true);

    try {
      // 1. SAVE TO FIREBASE (Cloud)
      await FirebaseFirestore.instance.collection('feedback').add({
        'title': _titleController.text.trim(),
        'message': _messageController.text.trim(),
        'timestamp': FieldValue.serverTimestamp(),
      });

      // 2. SAVE TO APPLICATION (Local)
      await _saveToLocal(_titleController.text.trim(), _messageController.text.trim());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Success! Saved to Cloud & App"), backgroundColor: Colors.green),
        );
        _titleController.clear();
        _messageController.clear();
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Firebase Error"),
            content: Text("Cloud save failed, but we'll try to save locally.\n\nError: $e"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dual Feedback (Cloud & App)"),
        backgroundColor: Colors.orangeAccent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const Icon(Icons.cloud_sync, size: 60, color: Colors.orangeAccent),
                    const SizedBox(height: 10),
                    const Text(
                      "Send & Save History",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    const Text("Data goes to Firestore & Local Storage."),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: "Subject",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: _messageController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: "Your Message",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orangeAccent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        onPressed: _isSending ? null : _submitFeedback,
                        child: _isSending
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text("Submit Everywhere", style: TextStyle(fontSize: 18)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 40, thickness: 2),
            const Text("Local Application History", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Expanded(
              child: _localHistory.isEmpty
                  ? const Center(child: Text("No local items saved yet."))
                  : ListView.builder(
                      itemCount: _localHistory.length,
                      itemBuilder: (context, index) {
                        final item = _localHistory[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: const Icon(Icons.history, color: Colors.orangeAccent),
                            title: Text(item['title'] ?? ""),
                            subtitle: Text(item['message'] ?? ""),
                            trailing: const Icon(Icons.check_circle, color: Colors.green, size: 16),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
