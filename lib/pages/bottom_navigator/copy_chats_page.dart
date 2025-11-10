import 'package:flutter/material.dart';

class ChatsPage extends StatefulWidget {
  const ChatsPage({Key? key}) : super(key: key);

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  bool _showFilters = false;
  String _selectedFilter = 'All';
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;
  final double _maxScrollForCollapse = 80.0;

  final List<Map<String, dynamic>> _messages = [
    {
      'name': 'Jack King',
      'message': 'Type....',
      'time': 'Now',
      'unread': 8,
      'avatar': '👔',
    },
    {
      'name': 'Michael',
      'message': 'Is the apartment still available?',
      'time': '8:05 PM',
      'unread': 8,
      'avatar': '😊',
    },
    {
      'name': 'Patel. G',
      'message': 'A place to slow down.',
      'time': '1 hour ago',
      'unread': 8,
      'avatar': '👨',
    },
    {
      'name': 'Johan. K',
      'message': 'A place to slow down.',
      'time': 'Yesterday',
      'unread': 8,
      'avatar': '👥',
    },
    {
      'name': 'Jack King',
      'message': 'Type....',
      'time': 'Now',
      'unread': 8,
      'avatar': '👔',
    },
    {
      'name': 'Michael',
      'message': 'Is the apartment still available?',
      'time': '8:05 PM',
      'unread': 8,
      'avatar': '😊',
    },
    {
      'name': 'Patel. G',
      'message': 'A place to slow down.',
      'time': '1 hour ago',
      'unread': 8,
      'avatar': '👨',
    },
    {
      'name': 'Johan. K',
      'message': 'A place to slow down.',
      'time': 'Yesterday',
      'unread': 8,
      'avatar': '👥',
    },
    {
      'name': 'Jack King',
      'message': 'Type....',
      'time': 'Now',
      'unread': 8,
      'avatar': '👔',
    },
    {
      'name': 'Michael',
      'message': 'Is the apartment still available?',
      'time': '8:05 PM',
      'unread': 8,
      'avatar': '😊',
    },
    {
      'name': 'Patel. G',
      'message': 'A place to slow down.',
      'time': '1 hour ago',
      'unread': 8,
      'avatar': '👨',
    },
    {
      'name': 'Johan. K',
      'message': 'A place to slow down.',
      'time': 'Yesterday',
      'unread': 8,
      'avatar': '👥',
    },
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    setState(() {
      _scrollOffset = _scrollController.offset.clamp(0.0, _maxScrollForCollapse);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF7F7F7),
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar - Camera and Edit buttons on right
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _buildRoundedIconButton(
                    context,
                    icon: Icons.camera_alt_outlined,
                  ),
                  const SizedBox(width: 8),
                  _buildRoundedIconButton(
                    context,
                    icon: Icons.edit_outlined,
                  ),
                ],
              ),
            ),

            // Title - stays visible always
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: const Text(
                  'Chats',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 30,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Search Bar and Filter Button - smoothly collapses based on scroll
            Container(
              color: Colors.red,
              height: 60 * (1 - (_scrollOffset / _maxScrollForCollapse)),
              child: ClipRect(
                child: Opacity(
                  opacity: (1 - (_scrollOffset / _maxScrollForCollapse)).clamp(0.0, 1.0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.grey.shade300,
                                width: 1.5,
                              ),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.search, color: Colors.grey),
                                SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    decoration: InputDecoration(
                                      hintText: 'Search',
                                      hintStyle: TextStyle(color: Colors.grey),
                                      border: InputBorder.none,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _showFilters = !_showFilters;
                            });
                          },
                          child: Container(
                            height: 50,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(50),
                              border: Border.all(
                                color: Colors.grey.shade300,
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(Icons.tune, color: Colors.black),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Animated Filter Chips - stays visible if open
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: _showFilters ? 50 : 0,
              curve: Curves.easeInOut,
              child: _showFilters
                  ? SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildFilterChip('All'),
                    _buildFilterChip('Contacts'),
                    _buildFilterChip('Unknown'),
                    _buildFilterChip('New'),
                    _buildFilterChip('Group'),
                  ],
                ),
              )
                  : const SizedBox.shrink(),
            ),

            // Messages List
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  return _buildMessageTile(
                    name: message['name'],
                    message: message['message'],
                    time: message['time'],
                    unread: message['unread'],
                    avatar: message['avatar'],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = label;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? Colors.black : Colors.white,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(
              color: isSelected ? Colors.black : const Color(0xFFE0E0E0),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageTile({
    required String name,
    required String message,
    required String time,
    required int unread,
    required String avatar,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.grey[300],
            child: Text(
              avatar,
              style: const TextStyle(fontSize: 24),
            ),
          ),
          const SizedBox(width: 12),

          // Name and Message
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Time and Unread Badge
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                time,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  unread.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoundedIconButton(BuildContext context, {required IconData icon}) {
    return Container(
      width: 43,
      height: 43,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1.5,
        ),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.grey.shade800, size: 19),
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('on working'),
              duration: Duration(seconds: 1),
            ),
          );
        },
      ),
    );
  }
}