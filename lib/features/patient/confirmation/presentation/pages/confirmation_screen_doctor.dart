import 'package:flutter/material.dart';
import 'package:dentalink/core/models/user.dart';
import 'package:dentalink/core/constants/colors.dart';
// Import Chat Screen so we can navigate directly to it
import 'package:dentalink/features/patient/chat/presentation/pages/chat_screen.dart';

/// Function to show the Confirmation Bottom Sheet
void showConfirmationDoctorSheet(BuildContext context, User doctor) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
    ),
    backgroundColor: Colors.white,
    builder: (BuildContext context) {
      return Padding(
        // Responsive padding for keyboard/system UI
        padding: EdgeInsets.fromLTRB(24.0, 32.0, 24.0, MediaQuery.of(context).viewInsets.bottom + 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // --- 1. ICON CHAT GRADIENT ---
            Container(
              padding: const EdgeInsets.all(8),
              child: ShaderMask(
                shaderCallback: (Rect bounds) {
                  return const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.darkBlue, AppColors.lightBlue],
                  ).createShader(bounds);
                },
                blendMode: BlendMode.srcIn,
                child: const Icon(
                  Icons.chat_rounded,
                  size: 80,
                  color: Colors.white,
                ),
              ),
            ),
            
            const SizedBox(height: 24.0),

            // --- 2. QUESTION TEXT ---
            const Text(
              'Apakah Anda Yakin Ingin\nKonsultasi dengan Dokter Ini?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'InstrumentSans',
                color: Colors.black,
                height: 1.2,
              ),
            ),

            const SizedBox(height: 32.0),

            // --- 3. BUTTON "IYA, LANJUTKAN" (DIRECT TO CHAT) ---
            Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.darkBlue, AppColors.lightBlue],
                ),
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: ElevatedButton(
                style: ButtonStyle(
                  elevation: MaterialStateProperty.all(0),
                  shape: MaterialStateProperty.all(
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                  ),
                  backgroundColor: MaterialStateProperty.all(Colors.transparent),
                  shadowColor: MaterialStateProperty.all(Colors.transparent),
                  foregroundColor: MaterialStateProperty.all(Colors.white),
                  overlayColor: MaterialStateProperty.resolveWith<Color?>((Set<MaterialState> states) {
                    if (states.contains(MaterialState.pressed)) return Colors.white.withOpacity(0.2);
                    return null;
                  }),
                ),
                onPressed: () {
                  Navigator.of(context).pop(); // Close the Popup
                  
                  // --- NAVIGATE DIRECTLY TO CHAT ROOM ---
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(
                        doctorId: doctor.id,
                        doctorName: doctor.name ?? 'Dokter',
                        doctorRole: doctor.specialization ?? 'Spesialis',
                        doctorAvatar: doctor.avatar ?? 'assets/images/ava.jpg',
                        isOnline: doctor.isOnline ?? false,
                      ),
                    ),
                  );
                },
                child: const Text(
                  'Iya, lanjutkan',
                  style: TextStyle(
                    fontFamily: 'InstrumentSans',
                    fontSize: 15,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12.0),

            // --- 4. BUTTON "TIDAK, KEMBALI" ---
            SizedBox(
              width: double.infinity,
              height: 50,
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close Popup
                },
                style: ButtonStyle(
                  shape: MaterialStateProperty.all(
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                  ),
                  foregroundColor: MaterialStateProperty.resolveWith<Color>((Set<MaterialState> states) {
                    if (states.contains(MaterialState.hovered) || states.contains(MaterialState.pressed)) {
                      return AppColors.darkBlue;
                    }
                    return AppColors.lightBlue;
                  }),
                  overlayColor: MaterialStateProperty.resolveWith<Color?>((Set<MaterialState> states) {
                    if (states.contains(MaterialState.hovered)) return AppColors.lightBlue.withOpacity(0.05);
                    return null;
                  }),
                ),
                child: const Text(
                  'Tidak, kembali',
                  style: TextStyle(
                    fontFamily: 'InstrumentSans',
                    fontSize: 15,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 10.0),
          ],
        ),
      );
    },
  );
}