import 'package:chatify/navigation_provider.dart';
import 'package:chatify/pages/home/home_page.dart';
import 'package:chatify/pages/login/login_page.dart';
import 'package:chatify/pages/register/registeration.dart';
import 'package:chatify/pages/user_list/user_list_page.dart';
import 'package:flutter/material.dart';

class AppRoutes {
  static const String loginPage = '/';
  static const String registrationPage = '/RegistrationPage';
  static const String homePage = '/home_page';
  static const String navigationMenu = '/navigationMenu';
  static const String userListPage = '/UserListPage';
  //register screens
  static Map<String, WidgetBuilder> routes = {
    loginPage: (context) => LoginPage(),
    registrationPage: (context) => RegisterPage(),
    homePage: (context) => HomePage(),
    navigationMenu: (context) => NavigationMenu(),
    userListPage: (context) => UsersListPage(),
  };
}
