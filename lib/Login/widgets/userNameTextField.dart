import 'package:flutter/material.dart';
class UserNameTextField extends StatelessWidget {
  const UserNameTextField({super.key, required this.userNameController});
  final TextEditingController userNameController;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: TextField(
        controller: userNameController,
        style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
        keyboardType: TextInputType.emailAddress,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: 'Enter your IITK Username',
          hintStyle: const TextStyle(fontSize: 13, color: Colors.white),
        ),
      ),
    );
  }
}
