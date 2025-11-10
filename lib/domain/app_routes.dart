import 'package:chat_app/pages/authentication/otp_verification_page.dart';
import 'package:chat_app/pages/authentication/phone_number_checker_page.dart';
import 'package:chat_app/pages/bottom_navigator/bottom_navigator.dart';
import 'package:chat_app/pages/bottom_navigator/calls_page.dart';
import 'package:chat_app/pages/bottom_navigator/chats_page.dart';
import 'package:chat_app/pages/bottom_navigator/settings_page.dart';
import 'package:chat_app/pages/bottom_navigator/updates_page.dart';
import 'package:chat_app/pages/chat/individual_chat_page.dart';
import 'package:flutter/material.dart';
import 'package:chat_app/pages/splash/splash_page.dart';
import '../pages/authentication/user_info_page.dart';


class AppRoutes{
  static const String splash_page = '/';
  static const String phone_number_checker_page = '/phone_number_checker_page';
  static const String otp_verification_page = '/otp_verification_page';
  static const String bottom_navigator = '/bottom_navigator';
  static const String user_info_page = '/user_info_page';
  static const String updates_page = '/updates_page';
  static const String calls_page = '/calls_page';
  static const String chats_page = '/chats_page';
  static const String settings_page = '/settings_page';
  static const String individual_chat_page = '/individual_chat_page';


  static Map<String, Widget Function(BuildContext)> getRoutes()=>{
    splash_page : (context) => SplashPage(),
    phone_number_checker_page : (context) => PhoneNumberCheckerPage(),
    otp_verification_page : (context) => OTPVerificationPage(),
    bottom_navigator : (context) => BottomNavigator(),
    user_info_page : (context) => UserInfoPage(),
    updates_page : (context) => UpdatesPage(),
    calls_page : (context) => CallsPage(),
    chats_page : (context) => ChatsPage(),
    settings_page : (context) => SettingsPage(),
  };
}