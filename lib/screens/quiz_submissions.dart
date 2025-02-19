import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class SubmissionsListScreen extends StatelessWidget {
  const SubmissionsListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Use a StreamBuilder to listen for real-time updates from the "QSubmissions" collection
    return Scaffold(
      appBar: AppBar(
        title: Text('Quiz Submissions'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Order by 'created_at' ascending to get oldest first
        stream: FirebaseFirestore.instance
            .collection('QSubmissions')
            .orderBy('created_at', descending: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          // Get the list of documents
          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return Center(child: Text('No submissions found.'));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              // Safely read fields
              final campaignTitle = data['campaignTitle'] ?? 'No Title';
              final questName = data['quest_name'] ?? 'No Quest';
              final userName = data['user_name'] ?? 'No User';

              return ListTile(
                title: Text(campaignTitle),
                subtitle: Text('$questName | $userName'),
                onTap: () {
                  // Navigate to detail screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SubmissionDetailScreen(document: doc),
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

class SubmissionDetailScreen extends StatelessWidget {
  final DocumentSnapshot document;

  const SubmissionDetailScreen({Key? key, required this.document})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get the data from the DocumentSnapshot
    final data = document.data() as Map<String, dynamic>;

    // Extract fields (excluding answers)
    final campaignTitle = data['campaignTitle'] ?? 'No Title';
    final questName = data['quest_name'] ?? 'No Quest';
    final userName = data['user_name'] ?? 'No User';
    final userEmail = data['user_email'] ?? 'No Email';
    final status = data['status'] ?? 'No Status';
    final score = data['score']?.toString() ?? 'N/A';

    // created_at could be a Timestamp or String; adjust as needed
    final createdAtValue = data['created_at'];
    String createdAtText = '';
    if (createdAtValue is Timestamp) {
      final dateTime = createdAtValue.toDate();
      createdAtText = DateFormat.yMMMd().add_jm().format(dateTime);
    } else if (createdAtValue is String) {
      // If it's stored as a string in Firestore
      createdAtText = createdAtValue;
    } else {
      createdAtText = 'Unknown';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Submission Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Display all fields except 'answers'
            Text('Campaign Title: $campaignTitle', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('Quest Name: $questName', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('User Name: $userName', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('User Email: $userEmail', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('Score: $score', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('Status: $status', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('Created At: $createdAtText', style: TextStyle(fontSize: 18)),

            // Answers field is deliberately excluded

            SizedBox(height: 20),
            // Three buttons: Reward, Accept, Reject
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    // Update status to "rewarded"
                    document.reference.update({'status': 'rewarded'});
                  },
                  child: Text('Reward'),
                ),
                ElevatedButton(
                  onPressed: () {
                    // Update status to "accepted"
                    document.reference.update({'status': 'accepted'});
                  },
                  child: Text('Accept'),
                ),
                ElevatedButton(
                  onPressed: () {
                    // Update status to "rejected"
                    document.reference.update({'status': 'rejected'});
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: Text('Reject'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
