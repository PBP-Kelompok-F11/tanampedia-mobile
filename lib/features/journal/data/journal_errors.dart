import 'package:tanampedia/core/network/api_exception.dart';

class JournalAuthException extends ApiException {
  const JournalAuthException({
    super.message = 'Masuk untuk mengakses jurnal tanaman.',
    super.statusCode = 403,
  });
}

class JournalValidationException extends ApiException {
  const JournalValidationException({required this.fields})
    : super(message: 'Periksa kembali isian yang ditandai.', statusCode: 400);

  final Map<String, String> fields;
}