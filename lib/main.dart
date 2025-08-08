import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const ShrineApp());

class ShrineApp extends StatelessWidget {
  const ShrineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(title: '神社からの駅検索', home: ShrineSearchPage());
  }
}

// 📌 Temple型（神社・寺）
class Temple {
  const Temple({required this.name, required this.lat, required this.lng, required this.address});

  final String name;
  final double lat;
  final double lng;
  final String address;
}

// 📌 検索対象の駅（山手線）
class Station {
  const Station(this.name, this.lat, this.lng);

  final String name;
  final double lat;
  final double lng;
}

// ✅ 基準地点（神社・寺）一覧（Temple型）
const List<Temple> temples = [
  Temple(name: '愛宕神社', address: '東京都港区愛宕1-5-3', lat: 35.6650691, lng: 139.7485152),
  Temple(name: '小網神社', address: '東京都中央区日本橋小網町16-23', lat: 35.6841779, lng: 139.7805744),
  Temple(name: '下総国一宮 香取神宮', address: '千葉県香取市香取1697-1', lat: 35.8861121, lng: 140.5287216),
  Temple(name: '日光東照宮', address: '栃木県日光市山内2301', lat: 36.7577916, lng: 139.5984805),
  Temple(name: '善光寺', address: '長野県長野市元善町491', lat: 36.6622551, lng: 138.1882753),
  Temple(name: '浅草寺', address: '東京都台東区浅草2-3-1', lat: 35.7134284, lng: 139.796664),
  Temple(name: '増上寺', address: '東京都港区芝公園4-7-35', lat: 35.6573, lng: 139.7478194),
  Temple(name: '熱田神宮', address: '愛知県名古屋市熱田区神宮1-1-1', lat: 35.1260036, lng: 136.9091857),
  Temple(name: '亀戸天神社', address: '東京都江東区亀戸3-6-1', lat: 35.7031439, lng: 139.8210074),
  Temple(name: '湯島聖堂', address: '東京都文京区湯島1-4-25', lat: 35.7000976, lng: 139.7668453),
];

// ✅ 山手線駅リスト（検索対象）
const List<Station> yamanoteStations = <Station>[
  Station('東京', 35.681236, 139.767125),
  Station('有楽町', 35.675069, 139.763328),
  Station('新橋', 35.666195, 139.758580),
  Station('浜松町', 35.655646, 139.757184),
  Station('田町', 35.645736, 139.747575),
  Station('高輪ゲートウェイ', 35.6423, 139.7402),
  Station('品川', 35.628471, 139.73876),
  Station('大崎', 35.61973, 139.72812),
  Station('五反田', 35.62644, 139.72301),
  Station('目黒', 35.633998, 139.71542),
  Station('恵比寿', 35.64669, 139.71014),
  Station('渋谷', 35.658517, 139.701334),
  Station('原宿', 35.67016, 139.70269),
  Station('代々木', 35.68306, 139.70201),
  Station('新宿', 35.690921, 139.700258),
  Station('新大久保', 35.701306, 139.700044),
  Station('高田馬場', 35.71226, 139.70356),
  Station('目白', 35.72168, 139.70622),
  Station('池袋', 35.728926, 139.71038),
  Station('大塚', 35.73198, 139.7284),
  Station('巣鴨', 35.73347, 139.73936),
  Station('駒込', 35.7365, 139.74693),
  Station('田端', 35.73825, 139.76003),
  Station('西日暮里', 35.7324, 139.7662),
  Station('日暮里', 35.72777, 139.77062),
  Station('鶯谷', 35.72063, 139.77895),
  Station('上野', 35.713768, 139.777254),
  Station('御徒町', 35.70724, 139.77454),
  Station('秋葉原', 35.698683, 139.773144),
  Station('神田', 35.69169, 139.77091),
];

class ShrineSearchPage extends StatefulWidget {
  const ShrineSearchPage({super.key});

  @override
  State<ShrineSearchPage> createState() => _ShrineSearchPageState();
}

class _ShrineSearchPageState extends State<ShrineSearchPage> {
  Temple? selectedTemple;
  double selectedRadius = 2.0;
  List<MapEntry<Station, double>> foundStations = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('神社からの駅検索')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('基準の神社を選択'),

              //////////////////////////////
              Wrap(
                spacing: 8,
                children: temples.map((Temple temple) {
                  return ChoiceChip(
                    label: Text(temple.name),
                    selected: selectedTemple == temple,
                    onSelected: (_) {
                      setState(() {
                        selectedTemple = temple;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              //////////////////////////////
              const Text('半径を選択'),
              Wrap(
                spacing: 8,
                children: <int>[1, 2, 3, 4, 5].map((int km) {
                  return ChoiceChip(
                    label: Text('$km km'),
                    selected: selectedRadius == km.toDouble(),
                    onSelected: (_) {
                      setState(() {
                        selectedRadius = km.toDouble();
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              //////////////////////////////
              ElevatedButton(
                onPressed: selectedTemple == null
                    ? null
                    : () {
                        final baseLat = selectedTemple!.lat;
                        final baseLng = selectedTemple!.lng;

                        final roughFiltered = _filterByBoundingBox(baseLat, baseLng, selectedRadius);

                        final result = roughFiltered
                            .map((station) {
                              final d = calcDistanceKm(baseLat, baseLng, station.lat, station.lng);
                              return MapEntry(station, d);
                            })
                            .where((entry) => entry.value <= selectedRadius)
                            .toList();

                        result.sort((a, b) => a.value.compareTo(b.value));

                        setState(() {
                          foundStations = result;
                        });
                      },
                child: const Text('Search'),
              ),
              const SizedBox(height: 24),

              //////////////////////////////
              Text('検索結果 (${foundStations.length}駅)', style: const TextStyle(fontWeight: FontWeight.bold)),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: foundStations.length,
                itemBuilder: (_, int i) {
                  final station = foundStations[i].key;
                  final distance = foundStations[i].value;
                  return ListTile(title: Text('${station.name}（${distance.toStringAsFixed(2)} km）'));
                },
              ),

              //////////////////////////////
            ],
          ),
        ),
      ),
    );
  }

  // 粗フィルタ（バウンディングボックス）
  List<Station> _filterByBoundingBox(double baseLat, double baseLng, double radiusKm) {
    const earthRadiusKm = 111.0;
    final latRange = radiusKm / earthRadiusKm;
    final lngRange = radiusKm / (earthRadiusKm * cos(baseLat * pi / 180.0));

    return yamanoteStations.where((station) {
      final latDiff = (station.lat - baseLat).abs();
      final lngDiff = (station.lng - baseLng).abs();
      return latDiff <= latRange && lngDiff <= lngRange;
    }).toList();
  }

  // 正確な距離（ハバースイン法）
  double calcDistanceKm(double lat1, double lng1, double lat2, double lng2) {
    const R = 6371.0;
    final dLat = _deg2rad(lat2 - lat1);
    final dLng = _deg2rad(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) + cos(_deg2rad(lat1)) * cos(_deg2rad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  ///
  double _deg2rad(double deg) {
    return deg * pi / 180.0;
  }
}
