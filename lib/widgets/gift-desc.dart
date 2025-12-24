import 'package:flutter/material.dart';
 
class DonationDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  // Bottle image and size
                  Image.network(
                    'https://your-server.com/bottle.png', // Upload and link your image
                    width: isMobile ? 100 : 150,
                  ),
                  const SizedBox(height: 8),
                  const Text("330 ML", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                  // Text Block
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      "Select the Holy Places where the guests of Guests and Pilgrims need your help",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                  ),

                  // Location Buttons
                  ...["MAKKAH PROVINCE", "MAKKAH CITY", "MADINAH CITY"].map((loc) {
                    return ListTile(
                      leading: Icon(Icons.check_box, color: Colors.teal),
                      title: Text(loc, style: const TextStyle(fontWeight: FontWeight.bold)),
                    );
                  }),

                  // Donation Options
                  const Divider(),
                  _buildDonationRow("330MLx40", "7.00 USD", "01"),
                  _buildDonationRow("330MLx20", "3.50 USD", "01"),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDonationRow(String label, String price, String qty) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text("Price: $price"),
        Text("Qty: $qty"),
        Icon(Icons.shopping_cart, color: Colors.teal),
      ],
    );
  }
}
