import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/AddStaffScreen.dart';
import 'package:savishclub_vendor/view/screens/StaffDetailScreen.dart';
import '../../widgets/backbutton.dart';

class TeammanagementList extends StatefulWidget {
  const TeammanagementList({Key? key}) : super(key: key);

  @override
  State<TeammanagementList> createState() => _TeammanagementListState();
}

class _TeammanagementListState extends State<TeammanagementList> {
  // Dummy staff data
  final List<Map<String, String>> staffList = [
    {
      "name": "Rohit Sharma",
      "email": "rohit@example.com",
      "role": "Cashier",
    },
    {
      "name": "Ananya Verma",
      "email": "ananya@example.com",
      "role": "Manager",
    },
    {
      "name": "Sahil Khan",
      "email": "sahil@example.com",
      "role": "Waiter",
    },
  ];

  int? _selectedIndex; // store selected staff index for delete

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          const SizedBox(height: 60),

          // Top Bar with Back & Title
          Row(
            children: [
              BackButtonWidget(),
              const SizedBox(width: 40),
              const Text(
                'Team Management',
                style: TextStyle(
                  color: Color(0xFFFEEB89),
                  fontSize: 20,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 30),

          // Delete Button
          if (_selectedIndex != null)
            GestureDetector(
              onTap: () {
                setState(() {
                  staffList.removeAt(_selectedIndex!);
                  _selectedIndex = null;
                });
              },
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFB27B2B), // Dark Golden (left)
                      Color(0xFFFFEC8A), // Light Golden (center)
                      Color(0xFFB37C2C), // Dark Golden (right)
                    ],
                    stops: [0.0, 0.5, 1.0], // ✅ Light color will stay at center
                  ),
                ),
                child: const Icon(Icons.delete_outlined, color: Color(0xFF545454)),
              ),
            ),

          const SizedBox(height: 20),

          // Staff List
          Expanded(
            child: ReorderableListView(
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) {
                    newIndex -= 1;
                  }
                  final item = staffList.removeAt(oldIndex);
                  staffList.insert(newIndex, item);
                });
              },
              proxyDecorator: (child, index, animation) {
                return Material(
                  color: Colors.black,
                  elevation: 8,
                  child: child,
                );
              },
              children: [
                for (int index = 0; index < staffList.length; index++)
                  Column(
                    key: ValueKey(staffList[index]["name"]),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          children: [
                            // 👈 Drag Handle Left
                            ReorderableDragStartListener(
                              index: index,
                              child: const Icon(Icons.menu_outlined, color: Colors.grey),
                            ),

                            const SizedBox(width: 12),

                            // Profile Image (clickable → detail screen)
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => StaffDetailScreen(
                                      staff: staffList[index],
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                width: 58,
                                height: 58,
                                decoration: ShapeDecoration(
                                  image:  DecorationImage(
                                    image: AssetImage("assets/images/travelportal.png"),
                                    fit: BoxFit.cover,
                                  ),
                                  shape: OvalBorder(
                                    side:  BorderSide(
                                      width: 2,
                                      strokeAlign: BorderSide.strokeAlignOutside,
                                      color: Color(0xFFB27B2B),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                             SizedBox(width: 12),

                            // Name, Email, Role
                            Expanded(
                              child: GestureDetector(
                                onLongPress: () {
                                  setState(() {
                                    _selectedIndex = index;
                                  });
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      staffList[index]["name"]!,
                                      style:  TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                     SizedBox(height: 4),
                                    Text(
                                      staffList[index]["email"]!,
                                      style:  TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14,
                                      ),
                                    ),
                                     SizedBox(height: 2),
                                    Text(
                                      staffList[index]["role"]!,
                                      style:  TextStyle(
                                        color: Color(0xFFFEEB89),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // Edit Button
                            IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => Addstaffscreen(
                                      // Pass the current staff data for editing
                                    ),
                                  ),
                                );
                              },
                              icon:  Icon(Icons.edit, color: Color(0xFFFEEB89)),
                            ),
                          ],
                        ),
                      ),

                      // Divider
                      if (index < staffList.length - 1)
                         Divider(thickness: 1, color: Color(0x5BA57100)),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}