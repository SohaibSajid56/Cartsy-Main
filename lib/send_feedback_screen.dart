import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'services/feedback_services.dart';

class SendFeedbackScreen extends StatefulWidget {
  final String productId; // REQUIRED for addReview()

  const SendFeedbackScreen({
    super.key,
    required this.productId,
  });

  @override
  State<SendFeedbackScreen> createState() => _SendFeedbackScreenState();
}

class _SendFeedbackScreenState extends State<SendFeedbackScreen> {
  double _rating = 4;
  final _controller = TextEditingController();
  final _svc = FeedbackService();

  Future<void> _submit() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login first.")),
      );
      return;
    }

    if (_controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please write a message")),
      );
      return;
    }

    await _svc.addReview(
      widget.productId,
      _controller.text.trim(),
      _rating.toInt(),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Thanks — feedback submitted")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Send Feedback')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Rate your experience',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final idx = i + 1;
                return IconButton(
                  icon: Icon(
                    Icons.star,
                    color: _rating >= idx ? Colors.amber : Colors.grey,
                  ),
                  onPressed: () => setState(() => _rating = idx.toDouble()),
                );
              }),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: _controller,
              maxLines: 6,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Message',
              ),
            ),

            const SizedBox(height: 12),

            ElevatedButton(
              onPressed: _submit,
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}
