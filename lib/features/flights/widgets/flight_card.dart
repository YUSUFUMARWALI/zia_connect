import 'package:flutter/material.dart';
import '../models/flight_model.dart';

class FlightCard extends StatelessWidget {
  final FlightModel flight;
  final VoidCallback? onTap;

  const FlightCard({
    super.key,
    required this.flight,
    this.onTap,
  });

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'boarding':
        return Colors.orange;
      case 'on time':
        return Colors.green;
      case 'delayed':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(flight.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [

              Row(
                children: [

                  const Icon(
                    Icons.flight_takeoff,
                    size: 32,
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text(
                          flight.airline,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                        Text(
                          flight.flightNo,
                          style: const TextStyle(
                            color: Colors.grey,
                          ),
                        ),

                      ],
                    ),
                  ),

                  Chip(
                    label: Text(flight.status),
                    backgroundColor: color.withValues(alpha: .15),
                  ),

                ],
              ),

              const SizedBox(height: 16),

              Row(
                children: [

                  Expanded(
                    child: Column(
                      children: [

                        Text(
                          flight.origin,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const Icon(Icons.arrow_downward),

                        Text(
                          flight.destination,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                      ],
                    ),
                  ),

                  Expanded(
                    child: Column(
                      children: [

                        Text("Terminal ${flight.terminal}"),

                        const SizedBox(height: 4),

                        Text("Gate ${flight.gate}"),

                      ],
                    ),
                  ),

                ],
              ),

            ],
          ),
        ),
      ),
    );
  }
}