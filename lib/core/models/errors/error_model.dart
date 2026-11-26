// todo: refactor the error handling
sealed class AppFailure {
  final String message;
  const AppFailure(this.message);
}

final class ImagePickFailure extends AppFailure {
  const ImagePickFailure(super.message);
}

final class ModelLoadFailure extends AppFailure {
  const ModelLoadFailure(super.message);
}

final class InferenceFailure extends AppFailure {
  const InferenceFailure(super.message);
}
