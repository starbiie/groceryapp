import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:groceryapp/useroradmin.dart';
import 'package:groceryapp/view/user/CartPage.dart';
import 'package:groceryapp/view/user/CategoriesPage.dart';
import 'package:groceryapp/view/user/OrderSuccessPage.dart';
import 'package:groceryapp/view/user/Payment%20Method.dart';
import 'package:groceryapp/view/user/ProfilePage.dart';
import 'package:groceryapp/view/user/Shipping%20Address.dart';
import 'package:groceryapp/view/user/ShippingMethodPage.dart';
import 'package:groceryapp/view/user/admin/AdminLoginPage.dart';
import 'package:groceryapp/view/user/admin/Homepage.dart';
import 'package:groceryapp/view/user/admin/bottomnavbar.dart';
import 'package:groceryapp/view/user/admin/message.dart';
import 'package:groceryapp/view/user/admin/orders.dart';
import 'package:groceryapp/view/user/home_page.dart';
import 'package:groceryapp/view/user/login_page.dart';
import 'package:groceryapp/view/user/main_screen.dart';
import 'package:groceryapp/view/user/signup_page.dart';
import 'package:groceryapp/view/user/track_order_page.dart';
import 'package:groceryapp/view/user/welcome_page.dart';

import 'firebase_options.dart';
import 'model/fun.dart';

void main() async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(

        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: RoleSelectionPage(),
      // home: ShippingAddressPage(),
    );
  }
}
