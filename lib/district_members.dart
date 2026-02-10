import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class DistrictForm extends StatefulWidget {
  final String userId;
  final String phone;
  const DistrictForm({Key? key, required this.userId, required this.phone}) : super(key: key);

  @override
  _DistrictFormState createState() => _DistrictFormState();
}

class _DistrictFormState extends State<DistrictForm> {
  String? _selectedDistrict;
  List<Map<String, String>> _districtData = [];

  final List<String> _districts = [
    'Alluri Sitharama Raju',
    'Anakapalli',
    'Anantapur',
    'Annamayya',
    'Bapatla',
    'Chittoor',
    'East Godavari',
    'Eluru',
    'Guntur',
    'Kakinada',
    'Konaseema',
    'Krishna',
    'Kurnool',
    'NTR',
    'Nandyal',
    'Palnadu',
    'Parvathipuram Manyam',
    'Prakasam',
    'SPSR Nellore',
    'Sri Balaji',
    'Sri Sathya Sai',
    'Srikakulam',
    'Tirupati',
    'Visakhapatnam',
    'Vizianagaram',
    'West Godavari',
    'YSR Kadapa',
  ];

  // Map district names to district IDs (example mapping, adjust as needed)
  final Map<String, String> _districtIdMap = {'srikakulam': '1','parvathipuram manyam': '2','vizianagaram': '3','visakhapatnam': '4','Alluri Sitarama Raju': '5','Anakapalli': '6','Kakinada': '7','East Godavari': '8','Konaseema': '9',
    'Eluru': '10','West Godavari': '11','NTR': '12','Krishna': '13','Palnadu': '16','Guntur': '17','Bapatla': '18','Sri Potti Sriramulu Nellore': '19','Prakasam': '20','Kurnool': '21','Nandyal': '22','Ananthapuramu': '23','Sri Sathya Sai': '24','YSR Kadapa': '25','Annamayya': '26','tirupati':'27','Chittoor':'28'};
    // Add other district mappings here, e.g., 'Anakapalli': '1', 'Anantapur': '2', etc.
    // For now, only Eluru is mapped as per the provided API data
  

  Future<void> _fetchDistrictData(String district) async {
    final districtId = _districtIdMap[district] ?? ''; // Default to Eluru's ID if not found
    final url = 'https://aptpca.in/api/get_users_by_district.php?district_id=$districtId';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['status'] == 'success') {
          final List<dynamic> users = jsonData['data'];
          setState(() {
            _districtData = users.map((user) => {
              'Name': user['fullname'] as String,
              'Contact': user['mobile'] as String,
            }).toList();
          });
        } else {
          setState(() {
            _districtData = [];
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${jsonData['message']}')),
          );
        }
      } else {
        setState(() {
          _districtData = [];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to fetch data: ${response.statusCode}')),
        );
      }
    } catch (e) {
      setState(() {
        _districtData = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching data: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.yellow[300]!,
              Colors.yellow[300]!,
              Colors.yellow[300]!,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      _buildFormCard(),
                      const SizedBox(height: 24),
                      if (_selectedDistrict != null) _buildDataTable(),
                      const SizedBox(height: 32),
                      Text(
                        "© 2025 A.P. Tax Practitioners Association",
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.yellow[900],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.yellow[800]!.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            Row(
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  width: 50,
                  height: 50,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.business, color: Colors.white, size: 32);
                  },
                ),
                const SizedBox(width: 8),
                Text(
                  "APTPCA",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 48), // Spacer to balance the back button
          ],
        ),
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.yellow[800]!.withOpacity(0.2),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildLabeledBox("District Form", Colors.yellow[900]!),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedDistrict,
            decoration: InputDecoration(
              labelText: 'District',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              filled: true,
              fillColor: Colors.yellow[50],
            ),
            items: _districts.map((String district) {
              return DropdownMenuItem<String>(
                value: district,
                child: Text(district),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedDistrict = newValue;
                _districtData = []; // Clear previous data
                if (newValue != null) {
                  _fetchDistrictData(newValue); // Fetch data for the selected district
                }
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLabeledBox(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildDataTable() {
    // Get screen width to calculate column widths
    final double screenWidth = MediaQuery.of(context).size.width;
    // Estimate column width (divide available width by number of columns, accounting for padding)
    final double columnWidth = (screenWidth - 32 - 20) / 2; // 32 for horizontal padding, 20 for column spacing

    return Container(
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.yellow[800]!.withOpacity(0.2),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: SingleChildScrollView(
        // Enable vertical scrolling for multiple rows
        child: DataTable(
          columnSpacing: 20,
          headingRowColor: MaterialStateColor.resolveWith(
              (states) => Colors.yellow[900]!.withOpacity(0.1)),
          dataRowColor: MaterialStateColor.resolveWith(
              (states) => Colors.yellow[50]!),
          columns: [
            DataColumn(
              label: SizedBox(
                width: columnWidth,
                child: Text(
                  'Name',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            DataColumn(
              label: SizedBox(
                width: columnWidth,
                child: Text(
                  'Contact',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          rows: _districtData.isNotEmpty
              ? _districtData
                  .map(
                    (data) => DataRow(
                      cells: [
                        DataCell(
                          SizedBox(
                            width: columnWidth,
                            child: Text(
                              data['Name'] ?? '',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        DataCell(
                          SizedBox(
                            width: columnWidth,
                            child: Text(
                              data['Contact'] ?? '',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList()
              : [
                  DataRow(
                    cells: [
                      DataCell(
                        SizedBox(
                          width: columnWidth,
                          child: Text(
                            'Loading $_selectedDistrict',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      DataCell(SizedBox(width: columnWidth, child: Text(''))),
                    ],
                  ),
                ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}