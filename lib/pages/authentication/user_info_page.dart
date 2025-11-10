import 'package:chat_app/domain/app_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/app_routes.dart';
import '../../resource/app_widgets.dart';

class UserInfoPage extends StatefulWidget {
  const UserInfoPage({super.key});

  @override
  State<UserInfoPage> createState() => _UserInfoPageState();
}

class _UserInfoPageState extends State<UserInfoPage> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();

  final FocusNode _firstNameFocus = FocusNode();
  final FocusNode _lastNameFocus = FocusNode();

  DateTime? _selectedDate;
  bool _isDatePickerActive = false;

  bool _isCreating = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _firstNameFocus.dispose();
    _lastNameFocus.dispose();
    super.dispose();
  }

  bool get isButtonEnabled =>
      _firstNameController.text.trim().isNotEmpty &&
          _lastNameController.text.trim().isNotEmpty &&
          _selectedDate != null;

  void _showIOSDatePicker() {
    final DateTime initialDate = _selectedDate ?? DateTime(2000, 1, 1);
    DateTime tempDate = initialDate;

    setState(() => _isDatePickerActive = true);

    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) => Container(
        height: 300,
        padding: const EdgeInsets.only(top: 6.0),
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // Header with Done button
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20
                ),
                decoration: BoxDecoration(
                  color: CupertinoColors.systemBackground.resolveFrom(context),
                  border: Border(
                    bottom: BorderSide(
                      color: CupertinoColors.separator.resolveFrom(context),
                      width: 0.5,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        setState(() => _isDatePickerActive = false);
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: CupertinoColors.systemGrey,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        setState(() {
                          _selectedDate = tempDate;
                          _isDatePickerActive = false;
                        });
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Done',
                        style: TextStyle(
                          color: AppColors.buttonlightmode,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Date Picker
              Expanded(
                child: CupertinoDatePicker(
                  initialDateTime: initialDate,
                  mode: CupertinoDatePickerMode.date,
                  maximumDate: DateTime.now(),
                  minimumDate: DateTime(1940),
                  onDateTimeChanged: (DateTime newDate) {
                    tempDate = newDate;
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ).then((_) {
      // Ensure the state is reset when dismissed by tapping outside
      setState(() => _isDatePickerActive = false);
    });
  }

  String _formatDate(DateTime date) {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  void _handleCreateProfile() async {
    if (!isButtonEnabled) return;

    _firstNameFocus.unfocus();
    _lastNameFocus.unfocus();

    setState(() => _isCreating = true);
    await Future.delayed(const Duration(milliseconds: 800));

    setState(() => _isCreating = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile created successfully!'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.bottom_navigator,
          (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey.shade300, width: 2),
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 20,
                    color: Colors.black,
                  ),
                  onPressed: () => SystemNavigator.pop(),
                ),
              ),
              const SizedBox(height: 40),

              // Title
              Center(
                child: Column(
                  children: [
                    const Text(
                      'Complete Your Profile',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Please enter your details to continue',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // First Name Field
              AppWidgets.customTextField(
                label: 'First Name',
                hintText: 'Enter first name',
                controller: _firstNameController,
                focusNode: _firstNameFocus,
                icon: CupertinoIcons.person,
                textCapitalization: TextCapitalization.words,
                onChanged: () => setState(() {}),
              ),
              const SizedBox(height: 20),

              // Last Name Field
              AppWidgets.customTextField(
                label: 'Last Name',
                hintText: 'Enter last name',
                controller: _lastNameController,
                focusNode: _lastNameFocus,
                icon: CupertinoIcons.person_solid,
                textCapitalization: TextCapitalization.words,
                onChanged: () => setState(() {}),
              ),
              const SizedBox(height: 20),

              // Birth Date Picker
              Text(
                'What\'s your date of birth?',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 10),

              GestureDetector(
                onTap: _showIOSDatePicker,
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _isDatePickerActive
                          ? AppColors.buttonlightmode
                          : Colors.grey.shade300,
                      width: _isDatePickerActive ? 2 : 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        CupertinoIcons.calendar,
                        color: _selectedDate != null
                            ? AppColors.buttonlightmode 
                            : Colors.grey[500],
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _selectedDate != null
                              ? _formatDate(_selectedDate!)
                              : 'Select your birth date',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                            _selectedDate != null ? FontWeight.w500 : FontWeight.w400,
                            color:
                            _selectedDate != null ? Colors.black : Colors.grey[400],
                          ),
                        ),
                      ),
                      if (_selectedDate != null)
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedDate = null;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              CupertinoIcons.clear_circled_solid,
                              color: Colors.grey[400],
                              size: 20,
                            ),
                          ),
                        )
                      else
                        Icon(
                          CupertinoIcons.chevron_down,
                          color: Colors.grey[400],
                          size: 18,
                        ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // Create Profile Button
              Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  color: isButtonEnabled
                      ? AppColors.buttonlightmode
                      : Colors.grey[300],
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: isButtonEnabled
                      ? [
                    BoxShadow(
                      color: AppColors.buttonlightmode.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                      : null,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: isButtonEnabled && !_isCreating
                        ? _handleCreateProfile
                        : null,
                    borderRadius: BorderRadius.circular(28),
                    child: Center(
                      child: _isCreating
                          ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Creating Profile...',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      )
                          : Text(
                        'NEXT',
                        style: TextStyle(
                          color: isButtonEnabled
                              ? Colors.white
                              : Colors.grey[600],
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}