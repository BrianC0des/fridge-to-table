library;

import 'dart:io';

import 'package:flutterflow_ai/flutterflow_ai.dart';

Future<void> main(List<String> args) async {
  if (Platform.environment['_FF_AI_DSL_LAUNCHER'] != '1') {
    stdout.writeln(
      'Tip: run this through `flutterflow ai run` (validated, faster)',
    );
  }
  final options = _parseCliOptions(args);
  try {
    await flutterFlowAI(
      buildFridgeToTableApp,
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
Run the Fridge to Table (Low-Fidelity MVP) FlutterFlow AI create flow.

Usage:
  flutterflow ai validate dsl/create.dart [options]
  flutterflow ai run dsl/create.dart [options]
''');
}

void buildFridgeToTableApp(App app) {
  // ---------------------------------------------------------------------------
  // 1. Low-Fidelity Wireframe Theme
  // ---------------------------------------------------------------------------
  app.themeColor('primary', 0xFF2F3640, dark: 0xFFDCDDE1);
  app.themeColor('secondary', 0xFF57606F, dark: 0xFFA4B0BE);
  app.themeColor('tertiary', 0xFF747D8C, dark: 0xFF747D8C);
  app.themeColor('alternate', 0xFFDCDDE1, dark: 0xFF2F3640);
  app.themeColor('primaryBackground', 0xFFF5F6FA, dark: 0xFF1E2229);
  app.themeColor('secondaryBackground', 0xFFFFFFFF, dark: 0xFF2A2F38);
  app.themeColor('primaryText', 0xFF1E272E, dark: 0xFFF5F6FA);
  app.themeColor('secondaryText', 0xFF747D8C, dark: 0xFFA4B0BE);

  app.themeColor('accent1', 0x222F3640);
  app.themeColor('accent2', 0x2257606F);
  app.themeColor('accent3', 0x22747D8C);
  app.themeColor('accent4', 0xCCFFFFFF);

  app.themeColor('success', 0xFF2ED573);
  app.themeColor('warning', 0xFFFFA502);
  app.themeColor('error', 0xFFFF4757);
  app.themeColor('info', 0xFF3742FA);

  app.darkMode(enabled: false);
  app.primaryFont('Inter');
  app.secondaryFont('Inter');

  app.typography('headlineSmall', fontSize: 20, fontWeight: 700);
  app.typography('titleMedium', fontSize: 16, fontWeight: 600);
  app.typography('titleSmall', fontSize: 14, fontWeight: 600);
  app.typography('bodyMedium', fontSize: 14, fontWeight: 400, lineHeight: 1.4);
  app.typography('bodySmall', fontSize: 12, fontWeight: 400, lineHeight: 1.35);
  app.typography('labelMedium', fontSize: 12, fontWeight: 600);

  // ---------------------------------------------------------------------------
  // 2. App State & Constants
  // ---------------------------------------------------------------------------
  app.constant('appName', 'Fridge to Table');
  app.state('groqApiKey', string.withDefault(''), persisted: true);

  // ---------------------------------------------------------------------------
  // 3. Firestore Collections (Basic Schema)
  // ---------------------------------------------------------------------------
  app.collection(
    'users',
    description: 'User accounts created via Firebase Auth.',
    fields: {
      'email': string,
      'display_name': string,
      'photo_url': imagePath,
      'uid': string,
      'created_time': dateTime,
      'phone_number': string,
    },
  );

  final pantryItems = app.collection(
    'pantry_items',
    description: 'Ingredients in the user pantry.',
    fields: {
      'userEmail': string,
      'name': string,
      'quantity': string,
      'addedAt': dateTime,
    },
  );

  final recipes = app.collection(
    'recipes',
    description: 'Saved and AI-generated recipes.',
    fields: {
      'userEmail': string,
      'title': string,
      'ingredientsText': string,
      'stepsText': string,
      'isFavorite': bool_,
      'createdAt': dateTime,
    },
  );

  final shoppingItems = app.collection(
    'shopping_items',
    description: 'Shopping list checklist items.',
    fields: {
      'userEmail': string,
      'name': string,
      'checked': bool_,
      'addedAt': dateTime,
    },
  );

  // ---------------------------------------------------------------------------
  // 4. AI Recipe Generator API (Groq Chat Completions)
  // ---------------------------------------------------------------------------
  final groqMessage = app.struct('GroqMessage', {'content': string});
  final groqChoice = app.struct('GroqChoice', {'message': groqMessage});
  final groqResponse = app.struct('GroqResponse', {
    'choices': listOf(groqChoice),
  });

  final askRecipeAi = Endpoint.post(
    'AskRecipeAI',
    'https://api.groq.com/openai/v1/chat/completions',
    variables: {
      'apiKey': string,
      'prompt': string,
    },
    headers: const {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer <apiKey>',
    },
    body: const {
      'model': 'llama-3.3-70b-versatile',
      'temperature': 0.7,
      'messages': [
        {
          'role': 'system',
          'content':
              'Suggest one simple, budget-friendly recipe using the given ingredients. Include Title, Ingredients, and Step-by-Step Instructions.',
        },
        {'role': 'user', 'content': '<prompt>'},
      ],
    },
    response: groqResponse,
  );
  app.api(askRecipeAi);

  // ---------------------------------------------------------------------------
  // 5. Reusable Low-Fi Components (Loading & Empty States)
  // ---------------------------------------------------------------------------
  final loadingState = app.component(
    'LoadingState',
    description: 'Low-fi loading spinner.',
    params: {'label': string.withDefault('Loading...')},
    body: Container(
      padding: 24,
      alignment: Alignment.center,
      child: Column(
        mainAxis: MainAxis.center,
        crossAxis: CrossAxis.center,
        spacing: 12,
        children: [
          ProgressBar.circular(size: 36, thickness: 4),
          Text(
            Param('label'),
            style: Styles.bodyMedium,
            color: Colors.secondaryText,
          ),
        ],
      ),
    ),
  );

  final emptyState = app.component(
    'EmptyState',
    description: 'Low-fi empty list placeholder.',
    params: {
      'title': string.withDefault('No items yet'),
      'subtitle': string.withDefault('Add an item above to get started.'),
    },
    body: Container(
      width: double.infinity,
      padding: 24,
      borderRadius: 8,
      color: Colors.secondaryBackground,
      child: Column(
        mainAxis: MainAxis.center,
        crossAxis: CrossAxis.center,
        spacing: 8,
        children: [
          const Icon('inbox', size: 36, color: Colors.secondaryText),
          Text(
            Param('title'),
            style: Styles.titleMedium,
            color: Colors.primaryText,
          ),
          Text(
            Param('subtitle'),
            style: Styles.bodySmall,
            color: Colors.secondaryText,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    ),
  );

  // ---------------------------------------------------------------------------
  // 6. Pages (Low-Fidelity MVP)
  // ---------------------------------------------------------------------------

  // Page 1: Reset Password
  final resetPasswordPage = app.page(
    'ResetPasswordPage',
    route: '/reset-password',
    description: 'Send Firebase password reset email.',
    body: Scaffold(
      appBar: AppBar(title: 'Reset Password'),
      body: Container(
        padding: 16,
        child: Column(
          crossAxis: CrossAxis.start,
          spacing: 16,
          children: [
            Text(
              'Enter your email to reset your password.',
              style: Styles.bodyMedium,
              color: Colors.secondaryText,
            ),
            TextField(
              name: 'ResetEmailField',
              label: 'Email',
              hint: 'you@example.com',
              keyboard: Keyboard.email,
            ),
            Button(
              'Send Reset Link',
              name: 'SendResetLinkButton',
              width: double.infinity,
              color: Colors.primary,
              textColor: Colors.hex(0xFFFFFFFF),
              borderRadius: 8,
              onTap: If(
                Equals(
                  WidgetState('ResetEmailField', WidgetStateProperty.text),
                  '',
                ),
                then: Snackbar('Please enter your email.'),
                orElse: [
                  ResetPassword(
                    WidgetState('ResetEmailField', WidgetStateProperty.text),
                  ),
                  Snackbar('Reset email sent.'),
                  const NavigateBack(),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  // Page 2: Sign In / Sign Up
  final signInPage = app.page(
    'SignInPage',
    route: '/sign-in',
    isInitial: true,
    description: 'Low-fi email/password login and signup screen.',
    body: Scaffold(
      appBar: AppBar(title: 'Fridge to Table — Login'),
      body: Container(
        padding: 16,
        child: Column(
          crossAxis: CrossAxis.start,
          spacing: 16,
          children: [
            Text('Sign In or Create Account', style: Styles.headlineSmall),
            TextField(
              name: 'SignInEmailField',
              label: 'Email',
              hint: 'email@example.com',
              keyboard: Keyboard.email,
            ),
            TextField(
              name: 'SignInPasswordField',
              label: 'Password',
              hint: 'Minimum 6 characters',
            ),
            Button(
              'Sign In',
              name: 'SignInButton',
              width: double.infinity,
              color: Colors.primary,
              textColor: Colors.hex(0xFFFFFFFF),
              borderRadius: 8,
              onTap: If(
                Equals(
                  WidgetState('SignInEmailField', WidgetStateProperty.text),
                  '',
                ),
                then: Snackbar('Please enter your email.'),
                orElse: If(
                  Equals(
                    WidgetState('SignInPasswordField', WidgetStateProperty.text),
                    '',
                  ),
                  then: Snackbar('Please enter your password.'),
                  orElse: [
                    LoginEmailPassword(
                      WidgetState('SignInEmailField', WidgetStateProperty.text),
                      WidgetState(
                        'SignInPasswordField',
                        WidgetStateProperty.text,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Button(
              'Create Account',
              name: 'CreateAccountButton',
              width: double.infinity,
              variant: ButtonVariant.outlined,
              borderRadius: 8,
              onTap: If(
                Equals(
                  WidgetState('SignInEmailField', WidgetStateProperty.text),
                  '',
                ),
                then: Snackbar('Please enter your email.'),
                orElse: If(
                  Equals(
                    WidgetState('SignInPasswordField', WidgetStateProperty.text),
                    '',
                  ),
                  then: Snackbar('Please enter a password.'),
                  orElse: [
                    SignupEmailPassword(
                      WidgetState('SignInEmailField', WidgetStateProperty.text),
                      WidgetState(
                        'SignInPasswordField',
                        WidgetStateProperty.text,
                      ),
                      confirmPassword: WidgetState(
                        'SignInPasswordField',
                        WidgetStateProperty.text,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Button(
              'Forgot Password?',
              name: 'ForgotPasswordButton',
              variant: ButtonVariant.text,
              onTap: Navigate.to(resetPasswordPage),
            ),
          ],
        ),
      ),
    ),
  );

  // Page 3: Recipe Detail
  final recipeDetailPage = app.page(
    'RecipeDetailPage',
    route: '/recipe-detail',
    description: 'Low-fi recipe detail with favorite toggle and delete.',
    params: {'recipe': recipes},
    body: Scaffold(
      appBar: AppBar(title: 'Recipe Detail'),
      body: Container(
        padding: 16,
        child: Column(
          crossAxis: CrossAxis.start,
          spacing: 12,
          children: [
            Text(PageParam('recipe')['title'], style: Styles.headlineSmall),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  Button(
                    'Toggle Favorite',
                    name: 'ToggleFavoriteButton',
                    color: Colors.primary,
                    textColor: Colors.hex(0xFFFFFFFF),
                    borderRadius: 8,
                    onTap: [
                      FirestoreUpdate(
                        DocumentReferenceOf(PageParam('recipe')),
                        collection: recipes,
                        fields: {
                          'isFavorite': Not(PageParam('recipe')['isFavorite']),
                        },
                      ),
                      Snackbar('Favorite updated'),
                    ],
                  ),
                ),
                Button(
                  'Delete',
                  name: 'DeleteRecipeButton',
                  variant: ButtonVariant.outlined,
                  borderRadius: 8,
                  onTap: ConfirmDialog(
                    title: 'Delete Recipe?',
                    message: 'Remove this recipe?',
                    onConfirm: [
                      FirestoreDelete(DocumentReferenceOf(PageParam('recipe'))),
                      Snackbar('Recipe deleted'),
                      const NavigateBack(),
                    ],
                  ),
                ),
              ],
            ),
            Text('Ingredients', style: Styles.titleMedium),
            Container(
              width: double.infinity,
              padding: 12,
              borderRadius: 8,
              color: Colors.secondaryBackground,
              child: Text(
                PageParam('recipe')['ingredientsText'],
                style: Styles.bodyMedium,
              ),
            ),
            Text('Instructions', style: Styles.titleMedium),
            Container(
              width: double.infinity,
              padding: 12,
              borderRadius: 8,
              color: Colors.secondaryBackground,
              child: Text(
                PageParam('recipe')['stepsText'],
                style: Styles.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  // Page 4: Pantry (Home)
  final pantryPage = app.page(
    'PantryPage',
    route: '/pantry',
    description: 'Low-fi pantry list with add/delete.',
    body: Scaffold(
      appBar: AppBar(title: 'Pantry'),
      body: Container(
        padding: 16,
        child: Column(
          crossAxis: CrossAxis.start,
          spacing: 12,
          children: [
            Row(
              mainAxis: MainAxis.spaceBetween,
              children: [
                Text('Add Ingredient', style: Styles.titleMedium),
                Button(
                  'Logout',
                  name: 'LogoutButton',
                  variant: ButtonVariant.text,
                  onTap: const [Logout()],
                ),
              ],
            ),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  TextField(
                    name: 'PantryNameField',
                    label: 'Ingredient',
                    hint: 'e.g., Eggs',
                  ),
                ),
                Expanded(
                  TextField(
                    name: 'PantryQtyField',
                    label: 'Qty',
                    hint: 'e.g., 4 pcs',
                  ),
                ),
              ],
            ),
            Button(
              'Add to Pantry',
              name: 'AddPantryItemButton',
              width: double.infinity,
              color: Colors.primary,
              textColor: Colors.hex(0xFFFFFFFF),
              borderRadius: 8,
              onTap: If(
                Equals(
                  WidgetState('PantryNameField', WidgetStateProperty.text),
                  '',
                ),
                then: Snackbar('Please enter an ingredient name.'),
                orElse: [
                  FirestoreCreate(
                    pantryItems,
                    fields: {
                      'userEmail': const AuthUser(AuthUserField.email),
                      'name': WidgetState(
                        'PantryNameField',
                        WidgetStateProperty.text,
                      ),
                      'quantity': WidgetState(
                        'PantryQtyField',
                        WidgetStateProperty.text,
                      ),
                      'addedAt': CodeExpression(
                        'DateTime.now()',
                        returns: dateTime,
                      ),
                    },
                  ),
                  Snackbar('Added to pantry'),
                ],
              ),
            ),
            Text('Pantry Items', style: Styles.titleMedium),
            Expanded(
              ListView(
                name: 'PantryListView',
                spacing: 8,
                query: FirestoreQuery(
                  pantryItems,
                  where: {'userEmail': const AuthUser(AuthUserField.email)},
                  orderBy: [FirestoreOrderBy('addedAt', descending: true)],
                ),
                loading: ComponentInstance(
                  component: loadingState,
                  arguments: const {'label': 'Loading pantry...'},
                ),
                empty: ComponentInstance(
                  component: emptyState,
                  arguments: const {
                    'title': 'No pantry items yet',
                    'subtitle': 'Add ingredients above.',
                  },
                ),
                itemBuilder:
                    (item) => Container(
                      padding: 12,
                      borderRadius: 8,
                      color: Colors.secondaryBackground,
                      child: Row(
                        mainAxis: MainAxis.spaceBetween,
                        children: [
                          Expanded(
                            Column(
                              crossAxis: CrossAxis.start,
                              spacing: 2,
                              children: [
                                Text(
                                  item['name'],
                                  style: Styles.titleSmall,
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
    ),
  );

  // Page 5: AI Chef
  final aiChefPage = app.page(
    'AiChefPage',
    route: '/ai-chef',
    description: 'Low-fi AI recipe generator and save to recipes.',
    state: {
      'isGenerating': bool_.withDefault(false),
      'generatedTitle': string.withDefault(''),
      'generatedRecipeText': string.withDefault(''),
    },
    body: Scaffold(
      appBar: AppBar(title: 'AI Chef'),
      body: Container(
        padding: 16,
        child: Column(
          crossAxis: CrossAxis.start,
          spacing: 12,
          children: [
            Text('Generate Recipe from Ingredients', style: Styles.titleMedium),
            TextField(
              name: 'AiIngredientsField',
              label: 'Ingredients',
              hint: 'e.g., eggs, rice, garlic',
            ),
            Button(
              'Generate Recipe',
              name: 'GenerateRecipeButton',
              width: double.infinity,
              color: Colors.primary,
              textColor: Colors.hex(0xFFFFFFFF),
              borderRadius: 8,
              onTap: If(
                Equals(
                  WidgetState('AiIngredientsField', WidgetStateProperty.text),
                  '',
                ),
                then: Snackbar('Please enter ingredients first.'),
                orElse: [
                  SetState('isGenerating', true),
                  ApiCall(
                    askRecipeAi,
                    outputAs: 'aiChefResponse',
                    params: {
                      'apiKey': AppState('groqApiKey'),
                      'prompt': WidgetState(
                        'AiIngredientsField',
                        WidgetStateProperty.text,
                      ),
                    },
                    onSuccess: (res) => [
                      SetState('isGenerating', false),
                      SetState(
                        'generatedTitle',
                        WidgetState(
                          'AiIngredientsField',
                          WidgetStateProperty.text,
                        ),
                      ),
                      SetState(
                        'generatedRecipeText',
                        CodeExpression(
                          r"(choices != null && choices.isNotEmpty) ? choices.first.message.content : ''",
                          args: {'choices': res['choices']},
                          returns: string,
                        ),
                      ),
                    ],
                    onFailure: [
                      SetState('isGenerating', false),
                      Snackbar('AI request failed. Check API key or network.'),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: 16,
              visible: State('isGenerating'),
              alignment: Alignment.center,
              child: Column(
                spacing: 8,
                children: [
                  ProgressBar.circular(size: 36, thickness: 4),
                  Text('Generating...', style: Styles.bodySmall),
                ],
              ),
            ),
            Expanded(
              Container(
                width: double.infinity,
                padding: 12,
                borderRadius: 8,
                color: Colors.secondaryBackground,
                visible: Not(Equals(State('generatedRecipeText'), '')),
                child: Column(
                  crossAxis: CrossAxis.start,
                  spacing: 8,
                  children: [
                    Text('AI Result', style: Styles.titleSmall),
                    Expanded(
                      Text(
                        State('generatedRecipeText'),
                        style: Styles.bodySmall,
                        maxLines: 12,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Button(
                      'Save Recipe',
                      name: 'SaveAiRecipeButton',
                      width: double.infinity,
                      color: Colors.secondary,
                      textColor: Colors.hex(0xFFFFFFFF),
                      borderRadius: 8,
                      onTap: [
                        FirestoreCreate(
                          recipes,
                          fields: {
                            'userEmail': const AuthUser(AuthUserField.email),
                            'title': State('generatedTitle'),
                            'ingredientsText': WidgetState(
                              'AiIngredientsField',
                              WidgetStateProperty.text,
                            ),
                            'stepsText': State('generatedRecipeText'),
                            'isFavorite': false,
                            'createdAt': CodeExpression(
                              'DateTime.now()',
                              returns: dateTime,
                            ),
                          },
                        ),
                        Snackbar('Recipe saved!'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  // Page 6: Saved Recipes
  final recipesPage = app.page(
    'RecipesPage',
    route: '/recipes',
    description: 'Low-fi list of saved recipes.',
    body: Scaffold(
      appBar: AppBar(title: 'Saved Recipes'),
      body: Container(
        padding: 16,
        child: ListView(
          name: 'SavedRecipesListView',
          spacing: 8,
          query: FirestoreQuery(
            recipes,
            where: {'userEmail': const AuthUser(AuthUserField.email)},
            orderBy: [FirestoreOrderBy('createdAt', descending: true)],
          ),
          loading: ComponentInstance(
            component: loadingState,
            arguments: const {'label': 'Loading recipes...'},
          ),
          empty: ComponentInstance(
            component: emptyState,
            arguments: const {
              'title': 'No saved recipes yet',
              'subtitle': 'Generate and save a recipe in AI Chef.',
            },
          ),
          itemBuilder:
              (item) => Container(
                padding: 12,
                borderRadius: 8,
                color: Colors.secondaryBackground,
                onTap: Navigate.to(recipeDetailPage, params: {'recipe': item}),
                child: Row(
                  mainAxis: MainAxis.spaceBetween,
                  children: [
                    Expanded(
                      Text(
                        item['title'],
                        style: Styles.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon('chevron_right', color: Colors.secondaryText),
                  ],
                ),
              ),
        ),
      ),
    ),
  );

  // Page 7: Shopping List
  final shoppingListPage = app.page(
    'ShoppingListPage',
    route: '/shopping',
    description: 'Low-fi shopping checklist.',
    body: Scaffold(
      appBar: AppBar(title: 'Shopping List'),
      body: Container(
        padding: 16,
        child: Column(
          crossAxis: CrossAxis.start,
          spacing: 12,
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(
                  TextField(
                    name: 'ShoppingItemField',
                    label: 'Item',
                    hint: 'e.g., Cooking oil',
                  ),
                ),
                Button(
                  'Add',
                  name: 'AddShoppingItemButton',
                  color: Colors.primary,
                  textColor: Colors.hex(0xFFFFFFFF),
                  borderRadius: 8,
                  onTap: If(
                    Equals(
                      WidgetState('ShoppingItemField', WidgetStateProperty.text),
                      '',
                    ),
                    then: Snackbar('Please enter an item name.'),
                    orElse: [
                      FirestoreCreate(
                        shoppingItems,
                        fields: {
                          'userEmail': const AuthUser(AuthUserField.email),
                          'name': WidgetState(
                            'ShoppingItemField',
                            WidgetStateProperty.text,
                          ),
                          'checked': false,
                          'addedAt': CodeExpression(
                            'DateTime.now()',
                            returns: dateTime,
                          ),
                        },
                      ),
                      Snackbar('Added to shopping list'),
                    ],
                  ),
                ),
              ],
            ),
            Expanded(
              ListView(
                name: 'ShoppingListView',
                spacing: 8,
                query: FirestoreQuery(
                  shoppingItems,
                  where: {'userEmail': const AuthUser(AuthUserField.email)},
                  orderBy: [FirestoreOrderBy('addedAt', descending: true)],
                ),
                loading: ComponentInstance(
                  component: loadingState,
                  arguments: const {'label': 'Loading shopping list...'},
                ),
                empty: ComponentInstance(
                  component: emptyState,
                  arguments: const {
                    'title': 'No shopping items yet',
                    'subtitle': 'Add items above.',
                  },
                ),
                itemBuilder:
                    (item) => Container(
                      padding: 10,
                      borderRadius: 8,
                      color: Colors.secondaryBackground,
                      child: Row(
                        mainAxis: MainAxis.spaceBetween,
                        children: [
                          Checkbox(
                            value: item['checked'],
                            label: item['name'],
                            onChanged: FirestoreUpdate(
                              DocumentReferenceOf(item),
                              collection: shoppingItems,
                              fields: {'checked': const WidgetValue()},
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
    ),
  );

  // Page 8: Favorites
  final favoritesPage = app.page(
    'FavoritesPage',
    route: '/favorites',
    description: 'Low-fi favorite recipes list.',
    body: Scaffold(
      appBar: AppBar(title: 'Favorites'),
      body: Container(
        padding: 16,
        child: ListView(
          name: 'FavoritesListView',
          spacing: 8,
          query: FirestoreQuery(
            recipes,
            where: {
              'userEmail': const AuthUser(AuthUserField.email),
              'isFavorite': true,
            },
          ),
          loading: ComponentInstance(
            component: loadingState,
            arguments: const {'label': 'Loading favorites...'},
          ),
          empty: ComponentInstance(
            component: emptyState,
            arguments: const {
              'title': 'No favorites yet',
              'subtitle': 'Open a recipe and tap Toggle Favorite.',
            },
          ),
          itemBuilder:
              (item) => Container(
                padding: 12,
                borderRadius: 8,
                color: Colors.secondaryBackground,
                onTap: Navigate.to(recipeDetailPage, params: {'recipe': item}),
                child: Row(
                  mainAxis: MainAxis.spaceBetween,
                  children: [
                    Expanded(
                      Text(
                        item['title'],
                        style: Styles.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      'favorite',
                      size: 20,
                      color: Colors.secondary,
                      onTap: FirestoreUpdate(
                        DocumentReferenceOf(item),
                        collection: recipes,
                        fields: {'isFavorite': false},
                      ),
                    ),
                  ],
                ),
              ),
        ),
      ),
    ),
  );

  // ---------------------------------------------------------------------------
  // 7. Bottom Navigation & Firebase Auth Wiring
  // ---------------------------------------------------------------------------
  app.bottomNav(
    items: [
      BottomNavItem(pantryPage, icon: 'kitchen'),
      BottomNavItem(aiChefPage, icon: 'auto_awesome'),
      BottomNavItem(recipesPage, icon: 'menu_book'),
      BottomNavItem(shoppingListPage, icon: 'shopping_cart'),
      BottomNavItem(favoritesPage, icon: 'favorite'),
    ],
    style: BottomNavStyle.flutter,
    backgroundColor: Colors.secondaryBackground,
    selectedColor: Colors.primary,
    unselectedColor: Colors.secondaryText,
  );

  app.firebaseAuth(
    providers: const [FirebaseAuthProvider.email],
    homePage: pantryPage,
    signInPage: signInPage,
    autoCreateUserDocument: true,
    userCollectionName: 'users',
  );
}
