import 'package:adminrenewa/models/campaign_model.dart';
import 'package:adminrenewa/screens/quiz_submissions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SubmissionsScreen extends StatefulWidget {
  const SubmissionsScreen({super.key, required this.campaign});
  final Campaign campaign;

  @override
  _SubmissionsScreenState createState() => _SubmissionsScreenState();
}

class _SubmissionsScreenState extends State<SubmissionsScreen> {
  String? userId;
  String? loggedInUserName;

  @override
  void initState() {
    super.initState();
    userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      _fetchUserName(userId!);
    }
  }

  /// Fetch the logged-in user's name once
  Future<void> _fetchUserName(String userId) async {
    final userSnapshot =
        await FirebaseFirestore.instance.collection('Users').doc(userId).get();
    if (userSnapshot.exists) {
      setState(() {
        loggedInUserName = userSnapshot['user_name'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (userId == null || loggedInUserName == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Submissions'),
        actions: [
          // Show the "Quiz" button if this campaign is the special campaign
          if (widget.campaign.title == "Terrace Snap")
            TextButton(
              onPressed: () {
                Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => SubmissionsListScreen()),
            );
              },
              child: const Text(
                'Quiz',
                style: TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
              ),
            ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Submissions')
            .where('campaign_id', isEqualTo: widget.campaign.title)
            .where('status', isEqualTo: 'pending')
            .orderBy('created_at', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No submissions available.'));
          }

          final submissions = snapshot.data!.docs;

          return ListView.builder(
            itemCount: submissions.length,
            itemBuilder: (context, index) {
              final submission = submissions[index];
              final submissionId = submission.id;
              final imageUrl = submission['photo_url'];
              final location = submission['location'];
              final submissionUserName = submission['user_name'];
              final createdAt = submission['created_at'] as Timestamp?;
              final formattedDate = createdAt != null
                  ? DateTime.fromMillisecondsSinceEpoch(
                          createdAt.millisecondsSinceEpoch)
                      .toString()
                  : 'N/A';

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SubmissionDetailsScreen(
                        submissionId: submissionId,
                        submissionData:
                            submission.data() as Map<String, dynamic>,
                      ),
                    ),
                  );
                },
                child: Card(
                  margin: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.network(imageUrl, fit: BoxFit.cover),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Location: $location',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text('Posted by: $submissionUserName'),
                            Text('Date: $formattedDate'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// A new screen that shows submission details and action buttons
class SubmissionDetailsScreen extends StatelessWidget {
  final String submissionId;
  final Map<String, dynamic> submissionData;

  const SubmissionDetailsScreen({
    Key? key,
    required this.submissionId,
    required this.submissionData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final imageUrl = submissionData['photo_url'];
    final campaignId = submissionData['campaign_id'];
    final submissionUserName = submissionData['user_name'];
    final submissionUserEmail = submissionData['user_email'] ?? 'N/A';
    final createdAt = submissionData['created_at'] as Timestamp?;
    final formattedDate = createdAt != null
        ? DateTime.fromMillisecondsSinceEpoch(createdAt.millisecondsSinceEpoch)
            .toString()
        : 'N/A';

    return Scaffold(
      appBar: AppBar(title: const Text('Submission Details')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              imageUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              height: 250,
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Campaign: $campaignId',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'User Name: $submissionUserName',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'User Email: $submissionUserEmail',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Submission Date: $formattedDate',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          // Review button: no action needed
                        },
                        child: const Text('Review'),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          // Update status to accepted
                          await FirebaseFirestore.instance
                              .collection('Submissions')
                              .doc(submissionId)
                              .update({'status': 'accepted'});
                          Navigator.pop(context);
                        },
                        child: const Text('Accept'),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          // Update status to rejected
                          await FirebaseFirestore.instance
                              .collection('Submissions')
                              .doc(submissionId)
                              .update({'status': 'rejected'});
                          Navigator.pop(context);
                        },
                        child: const Text('Reject'),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          // Update status to rewarded
                          await FirebaseFirestore.instance
                              .collection('Submissions')
                              .doc(submissionId)
                              .update({'status': 'rewarded'});
                          Navigator.pop(context);
                        },
                        child: const Text('Reward'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
