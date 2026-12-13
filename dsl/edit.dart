library;

import 'dart:io';

import 'package:flutterflow_ai/flutterflow_ai.dart';
import 'package:ff_app/flutterflow_project.dart' as ff;

Future<void> main(List<String> args) async {
  if (Platform.environment['_FF_AI_DSL_LAUNCHER'] != '1') {
    stdout.writeln(
      'Tip: run this through `flutterflow ai run` (validated, faster)',
    );
  }
  final options = _parseCliOptions(args);
  try {
    await flutterFlowAI(
      buildFigmaDesignOverhaul,
      apiKey: options.apiKey,
      baseUrl: options.baseUrl,
      projectName: options.projectName,
      projectId: options.projectId,
      findOrCreate: options.findOrCreate,
      allowNewProject: options.allowNewProject,
      dryRun: options.dryRun,
      commitMessage: options.commitMessage,
      validationFilter: _keepValidationError,
    );
  } catch (error, stackTrace) {
    stderr.writeln(
      'Error: ${formatFlutterFlowAIError(error, stackTrace: stackTrace)}',
    );
    exit(1);
  }
}

bool _keepValidationError(error) =>
    !error.message.contains('config file is not uploaded') &&
    !error.message.contains('config files are not uploaded');

final class _CliOptions {
  const _CliOptions({
    this.apiKey,
    this.baseUrl,
    this.projectName,
    this.projectId,
    this.findOrCreate = false,
    this.allowNewProject = false,
    this.dryRun = false,
    this.commitMessage,
  });

  final String? apiKey;
  final String? baseUrl;
  final String? projectName;
  final String? projectId;
  final bool findOrCreate;
  final bool allowNewProject;
  final bool dryRun;
  final String? commitMessage;
}

_CliOptions _parseCliOptions(List<String> args) {
  String? apiKey;
  String? baseUrl;
  String? projectName;
  String? projectId;
  String? commitMessage;
  var findOrCreate = false;
  var allowNewProject = false;
  var dryRun = false;

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    switch (arg) {
      case '--help':
      case '-h':
        _printUsage();
        exit(0);
      case '--api-key':
        apiKey = _requireValue(args, ++i, '--api-key');
      case '--base-url':
        baseUrl = _requireValue(args, ++i, '--base-url');
      case '--project-name':
        projectName = _requireValue(args, ++i, '--project-name');
      case '--project-id':
        projectId = _requireValue(args, ++i, '--project-id');
      case '--commit-message':
        commitMessage = _requireValue(args, ++i, '--commit-message');
      case '--find-or-create':
        findOrCreate = true;
      case '--allow-new-project':
        allowNewProject = true;
      case '--dry-run':
        dryRun = true;
      default:
        stderr.writeln('Unknown option: $arg');
        _printUsage();
        exit(64);
    }
  }

  return _CliOptions(
    apiKey: apiKey,
    baseUrl: baseUrl,
    projectName: projectName,
    projectId: projectId,
    findOrCreate: findOrCreate,
    allowNewProject: allowNewProject,
    dryRun: dryRun,
    commitMessage: commitMessage,
  );
}

String _requireValue(List<String> args, int index, String flag) {
  if (index >= args.length) {
    stderr.writeln('Missing value for $flag.');
    _printUsage();
    exit(64);
  }
  return args[index];
}

void _printUsage() {
  stdout.writeln('''
Run the Fridge to Table FlutterFlow AI edit flow.

Usage:
  flutterflow ai validate dsl/edit.dart [options]
  flutterflow ai run dsl/edit.dart [options]
''');
}

const _workerUrl = 'https://fridge-ai-proxy.fridgetotable-app.workers.dev';
void _hideAppBar(dynamic page, ProjectPageHandle handle, String title) {
  final appBar = handle.widgets.byPath('${handle.name}.appBar[0]').single;
  page.ensureReplaced(
    page.find(appBar),
    AppBar(key: appBar.key, name: 'AppBar', title: title, visible: false),
  );
}

