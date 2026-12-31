import 'package:flutter_test/flutter_test.dart';
import 'package:metro_masr/features/metro/domain/entities/station.dart';
import 'package:metro_masr/features/metro/domain/entities/station_connection.dart';
import 'package:metro_masr/features/metro/domain/repositories/metro_repository.dart';
import 'package:metro_masr/features/metro/domain/usecases/find_shortest_path_usecase.dart';

class _LineRepository implements IMetroRepository {
  _LineRepository(this.stations, this.connections);
  final List<Station> stations;
  final List<StationConnection> connections;

  @override
  Future<List<Station>> getAllStations() async => stations;

  @override
  Future<List<StationConnection>> getAllConnections() async => connections;

  @override
  Future<List<Station>> getStationsByLine(int lineId) async =>
      stations.where((s) => s.lineId == lineId).toList();
}

void main() {
  final useCase = FindShortestPathUseCase(_LineRepository([], []));

  group('calculatePrice', () {
    const fares = <int, int>{
      1: 8,
      9: 8,
      10: 10,
      16: 10,
      17: 15,
      23: 15,
      24: 20,
      40: 20,
    };
    fares.forEach((count, fare) {
      test('$count stations → $fare EGP', () {
        expect(useCase.calculatePrice(count), fare);
      });
    });
  });

  test('a routed trip is priced by the same table', () async {
    // One straight line of 12 stations: A1 … A12.
    final stations = [
      for (var i = 1; i <= 12; i++)
        Station(
          id: i,
          nameAr: 'A$i',
          nameEn: 'A$i',
          lineId: 1,
          latitude: 0,
          longitude: 0,
          isInterchange: false,
        ),
    ];
    final connections = <StationConnection>[
      for (var i = 1; i < 12; i++) ...[
        StationConnection(fromStationId: i, toStationId: i + 1, cost: 1),
        StationConnection(fromStationId: i + 1, toStationId: i, cost: 1),
      ],
    ];
    final route = await FindShortestPathUseCase(
      _LineRepository(stations, connections),
    )(stations.first, stations.last);

    expect(route.totalPrice, useCase.calculatePrice(route.totalStations));
    expect(route.totalPrice, 10.0);
  });
}
