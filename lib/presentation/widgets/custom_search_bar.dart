import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:louky_meteo/domain/providers/weather_provider.dart';

class CustomSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSearch;
  final VoidCallback onCurrentLocation;
  final ValueChanged<String>? onCitySelected;

  const CustomSearchBar({
    super.key,
    required this.controller,
    required this.onSearch,
    required this.onCurrentLocation,
    this.onCitySelected,
  });

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  bool _isFocused = false;
  final FocusNode _focusNode = FocusNode();
  List<String> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _onCityTap(String city) {
    // Extraire seulement le nom de la ville (sans le pays)
    final cityName = city.split(',').first.trim();
    widget.controller.text = cityName;
    widget.onCitySelected?.call(cityName);
    _focusNode.unfocus();
    setState(() {
      _suggestions = [];
    });
  }

  void _onSearchChanged(String value) async {
    if (value.length >= 2) {
      final suggestions = await Provider.of<WeatherProvider>(context, listen: false)
          .getCitySuggestions(value);
      setState(() {
        _suggestions = suggestions;
      });
    } else {
      setState(() {
        _suggestions = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focusNode,
                    decoration: const InputDecoration(
                      hintText: 'Rechercher une ville dans le monde...',
                      hintStyle: TextStyle(color: Color(0xFF7F8C8D)),
                      prefixIcon: Icon(Icons.search, color: Color(0xFF4A90E2)),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    ),
                    onSubmitted: (_) => widget.onSearch(),
                    onChanged: _onSearchChanged,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: IconButton(
                    icon: const Icon(Icons.my_location, color: Color(0xFF4A90E2)),
                    onPressed: () {
                      widget.onCurrentLocation();
                      _focusNode.unfocus();
                      setState(() {
                        _suggestions = [];
                      });
                    },
                    tooltip: 'Utiliser ma position actuelle',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _isFocused && _suggestions.isNotEmpty ? _buildSuggestions() : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Suggestions',
              style: TextStyle(
                color: Color(0xFF4A90E2),
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            ..._suggestions.map((city) => ListTile(
              leading: const Icon(Icons.location_on, size: 20, color: Color(0xFF4A90E2)),
              title: Text(
                city,
                style: const TextStyle(fontSize: 14),
              ),
              onTap: () => _onCityTap(city),
              dense: true,
              contentPadding: EdgeInsets.zero,
            )).toList(),
          ],
        ),
      ),
    );
  }
}