import 'package:flutter/material.dart';
import 'package:flutter_chat_app/auth/login_page.dart';
import 'package:flutter_chat_app/chat/one_to_one_chat.dart';
import 'package:flutter_chat_app/styles/styles.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_chat_app/utilities/network.dart';

class AllUsersPage extends StatefulWidget {
  const AllUsersPage({super.key});

  @override
  State<AllUsersPage> createState() => _AllUsersPageState();
}

class _AllUsersPageState extends State<AllUsersPage> {
  List<dynamic> _users = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final apiUrl = '${dotenv.env['API_URL']}api/users/otherUsers';
    print("All Users apiUrl: $apiUrl");

    try {
      final response = await ServiceWithHeader(apiUrl).data();

      if (response is List && response.length == 2 && response[0] == 200) {
        final responseData = response[1];
        if (responseData != null &&
            responseData['status'] == 'success' &&
            responseData['data'] != null &&
            responseData['data'] is List) {
          setState(() {
            _users = responseData['data'];
          });
        } else {
          setState(() {
            _errorMessage = "No users found";
          });
        }
      } else {
        setState(() {
          _errorMessage = "Failed to fetch users";
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Error fetching users: $e";
      });
      print("Error fetching users: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildUserCard(dynamic user) {
    String name = user["name"] ?? "Unknown User";
    String email = user["email"] ?? "No email";
    String dob = user["dob"] ?? "Unknown";

    DateTime? dobDate;
    try {
      dobDate = DateTime.parse(dob);
    } catch (_) {
      dobDate = null;
    }

    String day = dobDate != null ? dobDate.day.toString() : "--";
    String month = dobDate != null
        ? _getMonthAbbreviation(dobDate.month)
        : "--";
    String year = dobDate != null ? dobDate.year.toString() : "--";

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.blue.shade100,
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : "?",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: TextStyles.name(context)),
                  const SizedBox(height: 4),
                  Text(email),
                ],
              ),
            ),

            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) =>
                        OneToOneChat(receiverId: user['_id']),
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: Color(0xffF5790C),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text("SMS", style: TextStyles.sms(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getMonthAbbreviation(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
        title: Text("All Users", style: TextStyles.appBar(context)),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const LoginPage()),
            );
          },
        ),
      ),

      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
            ? Center(child: Text(_errorMessage!))
            : _users.isEmpty
            ? const Center(child: Text("No users found"))
            : RefreshIndicator(
                onRefresh: _fetchUsers,
                child: ListView.builder(
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    return _buildUserCard(_users[index]);
                  },
                ),
              ),
      ),
    );
  }
}
