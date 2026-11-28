import 'package:flutter/material.dart';

class LogoHeader extends StatelessWidget {
  const LogoHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset('assets/images/logo.png', height: 40),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              "Graha Dental App",
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF515978),
                fontFamily: "InstrumentSans",
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              "DentaLink",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: "Poppins",
                color: Color(0xFF2158A1),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
