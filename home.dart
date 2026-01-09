import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'location_service.dart';
import 'emergency_contacts.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  // 🚨 Save SOS to Firestore (for records)
  Future<void> sendSOS() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        showMessage("❌ User not logged in!");
        return;
      }

      final position = await LocationService.getCurrentLocation();
      if (position == null) {
        showMessage("⚠️ Enable GPS & allow location");
        return;
      }

      await FirebaseFirestore.instance.collection("alerts").add({
        "userId": user.uid,
        "email": user.email,
        "latitude": position.latitude,
        "longitude": position.longitude,
        "timestamp": FieldValue.serverTimestamp(),
      });

      showMessage("🚨 SOS Sent & Logged");

    } catch (e) {
      showMessage("❌ SOS Failed: $e");
    }
  }

  // 📩 WhatsApp SOS → Predefined Contacts
  Future<void> sendWhatsappSOS() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // 🔹 Get saved contacts
      final doc = await FirebaseFirestore.instance
          .collection("emergency_contacts")
          .doc(user.uid)
          .get();

      if (!doc.exists || doc["contacts"].isEmpty) {
        showMessage("❗ Add emergency contacts first");
        return;
      }

      final List<String> contacts = List<String>.from(doc["contacts"]);

      final position = await LocationService.getCurrentLocation();
      if (position == null) {
        showMessage("⚠️ Location unavailable");
        return;
      }

      final message = Uri.encodeComponent(
        "🚨 *SOS ALERT!* 🚨\n"
        "Emergency from: ${user.email}\n"
        "📍 Location:\n"
        "https://maps.google.com/?q=${position.latitude},${position.longitude}\n\n"
        "Please help immediately!\n"
        "— Sent via SheSafe+"
      );

      // 🔁 Send to each saved contact
      for (String number in contacts) {
        final url = "https://wa.me/$number?text=$message";
        await launchUrl(
          Uri.parse(url),
          mode: LaunchMode.externalApplication,
        );
      }

      showMessage("📩 WhatsApp SOS sent to contacts");

    } catch (e) {
      showMessage("❌ WhatsApp SOS failed: $e");
    }
  }

  // 💬 Snackbar Helper
  void showMessage(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF3FB),
      appBar: AppBar(
        title: const Text("SheSafe+ Dashboard"),
        backgroundColor: Colors.pink,
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const Text(
              "Need Help?",
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),

            // 🚨 SOS Button
            ElevatedButton(
              onPressed: sendSOS,
              style: mainButtonStyle(Colors.red),
              child: const Text("🚨 SOS", style: TextStyle(fontSize: 30)),
            ),
            const SizedBox(height: 20),

            // 📩 WhatsApp SOS Button
            ElevatedButton(
              onPressed: sendWhatsappSOS,
              style: mainButtonStyle(Colors.green),
              child: const Text("📩 WhatsApp SOS", style: TextStyle(fontSize: 22)),
            ),
            const SizedBox(height: 20),

            // 📞 Emergency Contacts Button
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const EmergencyContactsPage(),
                  ),
                );
              },
              style: mainButtonStyle(Colors.blue),
              child: const Text("📞 Emergency Contacts", style: TextStyle(fontSize: 22)),
            ),
          ],
        ),
      ),
    );
  }

  ButtonStyle mainButtonStyle(Color color) {
    return ElevatedButton.styleFrom(
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(50),
      ),
    );
  }
}
