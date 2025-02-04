import 'package:flutter/material.dart';
import 'package:travel_dost/Home/pages/home_page.dart';
import '../../Home/widgets/my_request_card.dart';
import '../../constants.dart';
import '../../Pending/pages/pending_tab.dart';
import '../../Profile/pages/profile_tab.dart';
import '../../Requests/pages/request_tab.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int index = 0;

  @override
  void initState() {
    super.initState();
    // requestPermission();
  }


  final screens = [
    HomePage(),
    // MyRequestCard(),
    AcceptedTab(),
    PendingTab(),
    AboutPage(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: NavigationBarTheme(
        data: const NavigationBarThemeData(),
        child: NavigationBar(
          backgroundColor: Colors.grey[350],
          height: 65,
          selectedIndex: index,
          onDestinationSelected: (index) {
            setState(() {
              this.index = index;
            });
          },
          destinations: const [
            NavigationDestination(
              selectedIcon: Icon(Icons.home),
                icon: Icon(Icons.home_outlined), label: 'Home'),
            NavigationDestination(
                selectedIcon: Icon(Icons.people_alt_rounded),
                icon: Icon(Icons.people_alt_outlined), label: 'Requests'),
            NavigationDestination(
                icon: Icon(Icons.query_builder_sharp), label: 'Pending'),
            NavigationDestination(
                selectedIcon: Icon(Icons.account_circle),
                icon: Icon(Icons.account_circle_outlined), label: 'Profile'),
          ],
        ),
      ),
      body: screens[index],
    );
  }
}
