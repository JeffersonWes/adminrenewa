import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ContactUsDetailScreen extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;

  const ContactUsDetailScreen({
    Key? key,
    required this.docId,
    required this.data,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Extract fields from the data map.
    final userName = data['user_name'] ?? 'N/A';
    final userEmail = data['user_email'] ?? 'N/A';
    final contactNumber = data['contact_number'] ?? 'N/A';
    final enteredName = data['entered_name'] ?? 'N/A';
    final message = data['comments'] ?? 'N/A';
    final loggedIn = data['logged_in'] ?? 'N/A';
    final status = data['status'] ?? 'N/A';

    // Handle the created_at field
    final createdAt = data['created_at'] as Timestamp?;
    final dateString = createdAt != null
        ? DateTime.fromMillisecondsSinceEpoch(createdAt.millisecondsSinceEpoch)
            .toString()
        : 'N/A';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Message Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('User Name: $userName', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('User Email: $userEmail', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Contact Number: $contactNumber',
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Entered Name: $enteredName',
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Message: $message', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Logged In: $loggedIn', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Status: $status', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Date: $dateString', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),
            // Delete button
            ElevatedButton(
              onPressed: () async {
                // Delete the document from Firestore
                await FirebaseFirestore.instance
                    .collection('ContactUs')
                    .doc(docId)
                    .delete();

                // Return to previous screen
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Delete this message'),
            ),
          ],
        ),
      ),
    );
  }
}
