import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final judulController = TextEditingController();
  final ceritaController = TextEditingController();

  final box = Hive.box("Catatan Harian");

  bool isEdit = false;
  int selectedIndex = -1;

  void simpanData() {
    String judul = judulController.text.trim();
    String cerita = ceritaController.text.trim();

    if (judul.isEmpty || cerita.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Judul dan Cerita wajib diisi")),
      );
      return;
    }

    Map<String, dynamic> data = {'judul': judul, 'cerita': cerita};

    if (isEdit) {
      box.putAt(selectedIndex, data);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Catatan ini berhasil diupdate")),
      );
    } else {
      box.add(data);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Catatan ini berhasil disimpan")),
      );
    }

    clearform();
    setState(() {}); // refresh UI setelah disimpan atau update data
  }

  void editData(int index) {
    var data = box.getAt(index);
    judulController.text = data['judul'];
    ceritaController.text = data['cerita'];

    isEdit = true;
    selectedIndex = index;

    setState(() {});
  }

  void hapusData(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Konfirmasi'),
          content: const Text('Yakin ingin hapus catatan ini?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Batal'),
            ),

            ElevatedButton(
              onPressed: () {
                box.deleteAt(index);
                Navigator.pop(context);
                setState(() {});

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Catatan berhasil dihapus')),
                );
              },
              child: const Text('Hapus'),
            ), // ElevatedButton
          ],
        ); // AlertDialog
      },
    );
  }

  void clearform() {
    judulController.clear();
    ceritaController.clear();

    isEdit = false;
    selectedIndex = -1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Catatan Harian ku")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 10),

            TextField(
              controller: judulController,
              decoration: const InputDecoration(
                labelText: "Judul",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),
            TextField(
              controller: ceritaController,
              decoration: const InputDecoration(
                labelText: "Cerita",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: simpanData,
                child: Text(isEdit ? "Update" : "Simpan"),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ValueListenableBuilder(
                valueListenable: box.listenable(),
                builder: (context, value, child) {
                  if (box.isEmpty) {
                    return const Center(child: Text("Belum ada catatan"));
                  }

                  return ListView.builder(
                    itemCount: box.length,
                    itemBuilder: (context, index) {
                      var data = box.getAt(index);
                      return Card(
                        child: ListTile(
                          title: Text(data['judul']),
                          subtitle: Text(data['cerita']),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () {
                                  editData(index);
                                },
                              ),

                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () {
                                  hapusData(index);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
