// // import 'package:campus_catalogue/constants/colors.dart';
// // import 'package:flutter/material.dart';

// // class FoundScreen extends StatefulWidget {
// //   final String value;
// //   final Function() screenClose;
// //   const FoundScreen({Key? key, required this.value, required this.screenClose})
// //       : super(key: key);

// //   @override
// //   State<FoundScreen> createState() => _FoundScreenState();
// // }

// // class _FoundScreenState extends State<FoundScreen> {
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         leading: Builder(
// //           builder: (BuildContext context) {
// //             return RotatedBox(
// //               quarterTurns: 0,
// //               child: IconButton(
// //                 icon: Icon(Icons.arrow_back_ios_new_rounded,
// //                     color: AppColors.backgroundOrange),
// //                 onPressed: () => Navigator.pop(context, false),
// //               ),
// //             );
// //           },
// //         ),
// //         title: Text("Result",
// //             style: TextStyle(
// //                 fontSize: 18,
// //                 fontWeight: FontWeight.w600,
// //                 color: AppColors.backgroundOrange)),
// //         backgroundColor: AppColors.backgroundYellow,
// //       ),
// //       body: Center(
// //         child: Padding(
// //           padding: EdgeInsets.all(20),
// //           child: Column(
// //             mainAxisSize: MainAxisSize.min,
// //             children: [
// //               Text(
// //                 "Result: ",
// //                 style: TextStyle(fontSize: 20),
// //               ),
// //               SizedBox(height: 20),
// //               Text(widget.value, style: TextStyle(fontSize: 16))
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }

// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:campus_catalogue/constants/colors.dart';

// class FoundScreen extends StatefulWidget {
//   final String value; // Raw QR data (in JSON string format)
//   final Function() screenClose;

//   const FoundScreen({
//     Key? key,
//     required this.value,
//     required this.screenClose,
//   }) : super(key: key);

//   @override
//   State<FoundScreen> createState() => _FoundScreenState();
// }

// class _FoundScreenState extends State<FoundScreen> {
//   late Map<String, dynamic> decodedData;

//   @override
//   void initState() {
//     super.initState();
//     decodedData =
//         jsonDecode(widget.value); // Decode QR data to get orders and order_id
//   }

//   @override
//   Widget build(BuildContext context) {
//     List orders = decodedData['orders'] ?? [];
//     // String orderId = decodedData['order_id'] ?? 'No Order ID';

//     return Scaffold(
//       appBar: AppBar(
//         leading: Builder(
//           builder: (BuildContext context) {
//             return RotatedBox(
//               quarterTurns: 0,
//               child: IconButton(
//                 icon: Icon(Icons.arrow_back_ios_new_rounded,
//                     color: AppColors.backgroundOrange),
//                 onPressed: () => Navigator.pop(context, false),
//               ),
//             );
//           },
//         ),
//         title: Text("Result",
//             style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.backgroundOrange)),
//         backgroundColor: AppColors.backgroundYellow,
//       ),
//       body: Center(
//         child: Padding(
//           padding: EdgeInsets.all(20),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // Text(
//               //   "Order ID: $orderId",
//               //   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//               // ),
//               SizedBox(height: 20),
//               Text("Orders:", style: TextStyle(fontSize: 16)),
//               SizedBox(height: 10),
//               // Use ListView to display orders with images
//               Expanded(
//                 child: ListView.builder(
//                   itemCount: orders.length,
//                   itemBuilder: (context, index) {
//                     final order = orders[index];
//                     final imgUrl = order['img'] ?? ''; // Get img URL from order
//                     return Card(
//                       margin: EdgeInsets.symmetric(vertical: 5),
//                       elevation: 4,
//                       child: Padding(
//                         padding: const EdgeInsets.all(8.0),
//                         child: Row(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             imgUrl.isNotEmpty
//                                 ? Container(
//                                     width:
//                                         150, // Adjust width to make image larger
//                                     height:
//                                         150, // Adjust height to make image larger
//                                     child: Image.network(
//                                       imgUrl,
//                                       fit: BoxFit
//                                           .cover, // Ensure the image fits within the given space
//                                     ),
//                                   )
//                                 : SizedBox(), // Show image if available
//                             SizedBox(width: 10),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text("Name: ${order['order_name']}"),
//                                   SizedBox(height: 5),
//                                   Text("Count: ${order['count']}"),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//               SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: widget.screenClose,
//                 child: Text("Close"),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColors.backgroundOrange,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:campus_catalogue/constants/colors.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FoundScreen extends StatefulWidget {
  final String value; // Raw QR data (in JSON string format)
  final Function()
      screenClose; // Function to close the screen and delete QR code

  const FoundScreen({
    Key? key,
    required this.value,
    required this.screenClose,
  }) : super(key: key);

  @override
  State<FoundScreen> createState() => _FoundScreenState();
}

class _FoundScreenState extends State<FoundScreen> {
  late Map<String, dynamic> decodedData;

  @override
  void initState() {
    super.initState();
    decodedData =
        jsonDecode(widget.value); // Decode QR data to get orders and order_id
  }

// Hàm xóa ảnh QR từ Firebase Storage
  Future<void> _deleteQRCode(String buyerId) async {
    try {
      // Đường dẫn tới tệp ảnh QR từ Firebase Storage
      final qrImagePath = 'qr_code/$buyerId/orders.png';

      // Log đường dẫn để kiểm tra
      print("Deleting QR image at: $qrImagePath");

      // Kiểm tra tồn tại của file trước khi xoá
      final ref = FirebaseStorage.instance.ref().child(qrImagePath);
      final exists =
          await ref.getMetadata().then((_) => true).catchError((_) => false);

      if (exists) {
        // Xoá ảnh QR
        await ref.delete();
        print("QR code image deleted successfully.");

        // Hiển thị thông báo xóa thành công
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("QR code image deleted successfully."),
            duration: Duration(seconds: 2), // Thời gian hiển thị thông báo
          ),
        );
      } else {
        print("QR image does not exist at the specified path.");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("QR code image not found."),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print("Error deleting QR code image: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error deleting QR code image."),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    List orders = decodedData['orders'] ?? [];
    String buyerId = decodedData['buyer_id'] ?? ''; // Get buyer ID from QR data

    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (BuildContext context) {
            return RotatedBox(
              quarterTurns: 0,
              child: IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded,
                    color: AppColors.backgroundOrange),
                onPressed: () => Navigator.pop(context, false),
              ),
            );
          },
        ),
        title: Text("Result",
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.backgroundOrange)),
        backgroundColor: AppColors.backgroundYellow,
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 20),
              Text("Orders:", style: TextStyle(fontSize: 16)),
              SizedBox(height: 10),
              // Use ListView to display orders with images
              Expanded(
                child: ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    final imgUrl = order['img'] ?? ''; // Get img URL from order
                    return Card(
                      margin: EdgeInsets.symmetric(vertical: 5),
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            imgUrl.isNotEmpty
                                ? Container(
                                    width:
                                        150, // Adjust width to make image larger
                                    height:
                                        150, // Adjust height to make image larger
                                    child: Image.network(
                                      imgUrl,
                                      fit: BoxFit
                                          .cover, // Ensure the image fits within the given space
                                    ),
                                  )
                                : SizedBox(), // Show image if available
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Name: ${order['order_name']}"),
                                  SizedBox(height: 5),
                                  Text("Count: ${order['count']}"),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  // Xoá ảnh QR sau khi đóng màn hình
                  _deleteQRCode(buyerId);

                  // Gọi hàm đóng màn hình
                  widget.screenClose();
                },
                child: Text("Close"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.backgroundOrange,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
