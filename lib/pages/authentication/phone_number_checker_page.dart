import 'package:chat_app/domain/app_colors.dart';
import 'package:chat_app/domain/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';

class PhoneNumberCheckerPage extends StatefulWidget {
  const PhoneNumberCheckerPage({Key? key}) : super(key: key);

  @override
  State<PhoneNumberCheckerPage> createState() => _PhoneNumberCheckerPageState();
}

class _PhoneNumberCheckerPageState extends State<PhoneNumberCheckerPage> {
  final TextEditingController _phoneController = TextEditingController();
  Country? _selectedCountry;
  String? _errorMessage;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  List<Country> _countries = [];
  bool _isLoading = true;
  bool _isSending = false;
  final FocusNode _phoneFocusNode = FocusNode();
  bool _isFocused = false;
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    _loadCountries();
    _phoneFocusNode.addListener(() {
      setState(() {
        _isFocused = _phoneFocusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _searchController.dispose();
    _phoneFocusNode.dispose();
    _removeOverlay();
    super.dispose();
  }

  Future<void> _loadCountries() async {
    final jsonString = await rootBundle.loadString('assets/country_codes.json');
    final Map<String, dynamic> data = json.decode(jsonString);
    final List<Country> loaded = [];

    data.forEach((key, value) {
      loaded.add(Country(
        name: value['name'],
        iso2: value['iso2'],
        dialCode: value['cc'],
        mask: value['mask'],
        digit: value['digit'] != null ? int.parse(value['digit'].toString()) : 10,
        flag: _getFlag(value['iso2']),
      ));
    });

    loaded.sort((a, b) => a.name.compareTo(b.name));

    setState(() {
      _countries = loaded;
      _selectedCountry = loaded.firstWhere(
            (e) => e.iso2 == 'IN',
        orElse: () => loaded.first,
      );
      _isLoading = false;
    });
  }

  String _getFlag(String iso2) {
    final int firstLetter = iso2.codeUnitAt(0) - 0x41 + 0x1F1E6;
    final int secondLetter = iso2.codeUnitAt(1) - 0x41 + 0x1F1E6;
    return String.fromCharCode(firstLetter) + String.fromCharCode(secondLetter);
  }

  void _validatePhone(String value) {
    if (_selectedCountry == null) return;

    setState(() {
      if (value.isEmpty) {
        _errorMessage = 'Please Enter Phone number';
      } else {
        final cleanValue = value.replaceAll(RegExp(r'[^0-9]'), '');
        final minLength = _selectedCountry!.minLength;
        final maxLength = _selectedCountry!.maxLength;

        if (cleanValue.length < minLength) {
          _errorMessage = 'Phone number is too short (min $minLength digits)';
        } else if (cleanValue.length > maxLength) {
          _errorMessage = 'Phone number is too long (max $maxLength digits)';
        } else {
          _errorMessage = null;
        }
      }
    });
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _showCountryDropdown() {
    _removeOverlay();

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: size.width - 40,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(20, 225),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(12),
            child: StatefulBuilder(
              builder: (context, setOverlayState) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(4),
                        child: TextField(
                          controller: _searchController,
                          autofocus: true,
                          decoration: InputDecoration(
                            hintText: 'Search country',
                            hintStyle: TextStyle(color: Colors.grey[400]),
                            prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                            filled: true,
                            fillColor: Colors.grey[50],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(vertical: 4),
                          ),
                          onChanged: (value) {
                            setOverlayState(() {
                              _isSearching = value.isNotEmpty;
                            });
                          },
                        ),
                      ),
                      Divider(height: 1, color: Colors.grey[300]),
                      _buildCountryList(),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  Widget _buildCountryList() {
    final filteredCountries = _isSearching
        ? _countries
        .where((c) =>
    c.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
        c.dialCode.contains(_searchController.text))
        .toList()
        : _countries;

    return Container(
      constraints: const BoxConstraints(maxHeight: 255),
      child: ListView.builder(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        itemCount: filteredCountries.length,
        itemBuilder: (context, index) {
          final country = filteredCountries[index];
          return InkWell(
            onTap: () {
              setState(() {
                _selectedCountry = country;
                _phoneController.clear();
                _errorMessage = null;
              });
              _searchController.clear();
              _isSearching = false;
              _removeOverlay();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Text(
                    country.flag,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      country.name,
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                  Text(
                    country.dialCode,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleSubmit() async {
    setState(() {
      _isSending = true;
    });

    // 🕒 Simulate API call - Replace with your actual call
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isSending = false;
    });

    if (!mounted) return;

    // ✅ Show snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Phone: ${_selectedCountry!.dialCode} ${_phoneController.text}',
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: const Duration(seconds: 2),
      ),
    );

    await Future.delayed(const Duration(milliseconds: 800));

    if (mounted) {

      await Navigator.pushNamed(
        context,
        AppRoutes.otp_verification_page,
        arguments: {
          'phone': _phoneController.text.trim(),
          'countryCode': _selectedCountry!.dialCode,
          'fullNumber': '${_selectedCountry!.dialCode} ${_phoneController.text.trim()}',
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.grey[50],
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_selectedCountry == null) {
      return Scaffold(
        backgroundColor: Colors.grey[50],
        body: const Center(
          child: Text('Failed to load countries'),
        ),
      );
    }

    final isButtonEnabled = _errorMessage == null && _phoneController.text.isNotEmpty && !_isSending;

    return GestureDetector(
      onTap: () {
        _removeOverlay();
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        body: CompositedTransformTarget(
          link: _layerLink,
          child: Padding(
            padding: const EdgeInsets.only(top: 40, left: 20, right: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const Text(
                  'Enter your phone number',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    letterSpacing: -0.5,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'We will send you the 4-digit verification code',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _errorMessage != null
                          ? Colors.red
                          : _isFocused
                          ? Colors.blue
                          : Colors.grey[300]!,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () {
                          FocusScope.of(context).unfocus();
                          _showCountryDropdown();
                        },
                        borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(12),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: const BorderRadius.horizontal(
                              left: Radius.circular(11),
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                _selectedCountry!.flag,
                                style: const TextStyle(fontSize: 24),
                              ),
                              const SizedBox(width: 6),
                              Icon(Icons.arrow_drop_down, color: Colors.grey[700]),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Phone number',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    _selectedCountry!.dialCode,
                                    style: TextStyle(
                                      color: Colors.grey[800],
                                      fontSize: 16,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: TextField(
                                      controller: _phoneController,
                                      focusNode: _phoneFocusNode,
                                      keyboardType: TextInputType.phone,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(_selectedCountry!.maxLength),
                                        PhoneNumberFormatter(_selectedCountry!.mask),
                                      ],
                                      style: const TextStyle(fontSize: 16, color: Colors.black87),
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.zero,
                                        isDense: true,
                                      ),
                                      onChanged: (value) {
                                        _validatePhone(value);
                                        setState(() {});

                                        final cleanValue = value.replaceAll(RegExp(r'[^0-9]'), '');
                                        final expectedLength = _selectedCountry?.digit ?? 10;

                                        // ✅ Auto-submit when valid and full length reached
                                        if (_errorMessage == null &&
                                            cleanValue.length == expectedLength &&
                                            !_isSending) {
                                          _handleSubmit();
                                        }
                                      },

                                    ),
                                  ),
                                  if (_phoneController.text.isNotEmpty)
                                    InkWell(
                                      onTap: () {
                                        _phoneController.clear();
                                        _errorMessage = null;
                                        setState(() {});
                                      },
                                      borderRadius: BorderRadius.circular(20),
                                      child: Padding(
                                        padding: const EdgeInsets.all(4),
                                        child: Icon(
                                          Icons.cancel,
                                          size: 20,
                                          color: Colors.grey[500],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_errorMessage != null)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      Text(
                        "${_phoneController.text.replaceAll(RegExp(r'[^0-9]'), '').length}/${_selectedCountry!.digit}",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  height: 54,
                  decoration: BoxDecoration(
                    color: isButtonEnabled ? AppColors.buttonlightmode : Colors.grey[300],
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isButtonEnabled
                        ? [
                      BoxShadow(
                        color: const Color(0xFF667EEA).withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ]
                        : null,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: isButtonEnabled ? _handleSubmit : null,
                      borderRadius: BorderRadius.circular(12),
                      child: Center(
                        child: _isSending
                            ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Sending...',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        )
                            : Text(
                          'Submit',
                          style: TextStyle(
                            color: isButtonEnabled ? Colors.white : Colors.grey[600],
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PhoneNumberFormatter extends TextInputFormatter {
  final String mask;

  PhoneNumberFormatter(this.mask);

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;

    final buffer = StringBuffer();
    int textIndex = 0;

    String maskToUse = mask;
    if (mask.startsWith('+')) {
      final parts = mask.split(' ');
      if (parts.length > 1) {
        maskToUse = parts.sublist(1).join(' ');
      }
    }

    for (int i = 0; i < maskToUse.length && textIndex < text.length; i++) {
      if (maskToUse[i] == '0') {
        buffer.write(text[textIndex]);
        textIndex++;
      } else {
        buffer.write(maskToUse[i]);
      }
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class Country {
  final String name;
  final String flag;
  final String dialCode;
  final String mask;
  final String iso2;
  final int digit;

  Country({
    required this.name,
    required this.flag,
    required this.dialCode,
    required this.mask,
    required this.iso2,
    required this.digit,
  });

  int get minLength {
    final maskWithoutDialCode = mask.replaceFirst(dialCode, '').trim();
    return maskWithoutDialCode.replaceAll(RegExp(r'[^0]'), '').length;
  }

  int get maxLength {
    final maskWithoutDialCode = mask.replaceFirst(dialCode, '').trim();
    return maskWithoutDialCode.replaceAll(RegExp(r'[^0]'), '').length;
  }
}