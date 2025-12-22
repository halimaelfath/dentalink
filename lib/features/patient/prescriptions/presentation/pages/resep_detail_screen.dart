import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:dentalink/core/constants/resep_model.dart';
import 'package:dentalink/core/utils/resep_saver.dart';

class ResepDetailPage extends StatefulWidget {
  final Resep resep;

  const ResepDetailPage({
    super.key,
    required this.resep,
  });

  @override
  State<ResepDetailPage> createState() => _ResepDetailPageState();
}

class _ResepDetailPageState extends State<ResepDetailPage> {
  final GlobalKey _resepKey = GlobalKey();

  Future<void> _captureAndSave() async {
    try {
      RenderRepaintBoundary boundary =
          _resepKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Gagal mengunduh resep: Data gambar tidak tersedia"),
          ),
        );
        return;
      }
      Uint8List pngBytes = byteData.buffer.asUint8List();
      final msg = await savePrescriptionPng(pngBytes);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal mengunduh resep: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 🔹 Tombol kembali
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Color(0xFF2158A1),
                  ),
                  label: const Text(
                    "Kembali",
                    style: TextStyle(
                      color: Color(0xFF2158A1),
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      fontFamily: 'IstokWeb',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // 🔹 Profil Dokter (SUDAH DISAMAKAN DENGAN KODE ANDA)
              Row(
                children: [
                  // --- KODE FOTO COPY-PASTE DARI RESEP DOKTER PAGE ---
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        color: Colors.blue[50], // Background biru muda
                      ),
                      child: Image.network(
                        // Logika Fallback URL yang sama
                        widget.resep.fotoDokter ??
                            'https://cdn-icons-png.flaticon.com/512/3774/3774299.png',
                        fit: BoxFit.cover,

                        // Loading State
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          );
                        },

                        // Error State
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.person,
                            color: Color(0xFF1F74D9),
                          );
                        },
                      ),
                    ),
                  ),
                  // ----------------------------------------------------

                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.resep.namaDokter,
                        style: const TextStyle(
                          fontFamily: 'InstrumentSans',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        widget.resep.spesialisasi,
                        style: const TextStyle(
                          fontFamily: 'IstokWeb',
                          color: Colors.black54,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20),


              // 🔹 KARTU RESEP (RepaintBoundary)
              RepaintBoundary(
                key: _resepKey,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 25,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.black),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // 🔸 Header Klinik - Informasi dari objek resep
                      Column(
                        children: [
                          Image.asset(
                            'assets/images/logo.png',
                            width: 60,
                            height: 60,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            widget.resep.namaKlinik ?? "Klinik Gigi DentaLink",
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: Color(0xFF2158A1),
                            ),
                          ),
                          Text(
                            widget.resep.alamatKlinik ?? "Alamat Klinik Tidak Tersedia",
                            style: const TextStyle(
                              fontFamily: 'InstrumentSans',
                              fontWeight: FontWeight.w400,
                              fontSize: 12,
                              color: Colors.black,
                            ),
                          ),
                          Text(
                            "Telp. ${widget.resep.teleponKlinik ?? "Nomor Telepon Tidak Tersedia"}",
                            style: const TextStyle(
                              fontFamily: 'InstrumentSans',
                              fontWeight: FontWeight.w400,
                              fontSize: 12,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),
                      const Divider(
                        color: Colors.black,
                        thickness: 1,
                        height: 25,
                      ),

                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "RESEP DOKTER GIGI",
                          style: TextStyle(
                            fontFamily: 'InstrumentSans',
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // 🔸 DETAIL RESEP (AREA ISI OBAT - SUDAH RAPI)
                      DefaultTextStyle(
                        style: const TextStyle(
                          fontFamily: 'InstrumentSans',
                          fontWeight: FontWeight.w500,
                          fontSize: 11,
                          color: Colors.black,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Tanggal : ${widget.resep.tanggal}"),
                            Text("Dokter  : ${widget.resep.namaDokter}"),
                            const SizedBox(height: 20),

                            // --- LOGIKA TAMPILAN OBAT (MENJOROK & ADA "SELAMA") ---
                            if (widget.resep.items.isNotEmpty)
                              ...widget.resep.items.map((item) {
                                return Padding(
                                  // Menjorok ke kanan (left: 15.0)
                                  padding: const EdgeInsets.only(
                                      bottom: 15.0, left: 15.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Baris 1: R/ Nama Obat + Dosis
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const SizedBox(
                                            width: 30, // Kolom R/
                                            child: Text(
                                              "R/",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              "${item.medicationName} ${item.dosage}",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),

                                      // Baris 2: S/ Frekuensi (Menjorok)
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const SizedBox(
                                              width: 30), // Spasi Indentasi

                                          const SizedBox(
                                            width: 30, // Kolom S/
                                            child: Text(
                                              "S/",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            // SUDAH ADA KATA "SELAMA"
                                            child: Text(
                                              item.duration.isNotEmpty
                                                  ? "${item.frequency} selama ${item.duration}"
                                                  : item.frequency,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              })
                            else
                              // Fallback
                              ...widget.resep.isiResep
                                  .split('\n')
                                  .map((line) => Text(line))
                                  ,
                            // ---------------------------

                            const SizedBox(height: 15),
                            const Divider(
                                thickness: 0.5, color: Colors.grey),
                            const SizedBox(height: 10),

                            Text("Nama   : ${widget.resep.namaPasien}"),
                            Text("Usia   : ${widget.resep.usiaPasien}"),
                            Text("Alamat : ${widget.resep.alamatPasien}"),
                            const SizedBox(height: 25),

                            // Tanggal di kanan bawah
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                  "Semarang, ${widget.resep.tanggal.split(' ')[0]}"),
                            ),

                            const SizedBox(height: 20),

                            // Tanda Tangan & Nama Dokter
                            Align(
                              alignment: Alignment.centerRight,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if (widget.resep.tandaTanganDokter.isNotEmpty)
                                    Image.network(
                                      widget.resep.tandaTanganDokter,
                                      width: 120,
                                      height: 70,
                                      fit: BoxFit.contain,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return const SizedBox(
                                          width: 120,
                                          height: 70,
                                        );
                                      },
                                    )
                                  else
                                    const SizedBox(
                                      width: 120,
                                      height: 70,
                                    ),

                                  const SizedBox(height: 7),
                                  Text(
                                    widget.resep.namaDokter,
                                    style: const TextStyle(
                                      fontFamily: 'InstrumentSans',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // 🔹 Tombol Unduh Resep
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2158A1),
                  minimumSize: const Size(double.infinity, 45),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _captureAndSave,
                child: const Text(
                  "Unduh Resep Digital",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'InstrumentSans',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}