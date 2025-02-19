import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// The HomeScreen with two options.
class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:const Text("Event Manager"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              child: const Text("Create New Event"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CreateEventScreen()),
                );
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              child:const Text("Manage Events"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ManageEventsScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// The screen to create a new event.
class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  _CreateEventScreenState createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  String _name = "";
  String _location = "";
  DateTime? _selectedDateTime;

  // Pick both date and time.
  Future<void> _pickDateTime() async {
    DateTime now = DateTime.now();
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (date == null) return;

    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (time == null) return;

    setState(() {
      _selectedDateTime = DateTime(
          date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  // Save event data to Firestore.
  Future<void> _saveEvent() async {
    if (_formKey.currentState?.validate() != true || _selectedDateTime == null) {
      // Optionally show a message if date/time is not selected.
      return;
    }
    _formKey.currentState!.save();
    await FirebaseFirestore.instance.collection('Offline-Events').add({
      'name': _name,
      'location': _location,
      'datetime': _selectedDateTime,
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    String dateTimeText = _selectedDateTime == null
        ? "Select Date & Time"
        : DateFormat.yMMMd().add_jm().format(_selectedDateTime!);
    return Scaffold(
      appBar: AppBar(
        title:const  Text("Create New Event"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Event Name'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Please enter event name' : null,
                onSaved: (value) => _name = value!,
              ),
              TextFormField(
                decoration:const InputDecoration(labelText: 'Location'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Please enter location' : null,
                onSaved: (value) => _location = value!,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _pickDateTime,
                child: Text(dateTimeText),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveEvent,
                child: const Text("Save Event"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Screen to manage (list) events.
class ManageEventsScreen extends StatelessWidget {
  const ManageEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Events"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('Offline-Events').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          var docs = snapshot.data!.docs;
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var doc = docs[index];
              return ListTile(
                title: Text(doc['name']),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EventDetailsScreen(eventDoc: doc),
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

// Screen to display event details with options to modify or delete.
class EventDetailsScreen extends StatefulWidget {
  final QueryDocumentSnapshot eventDoc;
  const EventDetailsScreen({super.key, required this.eventDoc});

  @override
  _EventDetailsScreenState createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  bool isEditing = false;
  late TextEditingController _nameController;
  late TextEditingController _locationController;
  DateTime? _selectedDateTime;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.eventDoc['name']);
    _locationController = TextEditingController(text: widget.eventDoc['location']);
    // Convert Firestore Timestamp to DateTime.
    Timestamp ts = widget.eventDoc['datetime'] as Timestamp;
    _selectedDateTime = ts.toDate();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // Allow picking a new date/time when editing.
  Future<void> _pickDateTime() async {
    DateTime now = DateTime.now();
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime ?? now,
      firstDate: now.subtract(Duration(days: 365)),
      lastDate: now.add(Duration(days: 365 * 5)),
    );
    if (date == null) return;

    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime ?? now),
    );
    if (time == null) return;

    setState(() {
      _selectedDateTime = DateTime(
          date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  // Update event in Firestore.
  Future<void> _updateEvent() async {
    await FirebaseFirestore.instance
        .collection('Offline-Events')
        .doc(widget.eventDoc.id)
        .update({
      'name': _nameController.text,
      'location': _locationController.text,
      'datetime': _selectedDateTime,
    });
    setState(() {
      isEditing = false;
    });
  }

  // Delete event from Firestore.
  Future<void> _deleteEvent() async {
    await FirebaseFirestore.instance
        .collection('Offline-Events')
        .doc(widget.eventDoc.id)
        .delete();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    String dateTimeText = _selectedDateTime == null
        ? "Select Date & Time"
        : DateFormat.yMMMd().add_jm().format(_selectedDateTime!);

    return Scaffold(
      appBar: AppBar(title: Text("Event Details")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isEditing
                ? TextField(
                    controller: _nameController,
                    decoration: InputDecoration(labelText: 'Event Name'),
                  )
                : Text("Name: ${_nameController.text}",
                    style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            isEditing
                ? TextField(
                    controller: _locationController,
                    decoration: InputDecoration(labelText: 'Location'),
                  )
                : Text("Location: ${_locationController.text}",
                    style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            isEditing
                ? Row(
                    children: [
                      ElevatedButton(
                        onPressed: _pickDateTime,
                        child: Text(dateTimeText),
                      ),
                    ],
                  )
                : Text("Date & Time: $dateTimeText",
                    style: TextStyle(fontSize: 18)),
            SizedBox(height: 20),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    if (isEditing) {
                      // Save modifications.
                      _updateEvent();
                    } else {
                      setState(() {
                        isEditing = true;
                      });
                    }
                  },
                  child: Text(isEditing ? "Save" : "Modify"),
                ),
                SizedBox(width: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: () {
                    // Confirm deletion.
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text("Delete Event"),
                        content: Text(
                            "Are you sure you want to delete this event?"),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text("Cancel")),
                          TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                _deleteEvent();
                              },
                              child: Text("Delete",
                                  style: TextStyle(color: Colors.red))),
                        ],
                      ),
                    );
                  },
                  child: Text("Delete"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
