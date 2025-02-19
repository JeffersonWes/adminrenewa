import 'dart:ui';
import 'package:adminrenewa/screens/about_us.dart';
import 'package:adminrenewa/screens/contact_submissions.dart';
import 'package:adminrenewa/screens/events_screen.dart';
import 'package:adminrenewa/screens/submissions.dart';
import 'package:adminrenewa/widgets/main_drawer.dart';
import 'package:flutter/material.dart';
import 'package:adminrenewa/data/boxes_data.dart';
import 'package:adminrenewa/data/campaigns_data.dart';

class GreenCampignsScreen extends StatelessWidget {
  const GreenCampignsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // List of screens corresponding to each box
    final List<Widget> screens = [
      SubmissionsScreen(
        campaign: campaigns[0],
      ),
      SubmissionsScreen(
        campaign: campaigns[1],
      ),
      SubmissionsScreen(
        campaign: campaigns[3],
      ),
      SubmissionsScreen(
        campaign: campaigns[12],
      ),
      SubmissionsScreen(
        campaign: campaigns[13],
      ),
      const EventsScreen()
    ];

    return Scaffold(
      drawer: const MainDrawer(),
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/Renewa-bg.png',
              fit: BoxFit.cover,
            ),
          ),
          // Main Content
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Builder(
                      builder: (context) => GestureDetector(
                        onTap: () {
                          Scaffold.of(context).openDrawer();
                        },
                        child: const Icon(
                          Icons.menu,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const Text(
                      'AdminRenewa', // Replace with your log.jpeg in assets
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (ctx) => const AboutUsScreen()),
                            );
                          },
                          child: const Text(
                            'About Us',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const ContactUsScreen()),
                            );
                          },
                          child: const Text(
                            'Contact Us',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 80),
                Expanded(
                  child: GridView.builder(
                    padding: EdgeInsets.zero,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 50.0,
                      crossAxisSpacing: 35.0,
                      childAspectRatio: 1.2,
                    ),
                    itemCount: boxes.length,
                    itemBuilder: (context, index) {
                      final box = boxes[index];
                      return InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (ctx) => screens[index],
                                settings: const RouteSettings(name: "/home")),
                          );
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(35.0),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(35.0),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Image.asset(
                                      box.imagePath,
                                      width: 55,
                                      height: 55,
                                      alignment: Alignment.topLeft,
                                    ),
                                    Center(
                                      child: Container(
                                        alignment: Alignment.center,
                                        child: Text(
                                          box.title,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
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
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