void buildFigmaDesignOverhaul(App app) {
  // Persisted kitchen preferences (survive app restarts on this device).
  app.state('profileDietPref', string.withDefault('High protein'),
      persisted: true);
  app.state('profileHouseholdSize', string.withDefault('2 people'),
      persisted: true);
  app.state('profileNotificationsOn', bool_.withDefault(true),
      persisted: true);

  // ---------------------------------------------------------------------------
  // 1. Figma Design System Tokens & Typography
  // ---------------------------------------------------------------------------
  app.themeColor('primary', 0xFF2E7D32, dark: 0xFF4CAF50);
  app.themeColor('secondary', 0xFFE65100, dark: 0xFFFF8A50);
  app.themeColor('tertiary', 0xFF40916C, dark: 0xFF74C69D);
  app.themeColor('alternate', 0xFFE8ECE7, dark: 0xFF2B3530);
  app.themeColor('primaryBackground', 0xFFFBFBFA, dark: 0xFF101813);
  app.themeColor('secondaryBackground', 0xFFFFFFFF, dark: 0xFF1B2420);
  app.themeColor('primaryText', 0xFF1E293B, dark: 0xFFF1F5F9);
  app.themeColor('secondaryText', 0xFF64748B, dark: 0xFF94A3B8);

  app.themeColor('accent1', 0x262E7D32);
  app.themeColor('accent2', 0x26E65100);
  app.themeColor('accent3', 0x2610B981);
  app.themeColor('accent4', 0xCCFFFFFF);

  app.themeColor('success', 0xFF10B981);
  app.themeColor('warning', 0xFFF59E0B);
  app.themeColor('error', 0xFFEF4444);
  app.themeColor('info', 0xFF2E7D32);

  app.darkMode(enabled: false);
  app.primaryFont('Plus Jakarta Sans');
  app.secondaryFont('Plus Jakarta Sans');

  app.typography('headlineLarge', fontSize: 28, fontWeight: 800);
  app.typography('headlineMedium', fontSize: 24, fontWeight: 800);
  app.typography('headlineSmall', fontSize: 20, fontWeight: 700);
  app.typography('titleLarge', fontSize: 18, fontWeight: 700);
  app.typography('titleMedium', fontSize: 16, fontWeight: 700);
  app.typography('titleSmall', fontSize: 14, fontWeight: 600);
  app.typography('bodyLarge', fontSize: 15, fontWeight: 400, lineHeight: 1.5);
  app.typography('bodyMedium', fontSize: 13, fontWeight: 400, lineHeight: 1.45);
  app.typography('bodySmall', fontSize: 12, fontWeight: 400, lineHeight: 1.4);
  app.typography('labelLarge', fontSize: 13, fontWeight: 700);
  app.typography('labelMedium', fontSize: 11, fontWeight: 700);
  app.typography('labelSmall', fontSize: 10, fontWeight: 700);

  // ---------------------------------------------------------------------------
  // 2. Preserve Custom Functions & Cloudflare Worker Proxy Endpoints
  // ---------------------------------------------------------------------------
  final fileToBase64 = app.customFunction(
    'uploadedFileToBase64',
    args: {'file': uploadedFile},
    returns: string,
    description:
        'Converts an FFUploadedFile to a base64 string for Gemini Vision.',
    code: '''
if (file == null || file.bytes == null) {
  return '';
}
return base64Encode(file.bytes!);
''',
  );

  final pantryToText = app.customFunction(
    'pantryItemsToText',
    args: {'items': listOf(ff.Collections.pantryItems)},
    returns: string,
    description:
        'Formats Firestore pantry items into a comma-separated string for AI Chef.',
    code: '''
if (items == null || items.isEmpty) {
  return '';
}
return items
    .map((e) => e.quantity.isNotEmpty ? '\${e.name} (\${e.quantity})' : e.name)
    .join(', ');
''',
  );

  final extractTitle = app.customFunction(
    'extractRecipeTitle',
    args: {'recipeText': string, 'fallback': string},
    returns: string,
    description:
        'Extracts the Title line from compact plain-text AI recipe output.',
    code: '''
if (recipeText == null || recipeText.trim().isEmpty) {
  return fallback ?? 'AI Recipe';
}
for (final line in recipeText.split('\\n')) {
  final trimmed = line.trim();
  if (trimmed.toLowerCase().startsWith('title:')) {
    final val = trimmed.substring(6).trim();
    if (val.isNotEmpty) return val;
  }
}
return (fallback != null && fallback.trim().isNotEmpty) ? fallback.trim() : 'AI Recipe';
''',
  );

  final matchesCategory = app.customFunction(
    'matchesPantryCategory',
    args: {'qtyText': string, 'activeCategory': string},
    returns: bool_,
    description:
        'Returns true if the pantry item quantity/category matches the active filter.',
    code: '''
if (activeCategory == null || activeCategory == 'All' || activeCategory.isEmpty) {
  return true;
}
if (qtyText == null) {
  return false;
}
return qtyText.toLowerCase().contains(activeCategory.toLowerCase());
''',
  );

  final aiIngredient = app.struct('AiIngredient', {
    'name': string,
    'quantity': double_,
    'unit': string,
  });
  final aiRecipe = app.struct('AiRecipe', {
    'title': string,
    'description': string,
    'servings': int_,
    'ingredients': listOf(aiIngredient),
    'steps': listOf(string),
  });
  final aiRecipeResponse = app.struct('AiRecipeResponse', {
    'status': string,
    'message': string,
    'recipe': aiRecipe,
  });
  final aiScanIngredient = app.struct('AiScanIngredient', {
    'name': string,
    'normalizedName': string,
    'confidence': double_,
  });
  final aiScanResponse = app.struct('AiScanResponse', {
    'status': string,
    'ingredients': listOf(aiScanIngredient),
  });

  final buildRecipeRequest = app.customFunction(
    'buildRecipeRequestJson',
    args: {'ingredientsText': string, 'servings': string},
    returns: string,
    description:
        'Builds the structured /generate-recipe JSON body from pantry ingredient text.',
    code: r'''
final parts = (ingredientsText ?? '')
    .split(',')
    .map((e) => e.trim())
    .where((e) => e.isNotEmpty);
final list = <Map<String, dynamic>>[];
for (final part in parts) {
  var name = part;
  var qtyText = '';
  final paren = RegExp(r'^(.*)\(([^)]*)\)$').firstMatch(part);
  if (paren != null) {
    name = paren.group(1)!.trim();
    qtyText = paren.group(2)!.trim();
  }
  final core = qtyText.split('·').first.trim();
  double? quantity;
  String? unit;
  var quantityType = 'unknown';
  if (core.isNotEmpty) {
    final m = RegExp(r'^([0-9]+(?:\.[0-9]+)?)\s*(.*)$').firstMatch(core);
    if (m != null) {
      quantity = double.tryParse(m.group(1)!);
      unit = m.group(2)!.trim();
      if (unit!.isEmpty) unit = 'pieces';
      const household = ['pcs','pc','piece','pieces','handful','pinch','slice','slices','clove','cloves','can','cans','bunch','bunches'];
      quantityType = household.contains(unit.toLowerCase()) ? 'household' : 'measured';
    } else {
      unit = core;
      quantityType = 'household';
    }
  }
  if (name.isEmpty) continue;
  list.add({
    'name': name,
    'quantity': quantityType == 'unknown' ? null : quantity,
    'unit': quantityType == 'unknown' ? null : unit,
    'quantityType': quantityType,
  });
}
final n = (int.tryParse((servings ?? '').trim()) ?? 2).clamp(1, 12);
return jsonEncode({'servings': n, 'ingredients': list});
''',
  );

  final formatRecipe = app.customFunction(
    'formatRecipeEnvelope',
    args: {'raw': aiRecipeResponse},
    returns: string,
    description:
        'Turns the Worker recipe envelope into readable recipe text for the UI.',
    code: r'''
try {
  if (raw == null) return 'AI response could not be read. Please try again.';
  final status = raw.status;
  if (status == 'insufficient_ingredients') {
    return raw.message ?? 'Not enough ingredients for a practical recipe.';
  }
  if (status != 'success') {
    return 'AI error: ' + (raw.message ?? 'Please try again.');
  }
  final r = raw.recipe;
  if (r == null) return 'AI response could not be read. Please try again.';
  final b = StringBuffer();
  b.writeln('Title: ' + (r.title ?? 'AI Recipe'));
  final desc = r.description ?? '';
  if (desc.isNotEmpty) b.writeln(desc);
  b.writeln('Servings: ' + (r.servings ?? 2).toString());
  b.writeln('Ingredients:');
  for (final i in (r.ingredients ?? [])) {
    final q = i.quantity == null ? '' : i.quantity.toString();
    final u = i.unit ?? '';
    b.writeln('- ' + (i.name ?? '') + (q.isEmpty ? '' : ' ' + q + ' ' + u));
  }
  b.writeln('Steps:');
  var n = 1;
  for (final s in (r.steps ?? [])) {
    b.writeln(n.toString() + '. ' + s);
    n++;
  }
  return b.toString().trim();
} catch (e) {
  return 'AI response could not be read. Please try again.';
}
''',
  );

  final formatScan = app.customFunction(
    'formatScanEnvelope',
    args: {'raw': aiScanResponse},
    returns: string,
    description: 'Turns the Worker scan envelope into a comma-separated name list.',
    code: r'''
try {
  if (raw == null || raw.status != 'success') return '';
  final items = raw.ingredients ?? [];
  return items
      .map((e) => e.name ?? '')
      .where((e) => e.isNotEmpty)
      .join(', ');
} catch (e) {
  return '';
}
''',
  );

  final authTokenFn = app.customFunction(
    'currentAuthToken',
    returns: string,
    description:
        'Returns the current Firebase ID token for authenticated API calls.',
    code: 'return currentJwtToken;',
  );

  final proxyRecipe = Endpoint.post(
    'AiRecipeProxy',
    '$_workerUrl/generate-recipe',
    variables: {'requestBody': string, 'authToken': string},
    headers: const {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer <authToken>',
    },
    bodyText: '<requestBody>',
    bodyType: HttpBodyType.json,
    response: aiRecipeResponse,
  );
  app.api(proxyRecipe);

  final proxyScan = Endpoint.post(
    'AiScanProxy',
    '$_workerUrl/scan-ingredients',
    variables: {'imageBase64': string, 'authToken': string},
    headers: const {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer <authToken>',
    },
    body: const {'imageBase64': '<imageBase64>', 'mimeType': 'image/jpeg'},
    response: aiScanResponse,
  );
  app.api(proxyScan);

  // ---------------------------------------------------------------------------
  // 3. New ProfilePage (5th Tab in Figma Bottom Navigation)
  // ---------------------------------------------------------------------------
  final profilePage = app.ensurePage(
    'ProfilePage',
    route: '/profile',
    description: 'Kitchen profile, stats, cooking preferences, and sign out.',
    state: {
      'dietPref': string.withDefault('High protein'),
      'householdSize': string.withDefault('2 people'),
      'notificationsOn': bool_.withDefault(true),
    },
    body: Scaffold(
      body: Container(
        width: double.infinity,
        padding: 20,
        color: Colors.primaryBackground,
        child: Column(
          crossAxis: CrossAxis.start,
          spacing: 18,
          scrollable: true,
          children: [
            // TopBar
            Row(
              mainAxis: MainAxis.spaceBetween,
              children: [
                Column(
                  crossAxis: CrossAxis.start,
                  spacing: 4,
                  children: [
                    Text(
                      'YOUR KITCHEN PROFILE',
                      style: Styles.labelSmall,
                      color: Colors.primary,
                    ),
                    Text('Hi, Chef', style: Styles.headlineMedium),
                  ],
                ),
                Container(
                  width: 44,
                  height: 44,
                  borderRadius: 15,
                  color: Colors.hex(0xFFE4EFE3),
                  alignment: Alignment.center,
                  child: Text(
                    'A',
                    style: Styles.titleMedium,
                    color: Colors.primary,
                  ),
                ),
              ],
            ),

            // Profile Card
            Container(
              width: double.infinity,
              padding: 22,
              borderRadius: 20,
              color: Colors.secondaryBackground,
              borderColor: Colors.alternate,
              borderWidth: 1,
              child: Column(
                crossAxis: CrossAxis.center,
                spacing: 10,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    borderRadius: 22,
                    color: Colors.hex(0xFFE6F0E5),
                    alignment: Alignment.center,
                    child: Text(
                      'A',
                      style: Styles.headlineMedium,
                      color: Colors.primary,
                    ),
                  ),
                  Text(
                    const AuthUser(AuthUserField.email),
                    style: Styles.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Home cook · Smart Kitchen',
                    style: Styles.bodySmall,
                    color: Colors.secondaryText,
                  ),
                ],
              ),
            ),

            Text('Cooking preferences', style: Styles.titleMedium),

            // Settings Card
            Container(
              width: double.infinity,
              padding: 14,
              borderRadius: 17,
              color: Colors.secondaryBackground,
              borderColor: Colors.alternate,
              borderWidth: 1,
              child: Column(
                spacing: 10,
                children: [
                  Container(
                    width: double.infinity,
                    height: 56,
                    padding: 16,
                    onTap: If(
                      Equals(AppState(ff.AppState.profileDietPref), 'High protein'),
                      then: UpdateAppStateBatch([
                        UpdateAppStateMutation.set(
                          ff.AppState.profileDietPref,
                          'Vegetarian',
                        ),
                      ]),
                      orElse: UpdateAppStateBatch([
                        UpdateAppStateMutation.set(
                          ff.AppState.profileDietPref,
                          'High protein',
                        ),
                      ]),
                    ),
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Text('Dietary preferences', style: Styles.bodyMedium),
                        Row(
                          spacing: 6,
                          children: [
                            Text(
                              AppState(ff.AppState.profileDietPref),
                              style: Styles.labelMedium,
                              color: Colors.secondaryText,
                            ),
                            const Icon(
                              'chevron_right',
                              size: 18,
                              color: Colors.secondaryText,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Divider(),
                  Container(
                    width: double.infinity,
                    height: 56,
                    padding: 16,
                    onTap: If(
                      Equals(
                        AppState(ff.AppState.profileHouseholdSize),
                        '2 people',
                      ),
                      then: UpdateAppStateBatch([
                        UpdateAppStateMutation.set(
                          ff.AppState.profileHouseholdSize,
                          '4 people',
                        ),
                      ]),
                      orElse: UpdateAppStateBatch([
                        UpdateAppStateMutation.set(
                          ff.AppState.profileHouseholdSize,
                          '2 people',
                        ),
                      ]),
                    ),
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Text('Household', style: Styles.bodyMedium),
                        Row(
                          spacing: 6,
                          children: [
                            Text(
                              AppState(ff.AppState.profileHouseholdSize),
                              style: Styles.labelMedium,
                              color: Colors.secondaryText,
                            ),
                            const Icon(
                              'chevron_right',
                              size: 18,
                              color: Colors.secondaryText,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Divider(),
                  Container(
                    width: double.infinity,
                    height: 56,
                    padding: 16,
                    onTap: [
                      UpdateAppStateBatch([
                        UpdateAppStateMutation.set(
                          ff.AppState.profileNotificationsOn,
                          Not(AppState(ff.AppState.profileNotificationsOn)),
                        ),
                      ]),
                      Snackbar('Notification preference updated'),
                    ],
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Text('Notifications', style: Styles.bodyMedium),
                        Row(
                          spacing: 6,
                          children: [
                            Text(
                              CodeExpression(
                                "on == true ? 'On' : 'Off'",
                                args: {
                                  'on': AppState(ff.AppState.profileNotificationsOn),
                                },
                                returns: string,
                              ),
                              style: Styles.labelMedium,
                              color: Colors.secondaryText,
                            ),
                            const Icon(
                              'chevron_right',
                              size: 18,
                              color: Colors.secondaryText,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Divider(),
                  Container(
                    width: double.infinity,
                    height: 56,
                    padding: 16,
                    onTap: Navigate.to(ff.Pages.favoritesPage),
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Text('Saved Favorites', style: Styles.bodyMedium),
                        Row(
                          spacing: 6,
                          children: [
                            Text(
                              'View',
                              style: Styles.labelMedium,
                              color: Colors.primary,
                            ),
                            const Icon(
                              'chevron_right',
                              size: 18,
                              color: Colors.secondaryText,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Button(
              'Sign out',
              name: 'ProfileSignOutButton',
              width: double.infinity,
              variant: ButtonVariant.outlined,
              borderRadius: 13,
              padding: EdgeInsets.symmetric(vertical: 14),
              onTap: const [Logout()],
            ),
          ],
        ),
      ),
    ),
  );

  // ---------------------------------------------------------------------------
  // 4. Rebuild SignInPage
  // ---------------------------------------------------------------------------
  app.editPageState(ff.Pages.signInPage, (state) {
    state.ensureField('emailInput', string.withDefault(''));
    state.ensureField('passwordInput', string.withDefault(''));
  });

  app.editPage(ff.Pages.signInPage, (page) {
    _hideAppBar(page, ff.Pages.signInPage, 'Sign In');
    page.ensureReplaced(
      page.find(
        ff.Pages.signInPage.widgets.byKey('Container_xe3tg0hu').single,
      ),
      Container(
        key: 'Container_xe3tg0hu',
        name: 'SignInBodyContainer',
        width: double.infinity,
        padding: 20,
        color: Colors.primaryBackground,
        child: Column(
          crossAxis: CrossAxis.start,
          spacing: 18,
          scrollable: true,
          children: [
            // Hero Banner
            Container(
              width: double.infinity,
              padding: 24,
              borderRadius: 24,
              color: Colors.hex(0xFF172A1C),
              child: Column(
                crossAxis: CrossAxis.start,
                spacing: 16,
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        borderRadius: 10,
                        color: Colors.primary,
                        alignment: Alignment.center,
                        child: Text(
                          'F',
                          style: Styles.titleMedium,
                          color: Colors.hex(0xFFFFFFFF),
                        ),
                      ),
                      Text(
                        'Fridge to Table',
                        style: Styles.titleMedium,
                        color: Colors.hex(0xFFFFFFFF),
                      ),
                    ],
                  ),
                  Column(
                    crossAxis: CrossAxis.start,
                    spacing: 6,
                    children: [
                      Text(
                        'COOK SMARTER, WASTE LESS',
                        style: Styles.labelSmall,
                        color: Colors.hex(0xFFB7D9B9),
                      ),
                      Text(
                        'Good food starts with what you have.',
                        style: Styles.headlineMedium,
                        color: Colors.hex(0xFFFFFFFF),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Auth Card
            Container(
              width: double.infinity,
              padding: 22,
              borderRadius: 24,
              color: Colors.secondaryBackground,
              borderColor: Colors.alternate,
              borderWidth: 1,
              child: Column(
                crossAxis: CrossAxis.start,
                spacing: 14,
                children: [
                  Column(
                    crossAxis: CrossAxis.start,
                    spacing: 4,
                    children: [
                      Text('Welcome back', style: Styles.titleLarge),
                      Text(
                        'Let’s turn your groceries into something delicious.',
                        style: Styles.bodySmall,
                        color: Colors.secondaryText,
                      ),
                    ],
                  ),
                  TextField(
                    name: 'SignInEmailField',
                    label: 'Email address',
                    hint: 'alex@fridgetotable.app',
                    keyboard: Keyboard.email,
                    onChanged: SetState('emailInput', const TextValue()),
                  ),
                  TextField(
                    name: 'SignInPasswordField',
                    label: 'Password',
                    hint: 'Enter your password',
                    obscureText: true,
                    onChanged: SetState('passwordInput', const TextValue()),
                  ),
                  Row(
                    mainAxis: MainAxis.end,
                    children: [
                      Button(
                        'Forgot password?',
                        name: 'ForgotPasswordButton',
                        variant: ButtonVariant.text,
                        onTap: Navigate.to(ff.Pages.resetPasswordPage),
                      ),
                    ],
                  ),
                  Button(
                    'Sign in to my kitchen',
                    name: 'SignInButton',
                    width: double.infinity,
                    color: Colors.primary,
                    textColor: Colors.hex(0xFFFFFFFF),
                    borderRadius: 13,
                    padding: EdgeInsets.symmetric(vertical: 14),
                    onTap: If(
                      Equals(State('emailInput'), ''),
                      then: Snackbar('Please enter your email.'),
                      orElse: If(
                        Equals(State('passwordInput'), ''),
                        then: Snackbar('Please enter your password.'),
                        orElse: [
                          LoginEmailPassword(
                            State('emailInput'),
                            State('passwordInput'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Button(
                    'Create my account',
                    name: 'CreateAccountButton',
                    width: double.infinity,
                    variant: ButtonVariant.outlined,
                    borderRadius: 13,
                    padding: EdgeInsets.symmetric(vertical: 14),
                    onTap: If(
                      Equals(State('emailInput'), ''),
                      then: Snackbar('Please enter your email.'),
                      orElse: If(
                        Equals(State('passwordInput'), ''),
                        then: Snackbar('Please enter a password.'),
                        orElse: [
                          SignupEmailPassword(
                            State('emailInput'),
                            State('passwordInput'),
                            confirmPassword: State('passwordInput'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  });

  // ---------------------------------------------------------------------------
  // 5. Rebuild PantryPage
  // ---------------------------------------------------------------------------
  app.editPageState(ff.Pages.pantryPage, (state) {
    state.ensureField('showAddSheet', bool_.withDefault(false));
    state.ensureField('activeCategory', string.withDefault('All'));
    state.ensureField('pantryNameInput', string.withDefault(''));
    state.ensureField('pantryQtyInput', string.withDefault(''));
    state.ensureField('pantryCategoryInput', string.withDefault('Produce'));
    state.ensureField('isEditingPantry', bool_.withDefault(false));
    state.ensureField('editingPantryRef', docRef(ff.Collections.pantryItems));
    state.ensureField('editingPantryName', string.withDefault(''));
    state.ensureField('editingPantryQty', string.withDefault(''));
  });

  app.editPage(ff.Pages.pantryPage, (page) {
    _hideAppBar(page, ff.Pages.pantryPage, 'Pantry');
    page.ensureReplaced(
      page.find(
        ff.Pages.pantryPage.widgets.byKey('Container_4xdklwkf').single,
      ),
      Container(
        key: 'Container_4xdklwkf',
        name: 'PantryBodyContainer',
        padding: 20,
        color: Colors.primaryBackground,
        child: Column(
          crossAxis: CrossAxis.start,
          spacing: 14,
          children: [
            // TopBar
            Row(
              mainAxis: MainAxis.spaceBetween,
              children: [
                Column(
                  crossAxis: CrossAxis.start,
                  spacing: 4,
                  children: [
                    Text(
                      'GOOD AFTERNOON, CHEF',
                      style: Styles.labelSmall,
                      color: Colors.primary,
                    ),
                    Text('What’s in your kitchen?', style: Styles.headlineSmall),
                  ],
                ),
                Container(
                  width: 48,
                  height: 48,
                  borderRadius: 15,
                  color: Colors.hex(0xFFE4EFE3),
                  alignment: Alignment.center,
                  onTap: Navigate.to(profilePage),
                  child: Text(
                    'A',
                    style: Styles.titleMedium,
                    color: Colors.primary,
                  ),
                ),
              ],
            ),

            // Freshness Stat Card
            Container(
              width: double.infinity,
              padding: 18,
              borderRadius: 20,
              color: Colors.primary,
              visible: Not(State('showAddSheet')),
              child: Row(
                mainAxis: MainAxis.spaceBetween,
                children: [
                  Expanded(
                    Column(
                      crossAxis: CrossAxis.start,
                      spacing: 4,
                      children: [
                        Text(
                          'YOUR PANTRY',
                          style: Styles.labelSmall,
                          color: Colors.hex(0xFFC5DFC5),
                        ),
                        Text(
                          'Fresh Kitchen Stock',
                          style: Styles.headlineSmall,
                          color: Colors.hex(0xFFFFFFFF),
                        ),
                        Text(
                          'Prioritize ingredients that need using soon',
                          style: Styles.bodySmall,
                          color: Colors.hex(0xFFD5E6D5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Header + Add Ingredient CTA (never squeezed)
            Row(
              mainAxis: MainAxis.spaceBetween,
              children: [
                Text('Your ingredients', style: Styles.titleMedium),
                Button(
                  '+ Add Ingredient',
                  name: 'OpenAddIngredientSheetButton',
                  color: Colors.primary,
                  textColor: Colors.hex(0xFFFFFFFF),
                  borderRadius: 20,
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  onTap: [
                    SetState('isEditingPantry', false),
                    SetState('pantryNameInput', ''),
                    SetState('pantryQtyInput', ''),
                    SetState('pantryCategoryInput', 'Produce'),
                    SetState('showAddSheet', true),
                  ],
                ),
              ],
            ),

            // Category Filter
            Dropdown(
              options: const ['All', 'Produce', 'Dairy', 'Protein'],
              label: 'Filter by category',
              value: State('activeCategory'),
              onChanged: SetState('activeCategory', const WidgetValue()),
            ),

            // Add Ingredient Bottom-Sheet Card
            Container(
              width: double.infinity,
              padding: 16,
              borderRadius: 20,
              color: Colors.secondaryBackground,
              borderColor: Colors.alternate,
              borderWidth: 1,
              visible: State('showAddSheet'),
              child: Column(
                crossAxis: CrossAxis.start,
                spacing: 10,
                children: [
                  Row(
                    mainAxis: MainAxis.spaceBetween,
                    children: [
                      Column(
                        crossAxis: CrossAxis.start,
                        spacing: 2,
                        children: [
                          Text(
                            'Add an ingredient',
                            style: Styles.titleMedium,
                            visible: Not(State('isEditingPantry')),
                          ),
                          Text(
                            'Edit ingredient',
                            style: Styles.titleMedium,
                            visible: State('isEditingPantry'),
                          ),
                          Text(
                            'Keep your pantry up to date.',
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                        ],
                      ),
                      IconButton(
                        'close',
                        size: 20,
                        color: Colors.secondaryText,
                        onTap: [
                          SetState('showAddSheet', false),
                          SetState('isEditingPantry', false),
                        ],
                      ),
                    ],
                  ),
                  TextField(
                    name: 'PantryNameField',
                    label: 'Ingredient name',
                    hint: CodeExpression(
                      "editing == true ? 'Now: ' + (current ?? '') : 'e.g. Cherry tomatoes'",
                      args: {
                        'editing': State('isEditingPantry'),
                        'current': State('editingPantryName'),
                      },
                      returns: string,
                    ),
                    onChanged: SetState('pantryNameInput', const TextValue()),
                  ),
                  TextField(
                    name: 'PantryQtyField',
                    label: 'Amount & unit',
                    hint: CodeExpression(
                      "editing == true ? 'Now: ' + (current ?? '') : 'e.g. 250 g'",
                      args: {
                        'editing': State('isEditingPantry'),
                        'current': State('editingPantryQty'),
                      },
                      returns: string,
                    ),
                    onChanged: SetState('pantryQtyInput', const TextValue()),
                  ),
                  Dropdown(
                    options: const ['Produce', 'Dairy', 'Protein'],
                    label: 'Category',
                    value: State('pantryCategoryInput'),
                    visible: Not(State('isEditingPantry')),
                    onChanged: SetState(
                      'pantryCategoryInput',
                      const WidgetValue(),
                    ),
                  ),
                  Button(
                    'Add to pantry',
                    name: 'AddPantryItemButton',
                    width: double.infinity,
                    color: Colors.primary,
                    textColor: Colors.hex(0xFFFFFFFF),
                    borderRadius: 13,
                    padding: EdgeInsets.symmetric(vertical: 12),
                    visible: Not(State('isEditingPantry')),
                    onTap: If(
                      Equals(State('pantryNameInput'), ''),
                      then: Snackbar('Enter an ingredient name'),
                      orElse: [
                        FirestoreCreate(
                          ff.Collections.pantryItems,
                          fields: {
                            'userEmail': const AuthUser(AuthUserField.email),
                            'name': State('pantryNameInput'),
                            'quantity': CodeExpression(
                              "(qty ?? '').trim().isEmpty ? (cat ?? 'Other') : (qty ?? '').trim() + ' · ' + (cat ?? 'Other')",
                              args: {
                                'qty': State('pantryQtyInput'),
                                'cat': State('pantryCategoryInput'),
                              },
                              returns: string,
                            ),
                            'addedAt': CodeExpression(
                              'DateTime.now()',
                              returns: dateTime,
                            ),
                          },
                        ),
                        SetState('showAddSheet', false),
                        SetState('pantryNameInput', ''),
                        SetState('pantryQtyInput', ''),
                        Snackbar('Ingredient added to your pantry'),
                      ],
                    ),
                  ),
                  Button(
                    'Save changes',
                    name: 'SavePantryItemButton',
                    width: double.infinity,
                    color: Colors.secondary,
                    textColor: Colors.hex(0xFFFFFFFF),
                    borderRadius: 13,
                    padding: EdgeInsets.symmetric(vertical: 12),
                    visible: State('isEditingPantry'),
                    onTap: If(
                      Equals(State('pantryNameInput'), ''),
                      then: Snackbar('Enter an ingredient name'),
                      orElse: [
                        FirestoreUpdate(
                          State('editingPantryRef'),
                          collection: ff.Collections.pantryItems,
                          fields: {
                            'name': CodeExpression(
                              "(name ?? '').trim()",
                              args: {'name': State('pantryNameInput')},
                              returns: string,
                            ),
                            'quantity': CodeExpression(
                              "(qty ?? '').trim().isEmpty ? (oldQty ?? '') : (qty ?? '').trim()",
                              args: {
                                'qty': State('pantryQtyInput'),
                                'oldQty': State('editingPantryQty'),
                              },
                              returns: string,
                            ),
                          },
                        ),
                        SetState('showAddSheet', false),
                        SetState('isEditingPantry', false),
                        SetState('pantryNameInput', ''),
                        SetState('pantryQtyInput', ''),
                        SetState('editingPantryName', ''),
                        SetState('editingPantryQty', ''),
                        Snackbar('Ingredient updated'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // AI Chef Terracotta Banner
            Container(
              width: double.infinity,
              padding: 14,
              borderRadius: 17,
              color: Colors.hex(0xFFFFF3E8),
              visible: Not(State('showAddSheet')),
              onTap: Navigate.to(ff.Pages.aiChefPage),
              child: Row(
                spacing: 12,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    borderRadius: 13,
                    color: Colors.secondary,
                    alignment: Alignment.center,
                    child: Icon(
                      'auto_awesome',
                      color: Colors.hex(0xFFFFFFFF),
                      size: 22,
                    ),
                  ),
                  Expanded(
                    Column(
                      crossAxis: CrossAxis.start,
                      spacing: 2,
                      children: [
                        Text(
                          'AI CHEF',
                          style: Styles.labelSmall,
                          color: Colors.secondary,
                        ),
                        Text('Make something with these', style: Styles.titleSmall),
                        Text(
                          'Get recipes matched to your pantry',
                          style: Styles.bodySmall,
                          color: Colors.secondaryText,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    'chevron_right',
                    color: Colors.secondary,
                  ),
                ],
              ),
            ),

            // Pantry ListView
            Expanded(
              ListView(
                name: 'PantryListView',
                spacing: 10,
                padding: EdgeInsets.only(bottom: 100),
                query: FirestoreQuery(
                  ff.Collections.pantryItems,
                  where: {'userEmail': const AuthUser(AuthUserField.email)},
                  orderBy: [FirestoreOrderBy('addedAt', descending: true)],
                  limit: 100,
                ),
                loading: ComponentInstance(
                  component: ff.Components.loadingState,
                  arguments: const {'label': 'Loading pantry...'},
                ),
                empty: ComponentInstance(
                  component: ff.Components.emptyState,
                  arguments: const {
                    'title': 'No pantry items yet',
                    'subtitle': 'Tap + Add Ingredient above to stock your kitchen.',
                  },
                ),
                itemBuilder:
                    (item) => Container(
                      padding: 14,
                      borderRadius: 17,
                      color: Colors.secondaryBackground,
                      borderColor: Colors.alternate,
                      borderWidth: 1,
                      visible: CustomFunction(
                        matchesCategory,
                        args: {
                          'qtyText': item['quantity'],
                          'activeCategory': State('activeCategory'),
                        },
                      ),
                      child: Row(
                        mainAxis: MainAxis.spaceBetween,
                        children: [
                          Expanded(
                            Column(
                              crossAxis: CrossAxis.start,
                              spacing: 6,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  borderRadius: 7,
                                  color: Colors.hex(0xFFE8F2E7),
                                  child: Text(
                                    'KITCHEN ITEM',
                                    style: Styles.labelSmall,
                                    color: Colors.primary,
                                  ),
                                ),
                                Text(
                                  item['name'],
                                  style: Styles.titleMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  item['quantity'],
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                              ],
                            ),
                          ),
                          Row(
                            spacing: 2,
                            children: [
                              IconButton(
                                'edit_outlined',
                                size: 20,
                                color: Colors.primary,
                                onTap: [
                                  SetState('pantryNameInput', item['name']),
                                  SetState('pantryQtyInput', item['quantity']),
                                  SetState('editingPantryName', item['name']),
                                  SetState('editingPantryQty', item['quantity']),
                                  SetState(
                                    'editingPantryRef',
                                    DocumentReferenceOf(item),
                                  ),
                                  SetState('isEditingPantry', true),
                                  SetState('showAddSheet', true),
                                ],
                              ),
                              IconButton(
                                'delete_outline',
                                size: 20,
                                color: Colors.error,
                                onTap:
                                    FirestoreDelete(DocumentReferenceOf(item)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  });

  // ---------------------------------------------------------------------------
  // 6. Rebuild ScanPage (Preserving ProxyScan & ProxyRecipe)
  // ---------------------------------------------------------------------------
  app.editPage(ff.Pages.scanPage, (page) {
    _hideAppBar(page, ff.Pages.scanPage, 'Scan Ingredients');
    page.ensureReplaced(
      page.find(
        ff.Pages.scanPage.widgets.byKey('Container_sec6x09d').single,
      ),
      Container(
        key: 'Container_sec6x09d',
        name: 'ScanBodyContainer',
        width: double.infinity,
        padding: 20,
        color: Colors.primaryBackground,
        child: Column(
          crossAxis: CrossAxis.start,
          spacing: 16,
          scrollable: true,
          children: [
            // Dark Camera Reticle Card
            Container(
              width: double.infinity,
              padding: 20,
              borderRadius: 24,
              color: Colors.hex(0xFF101813),
              child: Column(
                crossAxis: CrossAxis.start,
                spacing: 14,
                children: [
                  Column(
                    crossAxis: CrossAxis.start,
                    spacing: 4,
                    children: [
                      Text(
                        'Scan your fridge',
                        style: Styles.titleMedium,
                        color: Colors.hex(0xFFFFFFFF),
                      ),
                      Text(
                        'Hold steady or pick a photo from your gallery',
                        style: Styles.bodySmall,
                        color: Colors.hex(0xFFD1D5D2),
                      ),
                    ],
                  ),
                  Container(
                    width: double.infinity,
                    padding: 24,
                    borderRadius: 24,
                    borderColor: Colors.hex(0x55FFFFFF),
                    borderWidth: 1,
                    alignment: Alignment.center,
                    child: Column(
                      spacing: 10,
                      children: [
                        Icon(
                          'center_focus_strong',
                          size: 42,
                          color: Colors.hex(0xFFFFFFFF),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          borderRadius: 8,
                          color: Colors.secondaryBackground,
                          child: Text(
                            'AI photo analysis',
                            style: Styles.labelMedium,
                            color: Colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Button(
                    'Capture or Upload Fridge Photo',
                    name: 'CenterScanPhotoButton',
                    icon: 'photo_camera',
                    width: double.infinity,
                    color: Colors.secondary,
                    textColor: Colors.hex(0xFFFFFFFF),
                    borderRadius: 16,
                    padding: EdgeInsets.symmetric(vertical: 14),
                    onTap: [
                      const UploadData(
                        key: 'centerProxyUpload',
                        source: UploadSource.galleryOrCamera,
                        allowPhoto: true,
                        destination: UploadDestination.localFile,
                        actionName: 'centerProxyPhoto',
                      ),
                      If(
                        Not(
                          Equals(
                            CustomFunction(
                              fileToBase64,
                              args: {
                                'file': const ActionResult.uploadedFile(
                                  'centerProxyUpload',
                                ),
                              },
                            ),
                            '',
                          ),
                        ),
                        then: [
                          SetState(ff.Pages.scanPage.state.isBusy, true),
                          ApiCall(
                            proxyScan,
                            outputAs: 'centerProxyScanRes',
                            params: {
                              'imageBase64': CustomFunction(
                                fileToBase64,
                                args: {
                                  'file': const ActionResult.uploadedFile(
                                    'centerProxyUpload',
                                  ),
                                },
                              ),
                              'authToken': CustomFunction(authTokenFn, args: const {}),
                            },
                            onSuccess: (res) => [
                              SetState(ff.Pages.scanPage.state.isBusy, false),
                              SetState(
                                ff.Pages.scanPage.state.detectedItems,
                                CustomFunction(formatScan, args: {'raw': res}),
                              ),
                              Snackbar('Ingredients detected!'),
                            ],
                            onFailure: [
                              SetState(ff.Pages.scanPage.state.isBusy, false),
                              Snackbar('Scan failed. Please try another photo.'),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Loading State Card
            Container(
              width: double.infinity,
              padding: 20,
              borderRadius: 20,
              color: Colors.secondaryBackground,
              borderColor: Colors.alternate,
              borderWidth: 1,
              visible: State(ff.Pages.scanPage.state.isBusy),
              alignment: Alignment.center,
              child: Column(
                spacing: 8,
                children: [
                  ProgressBar.circular(size: 36, thickness: 4),
                  Text('Analyzing ingredients...', style: Styles.bodySmall),
                ],
              ),
            ),

            // Detection Bottom-Sheet Card
            Container(
              width: double.infinity,
              padding: 20,
              borderRadius: 24,
              color: Colors.secondaryBackground,
              borderColor: Colors.alternate,
              borderWidth: 1,
              visible: Not(
                Equals(State(ff.Pages.scanPage.state.detectedItems), ''),
              ),
              child: Column(
                crossAxis: CrossAxis.start,
                spacing: 12,
                children: [
                  Text(
                    'DETECTED ITEMS',
                    style: Styles.labelSmall,
                    color: Colors.primary,
                  ),
                  Text('Looks like a great start', style: Styles.titleLarge),
                  Container(
                    width: double.infinity,
                    padding: 12,
                    borderRadius: 12,
                    color: Colors.hex(0xFFE7F1E6),
                    child: Text(
                      State(ff.Pages.scanPage.state.detectedItems),
                      style: Styles.bodyMedium,
                      color: Colors.primary,
                    ),
                  ),
                  Button(
                    'Generate recipes with detected items',
                    name: 'ScanGenerateRecipeButton',
                    icon: 'auto_awesome',
                    width: double.infinity,
                    color: Colors.primary,
                    textColor: Colors.hex(0xFFFFFFFF),
                    borderRadius: 13,
                    padding: EdgeInsets.symmetric(vertical: 14),
                    onTap: [
                      SetState(ff.Pages.scanPage.state.isBusy, true),
                      ApiCall(
                        proxyRecipe,
                        outputAs: 'centerProxyRecipeRes',
                        params: {
                          'requestBody': CustomFunction(
                            buildRecipeRequest,
                            args: {
                              'ingredientsText': State(
                                ff.Pages.scanPage.state.detectedItems,
                              ),
                              'servings': '2',
                            },
                          ),
                          'authToken': CustomFunction(authTokenFn, args: const {}),
                        },
                        onSuccess: (res) => [
                          SetState(ff.Pages.scanPage.state.isBusy, false),
                          SetState(
                            ff.Pages.scanPage.state.recipeOutput,
                            CustomFunction(formatRecipe, args: {'raw': res}),
                          ),
                        ],
                        onFailure: [
                          SetState(ff.Pages.scanPage.state.isBusy, false),
                          Snackbar('AI request failed. Please try again.'),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Generated Recipe Output Card
            Container(
              width: double.infinity,
              padding: 18,
              borderRadius: 20,
              color: Colors.secondaryBackground,
              borderColor: Colors.alternate,
              borderWidth: 1,
              visible: Not(
                Equals(State(ff.Pages.scanPage.state.recipeOutput), ''),
              ),
              child: Column(
                crossAxis: CrossAxis.start,
                spacing: 12,
                children: [
                  Text('Suggested Recipe', style: Styles.titleMedium),
                  Text(
                    State(ff.Pages.scanPage.state.recipeOutput),
                    style: Styles.bodyMedium,
                  ),
                  Button(
                    'Save to My Cookbook',
                    name: 'ScanSaveRecipeButton',
                    width: double.infinity,
                    color: Colors.secondary,
                    textColor: Colors.hex(0xFFFFFFFF),
                    borderRadius: 13,
                    padding: EdgeInsets.symmetric(vertical: 14),
                    onTap: [
                      FirestoreCreate(
                        ff.Collections.recipes,
                        fields: {
                          'userEmail': const AuthUser(AuthUserField.email),
                          'title': CustomFunction(
                            extractTitle,
                            args: {
                              'recipeText': State(
                                ff.Pages.scanPage.state.recipeOutput,
                              ),
                              'fallback': State(
                                ff.Pages.scanPage.state.detectedItems,
                              ),
                            },
                          ),
                          'ingredientsText': State(
                            ff.Pages.scanPage.state.detectedItems,
                          ),
                          'stepsText': State(
                            ff.Pages.scanPage.state.recipeOutput,
                          ),
                          'isFavorite': false,
                          'createdAt': CodeExpression(
                            'DateTime.now()',
                            returns: dateTime,
                          ),
                        },
                      ),
                      Snackbar('Recipe saved to Cookbook!'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  });

  // ---------------------------------------------------------------------------
  // 7. Rebuild AiChefPage (Preserving ProxyRecipe & ProxyScan)
  // ---------------------------------------------------------------------------
  app.editPageState(ff.Pages.aiChefPage, (state) {
    state.ensureField('selectedTime', string.withDefault('Under 15 min'));
    state.ensureField('selectedDiet', string.withDefault('High protein'));
  });

  app.editPage(ff.Pages.aiChefPage, (page) {
    _hideAppBar(page, ff.Pages.aiChefPage, 'AI Chef');
    page.ensureReplaced(
      page.find(
        ff.Pages.aiChefPage.widgets.byKey('Container_bqe69iw7').single,
      ),
      Container(
        key: 'Container_bqe69iw7',
        name: 'AiChefBodyContainer',
          width: double.infinity,
          padding: 20,
          color: Colors.primaryBackground,
          child: Column(
            key: 'Column_fd42dsq7',
            name: 'AiChefScrollColumn',
            crossAxis: CrossAxis.start,
            spacing: 16,
            scrollable: true,
            children: [
              // TopBar with visible back button
              Row(
                spacing: 10,
                children: [
                  IconButton(
                    'arrow_back',
                    size: 22,
                    color: Colors.primaryText,
                    onTap: const NavigateBack(),
                  ),
                  Column(
                    crossAxis: CrossAxis.start,
                    spacing: 2,
                    children: [
                      Text(
                        'PERSONAL RECIPE GENERATOR',
                        style: Styles.labelSmall,
                        color: Colors.primary,
                      ),
                      Text('AI Chef Studio', style: Styles.headlineSmall),
                    ],
                  ),
                ],
              ),

          // Chef Intro Banner
          Container(
            width: double.infinity,
            padding: 15,
            borderRadius: 18,
            color: Colors.hex(0xFFEDF5EB),
            child: Row(
              spacing: 12,
              children: [
                Container(
                  width: 45,
                  height: 45,
                  borderRadius: 14,
                  color: Colors.primary,
                  alignment: Alignment.center,
                  child: Icon(
                    'auto_awesome',
                    size: 24,
                    color: Colors.hex(0xFFFFFFFF),
                  ),
                ),
                Expanded(
                  Column(
                    crossAxis: CrossAxis.start,
                    spacing: 2,
                    children: [
                      Text('Let’s cook with what you have', style: Styles.titleSmall),
                      Text(
                        'I’ll prioritize ingredients that need using soon.',
                        style: Styles.bodySmall,
                        color: Colors.secondaryText,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Selected Ingredients Card
          Container(
            width: double.infinity,
            padding: 16,
            borderRadius: 17,
            color: Colors.secondaryBackground,
            borderColor: Colors.alternate,
            borderWidth: 1,
            child: Column(
              crossAxis: CrossAxis.start,
              spacing: 10,
              children: [
                Text('Selected ingredients', style: Styles.titleMedium),
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      Button(
                        'Scan Photo',
                        name: 'ScanIngredientsButton',
                        variant: ButtonVariant.outlined,
                        borderRadius: 12,
                        onTap: [
                          const UploadData(
                            key: 'scanUploadProxy',
                            source: UploadSource.galleryOrCamera,
                            allowPhoto: true,
                            destination: UploadDestination.localFile,
                            actionName: 'scanPhotoProxy',
                          ),
                          If(
                            Not(
                              Equals(
                                CustomFunction(
                                  fileToBase64,
                                  args: {
                                    'file': const ActionResult.uploadedFile(
                                      'scanUploadProxy',
                                    ),
                                  },
                                ),
                                '',
                              ),
                            ),
                            then: [
                              SetState(
                                ff.Pages.aiChefPage.state.isGenerating,
                                true,
                              ),
                              ApiCall(
                                proxyScan,
                                outputAs: 'proxyScanRes',
                                params: {
                                  'imageBase64': CustomFunction(
                                    fileToBase64,
                                    args: {
                                      'file': const ActionResult.uploadedFile(
                                        'scanUploadProxy',
                                      ),
                                    },
                                  ),
                                  'authToken': CustomFunction(authTokenFn, args: const {}),
                                },
                                onSuccess: (res) => [
                                  SetState(
                                    ff.Pages.aiChefPage.state.isGenerating,
                                    false,
                                  ),
                                  SetState(
                                    ff.Pages.aiChefPage.state.scannedIngredients,
                                    CustomFunction(formatScan, args: {'raw': res}),
                                  ),
                                  Snackbar('Detected ingredients loaded!'),
                                ],
                                onFailure: [
                                  SetState(
                                    ff.Pages.aiChefPage.state.isGenerating,
                                    false,
                                  ),
                                  Snackbar(
                                    'Scan failed. Please try another photo.',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      Button(
                        'From Pantry',
                        name: 'UseMyPantryButton',
                        variant: ButtonVariant.outlined,
                        borderRadius: 12,
                        onTap: [
                          FirestoreQuery(
                            ff.Collections.pantryItems,
                            where: {
                              'userEmail': const AuthUser(AuthUserField.email),
                            },
                            outputAs: 'myPantryList2',
                          ),
                          SetState(
                            ff.Pages.aiChefPage.state.scannedIngredients,
                            CustomFunction(
                              pantryToText,
                              args: {'items': const ActionOutput('myPantryList2')},
                            ),
                          ),
                          If(
                            Equals(
                              State(ff.Pages.aiChefPage.state.scannedIngredients),
                              '',
                            ),
                            then: Snackbar(
                              'Your pantry is empty. Add items on Pantry tab first.',
                            ),
                            orElse: Snackbar('Pantry ingredients loaded!'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                TextField(
                  name: 'AiIngredientsField',
                  label: 'Selected or craved ingredients',
                  hint: 'e.g. Tomatoes, Eggs, Spinach, Cheddar — spicy & comforting',
                  onChanged: SetState(
                    ff.Pages.aiChefPage.state.scannedIngredients,
                    const TextValue(),
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: 10,
                  borderRadius: 12,
                  color: Colors.hex(0xFFE7F1E6),
                  visible: Not(
                    Equals(
                      State(ff.Pages.aiChefPage.state.scannedIngredients),
                      '',
                    ),
                  ),
                  child: Row(
                    mainAxis: MainAxis.spaceBetween,
                    children: [
                      Expanded(
                        Text(
                          State(ff.Pages.aiChefPage.state.scannedIngredients),
                          style: Styles.bodySmall,
                          color: Colors.primary,
                        ),
                      ),
                      IconButton(
                        'close',
                        size: 18,
                        color: Colors.primary,
                        onTap: SetState(
                          ff.Pages.aiChefPage.state.scannedIngredients,
                          '',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Make It Your Way (Preference Block)
          Text('Make it your way', style: Styles.titleMedium),
          Container(
            width: double.infinity,
            padding: 16,
            borderRadius: 17,
            color: Colors.secondaryBackground,
            borderColor: Colors.alternate,
            borderWidth: 1,
            child: Column(
              crossAxis: CrossAxis.start,
              spacing: 10,
              children: [
                Text(
                  'COOKING TIME',
                  style: Styles.labelSmall,
                  color: Colors.secondaryText,
                ),
                Dropdown(
                  options: const ['Under 15 min', '30 min', 'Any time'],
                  value: State(ff.Pages.aiChefPage.state.selectedTime),
                  onChanged: SetState(
                    ff.Pages.aiChefPage.state.selectedTime,
                    const WidgetValue(),
                  ),
                ),
                Text(
                  'DIET & MEAL',
                  style: Styles.labelSmall,
                  color: Colors.secondaryText,
                ),
                Dropdown(
                  options: const ['Vegetarian', 'High protein', 'Dinner'],
                  value: State(ff.Pages.aiChefPage.state.selectedDiet),
                  onChanged: SetState(
                    ff.Pages.aiChefPage.state.selectedDiet,
                    const WidgetValue(),
                  ),
                ),
              ],
            ),
          ),

          // Primary Generate CTA
          Button(
            'Generate my recipes',
            name: 'GenerateRecipeButton',
            icon: 'auto_awesome',
            width: double.infinity,
            color: Colors.primary,
            textColor: Colors.hex(0xFFFFFFFF),
            borderRadius: 13,
            padding: EdgeInsets.symmetric(vertical: 14),
            onTap: If(
              Equals(
                State(ff.Pages.aiChefPage.state.scannedIngredients),
                '',
              ),
              then: Snackbar(
                'Type ingredients, scan a photo, or tap From Pantry first.',
              ),
              orElse: [
                SetState(ff.Pages.aiChefPage.state.isGenerating, true),
                ApiCall(
                  proxyRecipe,
                  outputAs: 'proxyChefRes',
                  params: {
                    'requestBody': CustomFunction(
                      buildRecipeRequest,
                      args: {
                        'ingredientsText': State(
                          ff.Pages.aiChefPage.state.scannedIngredients,
                        ),
                        'servings': '2',
                      },
                    ),
                    'authToken': CustomFunction(authTokenFn, args: const {}),
                  },
                  onSuccess: (res) => [
                    SetState(ff.Pages.aiChefPage.state.isGenerating, false),
                    SetState(
                      ff.Pages.aiChefPage.state.generatedTitle,
                      State(ff.Pages.aiChefPage.state.scannedIngredients),
                    ),
                    SetState(
                      ff.Pages.aiChefPage.state.generatedRecipeText,
                      CustomFunction(formatRecipe, args: {'raw': res}),
                    ),
                  ],
                  onFailure: [
                    SetState(ff.Pages.aiChefPage.state.isGenerating, false),
                    Snackbar('AI request failed. Please try again.'),
                  ],
                ),
              ],
            ),
          ),

          // Loading Skeleton Card
          Container(
            width: double.infinity,
            padding: 20,
            borderRadius: 17,
            color: Colors.secondaryBackground,
            borderColor: Colors.alternate,
            borderWidth: 1,
            visible: State(ff.Pages.aiChefPage.state.isGenerating),
            alignment: Alignment.center,
            child: Column(
              spacing: 8,
              children: [
                ProgressBar.circular(size: 36, thickness: 4),
                Text(
                  'Pairing flavors and checking cook times...',
                  style: Styles.bodySmall,
                  color: Colors.primary,
                ),
              ],
            ),
          ),

          // Generated Recipe Result Card
          Container(
            width: double.infinity,
            padding: 16,
            borderRadius: 19,
            color: Colors.secondaryBackground,
            borderColor: Colors.alternate,
            borderWidth: 1,
            visible: Not(
              Equals(
                State(ff.Pages.aiChefPage.state.generatedRecipeText),
                '',
              ),
            ),
            child: Column(
              crossAxis: CrossAxis.start,
              spacing: 12,
              children: [
                Text(
                  State(ff.Pages.aiChefPage.state.generatedRecipeText),
                  style: Styles.bodyMedium,
                ),
                Button(
                  'Save to Cookbook',
                  name: 'SaveAiRecipeButton',
                  width: double.infinity,
                  color: Colors.secondary,
                  textColor: Colors.hex(0xFFFFFFFF),
                  borderRadius: 13,
                  padding: EdgeInsets.symmetric(vertical: 14),
                  onTap: [
                    FirestoreCreate(
                      ff.Collections.recipes,
                      fields: {
                        'userEmail': const AuthUser(AuthUserField.email),
                        'title': CustomFunction(
                          extractTitle,
                          args: {
                            'recipeText': State(
                              ff.Pages.aiChefPage.state.generatedRecipeText,
                            ),
                            'fallback': State(
                              ff.Pages.aiChefPage.state.generatedTitle,
                            ),
                          },
                        ),
                        'ingredientsText': State(
                          ff.Pages.aiChefPage.state.generatedTitle,
                        ),
                        'stepsText': State(
                          ff.Pages.aiChefPage.state.generatedRecipeText,
                        ),
                        'isFavorite': false,
                        'createdAt': CodeExpression(
                          'DateTime.now()',
                          returns: dateTime,
                        ),
                      },
                    ),
                    Snackbar('Recipe saved to Cookbook!'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  });

  // ---------------------------------------------------------------------------
  // 8. Rebuild RecipesPage (Cookbook)
  // ---------------------------------------------------------------------------
  app.editPage(ff.Pages.recipesPage, (page) {
    _hideAppBar(page, ff.Pages.recipesPage, 'Cookbook');
    page.ensureReplaced(
      page.find(
        ff.Pages.recipesPage.widgets.byKey('Container_yrm4ppou').single,
      ),
      Container(
        key: 'Container_yrm4ppou',
        name: 'RecipesBodyContainer',
        padding: 20,
        color: Colors.primaryBackground,
        child: Column(
          crossAxis: CrossAxis.start,
          spacing: 14,
          children: [
            Column(
              crossAxis: CrossAxis.start,
              spacing: 4,
              children: [
                Text(
                  'YOUR PERSONAL COLLECTION',
                  style: Styles.labelSmall,
                  color: Colors.primary,
                ),
                Text('Cookbook', style: Styles.headlineSmall),
                Text(
                  'Made for your pantry · Best ingredient matches first',
                  style: Styles.bodySmall,
                  color: Colors.secondaryText,
                ),
              ],
            ),
            Expanded(
              TabBar(
                name: 'RecipesTabs',
                style: TabBarStyle.button,
                tabs: [
                  TabItem(
                    'All saved',
                    ListView(
                      name: 'SavedRecipesListView',
                      spacing: 12,
                      padding: EdgeInsets.only(top: 4, bottom: 100),
                      query: FirestoreQuery(
                        ff.Collections.recipes,
                        where: {
                          'userEmail': const AuthUser(AuthUserField.email),
                        },
                        orderBy: [
                          FirestoreOrderBy('createdAt', descending: true),
                        ],
                        limit: 50,
                      ),
                      loading: ComponentInstance(
                        component: ff.Components.loadingState,
                        arguments: const {'label': 'Loading recipes...'},
                      ),
                      empty: ComponentInstance(
                        component: ff.Components.emptyState,
                        arguments: const {
                          'title': 'No saved recipes yet',
                          'subtitle': 'Generate and save a recipe in AI Chef or Scan.',
                        },
                      ),
                      itemBuilder:
                          (item) => Container(
                            padding: 16,
                            borderRadius: 19,
                            color: Colors.secondaryBackground,
                            borderColor: Colors.alternate,
                            borderWidth: 1,
                            onTap: Navigate.to(
                              ff.Pages.recipeDetailPage,
                              params: {'recipe': item},
                            ),
                            child: Column(
                              crossAxis: CrossAxis.start,
                              spacing: 10,
                              children: [
                                Row(
                                  mainAxis: MainAxis.end,
                                  children: [
                                    IconButton(
                                      'favorite',
                                      size: 20,
                                      color: Colors.secondary,
                                      onTap: FirestoreUpdate(
                                        DocumentReferenceOf(item),
                                        collection: ff.Collections.recipes,
                                        fields: {
                                          'isFavorite': Not(item['isFavorite']),
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  item['title'],
                                  style: Styles.titleLarge,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  item['ingredientsText'],
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Row(
                                  mainAxis:
                                      MainAxis.spaceBetween,
                                  children: [
                                    Row(
                                      spacing: 8,
                                      children: [
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          borderRadius: 7,
                                          color: Colors.hex(0xFFE8F2E7),
                                          child: Text(
                                            'Easy',
                                            style: Styles.labelSmall,
                                            color: Colors.primary,
                                          ),
                                        ),
                                        Text(
                                          '420 kcal',
                                          style: Styles.labelSmall,
                                          color: Colors.secondaryText,
                                        ),
                                      ],
                                    ),
                                    Text(
                                      'View recipe →',
                                      style: Styles.labelMedium,
                                      color: Colors.primary,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                    ),
                  ),
                  TabItem(
                    'Favorites',
                    ListView(
                      name: 'TabFavoritesListView',
                      spacing: 12,
                      padding: EdgeInsets.only(top: 4, bottom: 100),
                      query: FirestoreQuery(
                        ff.Collections.recipes,
                        where: {
                          'userEmail': const AuthUser(AuthUserField.email),
                          'isFavorite': true,
                        },
                        limit: 50,
                      ),
                      loading: ComponentInstance(
                        component: ff.Components.loadingState,
                        arguments: const {'label': 'Loading favorites...'},
                      ),
                      empty: ComponentInstance(
                        component: ff.Components.emptyState,
                        arguments: const {
                          'title': 'No favorites yet',
                          'subtitle': 'Tap the heart on a recipe to save it here.',
                        },
                      ),
                      itemBuilder:
                          (item) => Container(
                            padding: 16,
                            borderRadius: 19,
                            color: Colors.secondaryBackground,
                            borderColor: Colors.alternate,
                            borderWidth: 1,
                            onTap: Navigate.to(
                              ff.Pages.recipeDetailPage,
                              params: {'recipe': item},
                            ),
                            child: Column(
                              crossAxis: CrossAxis.start,
                              spacing: 10,
                              children: [
                                Row(
                                  mainAxis:
                                      MainAxis.spaceBetween,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 5,
                                      ),
                                      borderRadius: 8,
                                      color: Colors.hex(0xFFEAF5E9),
                                      child: Text(
                                        'FAVORITE',
                                        style: Styles.labelSmall,
                                        color: Colors.primary,
                                      ),
                                    ),
                                    IconButton(
                                      'favorite',
                                      size: 20,
                                      color: Colors.secondary,
                                      onTap: FirestoreUpdate(
                                        DocumentReferenceOf(item),
                                        collection: ff.Collections.recipes,
                                        fields: {'isFavorite': false},
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  item['title'],
                                  style: Styles.titleLarge,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  item['ingredientsText'],
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  });

  // ---------------------------------------------------------------------------
  // 9. Rebuild RecipeDetailPage
  // ---------------------------------------------------------------------------
  app.editPage(ff.Pages.recipeDetailPage, (page) {
    _hideAppBar(page, ff.Pages.recipeDetailPage, 'Recipe Detail');
    page.ensureReplaced(
      page.find(
        ff.Pages.recipeDetailPage.widgets.byKey('Container_oxy3r5u4').single,
      ),
      Container(
        key: 'Container_oxy3r5u4',
        name: 'RecipeDetailBodyContainer',
        width: double.infinity,
        padding: 20,
        color: Colors.primaryBackground,
        child: Column(
          crossAxis: CrossAxis.start,
          spacing: 16,
          scrollable: true,
          children: [
            // Dark Hero Header Card
            Container(
              width: double.infinity,
              padding: 20,
              borderRadius: 22,
              color: Colors.hex(0xFF172A1C),
              child: Column(
                crossAxis: CrossAxis.start,
                spacing: 14,
                children: [
                  Row(
                    mainAxis: MainAxis.spaceBetween,
                    children: [
                      IconButton(
                        'arrow_back',
                        size: 22,
                        color: Colors.hex(0xFFFFFFFF),
                        onTap: const NavigateBack(),
                      ),
                      Row(
                        spacing: 8,
                        children: [
                          Button(
                            'Favorite',
                            name: 'ToggleFavoriteButton',
                            color: Colors.primary,
                            textColor: Colors.hex(0xFFFFFFFF),
                            borderRadius: 10,
                            onTap: [
                              FirestoreUpdate(
                                DocumentReferenceOf(PageParam('recipe')),
                                collection: ff.Collections.recipes,
                                fields: {
                                  'isFavorite': Not(
                                    PageParam('recipe')['isFavorite'],
                                  ),
                                },
                              ),
                              Snackbar('Favorite updated'),
                            ],
                          ),
                          Button(
                            'Delete',
                            name: 'DeleteRecipeButton',
                            variant: ButtonVariant.outlined,
                            textColor: Colors.hex(0xFFFFFFFF),
                            borderRadius: 10,
                            onTap: ConfirmDialog(
                              title: 'Delete Recipe?',
                              message: 'Remove this recipe from Cookbook?',
                              onConfirm: [
                                FirestoreDelete(
                                  DocumentReferenceOf(PageParam('recipe')),
                                ),
                                Snackbar('Recipe deleted'),
                                const NavigateBack(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    borderRadius: 7,
                    color: Colors.hex(0xFFDFF0DD),
                    child: Text(
                      '98% PANTRY MATCH',
                      style: Styles.labelSmall,
                      color: Colors.primary,
                    ),
                  ),
                  Text(
                    PageParam('recipe')['title'],
                    style: Styles.headlineMedium,
                    color: Colors.hex(0xFFFFFFFF),
                  ),
                  Text(
                    'Golden, hearty, and ready in 20 minutes.',
                    style: Styles.bodySmall,
                    color: Colors.hex(0xFFE2E8E3),
                  ),
                ],
              ),
            ),

            // 4-Column Meta Bar
            Container(
              width: double.infinity,
              padding: 14,
              borderRadius: 16,
              color: Colors.secondaryBackground,
              borderColor: Colors.alternate,
              borderWidth: 1,
              child: Row(
                mainAxis: MainAxis.spaceAround,
                children: [
                  Column(
                    spacing: 2,
                    children: [
                      Text('20 min', style: Styles.titleSmall, color: Colors.primary),
                      Text('Total time', style: Styles.labelSmall, color: Colors.secondaryText),
                    ],
                  ),
                  Column(
                    spacing: 2,
                    children: [
                      Text('420', style: Styles.titleSmall, color: Colors.primary),
                      Text('kcal / serve', style: Styles.labelSmall, color: Colors.secondaryText),
                    ],
                  ),
                  Column(
                    spacing: 2,
                    children: [
                      Text('Budget', style: Styles.titleSmall, color: Colors.primary),
                      Text('Low cost', style: Styles.labelSmall, color: Colors.secondaryText),
                    ],
                  ),
                  Column(
                    spacing: 2,
                    children: [
                      Text('2 Serves', style: Styles.titleSmall, color: Colors.primary),
                      Text('Portions', style: Styles.labelSmall, color: Colors.secondaryText),
                    ],
                  ),
                ],
              ),
            ),

            // Ingredients Card
            Container(
              width: double.infinity,
              padding: 16,
              borderRadius: 17,
              color: Colors.secondaryBackground,
              borderColor: Colors.alternate,
              borderWidth: 1,
              child: Column(
                crossAxis: CrossAxis.start,
                spacing: 12,
                children: [
                  Text('What you’ll need', style: Styles.titleMedium),
                  Text(
                    PageParam('recipe')['ingredientsText'],
                    style: Styles.bodyMedium,
                  ),
                  Button(
                    'Add missing items to shopping list',
                    name: 'AddMissingToShoppingButton',
                    icon: 'shopping_bag',
                    width: double.infinity,
                    variant: ButtonVariant.outlined,
                    borderRadius: 13,
                    padding: EdgeInsets.symmetric(vertical: 12),
                    onTap: [
                      FirestoreCreate(
                        ff.Collections.shoppingItems,
                        fields: {
                          'userEmail': const AuthUser(AuthUserField.email),
                          'name': PageParam('recipe')['ingredientsText'],
                          'checked': false,
                          'addedAt': CodeExpression(
                            'DateTime.now()',
                            returns: dateTime,
                          ),
                        },
                      ),
                      Snackbar('Added ingredients to shopping list'),
                    ],
                  ),
                ],
              ),
            ),

            // Instructions Card
            Container(
              width: double.infinity,
              padding: 16,
              borderRadius: 17,
              color: Colors.secondaryBackground,
              borderColor: Colors.alternate,
              borderWidth: 1,
              child: Column(
                crossAxis: CrossAxis.start,
                spacing: 10,
                children: [
                  Column(
                    crossAxis: CrossAxis.start,
                    spacing: 2,
                    children: [
                      Text('Let’s get cooking', style: Styles.titleMedium),
                      Text(
                        'Step-by-step instructions',
                        style: Styles.bodySmall,
                        color: Colors.secondaryText,
                      ),
                    ],
                  ),
                  Text(
                    PageParam('recipe')['stepsText'],
                    style: Styles.bodyMedium,
                  ),
                ],
              ),
            ),

            // Bottom Cook Bar CTA
            Button(
              'I cooked this meal',
              name: 'MarkMealCookedButton',
              icon: 'check',
              width: double.infinity,
              color: Colors.primary,
              textColor: Colors.hex(0xFFFFFFFF),
              borderRadius: 13,
              padding: EdgeInsets.symmetric(vertical: 14),
              onTap: Snackbar('Meal logged! Great job cooking from your kitchen.'),
            ),
          ],
        ),
      ),
    );
  });

  // ---------------------------------------------------------------------------
  // 10. Rebuild ShoppingListPage
  // ---------------------------------------------------------------------------
  app.editPageState(ff.Pages.shoppingListPage, (state) {
    state.ensureField('shoppingItemInput', string.withDefault(''));
  });

  app.editPage(ff.Pages.shoppingListPage, (page) {
    _hideAppBar(page, ff.Pages.shoppingListPage, 'Shopping List');
    page.ensureReplaced(
      page.find(
        ff.Pages.shoppingListPage.widgets.byKey('Container_iwgp453z').single,
      ),
      Container(
        key: 'Container_iwgp453z',
        name: 'ShoppingBodyContainer',
        padding: 20,
        color: Colors.primaryBackground,
        child: Column(
          crossAxis: CrossAxis.start,
          spacing: 14,
          children: [
            // TopBar
            Column(
              crossAxis: CrossAxis.start,
              spacing: 4,
              children: [
                Text(
                  'WEEKLY ESSENTIALS',
                  style: Styles.labelSmall,
                  color: Colors.primary,
                ),
                Text('Shopping list', style: Styles.headlineSmall),
              ],
            ),

            // Progress Card
            Container(
              width: double.infinity,
              padding: 16,
              borderRadius: 18,
              color: Colors.hex(0xFFF0F6EE),
              child: Column(
                crossAxis: CrossAxis.start,
                spacing: 10,
                children: [
                  Row(
                    mainAxis: MainAxis.spaceBetween,
                    children: [
                      Text(
                        'Kitchen Restock Progress',
                        style: Styles.titleSmall,
                        color: Colors.primary,
                      ),
                      Text(
                        'Tap checkbox as you shop',
                        style: Styles.labelSmall,
                        color: Colors.secondaryText,
                      ),
                    ],
                  ),
                  Container(
                    width: double.infinity,
                    height: 7,
                    borderRadius: 8,
                    color: Colors.primary,
                  ),
                  Text(
                    'Check items off or add missing recipe ingredients below.',
                    style: Styles.bodySmall,
                    color: Colors.secondaryText,
                  ),
                ],
              ),
            ),

            // Quick-Add Card
            Container(
              width: double.infinity,
              padding: 10,
              borderRadius: 16,
              color: Colors.secondaryBackground,
              borderColor: Colors.alternate,
              borderWidth: 1,
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    TextField(
                      name: 'ShoppingItemField',
                      label: 'Quick add',
                      hint: 'Quick add an item...',
                      onChanged: SetState('shoppingItemInput', const TextValue()),
                    ),
                  ),
                  Button(
                    'Add',
                    name: 'AddShoppingItemButton',
                    color: Colors.primary,
                    textColor: Colors.hex(0xFFFFFFFF),
                    borderRadius: 10,
                    onTap: If(
                      Equals(State('shoppingItemInput'), ''),
                      then: Snackbar('Type an item first'),
                      orElse: [
                        FirestoreCreate(
                          ff.Collections.shoppingItems,
                          fields: {
                            'userEmail': const AuthUser(AuthUserField.email),
                            'name': State('shoppingItemInput'),
                            'checked': false,
                            'addedAt': CodeExpression(
                              'DateTime.now()',
                              returns: dateTime,
                            ),
                          },
                        ),
                        SetState('shoppingItemInput', ''),
                        Snackbar('Added to your shopping list'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Shopping ListView
            Expanded(
              ListView(
                name: 'ShoppingListView',
                spacing: 8,
                padding: EdgeInsets.only(bottom: 100),
                query: FirestoreQuery(
                  ff.Collections.shoppingItems,
                  where: {'userEmail': const AuthUser(AuthUserField.email)},
                  orderBy: [FirestoreOrderBy('addedAt', descending: true)],
                  limit: 100,
                ),
                loading: ComponentInstance(
                  component: ff.Components.loadingState,
                  arguments: const {'label': 'Loading shopping list...'},
                ),
                empty: ComponentInstance(
                  component: ff.Components.emptyState,
                  arguments: const {
                    'title': 'No shopping items yet',
                    'subtitle': 'Quick add items above.',
                  },
                ),
                itemBuilder:
                    (item) => Container(
                      padding: 12,
                      borderRadius: 13,
                      color: Colors.secondaryBackground,
                      borderColor: Colors.alternate,
                      borderWidth: 1,
                      child: Row(
                        mainAxis: MainAxis.spaceBetween,
                        children: [
                          Expanded(
                            Checkbox(
                              value: item['checked'],
                              label: item['name'],
                              onChanged: FirestoreUpdate(
                                DocumentReferenceOf(item),
                                collection: ff.Collections.shoppingItems,
                                fields: {'checked': const WidgetValue()},
                              ),
                            ),
                          ),
                          IconButton(
                            'delete_outline',
                            size: 20,
                            color: Colors.error,
                            onTap: FirestoreDelete(DocumentReferenceOf(item)),
                          ),
                        ],
                      ),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  });

  // ---------------------------------------------------------------------------
  // 10b. Rebuild FavoritesPage (Visible Back Button + Figma Design)
  // ---------------------------------------------------------------------------
  app.editPage(ff.Pages.favoritesPage, (page) {
    _hideAppBar(page, ff.Pages.favoritesPage, 'Favorites');
    page.ensureReplaced(
      page.find(
        ff.Pages.favoritesPage.widgets.byKey('Container_dp1msja2').single,
      ),
      Container(
        key: 'Container_dp1msja2',
        name: 'FavoritesBodyContainer',
          width: double.infinity,
          padding: 20,
          color: Colors.primaryBackground,
          child: Column(
            crossAxis: CrossAxis.start,
            spacing: 14,
            children: [
              Row(
                spacing: 10,
                children: [
                  IconButton(
                    'arrow_back',
                    size: 22,
                    color: Colors.primaryText,
                    onTap: const NavigateBack(),
                  ),
                  Column(
                    crossAxis: CrossAxis.start,
                    spacing: 2,
                    children: [
                      Text(
                        'SAVED RECIPES',
                        style: Styles.labelSmall,
                        color: Colors.primary,
                      ),
                      Text('Favorites', style: Styles.headlineSmall),
                    ],
                  ),
                ],
              ),
              Expanded(
                ListView(
                  name: 'FavoritesListView',
                  spacing: 12,
                  padding: EdgeInsets.only(bottom: 100),
                  query: FirestoreQuery(
                    ff.Collections.recipes,
                    where: {
                      'userEmail': const AuthUser(AuthUserField.email),
                      'isFavorite': true,
                    },
                    limit: 50,
                  ),
                  loading: ComponentInstance(
                    component: ff.Components.loadingState,
                    arguments: const {'label': 'Loading favorites...'},
                  ),
                  empty: ComponentInstance(
                    component: ff.Components.emptyState,
                    arguments: const {
                      'title': 'No favorites yet',
                      'subtitle': 'Tap the heart on a recipe to save it here.',
                    },
                  ),
                  itemBuilder:
                      (item) => Container(
                        padding: 16,
                        borderRadius: 19,
                        color: Colors.secondaryBackground,
                        borderColor: Colors.alternate,
                        borderWidth: 1,
                        onTap: Navigate.to(
                          ff.Pages.recipeDetailPage,
                          params: {'recipe': item},
                        ),
                        child: Column(
                          crossAxis: CrossAxis.start,
                          spacing: 10,
                          children: [
                            Row(
                              mainAxis: MainAxis.spaceBetween,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 5,
                                  ),
                                  borderRadius: 8,
                                  color: Colors.hex(0xFFEAF5E9),
                                  child: Text(
                                    'FAVORITE',
                                    style: Styles.labelSmall,
                                    color: Colors.primary,
                                  ),
                                ),
                                IconButton(
                                  'favorite',
                                  size: 20,
                                  color: Colors.secondary,
                                  onTap: FirestoreUpdate(
                                    DocumentReferenceOf(item),
                                    collection: ff.Collections.recipes,
                                    fields: {'isFavorite': false},
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              item['title'],
                              style: Styles.titleLarge,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              item['ingredientsText'],
                              style: Styles.bodySmall,
                              color: Colors.secondaryText,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                ),
              ),
            ],
          ),
        ),
    );
  });

  // ---------------------------------------------------------------------------
  // 10c. Rebuild ResetPasswordPage (Visible Back Button + Figma Design)
  // ---------------------------------------------------------------------------
  app.editPageState(ff.Pages.resetPasswordPage, (state) {
    state.ensureField('resetEmailInput', string.withDefault(''));
  });

  app.editPage(ff.Pages.resetPasswordPage, (page) {
    _hideAppBar(page, ff.Pages.resetPasswordPage, 'Reset Password');
    page.ensureReplaced(
      page.find(
        ff.Pages.resetPasswordPage.widgets.byKey('Container_dwxrjbdp').single,
      ),
      Container(
        key: 'Container_dwxrjbdp',
        name: 'ResetPasswordBodyContainer',
          width: double.infinity,
          padding: 20,
          color: Colors.primaryBackground,
          child: Column(
            crossAxis: CrossAxis.start,
            spacing: 16,
            children: [
              Row(
                spacing: 10,
                children: [
                  IconButton(
                    'arrow_back',
                    size: 22,
                    color: Colors.primaryText,
                    onTap: const NavigateBack(),
                  ),
                  Text('Reset Password', style: Styles.headlineSmall),
                ],
              ),
              Container(
                width: double.infinity,
                padding: 20,
                borderRadius: 20,
                color: Colors.secondaryBackground,
                borderColor: Colors.alternate,
                borderWidth: 1,
                child: Column(
                  crossAxis: CrossAxis.start,
                  spacing: 14,
                  children: [
                    Text(
                      'Enter your email to receive a password reset link.',
                      style: Styles.bodyMedium,
                      color: Colors.secondaryText,
                    ),
                    TextField(
                      name: 'ResetEmailField',
                      label: 'Email address',
                      hint: 'alex@fridgetotable.app',
                      keyboard: Keyboard.email,
                      onChanged: SetState('resetEmailInput', const TextValue()),
                    ),
                    Button(
                      'Send Reset Link',
                      name: 'SendResetLinkButton',
                      width: double.infinity,
                      color: Colors.primary,
                      textColor: Colors.hex(0xFFFFFFFF),
                      borderRadius: 13,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      onTap: If(
                        Equals(State('resetEmailInput'), ''),
                        then: Snackbar('Please enter your email.'),
                        orElse: [
                          ResetPassword(State('resetEmailInput')),
                          Snackbar('Reset link sent! Check your email.'),
                          const NavigateBack(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    );
  });

  // ---------------------------------------------------------------------------
  // 11. Floating 5-Tab Bottom Navigation Bar (Figma Layout)
  // ---------------------------------------------------------------------------
  app.bottomNav(
    items: [
      BottomNavItem(ff.Pages.pantryPage, icon: 'kitchen'),
      BottomNavItem(ff.Pages.recipesPage, icon: 'menu_book'),
      BottomNavItem(ff.Pages.scanPage, icon: 'photo_camera'),
      BottomNavItem(ff.Pages.shoppingListPage, icon: 'shopping_bag'),
      BottomNavItem(profilePage, icon: 'person'),
    ],
    style: BottomNavStyle.flutter,
    backgroundColor: Colors.secondaryBackground,
    selectedColor: Colors.primary,
    unselectedColor: Colors.secondaryText,
  );
}
