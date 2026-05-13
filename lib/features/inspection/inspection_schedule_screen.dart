import 'package:flutter/material.dart';

class InspectionScheduleScreen extends StatefulWidget {
  @override
  _InspectionScheduleScreenState createState() => _InspectionScheduleScreenState();
}

class _InspectionScheduleScreenState extends State<InspectionScheduleScreen> {
  String selectedSite = 'All Sites';

  final List<String> sites = [
    'All Sites',
    'Project Alpha',
    'Project Beta',
    'Project Gamma',
  ];

  final List<Map<String, dynamic>> inspections = [
    {
      'title': 'Foundation Inspection',
      'site': 'Project Alpha',
      'date': '2025-08-31',
      'time': '09:00 AM',
      'inspector': 'John Smith',
      'status': 'Scheduled',
      'type': 'Structural',
      'priority': 'High',
    },
    {
      'title': 'Electrical Systems Check',
      'site': 'Project Beta',
      'date': '2025-09-01',
      'time': '02:00 PM',
      'inspector': 'Sarah Johnson',
      'status': 'Scheduled',
      'type': 'Electrical',
      'priority': 'Medium',
    },
    {
      'title': 'Safety Compliance Review',
      'site': 'Project Gamma',
      'date': '2025-09-02',
      'time': '11:00 AM',
      'inspector': 'Mike Wilson',
      'status': 'Pending',
      'type': 'Safety',
      'priority': 'High',
    },
    {
      'title': 'Plumbing Installation Check',
      'site': 'Project Alpha',
      'date': '2025-09-03',
      'time': '10:30 AM',
      'inspector': 'Lisa Brown',
      'status': 'Scheduled',
      'type': 'Plumbing',
      'priority': 'Low',
    },
    {
      'title': 'Final Quality Assessment',
      'site': 'Project Beta',
      'date': '2025-09-05',
      'time': '03:00 PM',
      'inspector': 'David Lee',
      'status': 'Completed',
      'type': 'Quality',
      'priority': 'High',
    },
  ];

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredInspections = selectedSite == 'All Sites'
        ? inspections
        : inspections.where((inspection) => inspection['site'] == selectedSite).toList();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Inspection Schedule'),
        backgroundColor: Color(0xFF084C9D),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_today),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Section
          Container(
            color: Colors.white,
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter by Site',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButton<String>(
                    value: selectedSite,
                    isExpanded: true,
                    underline: SizedBox(),
                    items: sites.map((String site) {
                      return DropdownMenuItem<String>(
                        value: site,
                        child: Text(site),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        selectedSite = newValue!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),

          // Inspections List
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: filteredInspections.length,
              itemBuilder: (context, index) {
                final inspection = filteredInspections[index];
                return _buildInspectionCard(inspection);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: Color(0xFF084C9D),
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildInspectionCard(Map<String, dynamic> inspection) {
    Color statusColor = _getStatusColor(inspection['status']);
    Color priorityColor = _getPriorityColor(inspection['priority']);

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status and priority
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    inspection['title'],
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: priorityColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        inspection['priority'],
                        style: TextStyle(
                          color: priorityColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        inspection['status'],
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 16),

            // Site and Type
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.location_city, color: Color(0xFF084C9D), size: 16),
                      SizedBox(width: 6),
                      Text(
                        inspection['site'],
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    inspection['type'],
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),

            // Date and Time
            Row(
              children: [
                Icon(Icons.calendar_today, color: Colors.orange[600], size: 16),
                SizedBox(width: 6),
                Text(
                  inspection['date'],
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
                SizedBox(width: 16),
                Icon(Icons.access_time, color: Colors.green[600], size: 16),
                SizedBox(width: 6),
                Text(
                  inspection['time'],
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),

            // Inspector
            Row(
              children: [
                Icon(Icons.person, color: Colors.purple[600], size: 16),
                SizedBox(width: 6),
                Text(
                  'Inspector: ${inspection['inspector']}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: Icon(Icons.visibility, size: 16),
                    label: Text('View Details'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Color(0xFF084C9D),
                      side: BorderSide(color: Color(0xFF084C9D)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: inspection['status'] == 'Completed' ? null : () {},
                    icon: Icon(Icons.edit_note, size: 16),
                    label: Text('Update'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF084C9D),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'scheduled':
        return Color(0xFF084C9D);
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}