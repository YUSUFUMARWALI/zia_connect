import '../models/flight_model.dart';
import '../repository/flight_repository.dart';

/// Flight queries used by the passenger screens.
class FlightService {
  FlightService({FlightRepository? repository})
    : _repository = repository ?? FirestoreFlightRepository();

  final FlightRepository _repository;

  Future<List<FlightModel>> loadFlights(FlightDirection direction) {
    return _repository.getFlights(direction: direction);
  }

  /// Free-text search over the fields a passenger can see.
  List<FlightModel> filter(List<FlightModel> flights, String query) {
    final search = query.trim().toLowerCase();
    if (search.isEmpty) return flights;

    return flights.where((flight) {
      return flight.airline.toLowerCase().contains(search) ||
          flight.flightNumber.toLowerCase().contains(search) ||
          flight.origin.toLowerCase().contains(search) ||
          flight.destination.toLowerCase().contains(search) ||
          flight.status.name.contains(search);
    }).toList();
  }
}
