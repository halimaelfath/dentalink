import 'package:flutter/material.dart';
import '../models/banner_model.dart';
import '../../features/patient/banner/presentation/pages/banner_show.dart';

class BannerCard extends StatelessWidget {
  final BannerModel data;
  const BannerCard({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell( 
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BannerShowScreen(banner: data),
          ),
        );
      },
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 2,
        clipBehavior: Clip.antiAlias,
        child: Image.network(
          data.imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (c, o, s) => Container(color: Colors.grey),
        ),
      ),
    );
  }
}