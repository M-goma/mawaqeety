import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/core/settings.dart';
import 'package:mawaqeety/services/app_state.dart';

void main() {
  test('the place follows the phone only after 15 km', () {
    const cairo = Place.cairo;
    // ~5 km away (Nasr City): stays.
    expect(AppState.placeMoved(cairo, 30.0626, 31.3300), isFalse);
    // Giza pyramids, ~14 km: stays.
    expect(AppState.placeMoved(cairo, 29.9792, 31.1342), isFalse);
    // Alexandria, ~180 km: moves.
    expect(AppState.placeMoved(cairo, 31.2001, 29.9187), isTrue);
    // 10th of Ramadan City, ~50 km: moves.
    expect(AppState.placeMoved(cairo, 30.2967, 31.7433), isTrue);
  });
}
