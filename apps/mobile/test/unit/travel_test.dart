import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rattil/domain/adhkar.dart';
import 'package:rattil/domain/rukhas.dart';
import 'package:rattil/domain/travel.dart';

void main() {
  final c = TravelContent.parse(File(TravelContent.asset).readAsStringSync());

  test('content: the three duas of «حصن المسلم» with their recordings, Muslim 686, Ibn Baz on 80 km', () {
    expect(c.duas.map((d) => d.id), [TravelContent.rideId, TravelContent.travelId, TravelContent.returnId]);
    for (final d in c.duas) {
      expect(File(d.asset).existsSync(), isTrue, reason: d.asset);
      expect(d.url, startsWith('https://www.hisnmuslim.com/audio/ar/'));
      expect(d.text, isNotEmpty);
    }
    expect(c.dua('ride')!.text, contains('لَمُنقَلِبُونَ'));
    expect(c.distanceKm, 80);
    expect(c.hadithUrl, 'https://sunnah.com/muslim:686a');
    expect(c.hadith, contains('يَعْلَى'));
    // The explanation and the topics are the fatwas of «الرخص الشرعية», word for word.
    final r = Rukhas.parse(File('assets/content/rukhas.v1.json').readAsStringSync());
    final ids = [for (final s in r.sections) for (final t in s.topics) for (final f in t.fatwas) f.id];
    for (final id in c.explain) {
      expect(ids, contains(id));
    }
    for (final t in c.topics) {
      expect(r.topic(t), isNotNull, reason: t);
    }
  });

  test('trip: one notice when 80 km or more from home, the next only after coming back near home', () {
    expect(tripStep(km: 79.9, notified: false, limitKm: 80), TripStep.none);
    expect(tripStep(km: 80, notified: false, limitKm: 80), TripStep.notify);
    expect(tripStep(km: 400, notified: true, limitKm: 80), TripStep.none);
    expect(tripStep(km: 30, notified: true, limitKm: 80), TripStep.none);
    expect(tripStep(km: travelResetKm.toDouble(), notified: true, limitKm: 80), TripStep.reset);
    // Cairo → Alexandria.
    expect(roundKm(distanceKm(30.0444, 31.2357, 31.2001, 29.9187)), inInclusiveRange(175, 185));
    expect(distanceKm(21.4225, 39.8262, 21.4225, 39.8262), 0);
  });

  test('ride: once per ride (30 minutes), the adhkar of the time from Fajr to Asr is the morning', () {
    final t = DateTime(2026, 11, 29, 8);
    expect(rideDue(t, null), isTrue);
    expect(rideDue(t, t.subtract(const Duration(minutes: 29))), isFalse);
    expect(rideDue(t, t.subtract(const Duration(minutes: 30))), isTrue);
    final fajr = DateTime(2026, 11, 29, 5, 5);
    final asr = DateTime(2026, 11, 29, 14, 40);
    expect(sessionAt(DateTime(2026, 11, 29, 5, 5), fajr: fajr, asr: asr), AdhkarSession.morning);
    expect(sessionAt(DateTime(2026, 11, 29, 14, 39), fajr: fajr, asr: asr), AdhkarSession.morning);
    expect(sessionAt(DateTime(2026, 11, 29, 14, 40), fajr: fajr, asr: asr), AdhkarSession.evening);
    expect(sessionAt(DateTime(2026, 11, 29, 3), fajr: fajr, asr: asr), AdhkarSession.evening);
  });

  test('airports (OurAirports): inside the circle of a large or medium airport with flights, nowhere else', () {
    final list = Airport.parse(File(airportsAsset).readAsStringSync());
    expect(list.length, greaterThan(3000));
    // Cairo International (CAI) and King Abdulaziz, Jeddah (JED): a point on the field.
    expect(airportAt(list, 30.1219, 31.4056)?.iata, 'CAI');
    expect(airportAt(list, 21.68, 39.156)?.iata, 'JED');
    // Tahrir Square, central Cairo: about 20 km from the airport.
    expect(airportAt(list, 30.0444, 31.2357), isNull);
  });

  test('«هل أنت مسافر؟»: airports, named bus stations and real ports (OpenStreetMap); stations need precise', () {
    final airports = TravelPlace.fromAirports(Airport.parse(File(airportsAsset).readAsStringSync()));
    final stations = TravelPlace.parseStations(File(stationsAsset).readAsStringSync());
    expect(stations.length, greaterThan(2000));
    expect(stations.where((p) => p.kind == TravelPlaceKind.port).length, greaterThan(20));
    final all = [...airports, ...stations];
    expect(placeAt(all, 30.1219, 31.4056, precise: false)?.id, 'CAI');
    // A Nile water-bus stop in Cairo is not a port.
    expect(placeAt(all, 30.0006, 31.2154), isNull);
    // Al-Mounib (governorates) microbus station, Giza.
    final mounib = stations.firstWhere((p) => p.id == 'osm:n14128561729');
    // (Al-Mounib has a few station areas side by side: one of them.)
    expect(placeAt(all, mounib.lat, mounib.lng)?.kind, TravelPlaceKind.station);
    expect(placeAt(all, mounib.lat, mounib.lng, precise: false), isNull);
  });
}

