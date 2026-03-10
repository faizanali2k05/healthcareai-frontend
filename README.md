# ai_healthcare_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

---

## AI Agent Integration

This application now calls the Hugging Face **Inference Router** API
(`https://router.huggingface.co/v1/chat/completions` for chat) directly
from `ApiService` instead of relying on a separate Python backend.  A
few lines of Dart construct a simple conversation payload (system + user
messages) and the response text is extracted from the returned choices.

The `_model` constant in `api_service.dart` defaults to a conversational
model (`gpt-3.5-turbo`), but you can switch it to any other chat or
instruct model.  Earlier versions used a Dutch→English translation model
which would not answer user queries; make sure the chosen model supports
interactive chat if you want direct answers.

The token is stored in `_hfToken` (for demos). Replace the hard‑coded
token with secure storage or environment configuration before publishing.

> If you encounter HTTP 410 responses while testing, it means the old
> endpoint is being used; update the base URL in `ApiService` to the
> router domain as shown above.

To use your own model or token:

1. Obtain an API key from [Hugging Face](https://huggingface.co/settings/tokens).
2. Update `_hfToken` and `_model` in `lib/services/api_service.dart`.
3. Optionally remove the supabase chat history logic if you are not
   using Supabase.

The chat screen will continue to display messages and persist history in
Supabase when available, but all inference calls happen in the Flutter
app itself.

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
