import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:travel_dost/Dashboard/pages/dashboard_page.dart';
import 'package:travel_dost/misc_functions.dart';
import '../../Components/button.dart';
import '../../Components/custom_textfield.dart';
import '../../Requests/services/request_services.dart';
import '../widgets/scrollable_list.dart';
import '../../api.dart';
import '../../constants.dart';
import 'package:http/http.dart' as http;


class CreateRequestPage extends StatefulWidget {
  const CreateRequestPage({super.key});

  @override
  State<CreateRequestPage> createState() => _CreateRequestPageState();
}

class _CreateRequestPageState extends State<CreateRequestPage> {
  String? _selectedItem='Car';
  String fromPlace='';
  String toPlace='';
  final TextEditingController fromController = TextEditingController();
  final TextEditingController toController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();
  DateTime selectedDate = DateTime.now();
  List<String> visibility=['Y21','Y22','Y23','Y24'];
  List<String> batches = ['Y21','Y22','Y23','Y24'];
  List<String> genderVisibility=['ALL'];
  bool isPlaceSearching=false;
  bool isToSearching=false;
  bool isFromSearching=false;
  final FocusNode _focusNode = FocusNode();
  List<double> fromCoordinate=[];
  List<double> toCoordinate=[];

  @override
  void dispose() {
    fromController.dispose();
    _focusNode.dispose();
    toController.dispose();
    detailsController.dispose();

    super.dispose();
  }

  List<dynamic> _places = [];

  String apiKey = dotenv.env['GOOGLE_PLACES_API_KEY'] ?? "";

  void fetchPlaces(String input) async {
    if (input.isEmpty) {
      setState(() {
        _places = [];
      });
      return;
    }
    String url = "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$input&location=26.5%2C80.2&radius=400000&key=$apiKey";
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      setState(() {
        _places = jsonDecode(response.body)["predictions"];
      });
    } else {
      print("Error fetching places: ${response.statusCode}");
    }
  }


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
              TextField(
                autofocus: isFromSearching,
                onTap: () {
                  setState(() {
                    isFromSearching= true;
                    isToSearching= false;
                    _places = [];
                  });
                },
                controller: fromController,
                decoration: InputDecoration(
                  labelText: "From",
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => fetchPlaces(value), // Fetch results on input change
              ),
              SizedBox(height: 20),
              if(isFromSearching && _places.isNotEmpty)Container(
                height: 400,
                child: ListView.builder(
                  itemCount: _places.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: ListTile(
                        tileColor: Colors.grey[200],
                        leading: Icon(Icons.location_on, color: Colors.blue),
                        title: Text(_places[index]["structured_formatting"]["main_text"]),
                        onTap: () async {
                          String placeId = _places[index]["place_id"];
                          fromCoordinate = await getLatLongFromPlaceId(placeId)??[26,82];
                          print(fromCoordinate);
                          fromController.text = _places[index]["structured_formatting"]["main_text"];
                          setState(() {
                            isFromSearching= false;
                            _places = [];
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
              if(!isFromSearching)TextField(
                autofocus: isToSearching,
                onTap: () {
                  setState(() {
                    isToSearching = true;
                    isFromSearching= false;
                    _places = [];
                  });
                },
                controller: toController,
                decoration: InputDecoration(
                  labelText: "To",
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => fetchPlaces(value), // Fetch results on input change
              ),
              SizedBox(height: 10),
              if(isToSearching && _places.isNotEmpty)Container(
                height: 400,
                child: ListView.builder(
                  itemCount: _places.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: ListTile(
                        tileColor: Colors.grey[200],
                        leading: Icon(Icons.location_on, color: Colors.blue),
                        title: Text(_places[index]["structured_formatting"]["main_text"]),
                        onTap: () async {
                          print("hello");
                          debugPrint(_places[index]["place_id"].toString());
                          String placeId = _places[index]["place_id"];
                          toCoordinate = await getLatLongFromPlaceId(placeId)??[26,82];
                          print(toCoordinate);
                          toController.text = _places[index]["structured_formatting"]["main_text"];
                          setState(() {
                            isToSearching = false;
                            _places = [];
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
              if(!isToSearching && !isFromSearching) SizedBox(height: 15),
              if(!isToSearching && !isFromSearching)Row(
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
              if(!isToSearching && !isFromSearching) SizedBox(height: 15),
              if(!isToSearching && !isFromSearching)Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10),
                  InkWell(
                    onTap: (){
                      changeDate(context);
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Select Date: ', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.grey.shade700),),
                        Column(
                          children: [
                            Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: Colors.grey[200],
                                    border: Border.all(width: 1,color: Colors.grey.shade400)
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6),
                                  child: Row(
                                    children: [
                                      Text('${selectedDate.day}' , style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.blue),),
                                      const SizedBox(width: 5,),
                                      Text(months[selectedDate.month-1] , style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.blue),),
                                    ],
                                  ),
                                )),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Visible to:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.grey.shade700),),
                      Row(
                        children: [
                          visibilityChips('ALL'),
                          visibilityChips(batches[0]),
                          visibilityChips(batches[1]),
                          visibilityChips(batches[2]),
                          visibilityChips(batches[3]),
                        ],
                      ),
                      SizedBox(height: 5,),
                      Divider(),
                      Row(
                        children: [
                          genderVisibilityChips('ALL'),
                          genderVisibilityChips('MALE'),
                          genderVisibilityChips('FEMALE'),
                        ],
                      )
                    ],
                  ),
                  SizedBox(height: 20,),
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
            if(value=='ALL'){
              visibility.clear();
              visibility.addAll(batches);
            }
            else if(visibility.contains('ALL')){
              visibility.remove('ALL');
              visibility.add(value);
            }
            else{
              visibility.add(value);
            }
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
              color:visibility.contains(value)||visibility.length==batches.length? Colors.blue.shade100:Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(width: 1,color: visibility.contains(value)||visibility.length==batches.length? Colors.blue.shade400:Colors.grey.shade400)
          ),
          child: Text(value, style: TextStyle(color: visibility.contains(value)||visibility.length==batches.length? Colors.blue.shade800:Colors.grey.shade700),),
        ),
      ),
    );
  }
  Widget genderVisibilityChips(String value){
    return Padding(
      padding: const EdgeInsets.only(right: 8,top: 5),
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
    int statusCode = await RequestServices.createRequest(savedUser.id, travelTime, travelDate, _selectedItem!, fromController.text, toController.text, detailsController.text,visibility,genderVisibility, fromCoordinate, toCoordinate);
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


  Future<List<double>?> getLatLongFromPlaceId(String placeId) async {
    final detailsUrl = "https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$apiKey";

    try {
      final response = await http.get(Uri.parse(detailsUrl));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data["status"] == "OK") {
          double lat = data["result"]["geometry"]["location"]["lat"];
          double lon = data["result"]["geometry"]["location"]["lng"];

          // Convert to int and return as List<int>
          return [lat, lon];
        }
      }
    } catch (e) {
      print("Error fetching lat/lon: $e");
    }

    return null;
  }
}



