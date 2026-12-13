import 'package:flutter/material.dart';

import '../models/admin_resource.dart';
import '../repositories/admin_repository.dart';
import '../services/staff_auth_service.dart';
import 'admin_collection_screen.dart';

/// Passenger requests. Accommodation and transport requests are separate
/// collections, so they are separate tabs. Both are read-only for staff; staff
/// change the status only.
class AdminRequestsScreen extends StatelessWidget {
  const AdminRequestsScreen({
    super.key,
    required this.account,
    required this.repository,
  });

  final StaffAccount account;
  final AdminRepository repository;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Accommodation'),
              Tab(text: 'Transport'),
              Tab(text: 'Support'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                AdminCollectionScreen(
                  key: const PageStorageKey('admin-accommodation'),
                  resource: AdminResource.accommodationRequests,
                  account: account,
                  repository: repository,
                  title: 'Accommodation requests',
                  subtitle:
                      'Passenger requests are private. Staff can change the '
                      'status. The passenger and the server rules pin the '
                      'owner and the contact details.',
                ),
                AdminCollectionScreen(
                  key: const PageStorageKey('admin-transport'),
                  resource: AdminResource.transportRequests,
                  account: account,
                  repository: repository,
                  title: 'Transport requests',
                  subtitle:
                      'Passenger requests are private. Staff can change the '
                      'status. The passenger and the server rules pin the '
                      'owner and the contact details.',
                ),
                AdminCollectionScreen(
                  key: const PageStorageKey('admin-support'),
                  resource: AdminResource.supportRequests,
                  account: account,
                  repository: repository,
                  title: 'Support requests',
                  subtitle:
                      'Enquiries from passengers. Staff can change the status '
                      'and keep an internal note. The passenger never sees the '
                      'note.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
