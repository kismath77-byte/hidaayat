import 'package:flutter/material.dart';
import 'package:hidaayat/styles/textstyle.dart';

class WaterDonationPage extends StatefulWidget {
  @override
  _WaterDonationPageState createState() => _WaterDonationPageState();
}

class _WaterDonationPageState extends State<WaterDonationPage> {
  List<bool> selectedLocations = [true, true, true];
  int qty40 = 1;
  int qty20 = 1;

  double get totalPrice => (qty40 * 7.00) + (qty20 * 3.50);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final bool isWide = width > 700;
        final double fontSize = width < 500 ? 14 : 16;
        final double padding = width < 500 ? 8 : 16;
        final double imageHeight = width < 500 ? 150 : 250;

        return SingleChildScrollView(
          // padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flex(
                direction: isWide ? Axis.horizontal : Axis.vertical,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Image.asset(
                        'assets/images/gift-watar.png',
                        height: imageHeight,
                      ),
                      SizedBox(height: 8),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.teal,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "330 ML",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: fontSize,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: isWide ? 24 : 0, height: isWide ? 0 : 24),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(padding),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.teal),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Text(
                            "Select the Holy Places where the guests and Pilgrims need your help",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: fontSize,
                            ),
                          ),
                          SizedBox(height: 16),
                          ...[
                            "MAKKAH PROVINCE",
                            "MAKKAH CITY",
                            "MADINAH CITY",
                          ].asMap().entries.map((entry) {
                            int idx = entry.key;
                            String location = entry.value;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.teal.shade600,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        location,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: fontSize,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Checkbox(
                                    value: selectedLocations[idx],
                                    onChanged: (val) {
                                      setState(() {
                                        selectedLocations[idx] = val!;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24),
              _buildPackRow(
                "330MLx40",
                7.00,
                qty40,
                (val) => setState(() => qty40 = val),
                fontSize,
              ),
              SizedBox(height: 16),
              _buildPackRow(
                "330MLx20",
                3.50,
                qty20,
                (val) => setState(() => qty20 = val),
                fontSize,
              ),
              SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(padding),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.teal.shade200),
                ),
                child: Text(
                  "Total: \$${totalPrice.toStringAsFixed(2)} USD",
                  style: TextStyle(
                    fontSize: fontSize + 2,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal.shade900,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 16),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Donation submitted!")),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    textStyle: TextStyle(fontSize: fontSize),
                    backgroundColor: Colors.teal,
                  ),
                  child: Text(
                    "Submit Donation",
                    style: textStyle(
                      fontsize: 13,
                      fontColor: Colors.white,
                      bold: true,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPackRow(
    String label,
    double price,
    int qty,
    ValueChanged<int> onQtyChange,
    double fontSize,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.teal.shade800,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              label,
              style: TextStyle(color: Colors.white, fontSize: fontSize),
            ),
          ),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.teal),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              "Price: \$${price.toStringAsFixed(2)}",
              style: TextStyle(fontSize: fontSize),
            ),
          ),
          DropdownButton<int>(
            value: qty,
            items:
                List.generate(10, (index) => index + 1)
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(
                          "Qty: $e",
                          style: TextStyle(fontSize: fontSize),
                        ),
                      ),
                    )
                    .toList(),
            onChanged: (val) {
              if (val != null) onQtyChange(val);
            },
          ),
          IconButton(
            icon: Icon(Icons.add_shopping_cart, color: Colors.teal),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$label added to cart.'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
