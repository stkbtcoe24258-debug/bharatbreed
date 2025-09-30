import 'package:flutter/material.dart';
import '../services/api_service.dart';

class BreedsScreen extends StatefulWidget {
  const BreedsScreen({Key? key}) : super(key: key);

  @override
  State<BreedsScreen> createState() => _BreedsScreenState();
}

class _BreedsScreenState extends State<BreedsScreen> {
  List<Map<String, dynamic>> _breeds = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBreeds();
  }

  Future<void> _loadBreeds() async {
    try {
      final breeds = await ApiService.getCattleBreeds();
      setState(() {
        _breeds = breeds;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load breeds: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cattle Breeds'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_errorMessage!),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _isLoading = true;
                            _errorMessage = null;
                          });
                          _loadBreeds();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: _breeds.length,
                  itemBuilder: (context, index) {
                    final breed = _breeds[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16.0),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _showBreedDetails(context, breed),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                child: Icon(
                                  Icons.pets,
                                  color: Theme.of(context).primaryColor,
                                  size: 30,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      breed['name'] ?? 'Unknown',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${breed['purpose'] ?? 'General cattle'} • ${breed['origin'] ?? 'Unknown origin'}',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  void _showBreedDetails(BuildContext context, Map<String, dynamic> breed) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(breed['name'] ?? 'Unknown Breed'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Origin', breed['origin']),
              _buildDetailRow('Purpose', breed['purpose']),
              _buildDetailRow('Average Weight', breed['average_weight']),
              _buildDetailRow('Milk Production', breed['milk_production']),
              _buildDetailRow('Lifespan', breed['lifespan']),
              const SizedBox(height: 8),
              const Text('Characteristics:', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              if (breed['characteristics'] != null)
                ...(breed['characteristics'] as List<dynamic>)
                    .map((char) => Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: Text('• $char', style: const TextStyle(fontSize: 14)),
                        ))
                    .toList(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Text('$label: ${value ?? 'N/A'}', style: const TextStyle(fontSize: 14)),
    );
  }
}
