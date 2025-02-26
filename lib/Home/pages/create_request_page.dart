import 'package:flutter/material.dart';
import 'package:travel_dost/Dashboard/pages/dashboard_page.dart';
import 'package:travel_dost/misc_functions.dart';
import '../../Components/button.dart';
import '../../Components/custom_textfield.dart';
import '../widgets/scrollable_list.dart';
import '../../api.dart';
import '../../constants.dart';


class CreateRequestPage extends StatefulWidget {
  const CreateRequestPage({super.key});

  @override
  State<CreateRequestPage> createState() => _CreateRequestPageState();
}

class _CreateRequestPageState extends State<CreateRequestPage> {

  // String name = '';
  // String time = ''; String date = '';
  // String imageUrl = '';
  // String fromPlace = ''; String vehicle = ''; String toPlace = '';
  // bool isDeleted=false;
  String? _selectedItem='Auto';
  // late String deleteID;
  // bool isSmallExpanded = true;
  final TextEditingController fromController = TextEditingController();
  final TextEditingController toController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();
  DateTime selectedDate = DateTime.now();
  List<String> visibility=['ALL'];
  List<String> genderVisibility=['ALL'];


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
        child: SingleChildScrollView(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    height: 110,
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
                            height: 36,
                            width: 0.9*screenSize.width-135,
                            decoration: BoxDecoration(
                                color: Colors.grey[500],
                                borderRadius: BorderRadius.circular(50)
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ScrollHour(),
                            SizedBox(width: 20, child: Text(' :', style: TextStyle(fontSize: 24),),),
                            ScrollMinute(),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    alignment: Alignment.center,
                    height: 110,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        color: Colors.grey[300]
                    ),
                    child:Column(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(left: 8, right: 8),
                            decoration: BoxDecoration(
                              color: Colors.grey[400],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(5),
                              child: const Text('Travel mode', style: TextStyle(fontSize: 11),),
                            )
                        ),
                        DropdownButton<String>(
                          menuWidth: 95,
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
                              alignment: Alignment.center,
                              value: value,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 4, bottom: 4),
                                child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      color: Colors.grey[200],
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: Image.asset('assets/$value.png', width: 55, height: 80,),
                                    )
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: 20,),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextField(controller: fromController, obscureText: false, boxHeight: 50, hintText: 'From Place',),
                  const SizedBox(height: 20),
                  CustomTextField(controller: toController, obscureText: false, boxHeight: 50, hintText: 'To Place',),
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: (){
                      changeDate(context);
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Select Date: ', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.grey.shade700),),
                        SizedBox(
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
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Visible to:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.grey.shade700),),
                        Row(
                          children: [
                            visibilityChips('ALL'),
                            visibilityChips('Y21'),
                            visibilityChips('Y22'),
                            visibilityChips('Y23'),
                            visibilityChips('Y24'),
                          ],
                        ),
                        SizedBox(height: 2,),
                        Divider(),
                        // Text('Visible to:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.grey.shade700),),
                        Row(
                          children: [
                            genderVisibilityChips('ALL'),
                            genderVisibilityChips('MALE'),
                            genderVisibilityChips('FEMALE'),
                          ],
                        )
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: 30,),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Button(
                    buttonText: 'Create',
                    textColor: Colors.green[900],
                    buttonBgColor: Colors.green[100],
                    onPressed: ()  async {
                      await handleCreateRequest();
                      // await createRequest();
                    },
                    height: 40, width: 100, borderRadius: 15,
                    splashColor: Colors.green[200],
                  ),
                ],)
            ],
          ),
        ),
      ),
    );
  }


  Widget visibilityChips(String value){
    return Padding(
      padding: const EdgeInsets.only(right: 8,top: 8),
      child: InkWell(
        onTap:(){
          if(!visibility.contains(value)){
            visibility.add(value);
          }
          else{
            visibility.remove(value);
          }
          if(mounted) setState(() {});
          print(visibility);
        },
        child: Container(
          padding: EdgeInsets.all(8),
          decoration:BoxDecoration(
              color:visibility.contains(value)? Colors.blue.shade100:Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(width: 1,color: visibility.contains(value)? Colors.blue.shade400:Colors.grey.shade400)
          ),
          child: Text(value, style: TextStyle(color: visibility.contains(value)? Colors.blue.shade800:Colors.grey.shade700),),
        ),
      ),
    );
  }
  Widget genderVisibilityChips(String value){
    return Padding(
      padding: const EdgeInsets.only(right: 8,top: 8),
      child: InkWell(
        onTap:(){
          genderVisibility.clear();
          genderVisibility.add(value);
          if(mounted) setState(() {});
          print(genderVisibility);
        },
        child: Container(
          padding: EdgeInsets.all(8),
          decoration:BoxDecoration(
              color:genderVisibility.contains(value)? Colors.blue.shade100:Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(width: 1,color: genderVisibility.contains(value)? Colors.blue.shade400:Colors.grey.shade400)
          ),
          child: Text(value, style: TextStyle(color: genderVisibility.contains(value)? Colors.blue.shade800:Colors.grey.shade700),),
        ),
      ),
    );
  }
  Future<void> handleCreateRequest() async {
    if(fromController.text.isEmpty || toController.text.isEmpty){
      errorSnackMsg('Please enter all details!');
      return;
    }
    String travelTime = '${hours[selectedHour]}:${minutes[selectedMinute]}:00';
    String travelDate = '${selectedDate.year}-${selectedDate.month}-${selectedDate.day}';
    int statusCode = await API.createRequest(savedUser.id, travelTime, travelDate, _selectedItem!, fromController.text, toController.text, detailsController.text,visibility,genderVisibility);
    if(statusCode==200){
      pushReplacementNavigator(context, const DashboardPage());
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
