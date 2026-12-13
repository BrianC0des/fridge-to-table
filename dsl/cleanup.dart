library;

import 'dart:io';

import 'package:flutterflow_ai/flutterflow_ai.dart';

/// Removes dead project-level declarations that the typed DSL cannot remove.
///
/// Idempotent: removeWhere is a no-op when the entries are already gone.
const _deadEndpoints = <String>{
  'AskRecipeAI',
  'AskGeminiRecipe',
  'ScanIngredientsAI',
  'GeminiRecipe',
  'GeminiScan',
  'GeminiRecipeCompact',
};

const _deadAppStateFields = <String>{'geminiApiKey', 'groqApiKey'};

void buildCleanup(App app) {
  app.raw((project) {
    project.appState.fields.removeWhere(
      (field) =>
          _deadAppStateFields.contains(field.parameter.identifier.name),
    );
    project.backend.apiConfig.endpoints.removeWhere(
      (endpoint) => _deadEndpoints.contains(endpoint.identifier.name),
    );
  });
}

Future<void> main(List<String> args) async {
  String? apiKey;
  String? baseUrl;
  String? projectId;
  String? commitMessage;
  var dryRun = false;

  for (var i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--api-key':
        apiKey = args[++i];
      case '--base-url':
        baseUrl = args[++i];
      case '--project-id':
        projectId = args[++i];
      case '--commit-message':
        commitMessage = args[++i];
      case '--dry-run':
        dryRun = true;
      default:
        stderr.writeln('Unknown option: ${args[i]}');
        exit(64);
    }
  }

  try {
    await flutterFlowAI(
      buildCleanup,
      apiKey: apiKey,
      baseUrl: baseUrl,
      projectId: projectId,
      dryRun: dryRun,
      commitMessage: commitMessage,
    );
  } catch (error, stackTrace) {
    stderr.writeln(
      'Error: ${formatFlutterFlowAIError(error, stackTrace: stackTrace)}',
    );
    exit(1);
  }
}
