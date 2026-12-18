import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';
import 'base_layout.dart';
import 'booking_screen.dart';
import 'api_config.dart';

// ─────────────────────────────────────────────
//  MODEL
// ─────────────────────────────────────────────
class Shelter {
  final int id;
  final String name;
  final String city;
  final String area;
  final String address1;
  final double price;
  final int availableSlots;
  final int capacity;
  final String contact;
  final String pincode;
  LatLng? latLng;

  Shelter({
    required this.id,
    required this.name,
    required this.city,
    required this.area,
    required this.address1,
    required this.price,
    required this.availableSlots,
    required this.capacity,
    required this.contact,
    required this.pincode,
    this.latLng,
  });

  factory Shelter.fromJson(Map<String, dynamic> json) {
    return Shelter(
      id: json['shelter_id'],
      name: json['shelter_name'] ?? '',
      city: json['city'] ?? '',
      area: json['area'] ?? '',
      address1: json['address1'] ?? '',
      price: double.parse(json['price'].toString()),
      availableSlots: json['available_slot_count'] ?? 0,
      capacity: json['capacity'] ?? 0,
      contact: json['contact']?.toString() ?? '',
      pincode: json['pincode']?.toString() ?? '',
    );
  }

  String get geocodeQuery => '$area, $city, India';
}

// ─────────────────────────────────────────────
//  DISTANCE HELPER (Haversine formula)
// ─────────────────────────────────────────────
double _distanceKm(LatLng a, LatLng b) {
  const R = 6371.0;
  final dLat = _deg2rad(b.latitude - a.latitude);
  final dLon = _deg2rad(b.longitude - a.longitude);
  final x = sin(dLat / 2) * sin(dLat / 2) +
      cos(_deg2rad(a.latitude)) *
          cos(_deg2rad(b.latitude)) *
          sin(dLon / 2) *
          sin(dLon / 2);
  final c = 2 * atan2(sqrt(x), sqrt(1 - x));
  return R * c;
}

double _deg2rad(double deg) => deg * (pi / 180);

// ─────────────────────────────────────────────
//  SCREEN
// ─────────────────────────────────────────────
class ShelterScreen extends StatefulWidget {
  final int loggedInUserId;
  const ShelterScreen({super.key, required this.loggedInUserId});

  @override
  State<ShelterScreen> createState() => _ShelterScreenState();
}

