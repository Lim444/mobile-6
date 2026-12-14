
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _todoController = TextEditingController();
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  // Menambahkan tugas
  void _tambahTugas() async {
    final user = _auth.currentUser;

    if (user != null && _todoController.text.trim().isNotEmpty) {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('todos')
          .add({
        'task': _todoController.text.trim(),
        'createdAt': Timestamp.now(),
        'isDone': false,
      });

      _todoController.clear();
    }
  }

  // Menghapus tugas
  void _hapusTugas(String docId) async {
    final user = _auth.currentUser;

    if (user != null) {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('todos')
          .doc(docId)
          .delete();
    }
  }

  // Mengubah status tugas
  void _ubahStatus(String docId, bool status) async {
    final user = _auth.currentUser;

    if (user != null) {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('todos')
          .doc(docId)
          .update({
        'isDone': status,
      });
    }
  }

  @override
  void dispose() {
    _todoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser!;

    return Scaffold(
      appBar: AppBar(
        leading: Icon(Icons.assignment),
        title: Text('Daftar Tugas Anda'),
        actions: [
          IconButton(
            onPressed: () => _auth.signOut(),
            icon: Icon(Icons.logout, color: Colors.red),
          )
        ],
      ),

      body: Padding(
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Header
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.blue,
              ),
              child: ListTile(
                leading: Icon(Icons.assignment, size: 30),
                title: Text(
                  'Kelola Tugasmu',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                subtitle: Text(
                  'Catat Supaya Inget Tugas Anda',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),

            SizedBox(height: 10),

            // Input tugas
            Card(
              color: Colors.blue,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _todoController,
                        decoration: InputDecoration(
                          hintText: 'Masukkan Tugas Anda',
                          border: InputBorder.none,
                          prefixIcon: Icon(Icons.edit, size: 25),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _tambahTugas,
                      icon: Icon(Icons.add_circle, size: 25),
                    )
                  ],
                ),
              ),
            ),

            SizedBox(height: 15),

            Text(
              'Daftar Tugas',
              style: TextStyle(fontSize: 30),
            ),

            SizedBox(height: 15),

            // Daftar tugas dari Firestore
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('users')
                    .doc(user.uid)
                    .collection('todos')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),

                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Text('Belum Ada Tugas'),
                    );
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: docs.length,

                    itemBuilder: (context, index) {
                      final doc = docs[index];

                      final String task = doc['task'];
                      final bool isDone =
                          doc.data() is Map &&
                          (doc.data() as Map).containsKey('isDone')
                              ? doc['isDone']
                              : false;

                      return Card(
                        child: ListTile(
                          leading: Checkbox(
                            value: isDone,
                            onChanged: (value) {
                              _ubahStatus(
                                doc.id,
                                value ?? false,
                              );
                            },
                          ),

                          title: Text(
                            task,
                            style: TextStyle(
                              decoration: isDone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: isDone
                                  ? Colors.grey
                                  : Colors.black,
                            ),
                          ),

                          subtitle: Text(
                            isDone ? 'Tugas Selesai' : 'Belum Selesai',
                          ),

                          trailing: IconButton(
                            icon: Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: () {
                              _hapusTugas(doc.id);
                            },
                          ),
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
