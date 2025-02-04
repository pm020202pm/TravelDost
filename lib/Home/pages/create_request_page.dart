import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart'as http;
import 'package:intl/intl.dart';
import 'package:travel_dost/Dashboard/pages/dashboard_page.dart';
import 'package:travel_dost/misc_functions.dart';
import 'package:travel_dost/utils.dart';
import '../../Components/button.dart';
import '../../Components/custom_textfield.dart';
import '../../Components/scrollable_list.dart';
import '../../api.dart';
import '../../constants.dart';


class CreateRequestPage extends StatefulWidget {
  const CreateRequestPage({super.key});

  @override
  State<CreateRequestPage> createState() => _CreateRequestPageState();
}

class _CreateRequestPageState extends State<CreateRequestPage> {

  String name = '';
  String time = ''; String date = '';
  String imageUrl = '';
  String fromPlace = ''; String vehicle = ''; String toPlace = '';
  bool isDeleted=false;
  String? _selectedItem='Auto';
  late String deleteID;
  // bool isSmallExpanded = true;
  final TextEditingController fromController = TextEditingController();
  final TextEditingController toController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();
  DateTime selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    Size screenSize=MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Request'),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ////SET TIME WIDGET
                Container(
                  height: 100,
                  width: 0.9*screenSize.width-110,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: Colors.grey[300]
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Opacity(
                        opacity: .5,
                        child: Container(
                          height: 32,
                          width: 0.9*screenSize.width-135,
                          decoration: BoxDecoration(
                              color: Colors.grey[500],
                              borderRadius: BorderRadius.circular(50)
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 74,
                        width: 180,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ScrollHour(),
                            SizedBox(width: 20, child: Text(' :', style: TextStyle(fontSize: 24),),),
                            ScrollMinute(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                ////SET VEHICLE WIDGET
                Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Container(
                      alignment: Alignment.center,
                      height: 96,
                      width: 85,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          color: Colors.grey[300]
                      ),
                      child:Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Container(
                              alignment: Alignment.center,
                              width: 70,
                              height: 20,
                              decoration: BoxDecoration(
                                color: Colors.grey[400],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text('Travel mode', style: TextStyle(fontSize: 11),)
                          ),
                          DropdownButton<String>(
                            borderRadius: BorderRadius.circular(20),
                            iconSize: 0,
                            dropdownColor: Colors.grey[100],
                            value: _selectedItem,
                            elevation: 1,
                            onChanged: (String? newValue) {
                              setState(() {
                                _selectedItem = newValue;
                              });
                            },
                            items: <String>['Auto', 'Bus', 'Car', 'Train', 'Flight'].map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Container(
                                    height: 50,
                                    width: 70,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      color: Colors.grey[200],
                                    ),
                                    child: Image.asset('assets/$value.png')
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              ],
            ),
            const SizedBox(height: 20,),
            Row(
              children: [
                Expanded(child: CustomTextField(controller: fromController, obscureText: false, boxHeight: 40, hintText: 'From Place',)),
                const SizedBox(width: 10),
                Expanded(child: CustomTextField(controller: toController, obscureText: false, boxHeight: 40, hintText: 'To Place',)),
                const SizedBox(width: 10),
                InkWell(
                  onTap: (){
                    changeDate(context);
                  },
                  child: SizedBox(
                    height: 38,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        const Icon(Icons.date_range_rounded, color: Colors.blue, size: 37,),
                        Column(
                          children: [
                            const SizedBox(height: 13,),
                            Container(
                                alignment: Alignment.center,
                                height: 18,
                                width: 21,
                                color: Colors.grey[200],
                                child: Text('${selectedDate.day}' , style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.blue),)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20,),
            TextField(
              maxLines: 2,
              maxLength: 80,
              controller: detailsController,
              decoration: const InputDecoration(
                hintText: 'Add a message (optional)',
                hintStyle: TextStyle(fontSize: 13),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.lightBlue, width: 0,),
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.lightBlue, width: 1,),
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
                filled: true,
              ),
            ),
            const SizedBox(height: 10,),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Button(
                  buttonText: 'Create',
                  textColor: Colors.green[900],
                  buttonBgColor: Colors.green[100],
                  onPressed: ()  async {
                    await submitDetails();
                  },
                  height: 40, width: 100, borderRadius: 15,
                  splashColor: Colors.green[200],
                ),
              ],)
          ],
        ),
      ),
    );
  }

  Future<void> submitDetails() async {
    if(fromController.text.isEmpty || toController.text.isEmpty){
      errorSnackMsg('Please enter all details!');
      return;
    }
    String url = '$apiBaseUrl/createRequest';
    String travelTime = '${hours[selectedHour]}:${minutes[selectedMinute]}:00';
    String travelDate = '${selectedDate.year}-${selectedDate.month}-${selectedDate.day}';
    Map<String, dynamic> data = {
      'user_id' : savedUser.id,
      "time": travelTime,
      "date": travelDate,
      "vehicle": _selectedItem,
      "from": fromController.text,
      "to": toController.text,
      "message": detailsController.text
    };
    try{
      final res = await http.post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data)
      );
      if(res.statusCode == 200){
        successSnackMsg('Request created successfully');
        pushReplacementNavigator(context, const DashboardPage());
      }
      else if(res.statusCode == 400){
        errorSnackMsg('Request creation failed');
      }
      else{
        errorSnackMsg('Server error');
      }
    } catch (e) {
      errorSnackMsg('Server error');
    }
  }

  Future<void> changeDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(context: context, initialDate: selectedDate,
          firstDate: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
          lastDate: DateTime(DateTime.now().year+1),
    );
    if (pickedDate != null && pickedDate != selectedDate) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }
}
