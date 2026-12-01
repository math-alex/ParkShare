import 'package:flutter_test/flutter_test.dart';
import 'package:park_share/Parking_map/http_helper.dart';

void main() {
  test('reads a GeoJSON route, maneuver instructions and duration', () {
    final route = HttpHelper.parseRoute({
      'routes': [
        {
          'geometry': {
            'coordinates': [
              [-78.897, 43.945],
              [-78.895, 43.946]
            ]
          },
          'legs': [
            {
              'steps': [
                {'maneuver': {'instruction': 'Turn right on Founders Drive.'}}
              ]
            }
          ],
          'duration': 45
        }
      ]
    });
    expect(route.getPath.first.latitude, 43.945);
    expect(route.getPath.first.longitude, -78.897);
    expect(route.getPath.length, 2);
    expect(route.getInstructions.single, 'Turn right on Founders Drive.');
    expect(route.getTravelTime, 45.0);
  });

  test('an empty route produces a clear failure', () {
    expect(() => HttpHelper.parseRoute({'routes': []}), throwsStateError);
  });
}
