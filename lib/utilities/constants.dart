import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_dotenv/flutter_dotenv.dart';

class Constants {
// User Information
  static const String authTokenKey = 'authToken';
  static const String emailKey = 'email';
  static const String userIdKey = 'userId';
  static const String userNameKey = 'userName';
  static const String rememberKey = 'remember';

  //maps key
  static final String mapsKey = '${dotenv.env['MAPS_API_KEY']}';

  // Images
  static final String splash = "assets/images/splash.png";
  static final String logo = "assets/images/logo.png";
  static final String headerImg = "assets/images/header.png";
  static final String startImg = "assets/images/start.jpeg";

  static final String drawerHeaderImg = "assets/images/drawer_header.png";

  static final String editUser = "assets/images/edit_user.png";

  static final String emailError = "Enter valid email";
  static final String companyError = "Company is required";
  static final String firstNameError = "First name is required";
  static final String lastNameError = "Last name is required";
  static final String passwordMissingError = "Password is required";
  static final String passwordMissmatchError = "Passwords do not match";
  static final String contactNumberError = "Contact number error";
  static final String addressError = "Address is required";
  static final String cityError = "City is required";
  static final String stateError = "State is required";
  static final String countryError = " Country is required";
  static final String zipError = "Zipcode is required";

  static const Color kMain3 = const Color(0xffFBB53C);
  static const Color mediamTextColor = const Color(0xff666666);

  // ----------- background color Body for every page-----------------------//
  static const Color bgColorBody = Color.fromARGB(255, 239, 243, 250);

  // ----------- background color button for every page-----------------------//
  static const Color buttonBG = Color(0xff1FBFC2);

  // ----------- zaanvar white color every page-----------------------//
  static const Color whiteColor = Color.fromARGB(255, 255, 255, 255);

  // ----------- text Paragraph Text every page-----------------------//
  static const Color inputLable = Color(0xff727271);

  // ----------- text postDateColor Text every page-----------------------//
  static const Color postDateColor = Color(0xff727271);

  static const Color grayLigntTextColor = Color(0xff727271);

  static final Color chatItemBGColor = Color(0xffF1F1F1);

  static final Color processBarBgColor = Color(0xffD9D9D9);

  // ----------- text  headings every page-----------------------//
  static const Color headingstext = Color(0xff121212);

  // -----------  black every page-----------------------//
  static const Color blackcolor = Color(0xff131313);
  static const Color petSaleProcessBar = Color(0xff1FBFC212);
  static const Color allTextHeadingColor = Color(0xff121212);

  static const Color kMain = const Color(0xffF2D19B);
  static const Color kMain2 = const Color(0xffD1B27C);

  static const Color greyColor = const Color(0xffC4C4C4);
  static const Color lightPinkColor = const Color(0xffF5EDED);
  static const Color chatAppBar = const Color(0xffF6F9FE);
  static Color? greyLightColor = Colors.grey[200];

  // -----------  New ALL-BAR COLOR every page-----------------------//
  static const Color newAppBarColor = const Color(0xffF9FAFC);
  // -----------  orangeColor every page-----------------------//
  static const Color orangeColor = Color(0xffF5790C);

  // -----------  text Grey Color every page-----------------------//

  static const Color textGreyColor = Color(0xff727271);
  // -----------  text Grey Color every page-----------------------//

  static const Color bgHashGreyColor = Color(0xffF8F8F8);

  // -----------  text Grey Color every page-----------------------//

  static const Color dividerColor = Color(0xffF8F8F8);

  static final header1 = new TextStyle(
    fontSize: 18.0,
    color: Colors.black,
    fontWeight: FontWeight.w800,
  );
  static final khintStyle =
      new TextStyle(color: Colors.grey[500], fontSize: 14);
  static final sideHeadingStyle =
      new TextStyle(fontSize: 20.0, color: Constants.kMain);
  static final kButtonText = new TextStyle(
      fontSize: 16.0, color: Colors.black, fontWeight: FontWeight.w500);

  static final Color headingTextBlack = const Color(0xff2D2D2D);
  static final Color greyHeading = const Color(0xff404040);
  static final Color secondaryTextColor = const Color(0xff707070);
  static final Color redTextColor = const Color(0xff707070);
  static final Color labelButtonTextColor = const Color(0xff78adff);
  static final Color kBtnTextColor = Colors.black;
  static final Color kBtnBgColor = Constants.kMain;
  static final Color drawerColor = Colors.black;
  static final Color breedbgColor = Color(0xffF4FCFC);

  static String? userId;
  static String? userDetails;

  // Blog Data Store

  static List<dynamic> blogPosts = [];
  static List<dynamic> blogPostsNews = [];
  static List<dynamic> blogPostsStories = [];
  static List<dynamic> individualBlogs = [];

  // In Pet SALES ID and NAME

  static String? selectedPetId;
  static String? selectedPetName;

  static const inputLabelStyle = TextStyle(
    fontFamily: 'IBMPlexSansCondensed',
    fontWeight: FontWeight.w700,
    fontSize: 14,
    color: Color(0xff121212),
  );

  static final inputContainerDecoration = BoxDecoration(
    border: Border.all(color: Colors.grey),
    borderRadius: const BorderRadius.all(Radius.circular(8)),
  );

  static const textFieldDecoration = InputDecoration(
    border: InputBorder.none,
    isDense: true,
    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
  );

  static const Color primaryColor = Color(0xFF1fbfc2);
}
