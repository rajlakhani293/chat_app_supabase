// import 'package:chat_app/domain/app_colors.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';
//
// import '../../domain/app_routes.dart';
//
//
// class UserInfoPage extends StatefulWidget {
//   const UserInfoPage({super.key});
//
//   @override
//   State<UserInfoPage> createState() => _UserInfoPageState();
// }
//
// class _UserInfoPageState extends State<UserInfoPage> {
//   final TextEditingController _firstNameController = TextEditingController();
//   final TextEditingController _lastNameController = TextEditingController();
//
//   final FocusNode _firstNameFocus = FocusNode();
//   final FocusNode _lastNameFocus = FocusNode();
//
//   static const double heightBottomSheet = 400;
//
//   int? _selectedMonth;
//   int? _selectedDay;
//   int? _selectedYear;
//
//   bool _isCreating = false;
//
//   final List<String> _months = [
//     'January', 'February', 'March', 'April', 'May', 'June',
//     'July', 'August', 'September', 'October', 'November', 'December'
//   ];
//
//   @override
//   void dispose() {
//     _firstNameController.dispose();
//     _lastNameController.dispose();
//     _firstNameFocus.dispose();
//     _lastNameFocus.dispose();
//     super.dispose();
//   }
//
//   bool get isButtonEnabled =>
//       _firstNameController.text.trim().isNotEmpty &&
//           _lastNameController.text.trim().isNotEmpty &&
//           _selectedMonth != null &&
//           _selectedDay != null &&
//           _selectedYear != null;
//
//   int _getDaysInMonth(int month, int year) {
//     if (month == 2) {
//       return (year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)) ? 29 : 28;
//     }
//     return [4, 6, 9, 11].contains(month) ? 30 : 31;
//   }
//
//   void _showMonthPicker() {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       builder: (context) => Container(
//         height: heightBottomSheet,
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//         ),
//         child: Column(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 border: Border(
//                   bottom: BorderSide(color: Colors.grey.shade200),
//                 ),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: Text(
//                       'Cancel',
//                       style: TextStyle(
//                         color: Colors.grey[600],
//                         fontSize: 16,
//                       ),
//                     ),
//                   ),
//                   Text(
//                     'Select Month',
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.grey[800],
//                     ),
//                   ),
//                   TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: Text(
//                       'Done',
//                       style: TextStyle(
//                         color: AppColors.buttonlightmode,
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: ListView.builder(
//                 itemCount: _months.length,
//                 itemBuilder: (context, index) {
//                   final isSelected = _selectedMonth == index + 1;
//                   return InkWell(
//                     onTap: () {
//                       setState(() => _selectedMonth = index + 1);
//                       Navigator.pop(context);
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 24,
//                         vertical: 16,
//                       ),
//                       decoration: BoxDecoration(
//                         color: isSelected
//                             ? AppColors.buttonlightmode.withOpacity(0.1)
//                             : Colors.transparent,
//                       ),
//                       child: Text(
//                         _months[index],
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
//                           color: isSelected
//                               ? AppColors.buttonlightmode
//                               : Colors.grey[800],
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _showDayPicker() {
//     if (_selectedMonth == null || _selectedYear == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please select month and year first')),
//       );
//       return;
//     }
//
//     final daysInMonth = _getDaysInMonth(_selectedMonth!, _selectedYear!);
//
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       builder: (context) => Container(
//         height: heightBottomSheet,
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//         ),
//         child: Column(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 border: Border(
//                   bottom: BorderSide(color: Colors.grey.shade200),
//                 ),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: Text(
//                       'Cancel',
//                       style: TextStyle(
//                         color: Colors.grey[600],
//                         fontSize: 16,
//                       ),
//                     ),
//                   ),
//                   Text(
//                     'Select Day',
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.grey[800],
//                     ),
//                   ),
//                   TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: Text(
//                       'Done',
//                       style: TextStyle(
//                         color: AppColors.buttonlightmode,
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: GridView.builder(
//                 padding: const EdgeInsets.all(16),
//                 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 7,
//                   mainAxisSpacing: 8,
//                   crossAxisSpacing: 8,
//                 ),
//                 itemCount: daysInMonth,
//                 itemBuilder: (context, index) {
//                   final day = index + 1;
//                   final isSelected = _selectedDay == day;
//                   return InkWell(
//                     onTap: () {
//                       setState(() => _selectedDay = day);
//                       Navigator.pop(context);
//                     },
//                     child: Container(
//                       decoration: BoxDecoration(
//                         color: isSelected
//                             ? AppColors.buttonlightmode
//                             : Colors.transparent,
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(
//                           color: isSelected
//                               ? AppColors.buttonlightmode
//                               : Colors.grey.shade300,
//                         ),
//                       ),
//                       child: Center(
//                         child: Text(
//                           '$day',
//                           style: TextStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w600,
//                             color: isSelected ? Colors.white : Colors.grey[800],
//                           ),
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _showYearPicker() {
//     final currentYear = DateTime.now().year;
//     final years = List.generate(100, (index) => currentYear - index);
//
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       builder: (context) => Container(
//         height: heightBottomSheet,
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//         ),
//         child: Column(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 border: Border(
//                   bottom: BorderSide(color: Colors.grey.shade200),
//                 ),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: Text(
//                       'Cancel',
//                       style: TextStyle(
//                         color: Colors.grey[600],
//                         fontSize: 16,
//                       ),
//                     ),
//                   ),
//                   Text(
//                     'Select Year',
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.grey[800],
//                     ),
//                   ),
//                   TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: Text(
//                       'Done',
//                       style: TextStyle(
//                         color: AppColors.buttonlightmode,
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: ListView.builder(
//                 itemCount: years.length,
//                 itemBuilder: (context, index) {
//                   final year = years[index];
//                   final isSelected = _selectedYear == year;
//                   return InkWell(
//                     onTap: () {
//                       setState(() => _selectedYear = year);
//                       Navigator.pop(context);
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 24,
//                         vertical: 16,
//                       ),
//                       decoration: BoxDecoration(
//                         color: isSelected
//                             ? AppColors.buttonlightmode.withOpacity(0.1)
//                             : Colors.transparent,
//                       ),
//                       child: Text(
//                         '$year',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
//                           color: isSelected
//                               ? AppColors.buttonlightmode
//                               : Colors.grey[800],
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _handleCreateProfile() async {
//     if (!isButtonEnabled) return;
//
//     _firstNameFocus.unfocus();
//     _lastNameFocus.unfocus();
//
//     setState(() => _isCreating = true);
//     await Future.delayed(const Duration(milliseconds: 800));
//
//     setState(() => _isCreating = false);
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('Profile created successfully!'),
//         backgroundColor: Colors.green,
//       ),
//     );
//
//     Navigator.pushNamedAndRemoveUntil(
//       context,
//       AppRoutes.bottom_navigator,
//           (Route<dynamic> route) => false,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(24.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Back button
//               Container(
//                 width: 48,
//                 height: 48,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   border: Border.all(color: Colors.grey.shade300, width: 2),
//                 ),
//                 child: IconButton(
//                   icon: const Icon(
//                     Icons.arrow_back_ios_new,
//                     size: 20,
//                     color: Colors.black,
//                   ),
//                   onPressed: () => SystemNavigator.pop(),
//                 ),
//               ),
//               const SizedBox(height: 40),
//
//               // Title
//               Center(
//                 child: Column(
//                   children: [
//                     const Text(
//                       'Complete Your Profile',
//                       style: TextStyle(
//                         fontSize: 30,
//                         fontWeight: FontWeight.w800,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       'Please enter your details to continue',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w500,
//                         color: Colors.grey[600],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 50),
//
//               // First Name Field
//               Text(
//                 'First Name',
//                 style: TextStyle(
//                   fontSize: 15,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.grey[800],
//                 ),
//               ),
//               const SizedBox(height: 8),
//               TextField(
//                 controller: _firstNameController,
//                 focusNode: _firstNameFocus,
//                 textCapitalization: TextCapitalization.words,
//                 style: const TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w500,
//                 ),
//                 decoration: InputDecoration(
//                   hintText: 'Enter first name',
//                   hintStyle: TextStyle(
//                     color: Colors.grey[400],
//                     fontWeight: FontWeight.w400,
//                   ),
//                   filled: true,
//                   fillColor: Colors.white,
//                   enabledBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide(
//                       color: Colors.grey.shade300,
//                       width: 1.5,
//                     ),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide(
//                       color: AppColors.buttonlightmode,
//                       width: 2,
//                     ),
//                   ),
//                   contentPadding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 16,
//                   ),
//                 ),
//                 onChanged: (value) => setState(() {}),
//               ),
//               const SizedBox(height: 20),
//
//               // Last Name Field
//               Text(
//                 'Last Name',
//                 style: TextStyle(
//                   fontSize: 15,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.grey[800],
//                 ),
//               ),
//               const SizedBox(height: 8),
//               TextField(
//                 controller: _lastNameController,
//                 focusNode: _lastNameFocus,
//                 textCapitalization: TextCapitalization.words,
//                 style: const TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w500,
//                 ),
//                 decoration: InputDecoration(
//                   hintText: 'Enter last name',
//                   hintStyle: TextStyle(
//                     color: Colors.grey[400],
//                     fontWeight: FontWeight.w400,
//                   ),
//                   filled: true,
//                   fillColor: Colors.white,
//                   enabledBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide(
//                       color: Colors.grey.shade300,
//                       width: 1.5,
//                     ),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide(
//                       color: AppColors.buttonlightmode,
//                       width: 2,
//                     ),
//                   ),
//                   contentPadding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 16,
//                   ),
//                 ),
//                 onChanged: (value) => setState(() {}),
//               ),
//               const SizedBox(height: 20),
//
//               // Birth Date Section
//               Text(
//                 'What\'s your date of birth?',
//                 style: TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w700,
//                   color: Colors.grey[800],
//                 ),
//               ),
//               const SizedBox(height: 16),
//
//               Row(
//                 children: [
//                   // Month
//                   Expanded(
//                     flex: 2,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Month',
//                           style: TextStyle(
//                             fontSize: 13,
//                             fontWeight: FontWeight.w500,
//                             color: Colors.grey[600],
//                           ),
//                         ),
//                         const SizedBox(height: 6),
//                         GestureDetector(
//                           onTap: _showMonthPicker,
//                           child: Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 14,
//                               vertical: 16,
//                             ),
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(
//                                 color: _selectedMonth != null
//                                     ? AppColors.buttonlightmode
//                                     : Colors.grey.shade300,
//                                 width: _selectedMonth != null ? 2 : 1.5,
//                               ),
//                             ),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   _selectedMonth != null
//                                       ? _months[_selectedMonth! - 1].substring(0, 3)
//                                       : 'Month',
//                                   style: TextStyle(
//                                     fontSize: 15,
//                                     fontWeight: FontWeight.w500,
//                                     color: _selectedMonth != null
//                                         ? Colors.black
//                                         : Colors.grey[400],
//                                   ),
//                                 ),
//                                 Icon(
//                                   Icons.arrow_drop_down,
//                                   color: Colors.grey[600],
//                                   size: 20,
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//
//                   // Day
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Date',
//                           style: TextStyle(
//                             fontSize: 13,
//                             fontWeight: FontWeight.w500,
//                             color: Colors.grey[600],
//                           ),
//                         ),
//                         const SizedBox(height: 6),
//                         GestureDetector(
//                           onTap: _showDayPicker,
//                           child: Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 14,
//                               vertical: 16,
//                             ),
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(
//                                 color: _selectedDay != null
//                                     ? AppColors.buttonlightmode
//                                     : Colors.grey.shade300,
//                                 width: _selectedDay != null ? 2 : 1.5,
//                               ),
//                             ),
//                             child: Center(
//                               child: Text(
//                                 _selectedDay != null
//                                     ? '$_selectedDay'
//                                     : 'Day',
//                                 style: TextStyle(
//                                   fontSize: 15,
//                                   fontWeight: FontWeight.w500,
//                                   color: _selectedDay != null
//                                       ? Colors.black
//                                       : Colors.grey[400],
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//
//                   // Year
//                   Expanded(
//                     flex: 2,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Year',
//                           style: TextStyle(
//                             fontSize: 13,
//                             fontWeight: FontWeight.w500,
//                             color: Colors.grey[600],
//                           ),
//                         ),
//                         const SizedBox(height: 6),
//                         GestureDetector(
//                           onTap: _showYearPicker,
//                           child: Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 14,
//                               vertical: 16,
//                             ),
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(
//                                 color: _selectedYear != null
//                                     ? AppColors.buttonlightmode
//                                     : Colors.grey.shade300,
//                                 width: _selectedYear != null ? 2 : 1.5,
//                               ),
//                             ),
//                             child: Center(
//                               child: Text(
//                                 _selectedYear != null
//                                     ? '$_selectedYear'
//                                     : 'Year',
//                                 style: TextStyle(
//                                   fontSize: 15,
//                                   fontWeight: FontWeight.w500,
//                                   color: _selectedYear != null
//                                       ? Colors.black
//                                       : Colors.grey[400],
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//
//               const Spacer(),
//
//               // Create Profile Button
//               Container(
//                 width: double.infinity,
//                 height: 56,
//                 decoration: BoxDecoration(
//                   color: isButtonEnabled
//                       ? AppColors.buttonlightmode
//                       : Colors.grey[300],
//                   borderRadius: BorderRadius.circular(28),
//                   boxShadow: isButtonEnabled
//                       ? [
//                     BoxShadow(
//                       color: AppColors.buttonlightmode.withOpacity(0.3),
//                       blurRadius: 12,
//                       offset: const Offset(0, 4),
//                     ),
//                   ]
//                       : null,
//                 ),
//                 child: Material(
//                   color: Colors.transparent,
//                   child: InkWell(
//                     onTap: isButtonEnabled && !_isCreating
//                         ? _handleCreateProfile
//                         : null,
//                     borderRadius: BorderRadius.circular(28),
//                     child: Center(
//                       child: _isCreating
//                           ? Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: const [
//                           SizedBox(
//                             width: 20,
//                             height: 20,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 2.5,
//                               valueColor: AlwaysStoppedAnimation<Color>(
//                                 Colors.white,
//                               ),
//                             ),
//                           ),
//                           SizedBox(width: 12),
//                           Text(
//                             'Creating Profile...',
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 16,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ],
//                       )
//                           : Text(
//                         'NEXT',
//                         style: TextStyle(
//                           color: isButtonEnabled
//                               ? Colors.white
//                               : Colors.grey[600],
//                           fontSize: 16,
//                           fontWeight: FontWeight.w700,
//                           letterSpacing: 1.2,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }