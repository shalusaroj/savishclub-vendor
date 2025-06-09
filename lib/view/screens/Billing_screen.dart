import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../widgets/CreditDropdown.dart';
import '../../widgets/GradientBorderButton.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({Key? key}) : super(key: key);

  @override
  _BillingScreenState createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  String selectedTip = 'No tip';
  List<Map<String, dynamic>> products = [
    {
      "name": "Laptop",
      "image": "assets/images/crossbranding.png",
      "quantity": 1,
      "unitPrice": 65000,
    },
    {
      "name": "Mouse",
      "image": "assets/images/crossbranding.png",
      "quantity": 1,
      "unitPrice": 1200,
    },
    {
      "name": "Keyboard",
      "image": "assets/images/crossbranding.png",
      "quantity": 1,
      "unitPrice": 1800,
    },
  ];

  int getTotalAmount() {
    return products.fold(0, (sum, item) {
      int quantity = item["quantity"] as int;
      int unitPrice = item["unitPrice"] as int;
      return sum + (quantity * unitPrice);
    });
  }



  void incrementQuantity(int index) {
    setState(() {
      products[index]["quantity"] += 1;
    });
  }

  void decrementQuantity(int index) {
    setState(() {
      if (products[index]["quantity"] > 1) {
        products[index]["quantity"] -= 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Row(
                  children: [
                    const BackButtonWidget(),
                    const SizedBox(width: 77),
                    const Text(
                      'Bill Summary',
                      style: TextStyle(
                        color: Color(0xFFFEEB89),
                        fontSize: 20,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                Container(
                  width: double.infinity,
                  decoration: ShapeDecoration(
                    color: const Color(0xFF303030),
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(
                        width: 0.50,
                        color: Color(0x5BD4AD55),
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 14, 8, 14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,  // Make column wrap content height
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Product added',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            GradientBorderButton(
                              onPressed: () {
                                // Your on click logic here
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            SizedBox(
                              width: 88,
                              child: Text(
                                'Item name',
                                style: TextStyle(
                                  color: Color(0x5BD4AD55),
                                  fontSize: 14,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 88,
                              child: Text(
                                'Quantity',
                                style: TextStyle(
                                  color: Color(0x5BD4AD55),
                                  fontSize: 14,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            SizedBox(
                              width: 88,
                              child: Text(
                                'Price',
                                style: TextStyle(
                                  color: Color(0x5BD4AD55),
                                  fontSize: 14,
                                  fontFamily: 'Urbanist',
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Use Expanded here so ListView takes available space and scrolls inside
                        Flexible(
                          child: ListView.builder(
                            shrinkWrap: true,
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              final product = products[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    SizedBox(
                                      width: 88,
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 27,
                                            height: 25,
                                            decoration: BoxDecoration(
                                              image: DecorationImage(
                                                image: AssetImage(product["image"]),
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              product["name"],
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                                fontFamily: 'Urbanist',
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      width: 88,
                                      child: Container(
                                        height: 25,
                                        decoration: ShapeDecoration(
                                          color: const Color(0xFF303030),
                                          shape: RoundedRectangleBorder(
                                            side: const BorderSide(
                                              width: 0.5,
                                              color: Color(0xFFB27B2B),
                                            ),
                                            borderRadius: BorderRadius.circular(17),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                                          children: [
                                            GestureDetector(
                                              onTap: () => decrementQuantity(index),
                                              child: const Icon(Icons.remove, size: 14, color: Colors.white),
                                            ),
                                            Text(
                                              '${product["quantity"]}',
                                              style: const TextStyle(color: Colors.white, fontSize: 12),
                                            ),
                                            GestureDetector(
                                              onTap: () => incrementQuantity(index),
                                              child: const Icon(Icons.add, size: 14, color: Colors.white),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 88,
                                      child: Text(
                                        '₹${product["unitPrice"] * product["quantity"]}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontFamily: 'Urbanist',
                                          fontWeight: FontWeight.w500,
                                        ),
                                        textAlign: TextAlign.right,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 5),
                        const Divider(color: Color(0xFFB27B2B), thickness: 0.3),
                        const SizedBox(height: 8),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '₹${getTotalAmount()}',
                              style: const TextStyle(
                                color: Color(0xFFFEEB89),
                                fontSize: 16,
                                fontFamily: 'Urbanist',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 15),
          
          
                Text(
                  'Charges & fees',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'GST (%5)',
                      style: TextStyle(
                        color: const Color(0xFF999999) /* light-grey */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Rs 50',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
          
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Delivery fee',
                      style: TextStyle(
                        color: const Color(0xFF999999) /* light-grey */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Rs 50',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
          
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Delivery partner’s fee',
                      style: TextStyle(
                        color: const Color(0xFF999999) /* light-grey */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Rs 50',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
          
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Discount 20%',
                      style: TextStyle(
                        color: const Color(0xFF999999) /* light-grey */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Rs 50',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const Divider(color: Color(0xFFB27B2B),thickness: 0.3,),
                const SizedBox(height: 10),
          
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Subtotal',
                      style: TextStyle(
                        color: const Color(0xFF999999) /* light-grey */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Rs 1000',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: const Color(0xFFFEEB89) /* head */,
                        fontSize: 16,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
          
                const SizedBox(height: 6),
          
          
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Grand total',
                      style: TextStyle(
                        color: const Color(0xFF999999) /* light-grey */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Rs 1000',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: const Color(0xFFFEEB89) /* head */,
                        fontSize: 16,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(color: Color(0xFFB27B2B),thickness: 0.3,),
          
                const SizedBox(height: 10),
          
                Text(
                  'Apply Coupon',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 10),


                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: SizedBox(
                        height: 35,
                        child: TextField(
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Enter coupon code',
                            hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            filled: true,
                            fillColor: const Color(0xFF303030),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                width: 1,
                                color: Color(0x5BD4AD55),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                width: 1.5,
                                color: Color(0xFFFEEB89),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      height: 35,
                      child: ElevatedButton(
                        onPressed: () {
                          // apply coupon
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Ink(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFFB27B2B),
                                Color(0xFFFFEC8A),
                                Color(0xFFB37C2C),
                              ],
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                          ),
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: const Text(
                              "Apply",
                              style: TextStyle(
                                color: Color(0xFF545454),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 15,),
                Text(
                  'Tip',
                  style: TextStyle(
                    color:  Colors.white /* grey */,
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: 8,),


                Row(
                  children: [
                    tipButton(
                      'No tip',
                      isSelected: selectedTip == 'No tip',
                      onTap: () => setState(() => selectedTip = 'No tip'),
                    ),
                    const SizedBox(width: 8),
                    tipButton(
                      '₹10',
                      isSelected: selectedTip == '₹10',
                      onTap: () => setState(() => selectedTip = '₹10'),
                    ),
                    const SizedBox(width: 8),
                    tipButton(
                      '₹20',
                      isSelected: selectedTip == '₹20',
                      onTap: () => setState(() => selectedTip = '₹20'),
                    ),
                    const SizedBox(width: 8),
                    tipButton(
                      '₹100',
                      isSelected: selectedTip == '₹100',
                      onTap: () => setState(() => selectedTip = '₹100'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      'Other',
                      style: TextStyle(
                        color: Color(0x5BD4AD55),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Container(
                      width: 120,
                      height: 30,
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Color(0x5BD4AD55),
                            width: 1,
                          ),
                        ),
                      ),
                      child: const TextField(
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                          color: Color(0x5BD4AD55),
                          fontSize: 14,
                        ),
                        cursorColor: Color(0x5BD4AD55),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 18,),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Paymant method',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    CreditDropdown(),

                  ],
                ),

                SizedBox(height: 45,),








              ],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin: const Alignment(0.50, -1.64),
              end: const Alignment(0.50, 1.00),
              colors: [
                AppColors.charcoal,
                AppColors.charcoalDark,
              ],
            ),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x3F000000),
                blurRadius: 4,
                offset: Offset(0, -2),
                spreadRadius: 0,
              )
            ],
          ),
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Cancel Button
              Container(
                height: 49,
                decoration: ShapeDecoration(
                  color: const Color(0xFF303030),
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(
                      width: 1,
                      color: Color(0xFFB27B2B),
                    ),
                    borderRadius: BorderRadius.circular(80),
                  ),
                ),
                child: TextButton(
                  onPressed: () {
                    // Handle cancel logic here
                    Navigator.pop(context); // example: go back
                  },
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(80)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        color: Color(0xFFB27B2B),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              // Confirm Order Button
              Container(
                height: 49,
                decoration: ShapeDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFFB27B2B),
                      Color(0xFFFFEC8A),
                      Color(0xFFB37C2C),
                    ],
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(80)),
                ),
                child: TextButton(
                  onPressed: () {
                    // Handle confirm order logic here
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => BillingScreen()), // your target screen
                    );
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(80)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: const Text(
                      'Confirm Order',
                      style: TextStyle(
                        color: Color(0xFF545454),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

      ),

    );
  }

  Widget tipButton(String text, {required bool isSelected, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 75,
        height: 35,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: isSelected ? const Color(0xFFFEEB89) : const Color(0xFF303030),
          shape: RoundedRectangleBorder(
            side: const BorderSide(
              width: 1,
              color: Color(0x5BD4AD55),
            ),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontSize: 14,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

}



