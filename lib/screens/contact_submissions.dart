import 'package:adminrenewa/screens/contact_details.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Stream all documents from the ContactUs collection, ordered by created_at descending
    final contactUsStream = FirebaseFirestore.instance
        .collection('ContactUs')
        .orderBy('created_at', descending: true)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Us Messages'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: contactUsStream,
        builder: (context, snapshot) {
          // While data is loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // If there's no data or the collection is empty
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No messages yet.'));
          }

          // List of documents
          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final userName = data['user_name'] ?? 'N/A';

              // created_at is a Timestamp, so we convert it to a readable date string
              final createdAt = data['created_at'] as Timestamp?;
              final dateString = createdAt != null
                  ? DateTime.fromMillisecondsSinceEpoch(
                          createdAt.millisecondsSinceEpoch)
                      .toString()
                  : 'N/A';

              return ListTile(
                title: Text('Name: $userName'),
                subtitle: Text('Date: $dateString'),
                onTap: () {
                  // Navigate to detail screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ContactUsDetailScreen(
                        docId: doc.id,
                        data: data,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
