class FlightModel {
  final String id;
  final String airline;
  final String flightNo;
  final String origin;
  final String destination;
  final DateTime departure;
  final DateTime arrival;
  final String terminal;
  final String gate;
  final String status;

  const FlightModel({
    required this.id,
    required this.airline,
    required this.flightNo,
    required this.origin,
    required this.destination,
    required this.departure,
    required this.arrival,
    required this.terminal,
    required this.gate,
    required this.status,
  });
}
