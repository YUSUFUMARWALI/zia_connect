import '../models/flight_model.dart';

class FlightRepository {
  Future<List<FlightModel>> getFlights() async {
    await Future.delayed(const Duration(milliseconds: 600));

    return [
      FlightModel(
        id: '1',
        airline: 'Air Peace',
        flightNo: 'P4712',
        origin: 'Abuja',
        destination: 'Gusau',
        departure: DateTime.now(),
        arrival: DateTime.now().add(const Duration(hours: 1)),
        terminal: 'T1',
        gate: 'A3',
        status: 'Boarding',
      ),

      FlightModel(
        id: '2',
        airline: 'Max Air',
        flightNo: 'VM204',
        origin: 'Lagos',
        destination: 'Gusau',
        departure: DateTime.now().add(const Duration(hours: 2)),
        arrival: DateTime.now().add(const Duration(hours: 3)),
        terminal: 'T2',
        gate: 'B5',
        status: 'On Time',
      ),

      FlightModel(
        id: '3',
        airline: 'Azman Air',
        flightNo: 'AZ118',
        origin: 'Kano',
        destination: 'Gusau',
        departure: DateTime.now().add(const Duration(hours: 5)),
        arrival: DateTime.now().add(const Duration(hours: 6)),
        terminal: 'T1',
        gate: 'A7',
        status: 'Delayed',
      ),
    ];
  }
}
