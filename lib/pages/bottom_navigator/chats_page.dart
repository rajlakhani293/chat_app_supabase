import 'dart:ui';
import 'package:flutter/material.dart';
import '../../resource/app_widgets.dart';
import '../chat/individual_chat_page.dart';

class ChatsPage extends StatefulWidget {
  const ChatsPage({Key? key}) : super(key: key);

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  bool _showFilters = false;
  String _selectedFilter = 'All';
  final ScrollController _scrollController = ScrollController();
  bool _isTitleFixed = true;
  bool _isCenterTitleVisible = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<Map<String, dynamic>> _messages = [
    {'name': 'Jack King', 'message': 'Type....', 'time': 'Now', 'unread': 8, 'avatar': '👔',},
    {'name': 'Michael', 'message': 'Is the apartment still available?', 'time': '8:05 PM', 'unread': 8, 'avatar': '😊',},
    {'name': 'Patel. G', 'message': 'A place to slow down.', 'time': '1 hour ago', 'unread': 8, 'avatar': '👨',},
    {'name': 'Johan. K', 'message': 'A place to slow down.', 'time': 'Yesterday', 'unread': 8, 'avatar': '👥',},
    {'name': 'Jack King', 'message': 'Type....', 'time': 'Now', 'unread': 8, 'avatar': '👔',},
    {'name': 'Michael', 'message': 'Is the apartment still available?', 'time': '8:05 PM', 'unread': 8, 'avatar': '😊',},
    {'name': 'Patel. G', 'message': 'A place to slow down.', 'time': '1 hour ago', 'unread': 8, 'avatar': '👨',},
    {'name': 'Johan. K', 'message': 'A place to slow down.', 'time': 'Yesterday', 'unread': 8, 'avatar': '👥',},
    {'name': 'Jack King', 'message': 'Type....', 'time': 'Now', 'unread': 8, 'avatar': '👔',},
    {'name': 'Michael', 'message': 'Is the apartment still available?', 'time': '8:05 PM', 'unread': 8, 'avatar': '😊',},
    {'name': 'Patel. G', 'message': 'A place to slow down.', 'time': '1 hour ago', 'unread': 8, 'avatar': '👨',},
    {'name': 'Johan. K', 'message': 'A place to slow down.', 'time': 'Yesterday', 'unread': 8, 'avatar': '👥',},
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
    });
  }

  List<Map<String, dynamic>> get _filteredMessages {
    if (_searchQuery.isEmpty) {
      return _messages;
    }
    return _messages.where((message) {
      final name = (message['name'] as String).toLowerCase();
      final text = (message['message'] as String).toLowerCase();
      return name.contains(_searchQuery) || text.contains(_searchQuery);
    }).toList();
  }

  void _onScroll() {
    const searchBarHeight = 60.0;
    const double titleShowOffset = 100;

    if (_scrollController.offset >= searchBarHeight && _isTitleFixed) {
      setState(() {
        _isTitleFixed = false;
      });
    } else if (_scrollController.offset < searchBarHeight && !_isTitleFixed) {
      setState(() {
        _isTitleFixed = true;
      });
    }

    if (_scrollController.offset >= titleShowOffset && !_isCenterTitleVisible) {
      setState(() {
        _isCenterTitleVisible = true;
      });
    } else if (_scrollController.offset < titleShowOffset &&
        _isCenterTitleVisible) {
      setState(() {
        _isCenterTitleVisible = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: SafeArea(
        child: Column(
          children: [

            Container(
              color: _isCenterTitleVisible ? Color(0xFFDDDDDD).withOpacity(0.3) : Color(0xFFF7F7F7),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 16, top: 10, right: 16, bottom: 6,),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AnimatedOpacity(
                          opacity: _isCenterTitleVisible ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,

                          child: _isCenterTitleVisible
                              ? Expanded(
                            child: Center(
                              child: Text(
                                'Chats',
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                              : const SizedBox(width: 0),
                        ),

                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppWidgets.circleIconButton(
                              context: context,
                              icon: Icons.camera_alt_outlined,
                              onTap: () => print("Camera tapped!"),
                            ),
                            const SizedBox(width: 8),
                            AppWidgets.circleIconButton(
                              context: context,
                              icon: Icons.edit_outlined,
                              onTap: () => print("Edit tapped!"),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  if (_isTitleFixed)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 2),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Chats',
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 30,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Expanded(
              child: CustomScrollView(
                controller: _scrollController,
                slivers: [
                  // 1. Search Bar (Collapsible Header)
                  SliverPersistentHeader(
                    delegate: _SearchBarDelegate(
                      minHeight: 0,
                      maxHeight: 60,
                      searchController: _searchController,
                      onFilterTap: () {
                        setState(() {
                          _showFilters = !_showFilters;
                        });
                      },
                    ),
                  ),

                  // 2. Title in scroll view (only visible after search bar collapses)
                  if (!_isTitleFixed)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 2),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Chats',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 30,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),

                  // 3. Animated Filter Chips
                  SliverToBoxAdapter(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: _showFilters ? 50 : 0,
                      curve: Curves.easeInOut,
                      child: _showFilters
                          ? SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        child: Row(
                          children: [
                            AppWidgets.filterChip(
                              label: 'All',
                              selectedFilter: _selectedFilter,
                              onTap: (label) {
                                setState(() => _selectedFilter = label);
                              },
                            ),
                            AppWidgets.filterChip(
                              label: 'Contacts',
                              selectedFilter: _selectedFilter,
                              onTap: (label) {
                                setState(() => _selectedFilter = label);
                              },
                            ),
                            AppWidgets.filterChip(
                              label: 'Unknown',
                              selectedFilter: _selectedFilter,
                              onTap: (label) {
                                setState(() => _selectedFilter = label);
                              },
                            ),
                            AppWidgets.filterChip(
                              label: 'New',
                              selectedFilter: _selectedFilter,
                              onTap: (label) {
                                setState(() => _selectedFilter = label);
                              },
                            ),
                            AppWidgets.filterChip(
                              label: 'Group',
                              selectedFilter: _selectedFilter,
                              onTap: (label) {
                                setState(() => _selectedFilter = label);
                              },
                            ),
                          ],
                        ),
                      )
                          : const SizedBox.shrink(),
                    ),
                  ),

                  // 4. Messages List
                  SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final message = _filteredMessages[index];
                      return AppWidgets.messageTile(
                        name: message['name'] as String,
                        message: message['message'] as String,
                        time: message['time'] as String,
                        unread: message['unread'] as int,
                        avatar: message['avatar'] as String,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => IndividualChatPage(
                                name: message['name'] as String,
                                avatar: message['avatar'] as String,
                              ),
                            ),
                          );
                        },
                      );
                    }, childCount: _filteredMessages.length),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBarDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final TextEditingController searchController;
  final VoidCallback onFilterTap;

  _SearchBarDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.searchController,
    required this.onFilterTap,
  });

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final double progress =
    (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);

    return _flipCard(progress);
  }

  // 🔹 5. Flip Card
  Widget _flipCard(double progress) {
    final double rotation = progress * 0.1; // radians
    final double opacity = (1 - progress).clamp(0.0, 1);

    return Transform(
      alignment: Alignment.topCenter,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001)
        ..rotateX(rotation),
      child: Opacity(
        opacity: opacity,
        child: AppWidgets.searchBarContent(
          searchController: searchController,
          onFilterTap: onFilterTap,
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_SearchBarDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        searchController != oldDelegate.searchController ||
        onFilterTap != oldDelegate.onFilterTap;
  }
}