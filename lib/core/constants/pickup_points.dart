import '../../models/pickup_point.dart';

/// Branded SwiftLane pickup points. Booking from one of these is the
/// standard fare. Booking from anywhere else counts as an off point
/// pickup and adds the surcharge defined in [kOffPointSurcharge].
///
/// Coordinates are approximate neighborhood centers, close enough for
/// a student project demo. Swap these for verified coordinates before
/// using this for anything beyond coursework.
final List<PickupPoint> kSwiftLanePickupPoints = [
  // Accra
  const PickupPoint(
    id: 'acc_circle',
    name: 'Circle Interchange',
    city: 'Accra',
    latitude: 5.5716,
    longitude: -0.2280,
  ),
  const PickupPoint(
    id: 'acc_osu',
    name: 'Osu Oxford Street',
    city: 'Accra',
    latitude: 5.5560,
    longitude: -0.1830,
  ),
  const PickupPoint(
    id: 'acc_madina',
    name: 'Madina Market',
    city: 'Accra',
    latitude: 5.6685,
    longitude: -0.1670,
  ),
  const PickupPoint(
    id: 'acc_achimota',
    name: 'Achimota Retail Centre',
    city: 'Accra',
    latitude: 5.6180,
    longitude: -0.2295,
  ),
  const PickupPoint(
    id: 'acc_tema_stn',
    name: 'Tema Station',
    city: 'Accra',
    latitude: 5.5490,
    longitude: -0.2100,
  ),
  const PickupPoint(
    id: 'acc_eastlegon',
    name: 'East Legon American House',
    city: 'Accra',
    latitude: 5.6390,
    longitude: -0.1570,
  ),

  // Kumasi
  const PickupPoint(
    id: 'ksi_kejetia',
    name: 'Kejetia Market',
    city: 'Kumasi',
    latitude: 6.6960,
    longitude: -1.6244,
  ),
  const PickupPoint(
    id: 'ksi_adum',
    name: 'Adum Roundabout',
    city: 'Kumasi',
    latitude: 6.6900,
    longitude: -1.6280,
  ),
  const PickupPoint(
    id: 'ksi_bantama',
    name: 'Bantama High Street',
    city: 'Kumasi',
    latitude: 6.7080,
    longitude: -1.6270,
  ),
  const PickupPoint(
    id: 'ksi_asokwa',
    name: 'Asokwa Roundabout',
    city: 'Kumasi',
    latitude: 6.6660,
    longitude: -1.6140,
  ),
  const PickupPoint(
    id: 'ksi_suame',
    name: 'Suame Magazine',
    city: 'Kumasi',
    latitude: 6.7220,
    longitude: -1.6330,
  ),
  const PickupPoint(
    id: 'ksi_ktu',
    name: 'KNUST Main Gate',
    city: 'Kumasi',
    latitude: 6.6745,
    longitude: -1.5716,
  ),
];

/// Flat extra charge in GHS applied when a customer requests pickup
/// from a location that is not one of the branded pickup points.
const double kOffPointSurcharge = 15.0;

/// Roughly centers the map between Accra and Kumasi on first load.
const double kMapDefaultLat = 6.10;
const double kMapDefaultLng = -0.95;
const double kMapDefaultZoom = 7.4;
