import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: WelcomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              //  App Logo (replace with your image later)
              Icon(
                Icons.location_on,
                size: 100,
                color: Colors.deepPurple,
              ),

              SizedBox(height: 30),

              // Main Title
              Text(
                "Welcome to",
                style: TextStyle(
                  fontSize: 22,
                  color: Colors.grey[600],
                ),
              ),

              SizedBox(height: 5),

              Text(
                "Wake Me @ My Destination",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),

              SizedBox(height: 20),

              //  Subtitle
              Text(
                "Never miss your stop again.\nWe'll wake you up at the right place.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                ),
              ),

              SizedBox(height: 40),

              //  Start Button
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => MapScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text(
                  "Get Started",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng? destination;
  LatLng? currentLocation;

  Set<Marker> markers = {};

  double distanceInMeters = 0;

  final player = AudioPlayer();
  Timer? timer;

  @override
  void initState() {
    super.initState();
    requestPermission();
    startTracking();
  }

  //  Request location permission
  void requestPermission() async {
    await Geolocator.requestPermission();
  }

  //  Track location every 5 seconds
  void startTracking() {
    timer = Timer.periodic(Duration(seconds: 5), (timer) {
      getCurrentLocation();
    });
  }

  //  Get current location
  void getCurrentLocation() async {
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    setState(() {
      currentLocation = LatLng(position.latitude, position.longitude);

      // update current marker
      markers.removeWhere((m) => m.markerId.value == "current");

      markers.add(
        Marker(
          markerId: MarkerId("current"),
          position: currentLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueBlue),
        ),
      );

      calculateDistance();
    });
  }

  //  Calculate distance
  void calculateDistance() {
    if (currentLocation != null && destination != null) {
      distanceInMeters = Geolocator.distanceBetween(
        currentLocation!.latitude,
        currentLocation!.longitude,
        destination!.latitude,
        destination!.longitude,
      );

      print("Distance: $distanceInMeters meters");

      checkAlarm();
    }
  }

  //  Check alarm condition
  void checkAlarm() {
    if (distanceInMeters < 500) {
      triggerAlarm();
    }
  }

  //  Play alarm
  void triggerAlarm() async {
    await player.play(AssetSource('Tulasi.mp3'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Wake Me @ My Destination"),
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(13.0827, 80.2707),
          zoom: 14,
        ),
        onTap: (LatLng tappedPoint) {
          setState(() {
            destination = tappedPoint;

            // remove old destination marker
            markers.removeWhere(
                (m) => m.markerId.value == "destination");

            markers.add(
              Marker(
                markerId: MarkerId("destination"),
                position: tappedPoint,
              ),
            );
          });
        },
        markers: markers,
      ),
    );
  }
}