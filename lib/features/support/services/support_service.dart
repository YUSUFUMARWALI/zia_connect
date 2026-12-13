import '../models/support_model.dart';
import '../repository/support_repository.dart';

/// Airport support contacts.
class SupportService {
  SupportService({SupportRepository? repository})
    : _repository = repository ?? FirestoreSupportRepository();

  final SupportRepository _repository;

  Future<SupportContact?> loadContact() => _repository.getContact();
}
