import 'package:flutter/material.dart';
import 'package:hidaayat/styles/textstyle.dart';
import 'package:provider/provider.dart';
import 'package:wx_text/wx_text.dart';

import '../models/cart_item_model.dart';
import '../pages/cart_provider.dart';
import '../pages/cart_view.dart';
import '../pages/checkout.dart';
import 'quantity-selector.dart';

class ProductDescription extends StatefulWidget {
  Map<String, dynamic> product;
  ProductDescription({super.key, required this.product});

  @override
  State<ProductDescription> createState() => _ProductDescriptionState(product);
}

class _ProductDescriptionState extends State<ProductDescription> {
  Map<String, dynamic> product;
  _ProductDescriptionState(this.product);
  List<bool> selectedLocations = [false, false, false];

  // REMOVED: qty40, qty20, qty20Total, qty40Total
  double qty20Rate =
      3.50; // Kept only for reference/initial calculation if needed
  double qty40Rate =
      7.0; // Kept only for reference/initial calculation if needed

  List<Map<String, dynamic>> lstSelctedLoc = [];

  double totalPrice = 0.0;
  final List<String> _selectedLocationTitles = [];

  final CartItem notFoundItem = CartItem(
    pkg_id: 'NOT_FOUND',
    package: 'No',
    qty: 0,
    value: 0,
    currency: 'USD',
  );
  @override
  void initState() {
    super.initState();
    print(product);
    // Use an immediate assignment here, no need for setState in initState
    lstSelctedLoc = List<Map<String, dynamic>>.from(product['details']);
    _calculateTotalPrice(); // Calculate initial total
  }

