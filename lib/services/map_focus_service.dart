import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

enum MapFocusKind { state, county, city, retailer }

class MapFocusRequest {
  const MapFocusRequest.state(this.stateName, {this.game})
    : kind = MapFocusKind.state,
      countyId = null,
      city = null,
      location = null,
      retailerId = null;

  const MapFocusRequest.county({
    required this.stateName,
    required this.countyId,
  }) : kind = MapFocusKind.county,
       game = null,
       city = null,
       location = null,
       retailerId = null;

  const MapFocusRequest.city({
    required this.stateName,
    required this.city,
    required this.location,
    this.countyId,
  }) : kind = MapFocusKind.city,
       game = null,
       retailerId = null;

  const MapFocusRequest.retailer({
    required this.stateName,
    required this.retailerId,
  }) : kind = MapFocusKind.retailer,
       game = null,
       countyId = null,
       city = null,
       location = null;

  final ({String name, bool scratch})? game;
  final MapFocusKind kind;
  final String stateName;
  final String? countyId;
  final String? city;
  final LatLng? location;
  final String? retailerId;
}

/// Lightweight local navigation from a favorite or dashboard card back to map.
class MapFocusService {
  MapFocusService._();

  static final ValueNotifier<MapFocusRequest?> requestedFocus =
      ValueNotifier<MapFocusRequest?>(null);

  static void focusState(String stateName) {
    requestedFocus.value = MapFocusRequest.state(stateName);
  }

  static void focusGame(
    String stateName,
    String name, {
    required bool scratch,
  }) {
    requestedFocus.value = MapFocusRequest.state(
      stateName,
      game: (name: name, scratch: scratch),
    );
  }

  static void focusCounty({
    required String stateName,
    required String countyId,
  }) {
    requestedFocus.value = MapFocusRequest.county(
      stateName: stateName,
      countyId: countyId,
    );
  }

  static void focusCity({
    required String stateName,
    required String city,
    required LatLng location,
    String? countyId,
  }) {
    requestedFocus.value = MapFocusRequest.city(
      stateName: stateName,
      city: city,
      location: location,
      countyId: countyId,
    );
  }

  static void focusRetailer({
    required String stateName,
    required String retailerId,
  }) {
    requestedFocus.value = MapFocusRequest.retailer(
      stateName: stateName,
      retailerId: retailerId,
    );
  }

  static void clear() {
    if (requestedFocus.value != null) requestedFocus.value = null;
  }
}
