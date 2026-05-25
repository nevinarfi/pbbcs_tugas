import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final dataController = TextEditingController();

  final firestore = FirebaseFirestore.instance;

  Future<void> addData() async {

    final user = FirebaseAuth.instance.currentUser;

    await firestore.collection("notes").add({
      "text": dataController.text,
      "email": user!.email,
      "createdAt": Timestamp.now(),
    });

    dataController.clear();

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Home"),
        actions: [

          IconButton(
            onPressed: () {
              FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout),
          )

        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            TextField(
              controller: dataController,
              decoration: const InputDecoration(
                labelText: "Input Data",
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: addData,
              child: const Text("Simpan"),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: StreamBuilder(
                stream: firestore
                    .collection("notes")
                    .orderBy("createdAt", descending: true)
                    .snapshots(),

                builder: (context, snapshot) {

                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: docs.length,

                    itemBuilder: (context, index) {

                      return Card(
                        child: ListTile(
                          title: Text(docs[index]["text"]),
                          subtitle: Text(docs[index]["email"]),
                        ),
                      );

                    },
                  );

                },
              ),
            )

          ],
        ),
      ),
    );
  }
}