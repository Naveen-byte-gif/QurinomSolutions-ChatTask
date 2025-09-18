import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_chat_app/my_app.dart';
import 'package:flutter_chat_app/utilities/constants.dart';
import 'package:flutter_chat_app/utilities/network.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/intl.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class LostAndFoundConversations extends StatefulWidget {
  const LostAndFoundConversations({Key? key}) : super(key: key);

  @override
  State<LostAndFoundConversations> createState() =>
      LostAndFoundConversationsState();
}

class LostAndFoundConversationsState extends State<LostAndFoundConversations> {
  late IO.Socket socket;
  List<Map<String, dynamic>> conversations = [];
  List<Map<String, dynamic>> filteredConversations = [];
  final String userId = MyApp.userId?.replaceAll('"', '') ?? "";
  final String authToken = MyApp.authTokenValue ?? "";
  bool isLoading = true;
  bool _isSearching = false;
  Timer? _debounce;
  final TextEditingController _searchController = TextEditingController();
  List<String> recentSearches = [];
  final ScrollController _scrollController = ScrollController();
  bool _isConnected = false;
  bool _hasError = false;
  String _errorMessage = '';
  bool _isLoadingMore = false;
  int _currentPage = 1;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _initSocket();
    fetchConversations();
    _fetchRecentSearches();
    _scrollController.addListener(_scrollListener);
  }

  void _initSocket() {
    try {
      socket = IO.io(
        dotenv.env['SOCKET_SERVER_URL'] ?? 'https://dev.zaanvar.com',
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .setExtraHeaders({'Authorization': 'Bearer $authToken'})
            .setQuery({'userId': userId})
            .build(),
      );

      socket.onConnect((_) {
        if (mounted) {
          setState(() {
            _isConnected = true;
            _hasError = false;
          });
        }
        debugPrint('Socket connected');
      });

      socket.onDisconnect((_) {
        if (mounted) {
          setState(() {
            _isConnected = false;
          });
        }
        debugPrint('Socket disconnected');
      });

      socket.onConnectError((err) {
        if (mounted) {
          setState(() {
            _hasError = true;
            _errorMessage = 'Connection error: ${err.toString()}';
          });
        }
        debugPrint('Socket connection error: $err');
      });

      socket.on('newMessage', (data) {
        if (mounted && data is Map<String, dynamic>) {
          _handleNewMessage(data);
        }
      });

      socket.on('messageRead', (data) {
        if (mounted && data is Map<String, dynamic>) {
          _handleMessageRead(data);
        }
      });

      socket.connect();
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'Socket initialization failed: ${e.toString()}';
        });
      }
      debugPrint('Socket initialization error: $e');
    }
  }

  void _handleNewMessage(Map<String, dynamic> data) {
    setState(() {
      final index = conversations.indexWhere(
        (c) => c['_id'] == data['conversationId'],
      );

      if (index >= 0) {
        conversations[index]['lastMessage'] = data;
        if (data['sender']?['_id'] != userId) {
          conversations[index]['unreadCount'] =
              (conversations[index]['unreadCount'] as int? ?? 0) + 1;
        }
        final updated = conversations.removeAt(index);
        conversations.insert(0, updated);
      } else {
        conversations.insert(0, {
          '_id': data['conversationId'],
          'participants': [data['sender'], data['receiver']],
          'lastMessage': data,
          'unreadCount': data['sender']?['_id'] != userId ? 1 : 0,
          'createdAt': DateTime.now().toIso8601String(),
        });
      }

      if (!_isSearching) {
        filteredConversations = List.from(conversations);
      }
    });
  }

  void _handleMessageRead(Map<String, dynamic> data) {
    setState(() {
      final index = conversations.indexWhere(
        (c) => c['_id'] == data['conversationId'],
      );
      if (index >= 0) {
        conversations[index]['unreadCount'] = 0;
        if (conversations[index]['lastMessage'] != null) {
          conversations[index]['lastMessage']['isRead'] = true;
        }
      }
    });
  }

  Future<void> fetchConversations({bool loadMore = false}) async {
    if (loadMore) {
      if (!_hasMore || _isLoadingMore) return;
      setState(() => _isLoadingMore = true);
      _currentPage++;
    } else {
      setState(() => isLoading = true);
    }

    final url =
        '${dotenv.env['SOCKET_SERVER_URL']}api/LFM/conversations?page=$_currentPage';

    try {
      final response = await ChatGetService(url).data();

      if (response is List && response.length >= 2 && response[0] == 200) {
        final data = response[1];
        if (data is Map<String, dynamic> && data['conversations'] is List) {
          final newConversations = List<Map<String, dynamic>>.from(
            data['conversations'],
          );

          if (loadMore) {
            if (newConversations.isEmpty) {
              setState(() => _hasMore = false);
            } else {
              setState(() {
                conversations.addAll(newConversations);
                filteredConversations = List.from(conversations);
              });
            }
          } else {
            setState(() {
              conversations = newConversations
                ..sort((a, b) {
                  final aTime =
                      DateTime.tryParse(
                        a['lastMessage']?['timestamp'] ?? a['createdAt'] ?? '',
                      ) ??
                      DateTime.now();
                  final bTime =
                      DateTime.tryParse(
                        b['lastMessage']?['timestamp'] ?? b['createdAt'] ?? '',
                      ) ??
                      DateTime.now();
                  return bTime.compareTo(aTime);
                });
              filteredConversations = List.from(conversations);
              _hasMore = true;
              _currentPage = 1;
            });
          }
          setState(() {
            isLoading = false;
            _isLoadingMore = false;
            _hasError = false;
          });
          return;
        }
      }
      setState(() {
        isLoading = false;
        _isLoadingMore = false;
        _hasError = true;
        _errorMessage = 'Invalid response format';
      });
    } catch (e) {
      debugPrint('Error fetching conversations: $e');
      setState(() {
        isLoading = false;
        _isLoadingMore = false;
        _hasError = true;
        _errorMessage = 'Failed to load conversations: ${e.toString()}';
      });
    }
  }

  Future<void> _fetchRecentSearches() async {
    try {
      final url = '${dotenv.env['API_URL']}api/search/?service=LostAndFound';
      final response = await ServiceWithHeader(url).data();

      if (response != null &&
          response is List &&
          response.length >= 2 &&
          response[1] is Map<String, dynamic> &&
          response[1]['data'] is Map<String, dynamic>) {
        setState(() {
          recentSearches = List<String>.from(
            response[1]['data']['searchWords'] ?? [],
          );
        });
      }
    } catch (e) {
      debugPrint('Error fetching recent searches: $e');
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (query.isEmpty) {
        setState(() {
          _isSearching = false;
          filteredConversations = List.from(conversations);
        });
        return;
      }

      final lowercaseQuery = query.toLowerCase();
      setState(() {
        _isSearching = true;
        filteredConversations = conversations.where((conversation) {
          final participants = conversation['participants'] as List? ?? [];
          final hasParticipantMatch = participants.any(
            (participant) => (participant['name']?.toString() ?? '')
                .toLowerCase()
                .contains(lowercaseQuery),
          );

          final lastMessage =
              conversation['lastMessage'] as Map<String, dynamic>?;
          final hasMessageMatch =
              lastMessage != null &&
              (lastMessage['content']?.toString() ?? '').toLowerCase().contains(
                lowercaseQuery,
              );

          final petId = lastMessage?['petId'] as Map<String, dynamic>?;
          final hasPetMatch =
              petId != null &&
              (petId['petName']?.toString() ?? '').toLowerCase().contains(
                lowercaseQuery,
              );

          return hasParticipantMatch || hasMessageMatch || hasPetMatch;
        }).toList();
      });
    });
  }

  void _scrollListener() {
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange) {
      fetchConversations(loadMore: true);
    }
  }

  String _formatTimestamp(String timestamp) {
    try {
      // Parse and normalize to local time
      DateTime dateTime = DateTime.parse(timestamp).toLocal();

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

      if (messageDate == today) {
        // Example: 3:45 PM
        return DateFormat('h:mm a').format(dateTime);
      } else if (messageDate == yesterday) {
        return 'Yesterday';
      } else if (now.difference(dateTime).inDays < 7) {
        // Example: Monday
        return DateFormat('EEEE').format(dateTime);
      } else {
        // Example: Feb 12, 2025
        return DateFormat('MMM d, yyyy').format(dateTime);
      }
    } catch (e) {
      return timestamp;
    }
  }

  Widget _buildConnectionStatus() {
    if (!_isConnected || _hasError) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        color: _hasError ? Colors.red[100] : Colors.amber[100],
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _hasError ? Icons.error_outline : Icons.signal_wifi_off,
              size: 16,
              color: _hasError ? Colors.red : Colors.amber[800],
            ),
            const SizedBox(width: 8),
            Text(
              _hasError ? _errorMessage : 'Connecting...',
              style: TextStyle(
                fontSize: 12,
                color: _hasError ? Colors.red : Colors.amber[800],
              ),
            ),
            if (!_hasError)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.amber),
                ),
              ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildConversationList() {
    return RefreshIndicator(
      onRefresh: fetchConversations,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.only(top: 8),
        itemCount: filteredConversations.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == filteredConversations.length && _isLoadingMore) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final conversation = filteredConversations[index];
          final participants = (conversation['participants'] as List?) ?? [];
          final lastMessage =
              conversation['lastMessage'] as Map<String, dynamic>?;
          final unreadCount = conversation['unreadCount'] as int? ?? 0;

          final otherParticipant = participants.firstWhere(
            (p) => p['_id']?.toString() != userId,
            orElse: () => participants.isNotEmpty ? participants[0] : {},
          );

          final lastMessageTime = _formatTimestamp(
            conversation['lastMessage']['timestamp'],
          );
          '';

          // return ConversationListItem(

          // );
        },
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    socket.disconnect();
    socket.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constants.whiteColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              child: Row(
                children: [
                  // Search bar
                  Expanded(
                    child: Container(
                      height: 45,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(35),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 1,
                            offset: const Offset(0, 0),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        readOnly: true,
                        onTap: () {},
                        decoration: InputDecoration(
                          hintText: "Search",
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: Color(0xff121212),
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.clear,
                                    color: Colors.grey,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _searchController.clear();
                                      _isSearching = false;
                                      filteredConversations = conversations;
                                    });
                                  },
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Notification icon
                  GestureDetector(
                    onTap: () {
                      // Handle notification tap
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(35),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 0.5,
                            color: Colors.black.withOpacity(0.1),
                            offset: const Offset(0, 0),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: Constants.greyLightColor, thickness: 0.5),
            // _buildConnectionStatus(),
            // Expanded(
            //   child: isLoading
            //       ? ListView.builder(
            //           padding: EdgeInsets.zero,
            //           shrinkWrap: true,
            //           physics: NeverScrollableScrollPhysics(),
            //           itemCount: 12,
            //           itemBuilder: (context, index) {
            //             return Padding(
            //               padding: const EdgeInsets.symmetric(vertical: 8.0),
            //               child: AllFavListLoader(),
            //             );
            //           },
            //         )
            //       : filteredConversations.isEmpty
            //       ? _buildEmptyState()
            //       : _buildConversationList(),
            // ),
          ],
        ),
      ),
    );
  }
}
