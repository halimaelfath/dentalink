import 'package:flutter/material.dart';

class DaftarKonsultasiPage extends StatefulWidget {
  const DaftarKonsultasiPage({super.key});

  @override
  State<DaftarKonsultasiPage> createState() => _DaftarKonsultasiPageState();
}

class _DaftarKonsultasiPageState extends State<DaftarKonsultasiPage> {
  String search = "";
  String selectedFilter = "Terbaru";

  List<Map<String, dynamic>> konsultasi = [
    {
      "nama": "Josan Sonjaya",
      "keluhan": "Nyeri pada gigi kiri, susah untuk mengunyah makanan.",
      "tanggal": "Konsultasi dibuat pada 15 Agustus 2025",
    },
    {
      "nama": "Galang Hermawan",
      "keluhan": "Gusi sering berdarah ketika menyikat gigi.",
      "tanggal": "Konsultasi dibuat pada 11 Agustus 2025",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // BACK BUTTON
              Row(
                children: [
                  Icon(Icons.arrow_back, size: 24, color: Color(0xFF2E5AAC)),
                  SizedBox(width: 8),
                  Text(
                    "Kembali",
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2E5AAC),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16),

              // TITLE
              Text(
                "Daftar Konsultasi",
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1D3A6F),
                ),
              ),

              SizedBox(height: 4),

              Text(
                "Daftar Konsultasi pasien Dentalink",
                style: TextStyle(
                  fontFamily: "InstrumentSans",
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),

              SizedBox(height: 20),

              // SEARCH + FILTER
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 55,
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(color: Color(0xFF9EC5FF), width: 2),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search, color: Colors.grey),
                          SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              onChanged: (v) => setState(() => search = v),
                              decoration: InputDecoration(
                                hintText: "Search",
                                hintStyle: TextStyle(
                                  fontFamily: "InstrumentSans",
                                  fontSize: 16,
                                ),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(width: 12),

                  PopupMenuButton<String>(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    onSelected: (v) {
                      setState(() => selectedFilter = v);
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(value: "Terbaru", child: Text("Terbaru")),
                      PopupMenuItem(value: "Terlama", child: Text("Terlama")),
                    ],
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Color(0xFFE7F1FF),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.filter_list,
                        color: Color(0xFF1D3A6F),
                        size: 28,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 24),

              // LIST DATA
              Expanded(
                child: ListView.builder(
                  itemCount: konsultasi.length,
                  itemBuilder: (context, index) {
                    var item = konsultasi[index];

                    bool visible = item["nama"].toLowerCase().contains(
                      search.toLowerCase(),
                    );

                    if (!visible) return SizedBox();

                    return Container(
                      margin: EdgeInsets.only(bottom: 20),
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Color(0xFFFDFDFD),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // FOTO PASIEN (PLACEHOLDER)
                          Container(
                            width: 65,
                            height: 65,
                            decoration: BoxDecoration(
                              color: Color(0xFFE7F1FF),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(
                              Icons.person,
                              size: 40,
                              color: Colors.blue[800],
                            ),
                          ),

                          SizedBox(width: 16),

                          // TEKS INFORMASI
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item["nama"],
                                  style: TextStyle(
                                    fontFamily: "Poppins",
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                SizedBox(height: 6),

                                Text(
                                  item["keluhan"],
                                  style: TextStyle(
                                    fontFamily: "InstrumentSans",
                                    fontSize: 15,
                                    color: Colors.black87,
                                  ),
                                ),

                                SizedBox(height: 12),

                                Row(
                                  children: [
                                    Icon(
                                      Icons.event_note,
                                      size: 20,
                                      color: Color(0xFF1D3A6F),
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      item["tanggal"],
                                      style: TextStyle(
                                        fontFamily: "InstrumentSans",
                                        fontSize: 14,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