  // New method to calculate total based on current lstSelctedLoc state
  void _calculateTotalPrice() {
    totalPrice = 0.0;
    for (var item in lstSelctedLoc) {
      if (item.containsKey('qty') && item.containsKey('rate')) {
        totalPrice += (item['qty'] as int) * (item['rate'] as double);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final double fontSize = width < 500 ? 13 : 13;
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
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Image.network(
                      //   'https://firebasestorage.googleapis.com/v0/b/hidaayat.firebasestorage.app/o/date_inside.jpg?alt=media&token=f4642faf-a1c1-4541-913a-02b67a67f4a1',
                      //   height: imageHeight,
                      //   fit: BoxFit.cover, // Example property
                      // ),
                      SizedBox(height: 8),
                      imagedesc(
                        imageHeight,
                        fontSize,
                        product['imgdetails'].toString(),
                      ),
                      productdetails(padding, fontSize),
                    ],
                  ),
                  Divider(height: 3),
                  Column(
                    children: List.generate(
                      lstSelctedLoc.length,
                      (index) => _buildPackRow(
                        lstSelctedLoc[index]['title'],
                        lstSelctedLoc[index]['rate'],
                        lstSelctedLoc[index]['qty'],
                        // This callback updates the list and then recalculates total
                        (val) {
                          setState(() {
                            lstSelctedLoc[index]['qty'] = val;
                            _calculateTotalPrice(); // Recalculate after qty change
                          });
                        },
                        fontSize,
                        _selectedLocationTitles,
                      ),
                    ),
                  ),
                  SizedBox(height: 14),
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
                        final cart = Provider.of<CartProvider>(
                          context,
                          listen: false,
                        );

                        // 1. Filter only items with quantity > 0
                        final itemsToCart = lstSelctedLoc.where(
                          (item) => item['qty'] > 0,
                        );
                        _selectedLocationTitles.sort();
                        final locationDetails = _selectedLocationTitles.join(
                          ', ',
                        );

                        if (itemsToCart.isEmpty ||
                            _selectedLocationTitles.isEmpty) {
                          // Show an error if nothing is selected
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Please select a quantity and at least one location.",
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        // Clear the cart to ensure only the new donation items are saved
                        // cart.clearCart();

                        // 2. Iterate and add each pack as a SEPARATE CartItem
                        for (var item in itemsToCart) {
                          final packageTitle =
                              product['title']; // e.g., "Distribute water bottle..."
                          final packDetail = item['title']; // e.g., "330MLx20"

                          // Create a highly descriptive package name for the CartView
                          final descriptivePackageName =
                              "$packageTitle - $packDetail at: $locationDetails";

                          final newCartItem = CartItem(
                            // pkg_id must be unique for each item. Combining ID, pack title, and location is a good approach.
                            // pkg_id:
                            //     "${item['id']}_${packDetail}_$locationDetails}",
                            pkg_id:
                                "${item['id']}_${packDetail}_$locationDetails}",
                            package: descriptivePackageName,
                            qty: item['qty'].toDouble(),
                            value: item['rate'],
                            currency: 'USD', // Assumed currency
                          );

                          cart.addItem(newCartItem);
                        }

                        // 3. Navigate to the CartView
                        // Use showDialog to present your CartView widget
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            // Assuming CartView is the widget that shows the item list
                            return const CartView();
                          },
                        );

                        print(lstSelctedLoc);
                        setState(() {
                          bool hasRemainingItemsFromThisProduct = false;

                          // Iterate through every pack size defined on this screen
                          for (var item in lstSelctedLoc) {
                            final packDetail = item['title'];

                            // Reconstruct the unique ID that the CartProvider uses to store this item
                            final expectedPkgId =
                                "${item['id']}_${packDetail}_$locationDetails";

                            CartItem? cartItem;
                            print("packDetail. :: $packDetail");
                            print("expectedPkgId. :: $expectedPkgId");
                            // Search the cart for this specific item
                            cartItem = cart.items.firstWhere(
                              (i) => i.pkg_id == expectedPkgId,
                              orElse:
                                  () =>
                                      notFoundItem, // Use null to indicate item not found
                            );

                            print(cartItem.pkg_id);
                            print(cartItem.package);
                            print(cartItem.currency);
                            print(cartItem.qty);
                            print(cartItem.value);

                            if (cartItem.pkg_id != 'NOT_FOUND') {
                              // Item STILL exists in the cart: Update local quantity to match cart quantity
                              item['qty'] = (cartItem.qty).toInt();
                              hasRemainingItemsFromThisProduct = true;
                            } else if (cartItem != null) {
                              // Item STILL exists in the cart: Update local quantity to match cart quantity
                              item['qty'] = (cartItem.qty).toInt();
                              hasRemainingItemsFromThisProduct = true;
                            } else {
                              // Item was REMOVED from the cart: Reset local quantity to 0
                              item['qty'] = 0;
                            }
                          }

                          // 3. Reset location selection if NO items from this product are left in the cart
                          if (!hasRemainingItemsFromThisProduct) {
                            _selectedLocationTitles.clear();
                            selectedLocations = [false, false, false];
                          }

                          // 4. Recalculate the local total price
                          _calculateTotalPrice();
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        textStyle: TextStyle(fontSize: fontSize),
                        backgroundColor: Colors.teal,
                      ),
                      child: Text(
                        "To Cart",
                        style: textStyle(
                          fontsize: 13,
                          fontColor: Colors.white,
                          bold: true,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future _showGiftDialog(BuildContext context, String title) async {
    await showGeneralDialog(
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

  // ... (rest of the functions: _showGiftDialog, image_desc)

  imagedesc(double imageHeight, double fontSize, String imgpath) {
    return Column(
      children: [
        Image.asset(imgpath, height: imageHeight),
        SizedBox(height: 8),
        // ... (container commented out)
      ],
    );
  }

  productdetails(double padding, double fontSize) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(padding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Select the Holy Places where the guests and Pilgrims need your help",
              style: textStyle(
                fontColor: Colors.teal.shade800,
                fontsize: 12,
                bold: true,
              ),
            ),
            ...[
              "MAKKAH PROVINCE",
              "MAKKAH CITY",
              "MADINAH CITY",
            ].asMap().entries.map((entry) {
              int idx = entry.key;
              String location = entry.value;

              // Determine selection status by checking the new state list
              bool isSelected = _selectedLocationTitles.contains(location);

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              // Location is selected, remove it
                              _selectedLocationTitles.remove(location);
                              selectedLocations[idx] = false;
                            } else {
                              // Location is not selected, add it
                              _selectedLocationTitles.add(location);
                              selectedLocations[idx] = true;
                            }
                            // NOTE: lstSelctedLoc is NO LONGER manipulated here
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            // Use the isSelected status for color feedback
                            color:
                                isSelected
                                    ? Colors.teal.shade600
                                    : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            location,
                            style: TextStyle(
                              color:
                                  isSelected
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
                      value: isSelected, // Checkbox reflects the state
                      onChanged: (val) {
                        if (val!) {
                          setState(() {
                            _selectedLocationTitles.add(location);
                            selectedLocations[idx] = true;
                          });
                        } else {
                          setState(() {
                            _selectedLocationTitles.remove(location);
                            selectedLocations[idx] = false;
                          });
                        }
                      },
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // product_details(double padding, double fontSize) {
  //   return Expanded(
  //     child: Container(
  //       padding: EdgeInsets.all(padding),
  //       child: Column(
  //         mainAxisAlignment: MainAxisAlignment.start,
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Text(
  //             "Select the Holy Places where the guests and Pilgrims need your help",
  //             style: textStyle(
  //               fontColor: Colors.teal.shade800,
  //               fontsize: 12,
  //               bold: true,
  //             ),
  //           ),
  //           ...[
  //             "MAKKAH PROVINCE",
  //             "MAKKAH CITY",
  //             "MADINAH CITY",
  //           ].asMap().entries.map((entry) {
  //             int idx = entry.key;
  //             print("$idx ::: ${entry.value}");
  //             String location = entry.value;

  //             return Padding(
  //               padding: const EdgeInsets.symmetric(vertical: 6),
  //               child: Row(
  //                 children: [
  //                   Expanded(
  //                     child: InkWell(
  //                       onTap: () {
  //                         print("CLICKED >>> $idx ::: ${entry.value}");

  //                         // Safely get default rate and qty from the first product item
  //                         double defaultRate =
  //                             lstSelctedLoc.isNotEmpty &&
  //                                     lstSelctedLoc[0].containsKey('rate')
  //                                 ? lstSelctedLoc[0]['rate']
  //                                 : 0.0;

  //                         int defaultQty =
  //                             lstSelctedLoc.isNotEmpty &&
  //                                     lstSelctedLoc[0].containsKey('qty')
  //                                 ? 1
  //                                 : 1;

  //                         setState(() {
  //                           // Check if a location item with this title already exists
  //                           var ix = lstSelctedLoc.indexWhere(
  //                             (t) => t['title'] == entry.value,
  //                           );

  //                           if (ix > -1) {
  //                             // Location is already selected, so remove it
  //                             lstSelctedLoc.removeAt(ix);
  //                             selectedLocations[idx] = false;
  //                           } else {
  //                             // Location is not selected, so add it
  //                             lstSelctedLoc.add({
  //                               'id': idx,
  //                               'title': entry.value,
  //                               'qty': defaultQty,
  //                               'rate': defaultRate,
  //                               'location': [false, false, false],
  //                             });
  //                             selectedLocations[idx] = true;
  //                           }
  //                           _calculateTotalPrice(); // Recalculate total after adding/removing a location
  //                         });
  //                         print(lstSelctedLoc);
  //                       },
  //                       child: Container(
  //                         padding: EdgeInsets.symmetric(vertical: 12),
  //                         decoration: BoxDecoration(
  //                           color:
  //                               selectedLocations[idx]
  //                                   ? Colors.teal.shade600
  //                                   : Colors.grey.shade300,
  //                           borderRadius: BorderRadius.circular(8),
  //                         ),
  //                         alignment: Alignment.center,
  //                         child: Text(
  //                           location,
  //                           style: TextStyle(
  //                             color:
  //                                 selectedLocations[idx]
  //                                     ? Colors.amber
  //                                     : Colors.grey.shade600,
  //                             fontWeight: FontWeight.bold,
  //                             fontSize: fontSize,
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                   ),

  //                   SizedBox(width: 10),
  //                   Checkbox(
  //                     value: selectedLocations[idx],
  //                     onChanged: (val) {
  //                       setState(() {
  //                         selectedLocations[idx] = val!;
  //                       });
  //                       print(selectedLocations);
  //                     },
  //                   ),
  //                 ],
  //               ),
  //             );
  //           }),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildPackRow(
    String label,
    double price,
    int qty,
    ValueChanged<int> onQtyChange,
    double fontSize,
    List<String> selectedLocations,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          addtocartList(
            label,
            price,
            qty,
            onQtyChange,
            fontSize,
            selectedLocations,
          ),
        ],
      ),
    );
  }

  addtocartList(
    String label,
    double price,
    int qty,
    ValueChanged<int> onQtyChange,
    double fontSize,
    List<String> selectedLocations,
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
            // "Price: \$${price.toStringAsFixed(2)}",
            "\$${price.toStringAsFixed(2)}",
            style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
          ),
        ),
        // FIX: Use the item-specific qty and onQtyChange
        QuantitySelector(
          qty: qty, // 👈 Correctly using the item's qty
          onQtyChange:
              onQtyChange, // 👈 Correctly using the item's update callback
        ),
        IconButton(
          icon: Icon(Icons.add_shopping_cart, color: Colors.teal, size: 30),
          onPressed: () {
            setState(() {
              // Qty is already updated by QuantitySelector, just recalculate total
              _calculateTotalPrice();
              print(lstSelctedLoc);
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
              // Find the item by label and set its quantity to 0
              var indexToClear = lstSelctedLoc.indexWhere(
                (t) => t['title'] == label,
              );
              if (indexToClear > -1) {
                lstSelctedLoc[indexToClear]['qty'] = 0;
              }
              _calculateTotalPrice(); // Recalculate total
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$label quantity cleared.'),
                duration: Duration(seconds: 1),
              ),
            );
          },
        ),
        Expanded(
          child: Wrap(
            spacing: 4.0,
            runSpacing: 4.0,
            alignment: WrapAlignment.start,
            children:
                selectedLocations.map((locationTitle) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    margin: const EdgeInsets.only(left: 4),
                    decoration: BoxDecoration(
                      color: Colors.purple.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      locationTitle,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: fontSize * 0.5,
                      ),
                    ),
                  );
                }).toList(),
          ),
        ),
      ],
    );
  }

  // ... (rest of the functions: _showGiftDialog)
}
