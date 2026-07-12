import '../models/flight_model.dart';
import '../repository/flight_repository.dart';

class FlightService {

  final FlightRepository repository = FlightRepository();

  Future<List<FlightModel>> loadFlights() {

    return repository.getFlights();

  }

}
