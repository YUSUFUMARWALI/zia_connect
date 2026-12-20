import '../../../core/errors/app_exception.dart';
import '../models/support_request_model.dart';
import '../repository/support_request_repository.dart';

/// Passenger support requests.
///
/// The service creates the reference and writes one request. It returns the
/// reference only after Firestore accepted the write.
class SupportRequestService {
  SupportRequestService({SupportRequestRepository? repository})
    : _repository = repository ?? FirestoreSupportRequestRepository();

  final SupportRequestRepository _repository;

  /// Limits checked here as well as in the form. The rules check them again.
  String? validateSubject(String value) {
    final text = value.trim();
    if (text.length < SupportRequestRules.minSubject ||
        text.length > SupportRequestRules.maxSubject) {
      return 'subject';
    }
    return null;
  }

  String? validateDescription(String value) {
    final text = value.trim();
    if (text.length < SupportRequestRules.minDescription ||
        text.length > SupportRequestRules.maxDescription) {
      return 'description';
    }
    return null;
  }

  Future<String> submit({
    required String uid,
    required SupportCategory category,
    required String subject,
    required String description,
    String contactPhone = '',
  }) async {
    if (uid.trim().isEmpty) {
      throw const AppException(AppErrorKind.unauthenticated);
    }
    final subjectError = validateSubject(subject);
    if (subjectError != null) {
      throw AppException(AppErrorKind.invalidInput, code: subjectError);
    }
    final descriptionError = validateDescription(description);
    if (descriptionError != null) {
      throw AppException(AppErrorKind.invalidInput, code: descriptionError);
    }

    final reference = generateSupportReference();
    await _repository.submit(
      uid: uid,
      reference: reference,
      category: category,
      subject: subject,
      description: description,
      contactPhone: contactPhone,
    );
    return reference;
  }

  Stream<List<SupportRequest>> watchMine(String uid, {int limit = 50}) =>
      _repository.watchMine(uid, limit: limit);
}
