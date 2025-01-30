import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:savishclub_vendor/view/screens/account_screen/account_delete.dart';

class AccountDeletionScreen extends StatefulWidget {
  const AccountDeletionScreen({Key? key}) : super(key: key);

  @override
  State<AccountDeletionScreen> createState() => _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends State<AccountDeletionScreen> {
  void navigateToAccountDelete(String reason) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AccountDeleteScreen(reason: reason),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reasons = [
      "deletelist1".tr,
      "list2".tr,
      "list3".tr,
      "list4".tr,
      "list5".tr,
      "list6".tr,
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFDFDDDD),
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            size: 26,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title:  Text(
          "list7".tr,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.shopping_cart_outlined,
              size: 26,
              color: Colors.white,
            ),
            onPressed: () {
              print("Cart icon pressed");
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 40),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 45),
                   Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      "list7".tr,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                   Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      "list8".tr,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  const SizedBox(height: 80),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.8,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: ListView.separated(
                          itemCount: reasons.length,
                          separatorBuilder: (context, index) => Column(
                            children: const [
                              SizedBox(height: 10), // Space before divider
                              Divider(thickness: 0.9, color: Colors.black12),
                              SizedBox(height: 10), // Space after divider
                            ],
                          ),
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4.0),
                              child: InkWell(
                                onTap: () => navigateToAccountDelete(reasons[index]),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      reasons[index],
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward_ios_outlined,
                                      size: 22,
                                      color: Colors.black,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
