// // import 'package:flutter/material.dart';
// // import 'package:gojodiary/screens/all_sales_ledger_screen.dart';
// // import 'package:gojodiary/screens/pin_lock_screen.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'screens/home_screen.dart';
// // import 'screens/inventory_screen.dart';
// // //import 'package:flutter_localizations/flutter_localizations.dart';
// // void main() async {
// //   WidgetsFlutterBinding.ensureInitialized();
// //
// //   final prefs = await SharedPreferences.getInstance();
// //   final String? storedPin = prefs.getString('user_pin');
// //
// //   runApp(MaterialApp(
// //     debugShowCheckedModeBanner: false,
// //     theme: ThemeData(
// //       primaryColor: const Color(0xFF5CB85C),
// //       fontFamily: 'Roboto',
// //     ),
// //     // If no PIN exists, force setup. Otherwise, show login.
// //     initialRoute: storedPin == null ? '/setup-pin' : '/login',
// //     routes: {
// //       '/setup-pin': (context) => const PinLockScreen(isSetup: true),
// //       '/login': (context) => const PinLockScreen(isSetup: false),
// //       '/home': (context) =>  MainNavigation(),
// //     },
// //   ));
// // }
// //
// // class DairyLedgerApp extends StatelessWidget {
// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       debugShowCheckedModeBanner: false,
// //       title: 'DairyLedger',
// //       theme: ThemeData(
// //         primarySwatch: Colors.green,
// //         scaffoldBackgroundColor: const Color(0xFFF4F7F6),
// //         useMaterial3: true,
// //       ),
// //       home: MainNavigation(),
// //     );
// //   }
// // }
// //
// // class MainNavigation extends StatefulWidget {
// //   @override
// //   _MainNavigationState createState() => _MainNavigationState();
// // }
// //
// // class _MainNavigationState extends State<MainNavigation> {
// //   int _currentIndex = 0;
// //
// //   final List<Widget> _pages = [
// //     HomeScreen(),
// //     AllSalesLedgerScreen(),
// //     InventoryScreen(),
// //   ];
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       body: _pages[_currentIndex],
// //       bottomNavigationBar: BottomNavigationBar(
// //         currentIndex: _currentIndex,
// //         selectedItemColor: const Color(0xFF5CB85C),
// //         unselectedItemColor: Colors.grey,
// //         onTap: (index) => setState(() => _currentIndex = index),
// //         items: const [
// //           BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
// //           BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: "Ledgers"),
// //           BottomNavigationBarItem(icon: Icon(Icons.inventory), label: "Stock"),
// //
// //           // BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: "Sales"),
// //           // BottomNavigationBarItem(icon: Icon(Icons.inventory), label: "Stock"),
// //         ],
// //       ),
// //     );
// //   }
// // }

// import 'package:flutter/material.dart';
// import 'package:flutter_localizations/flutter_localizations.dart'; // 1. ይህ የግድ ያስፈልጋል
// import 'package:mezgebe/screens/all_sales_ledger_screen.dart';
// import 'package:mezgebe/screens/pin_lock_screen.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'screens/home_screen.dart';
// import 'screens/inventory_screen.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   final prefs = await SharedPreferences.getInstance();
//   final String? storedPin = prefs.getString('user_pin');

//   runApp(const DairyLedgerAppWrapper());
// }

// // አፑን በLocalization ደግፈን የምናስጀምርበት wrapper
// class DairyLedgerAppWrapper extends StatelessWidget {
//   final String? storedPin;
//   const DairyLedgerAppWrapper({super.key, this.storedPin});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'ጎጆ የወተት ደብተር',

//       // 2. የአማርኛ ቋንቋ መመሪያዎች (Localization Delegates)
//       localizationsDelegates: const [
//         GlobalMaterialLocalizations.delegate,
//         GlobalWidgetsLocalizations.delegate,
//         GlobalCupertinoLocalizations.delegate,
//       ],
//       supportedLocales: const [
//         Locale('am', 'ET'), // አማርኛ
//         Locale('en', 'US'), // እንግሊዝኛ
//       ],
//       locale: const Locale('am', 'ET'), // መተግበሪያው በአማርኛ እንዲጀምር

