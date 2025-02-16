
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:travel_dost/Home/widgets/user_card.dart';
import 'package:travel_dost/Home/models/othersRequestModel.dart';
import 'package:travel_dost/Home/widgets/my_request_card.dart';
import 'package:travel_dost/Home/models/myRequestModel.dart';
import 'package:travel_dost/api.dart';
import 'package:travel_dost/constants.dart';
import '../../misc_widgets.dart';
import '../widgets/top_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  MyRequestModel myRequestModel = MyRequestModel(request_id: -1, time: '', date: '', fromPlace: '', vehicle: '', toPlace: '', message: '');
  List allRequests = [];
  bool isAllRequestsLoading=true;
  bool isMyRequestLoading = true;
  bool isSearching = false;
  String _searchQuery = '';
  int limit=4;
  int page=1;
  bool hasMore = true;
  final TextEditingController searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    handleGetMyCreatedRequest(savedUser.id);
    handleGetAllRequests(savedUser.id,'', reset: true);
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    print('inside');
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 100 && !isAllRequestsLoading && hasMore) {
      setState(() {
        page++;
      });
      handleGetAllRequests(savedUser.id, _searchQuery);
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
                            width: screenSize.width-24,
                            child: Row(

                              children: [
                                const TopBar(),
                                // pageTitleText('Matches'),
                                const Spacer(),
                                OctagonalIconButton(
                                  onTap: () {
                                    setState(() {
                                      HapticFeedback.lightImpact();
                                      isSearching = !isSearching;
                                      searchController.clear();
                                      FocusScope.of(context).requestFocus(_focusNode);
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
                            padding: const EdgeInsets.only(left: 32.0, right: 8),
                            child: Container(
                              width: screenSize.width-32,
                              child: Row(
                                children: [
                                  Expanded(child: search()),
                                  const SizedBox(width: 7,),
                                  OctagonalIconButton(
                                    onTap: () async {
                                      if(searchController.text.isNotEmpty) await searchFun('');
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
                                ],
                              ),
                            ),
                          )
                        ],
                      ),
                    )
                ),
              ],
            ),
          ),
          // const TopBar(),
          const SizedBox(height: 15),
          if(!isSearching) Padding(
            padding: const EdgeInsets.only(left: 8),
            child: const Text('My Request'),
          ),
          if(!isSearching) MyRequestCard(myRequestModel: myRequestModel, isLoading: isMyRequestLoading),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: const Text('Other\'s Request'),
          ),
          (isAllRequestsLoading)
            ? Center(child: Column(
              children: [
                SizedBox(height: 100,),
                CircularProgressIndicator(),
              ],
            ))
            : allRequests.isEmpty
            ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 100,),
                  Lottie.asset('assets/whale.json', height: 140),
                  const Text('Oops! No trips on the radar 🙁'),
                ],
              )
          )
          : Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: allRequests.length+ (hasMore ? 1 : 0),
                itemBuilder: (context, index){
                  if (index == allRequests.length) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  OthersRequestModel requestModel = OthersRequestModel.fromJson(allRequests[index]);
                  if(index==allRequests.length-1){
                    return Column(
                      children: [
                        UserCard(requestModel: requestModel),
                        SizedBox(height: 75,)
                      ],
                    );
                  }
                    return UserCard(requestModel: requestModel);
                }
            ),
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
    await handleGetAllRequests(savedUser.id, _searchQuery, reset: true);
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
                  await searchFun(searchController.text);
                  FocusScope.of(context).unfocus();
                  },
                icon: Icons.check_rounded,
                iconColor: yellowColor,
                bgColor: yellowColor
            ),
          ),
        ],
      ),
    );
  }

  Future<void> handleGetMyCreatedRequest(int userId) async {
    myRequestModel = await API.getMyCreatedRequest(userId);
    isMyRequestLoading=false;
    if(mounted) setState(() {});
  }
  Future<void> handleGetAllRequests(int userId, String searchQuery, {bool reset = false}) async {
    if (reset) {
      page = 1;
      allRequests.clear();
      hasMore = true;
      isAllRequestsLoading = true;
      setState(() {});
    }


    List newRequests = await API.getAllRequests(userId, searchQuery, limit, page);
    if(mounted){
      setState(() {
        isAllRequestsLoading = false;
        if (newRequests.length < limit) {
          hasMore = false;
        }
        allRequests.addAll(newRequests);
      });
    }
  }
}

