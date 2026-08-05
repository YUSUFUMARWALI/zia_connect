import '../models/support_model.dart';

class SupportRepository {
  Future<List<SupportModel>> getSupportOptions() async {
    await Future.delayed(const Duration(milliseconds: 500));

    return const [
      SupportModel(
        id: '1',
        title: 'Airport Support',
        subtitle: '+234 000 000 0000',
        icon: 'phone',
      ),
      SupportModel(
        id: '2',
        title: 'Emergency Contact',
        subtitle: 'Airport security and medical assistance',
        icon: 'emergency',
      ),
      SupportModel(
        id: '3',
        title: 'Email Support',
        subtitle: 'support@ziaconnect.com',
        icon: 'email',
      ),
    ];
  }
}
