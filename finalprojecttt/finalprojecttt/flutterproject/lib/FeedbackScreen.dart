import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'customer.dart'; // <-- Make sure this file exists and is correctly linked

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({Key? key}) : super(key: key);

  @override
  _FeedbackScreenState createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final subjectController = TextEditingController();
  final feedbackController = TextEditingController();
  bool isSubmitting = false;

  final _subjectFocus = FocusNode();
  final _feedbackFocus = FocusNode();

  @override
  void dispose() {
    subjectController.dispose();
    feedbackController.dispose();
    _subjectFocus.dispose();
    _feedbackFocus.dispose();
    super.dispose();
  }

  Future<void> submitFeedback() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to submit feedback.')),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      await FirebaseFirestore.instance.collection('feedback').add({
        'email': user.email,
        'subject': subjectController.text.trim(),
        'feedback': feedbackController.text.trim(),
        'timestamp': FieldValue.serverTimestamp(),
      });

      subjectController.clear();
      feedbackController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thank you for your feedback!')),
      );
    } catch (e) {
      print("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Submission failed. Try again.')),
      );
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  InputDecoration buildInputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    required FocusNode focusNode,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: focusNode.hasFocus ? Colors.amber : Colors.white54),
      labelStyle: TextStyle(color: focusNode.hasFocus ? Colors.amber : Colors.white70),
      hintStyle: const TextStyle(color: Colors.white38),
      filled: true,
      fillColor: Colors.grey[850],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.amber),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const Customer()),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          centerTitle: true,
          title: const Text("Feedback", style: TextStyle(color: Colors.white)),
          backgroundColor: const Color.fromARGB(255, 44, 44, 44),
          iconTheme: const IconThemeData(color: Colors.white),
          elevation: 2,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const Customer()),
              );
            },
          ),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Card(
              color: Colors.grey[900],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 6,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.feedback_rounded, size: 60, color: Colors.white70),
                      const SizedBox(height: 12),
                      const Text(
                        "We’d love your feedback!",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Tell us what you think about your shopping experience.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Colors.white54),
                      ),
                      const SizedBox(height: 24),

                      // Subject Field
                      Focus(
                        onFocusChange: (_) => setState(() {}),
                        child: TextFormField(
                          controller: subjectController,
                          focusNode: _subjectFocus,
                          style: const TextStyle(color: Colors.white),
                          decoration: buildInputDecoration(
                            label: "Subject",
                            hint: "e.g. Order experience",
                            icon: Icons.title_outlined,
                            focusNode: _subjectFocus,
                          ),
                          validator: (value) => value == null || value.trim().isEmpty
                              ? 'Please enter a subject'
                              : null,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Feedback Field
                      Focus(
                        onFocusChange: (_) => setState(() {}),
                        child: TextFormField(
                          controller: feedbackController,
                          maxLines: 6,
                          focusNode: _feedbackFocus,
                          style: const TextStyle(color: Colors.white),
                          decoration: buildInputDecoration(
                            label: "Your Feedback",
                            hint: "Write your feedback here...",
                            icon: Icons.comment_outlined,
                            focusNode: _feedbackFocus,
                          ),
                          validator: (value) => value == null || value.trim().isEmpty
                              ? 'Feedback cannot be empty'
                              : null,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          curve: Curves.easeInOut,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: isSubmitting ? Colors.transparent : Colors.white.withOpacity(0.2),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.send, color: Colors.black),
                            onPressed: isSubmitting ? null : submitFeedback,
                            label: isSubmitting
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.grey,
                                      strokeWidth: 3,
                                    ),
                                  )
                                : const Text(
                                    "Submit Feedback",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              elevation: isSubmitting ? 0 : 8,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
