// This file contains configuration constants used across the app.
// You may want to keep sensitive values like the Hugging Face token out of
// version control by using a secure mechanism (e.g. flutter_dotenv) in a real
// project. For simplicity the example below uses a hard‑coded value.

class HuggingFaceConfig {
  /// The path to the model you want to use for inference.
  static const String model = 'FremyCompany/opus-mt-nl-en-healthcare';

  /// Your Hugging Face Inference API token. Replace this with your own token.
  ///
  /// **WARNING:** Do **not** commit this to a public repository. This example is
  /// provided to show where the token is used; in production you should load it
  /// from secure storage or an environment file that isn't checked in.
  static const String apiToken =
      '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';
}
