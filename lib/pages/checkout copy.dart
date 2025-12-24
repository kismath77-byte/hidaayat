import 'dart:js_interop';
import 'package:flutter/material.dart';
import 'package:hidaayat/styles/textstyle.dart';
import 'package:web/web.dart' as web;

class CheckoutDialogOld extends StatefulWidget {
  const CheckoutDialogOld({super.key});

  @override
  State<CheckoutDialogOld> createState() => _CheckoutDialogOldState();
}

class _CheckoutDialogOldState extends State<CheckoutDialogOld> {
  final double totalPrice = 20.00;

  void _launchStripeCheckout(double amount) {
    final stripeUrl = Uri.parse(
      'https://checkout.stripe.com/pay/cs_test_YOUR_CHECKOUT_SESSION_ID',
    );
    web.window.open(stripeUrl.toString(), '_blank');
  }

  void _showPayPalButton(double amount) {
    final container = web.document.getElementById('paypal-button-container');
    if (container != null) container.innerHTML = ''.toJS;

    final existing = web.document.querySelector(
      "script[src*='paypal.com/sdk/js']",
    );
    if (existing == null) {
      final script =
          web.document.createElement('script') as web.HTMLScriptElement
            ..src =
                "https://www.paypal.com/sdk/js?client-id=YOUR_CLIENT_ID&currency=USD"
            ..type = "text/javascript"
            ..async = true
            ..onLoad.listen((_) {
              _renderPayPalButton(amount);
            });
      web.document.body!.append(script);
    } else {
      _renderPayPalButton(amount);
    }
  }

  void _renderPayPalButton(double amount) {
    final script =
        web.document.createElement('script') as web.HTMLScriptElement
          ..type = 'text/javascript'
          ..text = '''
        paypal.Buttons({
          createOrder: function(data, actions) {
            return actions.order.create({
              purchase_units: [{
                amount: { value: '${amount.toStringAsFixed(2)}' }
              }]
            });
          },
          onApprove: function(data, actions) {
            return actions.order.capture().then(function(details) {
              alert('Payment completed by ' + details.payer.name.given_name);
            });
          }
        }).render('#paypal-button-container');
      ''';

    web.document.body!.append(script);
  }

  @override
  void initState() {
    super.initState();
    _showPayPalButton(totalPrice);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Checkout Summary",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: Icon(Icons.close, color: Colors.red),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        SizedBox(height: 16),
        Text("Items:"),
        Text("• 330ML x40: \$20.00"),
        Divider(height: 24, color: Colors.grey.shade400),
        Text(
          "Total: \$${totalPrice.toStringAsFixed(2)} USD",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              onPressed: () => _launchStripeCheckout(totalPrice),
              icon: Icon(Icons.credit_card, color: Colors.deepPurple.shade100),
              label: Text(
                "Pay with Stripe",
                style: textStyle(fontColor: Colors.deepPurple.shade100),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showPayPalButton(totalPrice),
              icon: Icon(Icons.paypal, color: Colors.blue.shade100),
              label: Text(
                "Pay with PayPal",
                style: textStyle(fontColor: Colors.blue.shade100),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade800,
              ),
            ),
          ],
        ),
        SizedBox(height: 32),
        Text("Or pay via PayPal:", style: TextStyle(fontSize: 16)),
        Container(
          key: UniqueKey(),
          height: 60,
          child: HtmlElementView(viewType: 'paypal-button-container'),
        ),
      ],
    );
  }
}
