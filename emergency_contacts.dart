import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EmergencyContactsPage extends StatefulWidget {
  const EmergencyContactsPage({super.key});

  @override
  State<EmergencyContactsPage> createState() => _EmergencyContactsPageState();
}

class _EmergencyContactsPageState extends State<EmergencyContactsPage> {
  final TextEditingController phoneController = TextEditingController();
  List<String> contacts = [];

  void addContact() {
    if (phoneController.text.length >= 10) {
      setState(() {
        contacts.add(phoneController.text.trim());
      });
      phoneController.clear();
    }
  }

  Future<void> saveContacts() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection("emergency_contacts")
        .doc(user.uid)
        .set({
      "contacts": contacts,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Contacts saved successfully"))
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Emergency Contacts")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Phone number (with country code)",
                hintText: "919876543210",
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: addContact,
              child: const Text("➕ Add Contact"),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: contacts.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(contacts[index]),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        setState(() {
                          contacts.removeAt(index);
                        });
                      },
                    ),
                  );
                },
              ),
            ),

            ElevatedButton(
              onPressed: saveContacts,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text("💾 Save Contacts"),
            )
          ],
        ),
      ),
    );
  }
}
