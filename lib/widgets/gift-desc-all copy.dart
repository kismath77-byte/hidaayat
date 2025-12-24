import 'package:flutter/material.dart';
import 'package:hidaayat/styles/textstyle.dart';
import 'package:wx_text/wx_text.dart';

import '../pages/checkout.dart';
import 'quantity-selector.dart';

class ProductDescription extends StatefulWidget {
  Map<String, dynamic> product;
  // final String imgpath;
  // final String title;
  ProductDescription({
    super.key,
    // required this.imgpath,
    // required this.title,
    required this.product,
  });

  @override
  // ignore: no_logic_in_create_state
  State<ProductDescription> createState() => _ProductDescriptionState(product);
}

class _ProductDescriptionState extends State<ProductDescription> {
  Map<String, dynamic> product;
  // final String imgpath;
  // final String title;
  _ProductDescriptionState(this.product);
  List<bool> selectedLocations = [false, false, false];
  int qty40 = 1;
  int qty20 = 1;
  double qty20Rate = 3.50;
  double qty40Rate = 7.0;
  double qty20Total = 0.0;
  double qty40Total = 0.0;

  List<Map<String, dynamic>> lstSelctedLoc = [
    // {
    //   'id': 0,
    //   'title': "330MLx20",
    //   'qty': 0,
    //   'rate': 3.50,
    //   'location': [false, false, false],
    // },
    // {
    //   'id': 1,
    //   'title': "330MLx40",
    //   'qty': 0,
    //   'rate': 7.0,
    //   'loaction': [false, false, false],
    // },
  ];

