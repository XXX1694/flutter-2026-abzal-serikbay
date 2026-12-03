import 'dart:convert';

import 'package:http/http.dart' as http;

Map<String, dynamic> countryJson() => {
  'cca2': 'KZ',
  'name': {'common': 'Kazakhstan', 'official': 'Republic of Kazakhstan'},
  'capital': ['Astana'],
  'region': 'Asia',
  'population': 19600000,
  'flag': '🇰🇿',
  'maps': {'googleMaps': 'https://goo.gl/maps/kz'},
  'languages': {'kaz': 'Kazakh', 'rus': 'Russian'},
};

Map<String, dynamic> tripJson() => {
  'id': '7',
  'country': 'Japan',
  'startDate': '2027-04-01T00:00:00.000',
  'endDate': '2027-04-12T00:00:00.000',
  'budget': 3200,
  'notes': null,
  'rating': 5,
};

http.Response jsonResponse(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);
