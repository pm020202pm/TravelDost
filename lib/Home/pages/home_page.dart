import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:travel_dost/Home/pages/create_request_page.dart';
import 'package:travel_dost/Home/widgets/batches_chips.dart';
import 'package:travel_dost/Home/widgets/user_card.dart';
import 'package:travel_dost/Home/models/others_request_model.dart';
import 'package:travel_dost/Home/widgets/my_request_card.dart';
import 'package:travel_dost/Home/models/my_request_model.dart';
import 'package:travel_dost/constants.dart';
import 'package:travel_dost/misc_functions.dart' hide emptyLottieAnimation;
import '../../Login/services/login_services.dart';
import '../../Requests/services/request_services.dart';
import '../../api.dart';
import '../../encryption.dart';
import '../../misc_widgets.dart';
import '../widgets/top_bar.dart';
import 'package:http/http.dart' as http;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  MyRequestModel myRequestModel = MyRequestModel(
      request_id: -1,
      time: '',
      date: '',
      fromPlace: '',
      vehicle: '',
      toPlace: '',
      message: '',
      fromCoordinates: [26, 82]);
  List allRequests = [];
  bool isAllRequestsLoading = true;
  bool isMyRequestLoading = true;
  bool isSearching = false;
  String _searchQuery = '';
  int limit = 8;
  int page = 1;
  bool hasMore = true;
  final TextEditingController searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  String groupValue = 'ALL';
  List<String> batches = ['Y21', 'Y22', 'Y23', 'Y24'];
  int timeFilteredRequestsCount = 0;
  int timePlaceFilteredRequestsCount = 0;

  Future<void> checkPrivateKey() async {
    // await Encryption.generateAndStoreKeys();
    // try {
    //   final secureStorage = FlutterSecureStorage();
    //   key = await secureStorage.read(key: 'private_key') ?? '';
    //   // await secureStorage.delete(key: 'private_key');
    //   if (key == '') {
    //     print('no private key');
    //     Encryption.generateAndStoreKeys();
    //   }
    // } catch (e) {
    //   print(e);
    // }
  }

  @override
  void initState() {
    super.initState();
    handleGetMyCreatedRequest(savedUser.id);
    handleGetAllRequests(savedUser.id, '', groupValue, reset: true);
    checkPrivateKey();
    Encryption.loadPrivateKeyOnAppStart();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 100 &&
        !isAllRequestsLoading &&
        hasMore) {
      setState(() {
        page++;
      });
      handleGetAllRequests(savedUser.id, _searchQuery, groupValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 50),
          Container(
            height: 66,
            child: Stack(
              // alignment: Alignment.bottomCenter,
              children: [
                AnimatedPositioned(
                    right: isSearching ? 0 : -screenSize.width,
                    top: 0,
                    bottom: 0,
                    left: isSearching ? -screenSize.width : 0,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    child: Container(
                      child: Row(
                        // crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            width: screenSize.width - 24,
                            child: Row(
                              children: [
                                const TopBar(),
                                const Spacer(),
                                OctagonalIconButton(
                                  onTap: () {
                                    setState(() {
                                      HapticFeedback.lightImpact();
                                      isSearching = !isSearching;
                                      searchController.clear();
                                      FocusScope.of(context)
                                          .requestFocus(_focusNode);
                                    });
                                  },
                                  icon: Icons.search,
                                  iconColor: blueColor,
                                  bgColor: blueColor,
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.only(left: 32.0, right: 8),
                            child: Container(
                              width: screenSize.width - 32,
                              child: Row(
                                children: [
                                  Expanded(child: search()),
                                  const SizedBox(
                                    width: 7,
                                  ),
                                  OctagonalIconButton(
                                      onTap: () async {
                                        await searchFun(searchController.text);
                                        FocusScope.of(context).unfocus();
                                      },
                                      icon: Icons.check_rounded,
                                      iconColor: yellowColor,
                                      bgColor: yellowColor),
                                ],
                              ),
                            ),
                          )
                        ],
                      ),
                    )),
              ],
            ),
          ),
          if (!isSearching) const SizedBox(height: 8),
          if (!isSearching)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: const Text('My Request'),
            ),
          if (!isSearching) const SizedBox(height: 5),
          if (!isSearching)
            MyRequestCard(
                myRequestModel: myRequestModel, isLoading: isMyRequestLoading),
          if (!isSearching) const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Column(
              children: [
                if (!isSearching)
                  Row(
                    children: [
                      const Text('Other\'s Requests'),
                      SizedBox(width: 8),
                      Container(
                        color: Colors.grey[300],
                        width: screenSize.width - 150,
                        height: 1,
                      )
                    ],
                  ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      visibilityChips2('Suggestions'),
                      BatchesChips(
                          value: 'ALL',
                          groupValue: groupValue,
                          onTap: () => handleBatchChipsTap('ALL')),
                      BatchesChips(
                          value: batches[3],
                          groupValue: groupValue,
                          onTap: () => handleBatchChipsTap(batches[3])),
                      BatchesChips(
                          value: batches[2],
                          groupValue: groupValue,
                          onTap: () => handleBatchChipsTap(batches[2])),
                      BatchesChips(
                          value: batches[1],
                          groupValue: groupValue,
                          onTap: () => handleBatchChipsTap(batches[1])),
                      BatchesChips(
                          value: batches[0],
                          groupValue: groupValue,
                          onTap: () => handleBatchChipsTap(batches[0])),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          (isAllRequestsLoading)
              ? Center(
                  child: Column(
                  children: [
                    SizedBox(
                      height: 100,
                    ),
                    CircularProgressIndicator(),
                  ],
                ))
              : allRequests.isEmpty
                  ? emptyLottieAnimation(context, screenSize.height * 0.55,
                      'Oops! No trips on the radar 🙁', '')
                  : groupValue == 'Suggestions'
                      ? Expanded(
                          child: ListView.builder(
                              padding: const EdgeInsets.only(top: 0),
                              controller: _scrollController,
                              itemCount: allRequests.length+2 + (hasMore ? 1 : 0),
                              itemBuilder: (context, index) {
                                if(index==0){
                                  return Padding(
                                    padding: const EdgeInsets.only(left: 8, top:  10),
                                    child: Text('Requests Filtered by Time and Location', style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w500, fontSize: 13),),
                                  );
                                }
                                else if(index==timePlaceFilteredRequestsCount+1){
                                  return (timeFilteredRequestsCount!=0)
                                      ? Padding(
                                    padding: const EdgeInsets.only(left: 8, top: 10),
                                    child: Text('Requests Filtered by Time only', style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w500, fontSize: 13),),
                                  ): SizedBox.shrink();
                                }
                                else {
                                  index = index>timePlaceFilteredRequestsCount+1?index-2:index-1;
                                  OthersRequestModel requestModel = OthersRequestModel.fromJson(allRequests[index]);
                                  if (index == allRequests.length+2 - 1) {
                                    return Column(
                                      children: [
                                        UserCard(requestModel: requestModel),
                                        SizedBox(
                                          height: 75,
                                        )
                                      ],
                                    );
                                  }
                                  return UserCard(requestModel: requestModel);
                                }


                              }),
                        )
                      : Expanded(
                          child: ListView.builder(
                              padding: const EdgeInsets.only(top: 0),
                              controller: _scrollController,
                              itemCount: allRequests.length + (hasMore ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == allRequests.length) {
                                  return const Center(
                                      child: CircularProgressIndicator());
                                }
                                OthersRequestModel requestModel =
                                    OthersRequestModel.fromJson(
                                        allRequests[index]);
                                if (index == allRequests.length - 1) {
                                  return Column(
                                    children: [
                                      UserCard(requestModel: requestModel),
                                      SizedBox(
                                        height: 75,
                                      )
                                    ],
                                  );
                                }
                                return UserCard(requestModel: requestModel);
                              }),
                        ),
        ],
      ),
    );
  }

  Future<void> searchFun(String value) async {
    setState(() {
      _searchQuery = value;
      page = 1;
      allRequests.clear();
      hasMore = true;
    });
    await handleGetAllRequests(savedUser.id, _searchQuery, groupValue,
        reset: true);
  }

  Widget search() {
    return Container(
      width: 100,
      height: 48,
      decoration: BoxDecoration(
        border: Border.all(color: blueColor),
        borderRadius: BorderRadius.circular(10),
        color: blueColor.withOpacity(0.1),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              focusNode: _focusNode,
              onSubmitted: (val) async {
                await searchFun(searchController.text);
              },
              controller: searchController,
              decoration: const InputDecoration(
                hintText: "Search...",
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(6.0),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(3),
            child: OctagonalIconButton(
              onTap: () async {
                if (searchController.text.isNotEmpty) await searchFun('');
                setState(() {
                  HapticFeedback.lightImpact();
                  isSearching = !isSearching;
                  searchController.clear();
                  FocusScope.of(context).unfocus();
                });
              },
              icon: Icons.close_rounded,
              iconColor: Colors.red,
              bgColor: Colors.red.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> handleGetMyCreatedRequest(int userId) async {
    myRequestModel = await RequestServices.getMyCreatedRequest(userId);
    isMyRequestLoading = false;
    if (mounted) setState(() {});
  }

  Future<void> handleGetAllRequests(
      int userId, String searchQuery, String group,
      {bool reset = false}) async {
    if (reset) {
      page = 1;
      allRequests.clear();
      hasMore = true;
      isAllRequestsLoading = true;
      setState(() {});
    }

    List newRequests = await RequestServices.getAllRequests(
        userId, searchQuery, limit, page, group);
    if (mounted) {
      setState(() {
        isAllRequestsLoading = false;
        if (newRequests.length < limit) {
          hasMore = false;
        }
        allRequests.addAll(newRequests);
      });
    }
  }

  void handleBatchChipsTap(String value) async {
    groupValue = value;
    await handleGetAllRequests(savedUser.id, _searchQuery, groupValue,
        reset: true);
    if (mounted) setState(() {});
    print(groupValue);
  }

  Widget visibilityChips2(String value) {
    return Padding(
      padding: const EdgeInsets.only(right: 8, top: 8),
      child: InkWell(
        radius: 12,
        onTap: () async {
          groupValue = value;
          await getSuggestions(savedUser.id);
        },
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: groupValue == value
                  ? Colors.blue.shade100
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  width: 1,
                  color: groupValue == value
                      ? Colors.blue.shade400
                      : Colors.grey.shade400)),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text('Smart',
                    style: TextStyle(
                        color: groupValue == value
                            ? Colors.blue.shade800
                            : Colors.grey.shade700,
                        fontWeight: FontWeight.w800,
                        fontSize: 8)),
              ),
              const SizedBox(width: 3),
              Text(
                value,
                style: TextStyle(
                    color: groupValue == value
                        ? Colors.blue.shade800
                        : Colors.grey.shade700),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> getSuggestions(int userId) async {
    isAllRequestsLoading = true;
    allRequests.clear();
    if (mounted) setState(() {});
    if (myRequestModel.time == '' && myRequestModel.date == '') {
      successSnackMsg('Please create a request first!');
      Future.delayed(const Duration(milliseconds: 400), () {
        pushNavigator(context, CreateRequestPage());
      });
    } else {
      String myDate = myRequestModel.date.substring(0, 10);
      double myTimestampInSeconds =
          DateTime.parse(myDate + ' ' + myRequestModel.time + 'Z')
                  .toUtc()
                  .millisecondsSinceEpoch /
              (1000);
      List coordinates = myRequestModel.fromCoordinates;
      String url =
          '${API.apiBaseUrl}/getSuggestions/$userId?timestamp=$myTimestampInSeconds&fromLat=${coordinates[0]}&fromLon=${coordinates[1]}';
      try {
        final res = await http.get(Uri.parse(url), headers: <String, String>{
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json; charset=UTF-8',
        });
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          allRequests = data['timePlaceFilteredRequests'];
          print(allRequests);
          timePlaceFilteredRequestsCount = allRequests.length;
          List timeFilteredRequests= data['timeFilteredRequests'];
          timeFilteredRequestsCount = timeFilteredRequests.length;
          allRequests.addAll(timeFilteredRequests);
          print(allRequests);
        }
      } catch (e) {
        print(e);
      }
    }

    isAllRequestsLoading = false;
    if (mounted) setState(() {});
  }
}
