const fs = require('fs');
const file = 'lib/screens/emt_tracking_screen.dart';
let content = fs.readFileSync(file, 'utf8');

// 1. Add RoutingService import
content = content.replace("import '../services/agora_service.dart';", "import '../services/agora_service.dart';\nimport '../services/routing_service.dart';");

// 2. Add variables to _EmtTrackingScreenState
const varInsertion = `
  List<LatLng> _routePoints = [];
  DateTime? _lastRouteFetch;
  LatLng? _lastRouteEnd;

  Future<void> _fetchRouteIfNeeded(LatLng start, LatLng end) async {
    final now = DateTime.now();
    if (_lastRouteFetch == null ||
        now.difference(_lastRouteFetch!).inSeconds > 10 ||
        _lastRouteEnd != end) {
      _lastRouteFetch = now;
      _lastRouteEnd = end;
      final points = await RoutingService.getRoute(start, end);
      if (mounted && points.isNotEmpty) {
        setState(() {
          _routePoints = points;
        });
      }
    }
  }
`;
content = content.replace("bool _hasFitBounds = false;", "bool _hasFitBounds = false;" + varInsertion);

// 3. Add fetch call in build
const fetchCallInsertion = `
          // Fetch route points
          if (hasEmt) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                if (isTransporting && destPos != null) {
                  _fetchRouteIfNeeded(emtPos!, destPos);
                } else {
                  _fetchRouteIfNeeded(emtPos!, patientPos);
                }
              }
            });
          }
`;
content = content.replace("// Auto-fit bounds if we have two points and haven't fit yet", fetchCallInsertion + "\n          // Auto-fit bounds if we have two points and haven't fit yet");

// 4. Update Polyline
content = content.replace("points: isTransporting && destPos != null ? [emtPos, destPos] : [patientPos, emtPos],", "points: _routePoints.isNotEmpty ? _routePoints : (isTransporting && destPos != null ? [emtPos, destPos] : [patientPos, emtPos]),");
// Remove dotted pattern because routing looks better as a solid line
content = content.replace("pattern: const StrokePattern.dotted(),", "// pattern: const StrokePattern.dotted(),");

fs.writeFileSync(file, content);
