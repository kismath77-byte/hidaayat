// lib/cart_view.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'cart_provider.dart';

class CartView extends StatefulWidget {
  const CartView({Key? key}) : super(key: key);

  @override
  State<CartView> createState() => _CartViewState();
}

class _CartViewState extends State<CartView> {
  static const Color _primaryBrandColor = Color.fromARGB(255, 24, 120, 115);

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    print("CART VIEW INIT");
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600; // Responsive breakpoint

    // Use Consumer to listen to changes in CartProvider
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return Dialog(
          backgroundColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: Container(
            width: isMobile ? screenWidth * 0.9 : 500.0, // Responsive width
            constraints: const BoxConstraints(
              maxWidth: 600,
            ), // Max width for desktop
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  spreadRadius: 5,
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min, // Make column take minimum height
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed:
                        () => Navigator.of(context).pop(), // Close button
                  ),
                ),
                Text(
                  'Your Cart',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _primaryBrandColor,
                  ),
                ),
                const SizedBox(height: 20),
                cart.itemCount == 0
                    ? Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.shopping_cart_outlined,
                              size: 60,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Your cart is empty.',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    : Flexible(
                      // Use Flexible instead of Expanded if there's other content
                      child: ListView.builder(
                        shrinkWrap: true, // Only take as much space as needed
                        itemCount: cart.itemCount,
                        itemBuilder: (context, index) {
                          final item = cart.items[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              vertical: 8.0,
                              horizontal: 4.0,
                            ),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                children: [
                                  // Optional: Image for the package
                                  // Container(
                                  //   width: 60,
                                  //   height: 60,
                                  //   color: Colors.grey[200],
                                  //   child: Center(child: Text('IMG')),
                                  // ),
                                  // const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.package,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          '${item.currency} ${item.value.toStringAsFixed(2)} / unit',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: Icon(
                                          Icons.remove_circle_outline,
                                          color: _primaryBrandColor,
                                        ),
                                        onPressed: () {
                                          cart.updateItemQuantity(
                                            item.pkg_id,
                                            item.qty - 1,
                                          );
                                        },
                                      ),
                                      Text(item.qty.toStringAsFixed(0)),
                                      IconButton(
                                        icon: Icon(
                                          Icons.add_circle_outline,
                                          color: _primaryBrandColor,
                                        ),
                                        onPressed: () {
                                          cart.updateItemQuantity(
                                            item.pkg_id,
                                            item.qty + 1,
                                          );
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_forever,
                                          color: Colors.redAccent,
                                        ),
                                        onPressed: () {
                                          cart.removeItem(item.pkg_id);
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                const SizedBox(height: 20),
                if (cart.itemCount > 0) ...[
                  // Only show total and checkout if cart has items
                  Divider(color: Colors.grey.shade300),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${cart.currencyType} ${cart.totalAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _primaryBrandColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // Implement checkout logic here
                        print(
                          'Proceeding to checkout with total: ${cart.currencyType} ${cart.totalAmount.toStringAsFixed(2)}',
                        );
                        // Example: Navigator.of(context).push(MaterialPageRoute(builder: (context) => CheckoutScreen()));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Proceeding to Checkout! (Demo)'),
                          ),
                        );
                        Navigator.of(context).pop(); // Close cart view
                      },
                      icon: const Icon(Icons.payment),
                      label: const Text('Proceed to Checkout'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryBrandColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
