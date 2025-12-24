import 'package:flutter/material.dart';

class QuantityDemo extends StatefulWidget {
  const QuantityDemo({super.key});

  @override
  State<QuantityDemo> createState() => _QuantityDemoState();
}

class _QuantityDemoState extends State<QuantityDemo> {
  int qty = 1;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    print("QTY IN BUTTON ::: $qty");
  }

  @override
  Widget build(BuildContext context) {
    return QuantitySelector(
      qty: qty,
      onQtyChange: (newQty) {
        setState(() {
          qty = newQty;
        });
      },
    );
  }
}

class QuantitySelector extends StatelessWidget {
  final int qty;
  final double fontSize;
  final ValueChanged<int> onQtyChange;
  final int minQty;
  final int maxQty;

  const QuantitySelector({
    super.key,
    required this.qty,
    required this.onQtyChange,
    this.fontSize = 12.0,
    this.minQty = 1,
    this.maxQty = 100,
  });

  @override
  Widget build(BuildContext context) {
    final bool canSubtract = qty > minQty;
    final bool canAdd = qty < maxQty;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ElevatedButton(
          onPressed:
              qty > 0
                  ? () => onQtyChange(qty - 1)
                  : null, //canSubtract ? () => onQtyChange(qty - 1) : null,
          style: ElevatedButton.styleFrom(
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(12),
            backgroundColor:
                qty > 0
                    ? Colors.red
                    : Colors
                        .grey, //canSubtract ? Colors.redAccent : Colors.grey.shade300,
            foregroundColor: Colors.white,
          ),
          child: const Icon(Icons.remove, size: 20),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blueAccent),
          ),
          child: Text(
            'Qty: $qty',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade900,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: canAdd ? () => onQtyChange(qty + 1) : null,
          style: ElevatedButton.styleFrom(
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(12),
            backgroundColor: canAdd ? Colors.green : Colors.grey.shade300,
            foregroundColor: Colors.white,
          ),
          child: const Icon(Icons.add, size: 20),
        ),
      ],
    );
  }
}
