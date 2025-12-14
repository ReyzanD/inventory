/// Base interface for all models that need validation
abstract class BaseModel {
  /// Validates the model and returns true if valid
  bool validate();

  /// Returns a list of validation error messages
  /// Returns empty list if model is valid
  List<String> getValidationErrors();
}

