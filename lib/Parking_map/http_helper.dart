import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:latlong2/latlong.dart';
import 'package:park_share/Parking_map/route.dart' as r;

class HttpHelper with ChangeNotifier {
  static const String accessToken = String.fromEnvironment('MAPBOX_ACCESS_TOKEN');
  static const String urlTemplate =
      'https://api.mapbox.com/styles/v1/mapbox/streets-v12/tiles/256/{z}/{x}/{y}@2x?access_token={accessToken}';

  bool _poly = false;
  LatLng? _source;
  LatLng? _destination;

  bool get getPoly {
    return _poly;
  }

  set setPoly(bool poly) {
    _poly = poly;
    notifyListeners();
  }

  LatLng? get getSource {
    return _source;
  }

  set setSource(LatLng? source) {
    _source = source;
    notifyListeners();
  }

  LatLng? get getDestination {
    return _destination;
  }

  set setDestination(LatLng? destination) {
    _destination = destination;
    notifyListeners();
  }

  static Future<r.Route> getRoute(lat1, lng1, lat2, lng2) async {
    // For http request;
    LatLng latLng1 = LatLng(lat1, lng1);
    LatLng latLng2 = LatLng(lat2, lng2);
    String service = "directions";
    String version = "v5";
    String modeOfTravel = "mapbox/driving";
    String geometries = "geojson";
    String steps = "true";
    final queryParameters = {
      "geometries": geometries,
      "access_token": accessToken,
      "steps": steps,
    };

    var url = Uri.https(
        "api.mapbox.com",
        "/${service}/${version}/${modeOfTravel}/${latLng1.longitude},${latLng1.latitude};${latLng2.longitude},${latLng2.latitude}",
        queryParameters);
    var response = await get(url);
    if (response.statusCode != 200) {
      throw StateError('Mapbox directions returned HTTP ${response.statusCode}.');
    }
    return parseRoute(jsonDecode(response.body));
  }

  static r.Route parseRoute(Map<String, dynamic> data) {
    final routes = data['routes'] as List;
    if (routes.isEmpty) {
      throw StateError('No driving route was available.');
    }
    final route = routes.first;
    final coordinates = route['geometry']['coordinates'] as List;
    final steps = route['legs'].first['steps'] as List;
    // GeoJSON stores longitude first. Flutter map points take latitude first.
    final path = coordinates.map((pair) =>
        LatLng((pair[1] as num).toDouble(), (pair[0] as num).toDouble())).toList();
    final instructions = steps.map((step) => step['maneuver']['instruction'] as String).toList();
    return r.Route(path, instructions, (route['duration'] as num).toDouble());
  }
}
