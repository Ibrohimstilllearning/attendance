import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

enum MenuOption {deleteAbsen, editAbsen}

class AbsensiPage extends StatefulWidget {
  final String baseUrl;
  AbsensiPage({required this.baseUrl});

  @override
  _AbsensiPageState createState() => _AbsensiPageState();
}

class _AbsensiPageState extends State<AbsensiPage> {
  List absensi = [];
  final _namaController = TextEditingController();
  final _dateController = TextEditingController();
  final _masukController = TextEditingController();
  final _pulangController = TextEditingController();
  final _keteranganController = TextEditingController();


  @override
  void initState() {
    super.initState();
    fetchSiswa();
  }

  // GET METHOD
  Future<void> fetchSiswa() async {
    final response = await http.get(Uri.parse('${widget.baseUrl}/api/absen'));
    if (response.statusCode == 200) {
      setState(() {
        absensi = jsonDecode(response.body);
      });
    }
  }

  Future<void> createSiswa() async {
    final response = await http.post(
      Uri.parse('${widget.baseUrl}/api/absen'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nama': _namaController.text,
        'date': _dateController.text,
        'masuk': _masukController.text,
        'pulang': _pulangController.text,
        'keterangan': _keteranganController.text
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      Navigator.pop(context); // tutup dialog dulu
      Future.delayed(Duration.zero, () {
        fetchSiswa();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Absen berhasil didata')),
        );
        _namaController.clear();
        _dateController.clear();
        _masukController.clear();
        _pulangController.clear();
        _keteranganController.clear();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Absen gagal didata')),
      );
    }
  }

  Future<void> updateAbsen(int id, String nama, String date, String masuk, String pulang, String keterangan) async {
    final response = await http.put(
      Uri.parse('${widget.baseUrl}/api/absen/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nama': nama,
        'date': date,
        'masuk': masuk,
        'pulang': pulang,
        'keterangan': keterangan
      }),
    );

    if (response.statusCode == 200) {
      Navigator.pop(context);
      Future.delayed(Duration.zero, () {
        fetchSiswa();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Absen telah diperbarui')),
        );
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Absen gagal diperbarui')),
      );
    }
  }

  Future<void> deleteAbsen(int id) async {
    final response = await http.delete(Uri.parse('${widget.baseUrl}/api/absen/$id'));
    if (response.statusCode == 200) {
      fetchSiswa();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Absen telah dihapus")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Absen gagal dihapus")),
      );
    }
  }

  void showCreateInputDialog() {
    _namaController.clear();
    _dateController.clear();
    _masukController.clear();
    _pulangController.clear();
    _keteranganController.clear();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              title: Text('Tambah Absen'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: _namaController, decoration: InputDecoration(labelText: 'Nama')),
                    TextField(
                      controller: _dateController,
                      readOnly: true,
                      decoration: InputDecoration(labelText: 'Tanggal (YYYY-MM-DD)', suffixIcon: Icon(Icons.calendar_today)),
                      onTap: () async {
                        DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (pickedDate != null) {
                          String formattedDate = "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
                          dialogSetState(() {
                            _dateController.text = formattedDate;
                          });
                        }
                      },
                    ),
                    TextField(controller: _masukController, decoration: InputDecoration(labelText: 'Jam Masuk (HH:mm)')),
                    TextField(controller: _pulangController, decoration: InputDecoration(labelText: 'Jam Pulang (HH:mm)')),
                    TextField(controller: _keteranganController, decoration: InputDecoration(labelText: 'Keterangan')),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: Text('Batal')),
                ElevatedButton(onPressed: createSiswa, child: Text('Simpan')),
              ],
            );
          },
        );
      },
    );
  }

  void showUpdateInputDialog(Map siswaItem) {
    final TextEditingController namaController = TextEditingController(text: siswaItem['nama']);
    final TextEditingController dateController = TextEditingController(text: siswaItem['date']);
    final TextEditingController masukController = TextEditingController(text: siswaItem['masuk']);
    final TextEditingController pulangController = TextEditingController(text: siswaItem['pulang']);
    final TextEditingController keteranganController = TextEditingController(text: siswaItem['keterangan']);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              title: Text('Edit Absen'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: namaController, decoration: InputDecoration(labelText: 'Nama')),
                    TextField(
                      controller: dateController,
                      readOnly: true,
                      decoration: InputDecoration(labelText: 'Tanggal (YYYY-MM-DD)', suffixIcon: Icon(Icons.calendar_today)),
                      onTap: () async {
                        DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.tryParse(dateController.text) ?? DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (pickedDate != null) {
                          String formattedDate = "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
                          dialogSetState(() {
                            dateController.text = formattedDate;
                          });
                        }
                      },
                    ),
                    TextField(controller: masukController, decoration: InputDecoration(labelText: 'Jam Masuk (HH:mm)')),
                    TextField(controller: pulangController, decoration: InputDecoration(labelText: 'Jam Pulang (HH:mm)')),
                    TextField(controller: keteranganController, decoration: InputDecoration(labelText: 'Keterangan')),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: Text('Batal')),
                ElevatedButton(
                  onPressed: () {
                    updateAbsen(
                      siswaItem['id'],
                      namaController.text,
                      dateController.text,
                      masukController.text,
                      pulangController.text,
                      keteranganController.text,
                    );
                  },
                  child: Text('Update'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/img-start.png', width: 50, height: 50),
            Text(
              'Absensi',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: 20),
            child: Center(
              child: IconButton(
                onPressed: () {
                  showCreateInputDialog();
                },
                style: IconButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  iconSize: 20,
                  padding: EdgeInsets.all(20),
                ),
                icon: Icon(Icons.add),
              ),
            ),
          ),
          Expanded(
            child: absensi.isEmpty
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: absensi.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Text('Nama: ${absensi[index]['nama']}'),
                        subtitle: Text(
                            'Keterangan: ${absensi[index]['keterangan']} | Jadwal: ${absensi[index]['date']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
            
                              Row(
                              children: [
                                Icon(Icons.login, color: Colors.green),
                                Text('${absensi[index]['masuk']}'),
                              ],
                            ),
                            
                            Padding(
                              padding: EdgeInsetsGeometry.symmetric(horizontal: 25),
                              child: Icon(Icons.arrow_right_alt),
                            ),
                            Row(
                              children: [
                                Icon(Icons.logout, color: Colors.red),
                                Text('${absensi[index]['pulang']}'),
                              ],
                            ),
                            PopupMenuButton<MenuOption>(
                              icon: Icon(Icons.more_vert),
                              onSelected: (MenuOption item) {
                                final siswaItem = absensi[index];
                                switch (item) {
                                  case MenuOption.deleteAbsen:
                                    deleteAbsen(siswaItem["id"]);
                                    break;
                                  case MenuOption.editAbsen:
                                  showUpdateInputDialog(siswaItem);
                                  break;
                                }
                              },
                              itemBuilder: (BuildContext context) => <PopupMenuEntry<MenuOption>>[
                                PopupMenuItem<MenuOption>(
                                  value: MenuOption.deleteAbsen,
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete, color: Colors.grey,),
                                      SizedBox(width: 8,),
                                      Text('Delete')
                                    ],
                                  ),
                                ),
                                PopupMenuItem<MenuOption>(
                                  value: MenuOption.editAbsen,
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit, color: Colors.grey,),
                                      SizedBox(width: 8,),
                                      Text('Edit')
                                    ],
                                  ),
                                )
                              ]
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
