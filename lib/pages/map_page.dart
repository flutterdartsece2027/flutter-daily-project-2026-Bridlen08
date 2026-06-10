import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  GoogleMapController? mapController;

  static const String googleApiKey = "AIzaSyAJGUYUdhVOmp1DoDe640xRLCE7JjFZdMw"; // ← Replace this

  LatLng? currentLocation;
  LatLng destination = const LatLng(10.2381, 77.4892);
  String selectedPlace = "Kodaikanal";
  String distance = "--";
  String duration = "--";
  MapType mapType = MapType.normal;
  String? locationError; // ← new: show error to user

  final Set<Marker> markers = {};
  final Set<Polyline> polylines = {};

  final Map<String, LatLng> touristPlaces = {
    "Kodaikanal": const LatLng(10.2381, 77.4892),
    "Ooty": const LatLng(11.4064, 76.6932),
    "Marina Beach": const LatLng(13.0500, 80.2824),
    "Kanyakumari": const LatLng(8.0883, 77.5385),
  };

  @override
  void initState() {
    super.initState();
    getCurrentLocation();
  }

  Future<void> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => locationError = "GPS is disabled. Please enable location services.");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => locationError = "Location permission denied.");
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() => locationError = "Location permission permanently denied. Enable it in Settings.");
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      print("Location: ${position.latitude}, ${position.longitude}");

      currentLocation = LatLng(position.latitude, position.longitude);

      markers.add(Marker(
        markerId: const MarkerId("current"),
        position: currentLocation!,
        infoWindow: const InfoWindow(title: "Your Location"),
      ));

      await loadRoute();
      setState(() {});

    } catch (e) {
      print("LOCATION ERROR: $e");
      setState(() => locationError = "Failed to get location: $e");
    }
  }

  Future<void> loadRoute() async {
    if (currentLocation == null) return;

    markers.removeWhere((m) => m.markerId.value == "destination");
    markers.add(Marker(
      markerId: const MarkerId("destination"),
      position: destination,
      infoWindow: InfoWindow(title: selectedPlace),
    ));

    await getPolyline();
    await getDistanceAndTime();
    fitRoute();
  }

  Future<void> getPolyline() async {
    polylines.clear();

    PolylinePoints polylinePoints = PolylinePoints();
    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      googleApiKey: googleApiKey,
      request: PolylineRequest(
        origin: PointLatLng(currentLocation!.latitude, currentLocation!.longitude),
        destination: PointLatLng(destination.latitude, destination.longitude),
        mode: TravelMode.driving,
      ),
    );

    print("Polyline status: ${result.status}");       // ← add this
    print("Polyline error: ${result.errorMessage}");  // ← add this

    if (result.points.isNotEmpty) {
      polylines.add(Polyline(
        polylineId: const PolylineId("route"),
        color: Colors.blue,
        width: 6,
        points: result.points
            .map((p) => LatLng(p.latitude, p.longitude))
            .toList(),
      ));
    } else {
      // Show user-visible error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Route unavailable: ${result.errorMessage ?? 'Check API key'}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    setState(() {});
  }

  Future<void> getDistanceAndTime() async {
    try {
      String url =
          "https://maps.googleapis.com/maps/api/directions/json?"
          "origin=${currentLocation!.latitude},${currentLocation!.longitude}"
          "&destination=${destination.latitude},${destination.longitude}"
          "&key=$googleApiKey";

      final response = await http.get(Uri.parse(url));
      final data = jsonDecode(response.body);

      print("Directions API status: ${data['status']}"); // ← check for REQUEST_DENIED

      if (data["routes"] != null && data["routes"].isNotEmpty) {
        final leg = data["routes"][0]["legs"][0];
        setState(() {
          distance = leg["distance"]["text"];
          duration = leg["duration"]["text"];
        });
      }
    } catch (e) {
      print("Directions error: $e");
    }
  }

  void fitRoute() {
    if (currentLocation == null) return;

    LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(
        currentLocation!.latitude < destination.latitude ? currentLocation!.latitude : destination.latitude,
        currentLocation!.longitude < destination.longitude ? currentLocation!.longitude : destination.longitude,
      ),
      northeast: LatLng(
        currentLocation!.latitude > destination.latitude ? currentLocation!.latitude : destination.latitude,
        currentLocation!.longitude > destination.longitude ? currentLocation!.longitude : destination.longitude,
      ),
    );

    mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 100));
  }

  Future<void> openGoogleMaps() async {
    final url =
        "https://www.google.com/maps/dir/?api=1"
        "&destination=${destination.latitude},${destination.longitude}";
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tourist Map"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            child: DropdownButtonFormField<String>(
              value: selectedPlace,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Select Destination",
              ),
              items: touristPlaces.keys
                  .map((place) => DropdownMenuItem(value: place, child: Text(place)))
                  .toList(),
              onChanged: (value) async {
                if (value == null) return;
                selectedPlace = value;
                destination = touristPlaces[value]!;
                await loadRoute();
                setState(() {});
              },
            ),
          ),

          Expanded(
            child: currentLocation == null
                ? Center(
              child: locationError != null
                  ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_off, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      locationError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      setState(() => locationError = null);
                      getCurrentLocation();
                    },
                    child: const Text("Retry"),
                  ),
                ],
              )
                  : const CircularProgressIndicator(),
            )
                : GoogleMap(
              initialCameraPosition: CameraPosition(target: currentLocation!, zoom: 12),
              mapType: mapType,
              markers: markers,
              polylines: polylines,
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              zoomControlsEnabled: true,
              onMapCreated: (controller) => mapController = controller,
            ),
          ),

          Container(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                Text("Distance: $distance", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text("Duration: $duration", style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: openGoogleMaps,
                  icon: const Icon(Icons.navigation),
                  label: const Text("Open in Google Maps"),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        child: const Icon(Icons.layers),
        onPressed: () {
          setState(() {
            mapType = mapType == MapType.normal ? MapType.satellite : MapType.normal;
          });
        },
      ),
    );
  }
}