  double totalPrice = 0.0; //(qty40 * qty40Rate) + (qty20 * qty20Rate);

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    print(product);
    setState(() {
      lstSelctedLoc = product['details'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final bool isWide = width > 700;
        final double fontSize = width < 500 ? 8 : 10;
        final double padding = width < 500 ? 5 : 8;
        final double imageHeight = width < 500 ? 130 : 180;

        return Scaffold(
          appBar: AppBar(
            leading: Text(""),
            title: Row(
              children: [
                Expanded(
                  child: WxAnimatedText(
                    duration: const Duration(milliseconds: 2500),
                    transition: WxAnimatedText.shimmer(
                      colors: [
                        Colors.black87,
                        Colors.red,
                        Colors.amber,
                        Colors.black87,
                        Colors.black87,
                      ],
                      stops: [0.0, 0.35, 0.5, 0.65, 1.0],
                    ),
                    child: WxText.bodyLarge(
                      product['title'].toString(),
                      textAlign: TextAlign.center,
                      style: textStyle(
                        fontsize: 16,
                        fontColor: Color.fromARGB(255, 54, 54, 54),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close, color: Colors.red.shade700, size: 35),
                ),
              ],
            ),
          ),
          body: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    image_desc(
                      imageHeight,
                      fontSize,
                      product['image'].toString(),
                    ),
                    product_details(padding, fontSize),
                  ],
                ),
                //vxcvxcvcxvxvxvxc
                // SizedBox(height: 24),
                Divider(height: 3),
                Column(
                  children: List.generate(
                    lstSelctedLoc.length,
                    (index) => _buildPackRow(
                      lstSelctedLoc[index]['title'],
                      lstSelctedLoc[index]['rate'],
                      lstSelctedLoc[index]['qty'],
                      (val) =>
                          setState(() => lstSelctedLoc[index]['qty'] = val),
                      fontSize,
                    ),
                  ),
                ),

                // _buildPackRow(
                //   "330MLx40",
                //   qty40Rate,
                //   qty40,
                //   (val) => setState(() => qty40 = val),
                //   fontSize,
                // ),
                // SizedBox(height: 16),
                // _buildPackRow(
                //   "330MLx20",
                //   qty20Rate,
                //   qty20,
                //   (val) => setState(() => qty20 = val),
                //   fontSize,
                // ),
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
                    onPressed: () async {
                      _showGiftDialog(context, 'fDFDFDFDF');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Donation submitted!")),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      textStyle: TextStyle(fontSize: fontSize),
                      backgroundColor: Colors.teal,
                    ),
                    child: Text("Submit Donation"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showGiftDialog(BuildContext context, String title) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "GiftDialog",
      transitionDuration: Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 600, // 👈 Limit width
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
            child: Material(
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: CheckoutDialog(), // 👈 Your custom widget
            ),
            // child: Scaffold(
            //   backgroundColor: Colors.white,
            //   body: ProductDescription(),
            // ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
    // showGeneralDialog(
    //   context: context,
    //   barrierDismissible: true,
    //   barrierLabel: "Donation Dialog",
    //   pageBuilder: (context, anim1, anim2) {
    //     return Center(
    //       child: FractionallySizedBox(
    //         widthFactor: MediaQuery.of(context).size.width < 600 ? 0.95 : 0.6,
    //         heightFactor: 0.9,
    //         child: DonationDialog(),
    //       ),
    //     );
    //   },
    // );
  }

  image_desc(double imageHeight, double fontSize, String imgpath) {
    return Column(
      children: [
        Image.asset(imgpath, height: imageHeight),
        SizedBox(height: 8),
        // Container(
        //   padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        //   decoration: BoxDecoration(
        //     color: Colors.teal,
        //     borderRadius: BorderRadius.circular(8),
        //   ),
        //   child: Text(
        //     "330 ML",
        //     style: TextStyle(color: Colors.white, fontSize: fontSize),
        //   ),
        // ),
      ],
    );
  }

  product_details(double padding, double fontSize) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(padding),
        // decoration: BoxDecoration(
        //   border: Border.all(color: Colors.teal),
        //   borderRadius: BorderRadius.circular(16),
        // ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Select the Holy Places where the guests and Pilgrims need your help",
              // textAlign: TextAlign.center,
              style: textStyle(
                fontColor: Colors.teal.shade800,
                fontsize: 12,
                bold: true,
              ),
            ),
            // SizedBox(height: 16),
            ...[
              "MAKKAH PROVINCE",
              "MAKKAH CITY",
              "MADINAH CITY",
            ].asMap().entries.map((entry) {
              int idx = entry.key;
              print("$idx ::: ${entry.value}");
              String location = entry.value;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          print("CLICKED >>> $idx ::: ${entry.value}");

                          // 1. Get the Rate and Qty from the existing '330MLx20' or '330MLx40' packs.
                          // We'll use the '330MLx20' rate (index 0) as a default, which is $3.50.
                          // If the list is empty (though unlikely initially), fall back to safe defaults.
                          double defaultRate =
                              lstSelctedLoc.isNotEmpty &&
                                      lstSelctedLoc[0].containsKey('rate')
                                  ? lstSelctedLoc[0]['rate']
                                  : 0.0;

                          int defaultQty =
                              lstSelctedLoc.isNotEmpty &&
                                      lstSelctedLoc[0].containsKey('qty')
                                  ? 1 // Start the location-based quantity at 1, as 0 may hide the row.
                                  : 1;

                          setState(() {
                            // Check if a location item with this title already exists
                            var ix = lstSelctedLoc.indexWhere(
                              (t) => t['title'] == entry.value,
                            );

                            if (ix > -1) {
                              // Location is already selected, so remove it
                              lstSelctedLoc.removeAt(ix);
                              selectedLocations[idx] = false;
                            } else {
                              // Location is not selected, so add it using the retrieved default values
                              lstSelctedLoc.add({
                                'id': idx,
                                'title': entry.value,
                                'qty':
                                    defaultQty, // 👈 Now using default quantity (e.g., 1)
                                'rate':
                                    defaultRate, // 👈 Now using default rate (e.g., 3.50)
                                'location': [
                                  false,
                                  false,
                                  false,
                                ], // Match structure
                              });
                              selectedLocations[idx] = true;
                            }
                          });
                          print(lstSelctedLoc);
                          // print("CLICKED >>> $idx ::: ${entry.value}");
                          // setState(() {
                          //   if (lstSelctedLoc.isNotEmpty) {
                          //     var ix = lstSelctedLoc.indexWhere(
                          //       (t) => t['id'] == idx,
                          //     );
                          //     if (ix > -1) {
                          //       lstSelctedLoc.removeAt(ix);
                          //       selectedLocations[idx] = false;
                          //     } else {

                          //       lstSelctedLoc.add({
                          //         'id': idx,
                          //         'title': entry.value,
                          //         'qty':0,
                          //         'rate': lstSelctedLoc[ix]['rate'],
                          //         'location': lstSelctedLoc[ix]['location'],
                          //       });
                          //       selectedLocations[idx] = true;
                          //     }
                          //   } else {
                          //     lstSelctedLoc.add({
                          //       'id': idx,
                          //       'title': entry.value,
                          //        'qty':0,
                          //         'rate': ,
                          //         'location': lstSelctedLoc[ix]['location'],
                          //     });
                          //     selectedLocations[idx] = true;
                          //   }
                          // });
                          // print(lstSelctedLoc);
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color:
                                selectedLocations[idx]
                                    ? Colors.teal.shade600
                                    : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            location,
                            style: TextStyle(
                              color:
                                  selectedLocations[idx]
                                      ? Colors.amber
                                      : Colors.grey.shade600,
                              fontWeight: FontWeight.bold,
                              fontSize: fontSize,
                            ),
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
                        print(selectedLocations);
                      },
                    ),
                  ],
                ),
              );
            }),

            // SelectableContainer(),
          ], //
        ),
      ),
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
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [addtocartList(label, price, qty, onQtyChange, fontSize)],
      ),
    );
  }

  addtocartList(
    String label,
    double price,
    int qty,
    ValueChanged<int> onQtyChange,
    double fontSize,
  ) {
    return Row(
      children: [
        Container(
          margin: const EdgeInsets.only(right: 8),
          padding: EdgeInsets.all(10),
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
          margin: const EdgeInsets.only(right: 8),
          padding: EdgeInsets.all(10),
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
        // DropdownButton<int>(
        //   value: qty,
        //   items:
        //       List.generate(10, (index) => index + 1)
        //           .map(
        //             (e) => DropdownMenuItem(
        //               value: e,
        //               child: Text(
        //                 "Qty: $e",
        //                 style: TextStyle(fontSize: fontSize),
        //               ),
        //             ),
        //           )
        //           .toList(),
        //   onChanged: (val) {
        //     if (val != null) onQtyChange(val);
        //     print(val);
        //   },
        // ),
        QuantitySelector(
          qty: qty40,
          onQtyChange: (newQty) {
            setState(() {
              qty40 = newQty;
            });
            print("NEW QTY ::: $newQty");
            print("QTY ::: $qty40");
          },
        ),
        IconButton(
          icon: Icon(Icons.add_shopping_cart, color: Colors.teal, size: 30),
          onPressed: () {
            setState(() {
              if (label == '330MLx40') {
                qty40Total = 0.0;
              } else if (label == '330MLx20') {
                qty20Total = 0.0;
              }
              totalPrice = qty40Total + qty20Total;
              if (label == '330MLx40') {
                qty40Total = qty40Total + (qty40 * qty40Rate);
              } else if (label == '330MLx20') {
                qty20Total = qty20Total + (qty20 * qty20Rate);
              }
              totalPrice = qty40Total + qty20Total;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$label added to cart.'),
                duration: Duration(seconds: 1),
              ),
            );
          },
        ),
        IconButton(
          icon: Icon(Icons.clear, color: Colors.red),
          onPressed: () {
            setState(() {
              if (label == '330MLx40') {
                qty40Total = 0.0;
              } else if (label == '330MLx20') {
                qty20Total = 0.0;
              }
              totalPrice = qty40Total + qty20Total;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$label added to cart.'),
                duration: Duration(seconds: 1),
              ),
            );
          },
        ),
        Container(
          padding: const EdgeInsets.all(5),
          color: Colors.green,
          child: Text("DFDFDFDFDF"),
        ),
      ],
    );
  }
}
