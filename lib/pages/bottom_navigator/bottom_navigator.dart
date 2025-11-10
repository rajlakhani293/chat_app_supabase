import 'package:flutter/material.dart';
import 'calls_page.dart';
import 'chats_page.dart';
import 'settings_page.dart';
import 'updates_page.dart';

class BottomNavigator extends StatefulWidget {
  const BottomNavigator({super.key});

  @override
  State<BottomNavigator> createState() => _BottomNavigatorState();
}

class _BottomNavigatorState extends State<BottomNavigator> {
  int _currentIndex = 2;

  final List<Map<String, dynamic>> _items = [
    {'icon': Icons.update, 'label': 'Updates'},
    {'icon': Icons.call, 'label': 'Calls'},
    {'icon': Icons.chat, 'label': 'Chats'},
    {'icon': Icons.settings, 'label': 'Settings'},
  ];

  final List<Widget> _pages = const [
    UpdatesPage(),
    CallsPage(),
    ChatsPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          _pages[_currentIndex],
          Positioned(
            bottom: 25,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: Colors.grey.shade300, width: 1.5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_items.length, (index) {
                  final item = _items[index];
                  final isSelected = _currentIndex == index;

                  return Row(
                    children: [
                      // Each tab
                      GestureDetector(
                        onTap: () => setState(() => _currentIndex = index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          padding: EdgeInsets.symmetric(
                            horizontal: isSelected ? 12 : 6,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.blue.withOpacity(0.1)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.blue
                                  : Colors.grey[300]!,
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: isSelected
                                    ? Colors.blue
                                    : Colors.white,
                                child: Icon(
                                  item['icon'],
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.grey[700],
                                ),
                              ),
                              if (isSelected)
                                Padding(
                                  padding: const EdgeInsets.only(left: 6.0),
                                  child: Text(
                                    item['label'],
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),

                      // Add spacing after each tab except the last one
                      if (index != _items.length - 1)
                        const SizedBox(width: 6),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
