import 'package:flutter/material.dart';
import '../services/api/api_service.dart';
import '../utils/logger.dart';

/// Example screen showing how to use REST API calls
/// 
/// This demonstrates:
/// - Fetching data with GET requests
/// - Handling loading/error states
/// - Executing POST/DELETE requests
/// - Refreshing data after mutations
class ExampleApiScreen extends StatefulWidget {
  const ExampleApiScreen({super.key});

  @override
  State<ExampleApiScreen> createState() => _ExampleApiScreenState();
}

class _ExampleApiScreenState extends State<ExampleApiScreen> {
  final ApiService _apiService = ApiService.instance;
  
  List<dynamic> _items = [];
  bool _isLoading = false;
  String? _error;
  bool _isCreating = false;

  @override
  void initState() {
    super.initState();
    _fetchItems();
  }

  /// Fetch items from API
  /// Expected endpoint: GET /api/items?limit=10&offset=0
  /// Expected response: { "items": [...] }
  Future<void> _fetchItems() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await _apiService.get(
        '/api/items',
        queryParameters: {
          'limit': 10,
          'offset': 0,
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _items = response.data['items'] as List? ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Failed to load items';
          _isLoading = false;
        });
      }
    } catch (e) {
      AppLogger.error('Failed to fetch items', e);
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  /// Create a new item
  /// Expected endpoint: POST /api/items
  /// Expected body: { "title": "...", "description": "...", "content": "..." }
  /// Expected response: { "item": {...} }
  Future<void> _createItem() async {
    setState(() {
      _isCreating = true;
    });

    try {
      final response = await _apiService.post(
        '/api/items',
        data: {
          'title': 'New Item ${DateTime.now().millisecondsSinceEpoch}',
          'description': 'Created from Flutter app',
          'content': 'Sample content',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Item created successfully!')),
          );
        }
        // Refresh the list
        await _fetchItems();
      }
    } catch (e) {
      AppLogger.error('Failed to create item', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCreating = false;
        });
      }
    }
  }

  /// Delete an item
  /// Expected endpoint: DELETE /api/items/{id}
  /// Expected response: { "success": true }
  Future<void> _deleteItem(String itemId) async {
    try {
      final response = await _apiService.delete('/api/items/$itemId');

      if (response.statusCode == 200 || response.statusCode == 204) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Item deleted')),
          );
        }
        // Refresh the list
        await _fetchItems();
      }
    } catch (e) {
      AppLogger.error('Failed to delete item', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('REST API Example'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _fetchItems,
          ),
        ],
      ),
      body: Column(
        children: [
          // Items list
          Expanded(
            child: _buildContent(),
          ),

          // Create button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: _isCreating ? null : _createItem,
              icon: _isCreating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add),
              label: Text(_isCreating ? 'Creating...' : 'Create Item'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    // Show loading indicator
    if (_isLoading && _items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Show error message
    if (_error != null && _items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              'Error: $_error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchItems,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    // Show empty state
    if (_items.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No items found',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Show list of items
    return RefreshIndicator(
      onRefresh: _fetchItems,
      child: ListView.builder(
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index];
          return ListTile(
            leading: CircleAvatar(
              child: Text('${index + 1}'),
            ),
            title: Text(item['title'] ?? 'No title'),
            subtitle: Text(item['description'] ?? ''),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _showDeleteDialog(item['id']?.toString() ?? ''),
            ),
          );
        },
      ),
    );
  }

  void _showDeleteDialog(String itemId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Item'),
        content: const Text('Are you sure you want to delete this item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _deleteItem(itemId);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