class _ShelterScreenState extends State<ShelterScreen>
    with SingleTickerProviderStateMixin {

  late TabController _tabController;
  GoogleMapController? _mapController;

  String searchQuery = '';
  List<Shelter> _allShelters = [];
  List<Shelter> _filtered = [];
  Set<Marker> _markers = {};
  bool _loading = true;
  String _loadingStatus = 'Loading shelters...';
  bool _showingNearby = false; // ✅ tracks if we're in "nearby" mode

  LatLng? _pendingFlyTarget;
  LatLng? _searchedLatLng; // ✅ the geocoded location of the search query

  static const CameraPosition _initialCamera = CameraPosition(
    target: LatLng(23.0225, 72.5714), // Ahmedabad
    zoom: 11,
  );

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _requestLocationAndLoad();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _requestLocationAndLoad() async {
    final status = await Permission.locationWhenInUse.request();
    debugPrint('Location permission: $status');
    await _loadShelters();
  }

  // ─────────────────────────────────────────────
  //  FETCH + GEOCODE
  // ─────────────────────────────────────────────
  Future<void> _loadShelters() async {
    setState(() {
      _loading = true;
      _loadingStatus = 'Fetching shelters...';
    });

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/shelters/'),
      );

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        final shelters = data.map((e) => Shelter.fromJson(e)).toList();
        shelters.sort((a, b) => b.id.compareTo(a.id)); // ✅ newest first
        debugPrint('Fetched ${shelters.length} shelters');

        setState(() => _loadingStatus = 'Mapping locations...');
        await _geocodeAll(shelters);

        setState(() {
          _allShelters = shelters;
          _filtered = shelters;
          _loading = false;
          _showingNearby = false;
        });

        _buildMarkers(shelters);

        final first = shelters.firstWhere(
              (s) => s.latLng != null,
          orElse: () => shelters.first,
        );
        if (first.latLng != null) {
          _pendingFlyTarget = first.latLng;
          _mapController?.animateCamera(
            CameraUpdate.newLatLngZoom(first.latLng!, 12),
          );
        }
      } else {
        setState(() => _loading = false);
        _showError('Failed to load shelters (${response.statusCode})');
      }
    } catch (e) {
      debugPrint('FETCH ERROR: $e');
      setState(() => _loading = false);
      _showError('Could not connect to server');
    }
  }

  Future<void> _geocodeAll(List<Shelter> shelters) async {
    int success = 0;
    for (final shelter in shelters) {
      try {
        List<Location> locations = [];
        try {
          locations = await locationFromAddress(shelter.geocodeQuery);
        } catch (_) {
          locations = await locationFromAddress('${shelter.city}, India');
        }

        if (locations.isNotEmpty) {
          shelter.latLng = LatLng(
            locations.first.latitude,
            locations.first.longitude,
          );
          success++;
        }
      } catch (e) {
        debugPrint('❌ Geocode FAILED for ${shelter.name}: $e');
      }
    }
    debugPrint('Geocoded $success / ${shelters.length} shelters');
  }

  void _buildMarkers(List<Shelter> shelters, {LatLng? searchCenter}) {
    final markers = <Marker>{};

    // ✅ Add search location marker if searching
    if (searchCenter != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('search_location'),
          position: searchCenter,
          infoWindow: const InfoWindow(title: 'Search Location'),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueBlue,
          ),
        ),
      );
    }

    for (final shelter in shelters) {
      if (shelter.latLng == null) continue;
      markers.add(
        Marker(
          markerId: MarkerId(shelter.id.toString()),
          position: shelter.latLng!,
          infoWindow: InfoWindow(
            title: shelter.name,
            snippet: '${shelter.area} • ₹${shelter.price.toInt()}/day',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            shelter.availableSlots > 0
                ? BitmapDescriptor.hueOrange
                : BitmapDescriptor.hueRed,
          ),
          onTap: () => _showShelterSheet(shelter),
        ),
      );
    }
    setState(() => _markers = markers);
  }

  // ─────────────────────────────────────────────
  //  SEARCH (name + area + pincode + nearby)
  // ─────────────────────────────────────────────
  Future<void> _onSearch(String value) async {
    final q = value.toLowerCase().trim();
    setState(() => searchQuery = q);

    if (q.isEmpty) {
      // Reset to all shelters
      setState(() {
        _filtered = _allShelters;
        _showingNearby = false;
        _searchedLatLng = null;
      });
      _buildMarkers(_allShelters);
      return;
    }

    // ✅ Filter by name, area, city, pincode
    final directMatches = _allShelters.where((s) =>
    s.name.toLowerCase().contains(q) ||
        s.city.toLowerCase().contains(q) ||
        s.area.toLowerCase().contains(q) ||
        s.pincode.contains(q)).toList();

    if (directMatches.isNotEmpty) {
      setState(() {
        _filtered = directMatches;
        _showingNearby = false;
        _searchedLatLng = null;
      });
      _buildMarkers(directMatches);

      // Fly to first match
      final first = directMatches.firstWhere(
            (s) => s.latLng != null,
        orElse: () => directMatches.first,
      );
      if (first.latLng != null) {
        _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(first.latLng!, 13),
        );
      }
    } else {
      // ✅ No direct matches — try geocoding the query and find nearby (5km)
      await _findNearby(q);
    }
  }

  Future<void> _findNearby(String query) async {
    setState(() {
      _loadingStatus = 'Finding nearby shelters...';
    });

    try {
      // Geocode the search query
      List<Location> locations = [];
      try {
        locations = await locationFromAddress('$query, India');
      } catch (_) {
        locations = await locationFromAddress(query);
      }

      if (locations.isEmpty) {
        setState(() {
          _filtered = [];
          _showingNearby = false;
          _searchedLatLng = null;
        });
        _buildMarkers([]);
        _showError('Location "$query" not found');
        return;
      }

      final searchLatLng = LatLng(
        locations.first.latitude,
        locations.first.longitude,
      );

      setState(() => _searchedLatLng = searchLatLng);

      // ✅ Find shelters within 5km radius
      final nearby = _allShelters.where((s) {
        if (s.latLng == null) return false;
        return _distanceKm(searchLatLng, s.latLng!) <= 5.0;
      }).toList();

      // Sort by distance
      nearby.sort((a, b) {
        final dA = _distanceKm(searchLatLng, a.latLng!);
        final dB = _distanceKm(searchLatLng, b.latLng!);
        return dA.compareTo(dB);
      });

      setState(() {
        _filtered = nearby;
        _showingNearby = true;
      });

      _buildMarkers(nearby, searchCenter: searchLatLng);

      // Fly to searched location
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(searchLatLng, 13),
      );

      if (nearby.isEmpty) {
        _showError('No shelters found within 5km of "$query"');
      }
    } catch (e) {
      debugPrint('NEARBY SEARCH ERROR: $e');
      setState(() {
        _filtered = [];
        _showingNearby = false;
      });
      _buildMarkers([]);
      _showError('Could not find location');
    }
  }

  void _showShelterSheet(Shelter shelter) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ShelterSheet(
        shelter: shelter,
        userId: widget.loggedInUserId,
        searchLatLng: _searchedLatLng,
      ),
    );
  }

  void _flyTo(Shelter shelter) {
    if (shelter.latLng == null || _mapController == null) return;
    _mapController!.animateCamera(
      CameraUpdate.newLatLngZoom(shelter.latLng!, 15),
    );
    _tabController.animateTo(0);
    Future.delayed(const Duration(milliseconds: 400), () {
      _showShelterSheet(shelter);
    });
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  // ─────────────────────────────────────────────
  //  BUILD
  // ─────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return BaseLayout(
      showSearch: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Nearby Pet Shelters",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: TextField(
              onChanged: _onSearch,
              decoration: const InputDecoration(
                icon: Icon(Icons.search),
                hintText: "Search by name, area, city or pincode...",
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // ✅ Show nearby banner when in nearby mode
          if (_showingNearby)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.radar, color: Colors.blue.shade700, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _filtered.isEmpty
                          ? 'No shelters found within 5km'
                          : 'Showing ${_filtered.length} shelter(s) within 5km',
                      style: TextStyle(color: Colors.blue.shade700, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 8),

          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: Colors.brown,
                borderRadius: BorderRadius.circular(14),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.brown,
              tabs: const [
                Tab(text: "Map View"),
                Tab(text: "List View"),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Expanded(
            child: _loading
                ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: Colors.brown),
                  const SizedBox(height: 12),
                  Text(
                    _loadingStatus,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
                : TabBarView(
              controller: _tabController,
              children: [_buildMap(), _buildList()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMap() {
    final geocodedCount = _filtered.where((s) => s.latLng != null).length;
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: GoogleMap(
            initialCameraPosition: _initialCamera,
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: true,
            onMapCreated: (controller) {
              _mapController = controller;
              if (_pendingFlyTarget != null) {
                controller.animateCamera(
                  CameraUpdate.newLatLngZoom(_pendingFlyTarget!, 12),
                );
              }
            },
          ),
        ),
        Positioned(
          top: 10,
          left: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _showingNearby ? Colors.blue : Colors.brown,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _showingNearby
                  ? '$geocodedCount within 5km'
                  : '$geocodedCount shelter${geocodedCount == 1 ? '' : 's'} on map',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildList() {
    if (_filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              _showingNearby
                  ? 'No shelters within 5km radius'
                  : 'No shelters found',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      itemCount: _filtered.length,
      itemBuilder: (context, index) {
        final shelter = _filtered[index];
        return _ShelterCard(
          shelter: shelter,
          userId: widget.loggedInUserId,
          onMapTap: shelter.latLng != null ? () => _flyTo(shelter) : null,
          distanceKm: _searchedLatLng != null && shelter.latLng != null
              ? _distanceKm(_searchedLatLng!, shelter.latLng!)
              : null,
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  SHELTER CARD
// ─────────────────────────────────────────────
class _ShelterCard extends StatelessWidget {
  final Shelter shelter;
  final int userId;
  final VoidCallback? onMapTap;
  final double? distanceKm; // ✅ show distance when in nearby mode

  const _ShelterCard({
    required this.shelter,
    required this.userId,
    this.onMapTap,
    this.distanceKm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(blurRadius: 10, color: Colors.black.withOpacity(0.08)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    shelter.name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                // ✅ Show distance badge
                if (distanceKm != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${distanceKm!.toStringAsFixed(1)} km',
                      style: TextStyle(
                          color: Colors.blue.shade700, fontSize: 12),
                    ),
                  ),
                if (onMapTap != null)
                  IconButton(
                    icon: const Icon(Icons.map_outlined, color: Colors.brown),
                    tooltip: "Show on map",
                    onPressed: onMapTap,
                  )
                else
                  const Tooltip(
                    message: 'Location unavailable',
                    child: Icon(Icons.location_off,
                        color: Colors.grey, size: 20),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              "${shelter.area}, ${shelter.city}",
              style: TextStyle(color: Colors.grey.shade700),
            ),
            if (shelter.pincode.isNotEmpty)
              Text(
                "Pincode: ${shelter.pincode}",
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "₹${shelter.price.toInt()} per day",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: shelter.availableSlots > 0
                        ? Colors.brown
                        : Colors.red,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    shelter.availableSlots > 0
                        ? "${shelter.availableSlots} Slots Available"
                        : "Full",
                    style: const TextStyle(
                        color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text("Capacity: ${shelter.capacity}",
                style: const TextStyle(fontSize: 13)),
            Text("Contact: ${shelter.contact}",
                style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: shelter.availableSlots > 0
                    ? () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookingScreen(
                        shelter: shelter, userId: userId),
                  ),
                )
                    : null,
                child: const Text("Book Shelter",
                    style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  BOTTOM SHEET
// ─────────────────────────────────────────────
class _ShelterSheet extends StatelessWidget {
  final Shelter shelter;
  final int userId;
  final LatLng? searchLatLng;

  const _ShelterSheet({
    required this.shelter,
    required this.userId,
    this.searchLatLng,
  });

  @override
  Widget build(BuildContext context) {
    final distance = searchLatLng != null && shelter.latLng != null
        ? _distanceKm(searchLatLng!, shelter.latLng!)
        : null;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  shelter.name,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              if (distance != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${distance.toStringAsFixed(1)} km away',
                    style: TextStyle(
                        color: Colors.blue.shade700, fontSize: 12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            "${shelter.area}, ${shelter.city}",
            style: TextStyle(color: Colors.grey.shade600),
          ),
          if (shelter.pincode.isNotEmpty)
            Text(
              "Pincode: ${shelter.pincode}",
              style:
              TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "₹${shelter.price.toInt()} / day",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: shelter.availableSlots > 0
                      ? Colors.brown
                      : Colors.red,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  shelter.availableSlots > 0
                      ? "${shelter.availableSlots} slots"
                      : "Full",
                  style: const TextStyle(
                      color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text("Contact: ${shelter.contact}"),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.brown,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: shelter.availableSlots > 0
                  ? () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookingScreen(
                        shelter: shelter, userId: userId),
                  ),
                );
              }
                  : null,
              child: const Text("Book Shelter",
                  style: TextStyle(color: Colors.white)),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
