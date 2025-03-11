import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travel_dost/Home/pages/home_page.dart';
import '../../Chat/pages/chat_list_screen.dart';
import '../../constants.dart';
import '../../Profile/pages/profile_tab.dart';
import '../../Requests/pages/request_tab.dart';
import '../widgets/nav_button.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, this.currIndex= 0});
  final int currIndex;
  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int index = 0;
  double navBarTextSize = 15;
  double iconSize = 22;
  @override
  void initState() {
    setState(() {
      index= widget.currIndex;
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: (index == 0)
          ? HomePage()
          : (index == 1)
          ? const AcceptedTab()
          : (index == 3)
          ? const AboutPage()
          : ChatListScreen(),

      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            color: dark? Colors.grey.shade900:Colors.white,
            boxShadow: [
              BoxShadow(
                color: dark? Colors.grey.shade900: Colors.grey.withOpacity(0.5),
                spreadRadius: 1,
                blurRadius: 3,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              customStyledNavButton(0, "Home", Icons.home_filled),
              customStyledNavButton(1, "Requests", Icons.people),
              // customStyledNavButton(2, "Pending", Icons.pending),
              customStyledNavButton(4, "Chats", Icons.chat),

              customStyledNavButton(3, "Profile", Icons.account_circle_rounded),

            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
  Widget customStyledNavButton(int ind, String text, IconData icon){
    return NavButton(
      onTap: (){
        HapticFeedback.lightImpact();
        setState(() {
          index = ind;
        });
      },
      isActive: index==ind, text: text,textSize: navBarTextSize, icon: icon, iconSize: iconSize,
      child: ind==3
          ? Container(
        width: 25,
        height: 25,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          color: dark? Colors.grey.shade900:Colors.white,
          image: DecorationImage(
            image: NetworkImage(savedUser.photoUrl??defaultImageUrl),
            fit: BoxFit.cover,
          ),
        ),
      )
          : Icon(icon, color: ind==index ? darkBlueColor: dark? Colors.white:yellowColor, size: iconSize)
    );
  }
}
