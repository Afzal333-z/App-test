import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/service_provider.dart';
import '../../models/service_request_model.dart';

class AssignServicemenScreen extends StatefulWidget {
  final ServiceRequest request;

  const AssignServicemenScreen({
    super.key,
    required this.request,
  });

  @override
  State<AssignServicemenScreen> createState() => _AssignServicemenScreenState();
}

class _AssignServicemenScreenState extends State<AssignServicemenScreen> {
  String? _selectedServicemenId;
  bool _isAssigning = false;

  // Demo servicemen list - in production, fetch from backend
  final List<Map<String, String>> _servicemenList = [
    {'id': '3', 'name': 'Mike Servicemen'},
    {'id': '4', 'name': 'John Technician'},
    {'id': '5', 'name': 'David Electrician'},
  ];

  Future<void> _assignServicemen() async {
    if (_selectedServicemenId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a servicemen')),
      );
      return;
    }

    setState(() => _isAssigning = true);

    final serviceProvider =
        Provider.of<ServiceProvider>(context, listen: false);
    final selectedServicemen = _servicemenList.firstWhere(
      (s) => s['id'] == _selectedServicemenId,
    );

    await serviceProvider.assignServicemen(
      widget.request.id,
      selectedServicemen['id']!,
      selectedServicemen['name']!,
    );

    setState(() => _isAssigning = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Servicemen assigned successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assign Servicemen'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Request Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Customer: ${widget.request.customerName}'),
                    Text('Phone: ${widget.request.customerPhone}'),
                    Text('Address: ${widget.request.address}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Select Servicemen',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ..._servicemenList.map((servicemen) {
              final isSelected = _selectedServicemenId == servicemen['id'];
              return Card(
                color: isSelected ? Colors.blue.shade50 : null,
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(servicemen['name']!),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle, color: Colors.blue)
                      : null,
                  onTap: () {
                    setState(() => _selectedServicemenId = servicemen['id']);
                  },
                ),
              );
            }),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isAssigning ? null : _assignServicemen,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.blue,
              ),
              child: _isAssigning
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Assign',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

