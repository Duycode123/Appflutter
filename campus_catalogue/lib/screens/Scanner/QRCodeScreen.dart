import 'package:campus_catalogue/constants/colors.dart';
import 'package:campus_catalogue/screens/home_screen.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart'; // Import to cache images from the internet

class QRCodeScreen extends StatelessWidget {
  final String
      buyerId; // Receive buyer ID from the widget or another data source

  QRCodeScreen({required this.buyerId});

  @override
  Widget build(BuildContext context) {
    // Path to the QR image in Firebase Storage
    final String qrImageUrl =
        'https://firebasestorage.googleapis.com/v0/b/campuspro-cabab.appspot.com/o/qr_code%2F$buyerId%2Forders.png?alt=media';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.backgroundOrange,
          ),
        ),
        backgroundColor: AppColors.backgroundYellow,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'QR Code ',
          style: TextStyle(color: AppColors.backgroundOrange),
        ),
      ),
      body: Center(
        child: FutureBuilder(
          future: _loadQRCodeImage(
              qrImageUrl), // Method to load the QR image from Firebase Storage
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return CircularProgressIndicator();
            } else if (snapshot.hasError) {
              return Text(
                'You don\'t have a QR code image available.',
                style: TextStyle(fontSize: 18, color: Colors.red),
                textAlign: TextAlign.center,
              );
            } else {
              return CachedNetworkImage(
                imageUrl:
                    qrImageUrl, // URL of the QR image from Firebase Storage
                placeholder: (context, url) => CircularProgressIndicator(),
                errorWidget: (context, url, error) => Icon(Icons.error),
                height: 350.0,
                width: 350.0,
                fit: BoxFit.cover,
              );
            }
          },
        ),
      ),
    );
  }

  Future<void> _loadQRCodeImage(String imageUrl) async {
    // Try to load the image from Firebase Storage (this can be used to check if the image exists)
    try {
      final storageRef = FirebaseStorage.instance.refFromURL(imageUrl);
      await storageRef.getDownloadURL();
    } catch (e) {
      throw 'Error loading image: $e';
    }
  }
}