//       theme: ThemeData(
//         primaryColor: const Color(0xFF5CB85C),
//         colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5CB85C)),
//         fontFamily: 'Roboto',
//         useMaterial3: true,
//       ),

//       // ካልተመዘገበ ወደ PIN ማዋቀሪያ፣ ከተመዘገበ ወደ መግቢያ ገጽ
//       initialRoute: '/check-status',
//       onGenerateRoute: (settings) {
//         // እዚህ ጋር በዳይናሚክ ሁኔታ PIN መኖሩን ማረጋገጥ እንችላለን
//         return null;
//       },
//       // ለቀላልነት የእርስዎን logic እዚህ እንጠቀም
//       home: FutureBuilder<SharedPreferences>(
//         future: SharedPreferences.getInstance(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData)
//             return const Scaffold(
//               body: Center(child: CircularProgressIndicator()),
//             );
//           final pin = snapshot.data!.getString('user_pin');
//           if (pin == null) return const PinLockScreen(isSetup: true);
//           return const PinLockScreen(isSetup: false);
//         },
//       ),
//       routes: {
//         '/setup-pin': (context) => const PinLockScreen(isSetup: true),
//         '/login': (context) => const PinLockScreen(isSetup: false),
//         '/home': (context) => MainNavigation(),
//       },
//     );
//   }
// }

// class MainNavigation extends StatefulWidget {
//   @override
//   _MainNavigationState createState() => _MainNavigationState();
// }

// class _MainNavigationState extends State<MainNavigation> {
//   int _currentIndex = 0;

//   final List<Widget> _pages = [
//     HomeScreen(),
//     AllSalesLedgerScreen(),
//     InventoryScreen(),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _pages[_currentIndex],
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _currentIndex,
//         selectedItemColor: const Color(0xFF5CB85C),
//         unselectedItemColor: Colors.grey,
//         selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
//         onTap: (index) => setState(() => _currentIndex = index),
//         items: const [
//           BottomNavigationBarItem(
//             icon: Icon(Icons.home),
//             label: "መነሻ", // Home -> መነሻ
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.menu_book),
//             label: "መዝገቦች", // Ledgers -> መዝገቦች
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.inventory),
//             label: "ክምችት", // Stock -> ክምችት
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mezgebe/screens/all_sales_ledger_screen.dart';
import 'package:mezgebe/screens/pin_lock_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showcaseview/showcaseview.dart'; // 1. Showcase package ን እዚህ እንጨምራለን
import 'screens/home_screen.dart';
import 'screens/inventory_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DairyLedgerAppWrapper());
}

class DairyLedgerAppWrapper extends StatelessWidget {
  const DairyLedgerAppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ጎጆ የወተት ደብተር',
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('am', 'ET'), Locale('en', 'US')],
      locale: const Locale('am', 'ET'),
      theme: ThemeData(
        primaryColor: const Color(0xFF5CB85C),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5CB85C)),
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: FutureBuilder<SharedPreferences>(
        future: SharedPreferences.getInstance(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final pin = snapshot.data!.getString('user_pin');
          if (pin == null) return const PinLockScreen(isSetup: true);
          return const PinLockScreen(isSetup: false);
        },
      ),
      routes: {
        '/setup-pin': (context) => const PinLockScreen(isSetup: true),
        '/login': (context) => const PinLockScreen(isSetup: false),
        '/home': (context) => ShowCaseWidget(
          // 2. MainNavigation ን በ ShowCaseWidget እንጠቅልለዋለን
          builder: (context) => MainNavigation(),
        ),
      },
    );
  }
}

class MainNavigation extends StatefulWidget {
  @override
  _MainNavigationState createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  // ገጾቹን እዚህ ጋር እናስቀምጣለን
  final List<Widget> _pages = [
    HomeScreen(),
    const AllSalesLedgerScreen(), // እዚህ ገጽ ውስጥ ነው የ Showcase logic ያለው
    InventoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF5CB85C),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "መነሻ"),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: "መዝገቦች"),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: "ክምችት"),
        ],
      ),
    );
  }
}
