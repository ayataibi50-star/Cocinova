import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/auth/auth_service.dart';
import '../../core/constants/brand.dart';
import '../../core/constants/fiche_options.dart';
import '../../core/constants/intercocina_colors.dart';
import '../../core/constants/project_status.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/app_button.dart';
import '../../data/local_store.dart';
import '../../models/app_notification.dart';
import '../../models/project.dart';
import 'plan_sketch.dart';

/// Client request built like the paper "Fiche client — Placard / Dressing".
class CustomizationWizardScreen extends StatefulWidget {
  const CustomizationWizardScreen({super.key, this.initialType});

  final String? initialType;

  @override
  State<CustomizationWizardScreen> createState() =>
      _CustomizationWizardScreenState();
}

class _CustomizationWizardScreenState extends State<CustomizationWizardScreen> {
  static const _stepCount = 8;

  final _pageController = PageController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _heightController = TextEditingController();
  final _widthController = TextEditingController();
  final _depthController = TextEditingController();
  final _colorSearchController = TextEditingController();
  final _debordCombienController = TextEditingController();
  final _socaloCmController = TextEditingController();
  final _notesController = TextEditingController();

  int _step = 0;
  String? _family;
  String? _model;
  String? _installation;
  int? _doors;
  IntercocinaColor? _colorInterior;
  IntercocinaColor? _colorExterior;
  bool _pickingExterior = false;
  String _colorGamme = 'Toutes';
  bool? _led;
  String? _tapajunta;
  bool? _debord;
  bool? _socalo;
  bool _cajon = false;
  bool _oculta = false;
  bool _sola = false;
  List<List<Offset>> _strokes = [];
  bool _submitting = false;
  bool _profileReady = false;

  bool get _needsDoorCount =>
      _model != null && _model != 'Dressing sans porte';

  @override
  void initState() {
    super.initState();
    _loadProfile();
    final initial = widget.initialType ?? '';
    if (initial.contains('Dressing')) {
      _family = FicheOptions.dressing;
    } else if (initial.contains('Placard') ||
        initial.contains('coulissant') ||
        initial.contains('battant') ||
        initial.contains('abattable')) {
      _family = FicheOptions.placard;
    }
  }

  Future<void> _loadProfile() async {
    final email = await AuthService.currentUser();
    final profile = await AuthService.profileFor(email);
    if (!mounted) return;
    setState(() {
      final name = profile?.name.trim() ?? '';
      _nameController.text = name.isNotEmpty ? name : (email ?? '');
      _phoneController.text = profile?.phone.trim() ?? '';
      _profileReady = true;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _heightController.dispose();
    _widthController.dispose();
    _depthController.dispose();
    _colorSearchController.dispose();
    _debordCombienController.dispose();
    _socaloCmController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  double? _cm(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  String? _validateStep() {
    switch (_step) {
      case 0:
        if (_family == null) return 'Choisissez Placard ou Dressing.';
        return null;
      case 1:
        final h = _cm(_heightController);
        final l = _cm(_widthController);
        final p = _cm(_depthController);
        if (h == null || l == null || p == null || h <= 0 || l <= 0 || p <= 0) {
          return 'Indiquez la hauteur, la largeur et la profondeur en cm.';
        }
        return null;
      case 2:
        if (_installation == null) return 'Choisissez l\'installation.';
        return null;
      case 3:
        if (_model == null) return 'Choisissez le type de porte.';
        if (_needsDoorCount && (_doors == null || _doors! < 1)) {
          return 'Indiquez le nombre de portes.';
        }
        return null;
      case 4:
        if (_colorInterior == null) {
          return 'Choisissez la couleur intérieure.';
        }
        if (_colorExterior == null) {
          return 'Choisissez la couleur extérieure.';
        }
        return null;
      case 5:
        if (_led == null) return 'Indiquez LED : oui ou non.';
        if (_tapajunta == null) return 'Choisissez la tapajunta : 70 mm ou 90 mm.';
        if (_debord == null) return 'Indiquez le débord : oui ou non.';
        if (_debord == true && _debordCombienController.text.trim().isEmpty) {
          return 'Indiquez combien pour le débord.';
        }
        if (_socalo == null) return 'Indiquez le socalo : oui ou non.';
        if (_socalo == true && _cm(_socaloCmController) == null) {
          return 'Indiquez la mesure du socalo en cm.';
        }
        return null;
      default:
        return null;
    }
  }

  void _next() {
    final error = _validateStep();
    if (error != null) {
      _snack(error);
      return;
    }
    if (_step < _stepCount - 1) {
      setState(() => _step++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      _submit();
    }
  }

  void _back() {
    if (_step == 0) {
      Navigator.pop(context);
      return;
    }
    setState(() => _step--);
    _pageController.previousPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    final email = await AuthService.currentUser();
    final id =
        'IC-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch % 10000}';
    final model = _model!;
    final project = Project(
      id: id,
      name: _nameController.text.trim(),
      type: model,
      status: ProjectStatus.submitted,
      progress: ProjectStatus.progressFor(ProjectStatus.submitted),
      date: formatFrenchDate(DateTime.now()),
      heightCm: _cm(_heightController),
      widthCm: _cm(_widthController),
      depthCm: _cm(_depthController),
      doors: _needsDoorCount ? _doors : 0,
      doorType: FicheOptions.doorLabel(model),
      color: [
        if (_colorInterior != null) 'Int. ${_colorInterior!.label}',
        if (_colorExterior != null) 'Ext. ${_colorExterior!.label}',
      ].join(' · '),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      ownerEmail: email,
      clientPhone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      family: _family,
      model: model,
      installation: _installation,
      colorInterior: _colorInterior?.label,
      colorExterior: _colorExterior?.label,
      led: _led,
      tapajunta: _tapajunta,
      debord: _debord,
      debordCombien: _debord == true ? _debordCombienController.text.trim() : null,
      socalo: _socalo,
      socaloCm: _socalo == true ? _socaloCmController.text.trim() : null,
      cajon: _cajon,
      oculta: _oculta,
      sola: _sola,
      planSketch: _strokes.isEmpty ? null : encodeSketch(_strokes),
    );

    await LocalStore.addProject(project);
    await LocalStore.addNotification(
      AppNotification(
        id: 'n-${DateTime.now().microsecondsSinceEpoch}',
        title: 'Demande envoyée',
        body: 'Votre fiche ${project.name} ($id) a été soumise à INTERCOCINA.',
        date: 'À l\'instant',
        type: 'project',
        ownerEmail: email,
      ),
    );

    if (!mounted) return;
    setState(() => _submitting = false);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Fiche enregistrée'),
        content: Text(
          'Votre demande a été sauvegardée ($id). '
          'INTERCOCINA vous répondra avec le suivi et le devis.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    Navigator.pop(context, project);
  }

  @override
  Widget build(BuildContext context) {
    if (!_profileReady) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    const titles = [
      'Type de projet',
      'Dimensions',
      'Installation',
      'Porte',
      'Couleur',
      'Aménagements',
      'Plan intérieur',
      'Remarques',
    ];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Nouvelle demande'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _back,
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ÉTAPE ${_step + 1} SUR $_stepCount',
                  style: AppTypography.caption.copyWith(
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandRed,
                  ),
                ),
                const SizedBox(height: 4),
                Text(titles[_step], style: AppTypography.title),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (var i = 0; i < _stepCount; i++) ...[
                      Expanded(
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: i <= _step
                                ? AppColors.brandRed
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      if (i < _stepCount - 1) const SizedBox(width: 4),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _stepFamily(),
                _stepDimensions(),
                _stepInstallation(),
                _stepPorte(),
                _stepCouleur(),
                _stepAmenagements(),
                _stepPlan(),
                _stepRemarques(),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  if (_step > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _back,
                        child: const Text('Retour'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      label: _step == _stepCount - 1
                          ? 'Soumettre la fiche'
                          : 'Continuer',
                      loading: _submitting,
                      onPressed: _next,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(String number, String title, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        hint,
        style: AppTypography.body.copyWith(color: AppColors.textSecondary),
      ),
    );
  }

  Widget _panel(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _photoChoice({
    required String label,
    required String subtitle,
    required String image,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? AppColors.brandRed : AppColors.border,
                width: selected ? 1.8 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 132,
                  width: double.infinity,
                  child: Image.asset(image, fit: BoxFit.cover),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(label, style: AppTypography.subtitle),
                            const SizedBox(height: 2),
                            Text(subtitle, style: AppTypography.caption),
                          ],
                        ),
                      ),
                      Icon(
                        selected
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        color: selected
                            ? AppColors.brandRed
                            : AppColors.brandGreyLight,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _yesNo({
    required String label,
    required bool? value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTypography.subtitle)),
          ChoiceChip(
            label: const Text('Oui'),
            selected: value == true,
            onSelected: (_) => onChanged(true),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Non'),
            selected: value == false,
            onSelected: (_) => onChanged(false),
          ),
        ],
      ),
    );
  }

  Widget _stepFamily() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        _header('1', 'Type de projet', 'Choisissez la famille du projet.'),
        _photoChoice(
          label: 'Placard',
          subtitle: 'Portes coulissantes, abattable ou vitrine',
          image: Brand.slidingAsset,
          selected: _family == FicheOptions.placard,
          onTap: () => setState(() {
            _family = FicheOptions.placard;
            _model = null;
            _doors = null;
          }),
        ),
        _photoChoice(
          label: 'Dressing',
          subtitle: 'Sans porte ou porte vitrine',
          image: Brand.heroAsset,
          selected: _family == FicheOptions.dressing,
          onTap: () => setState(() {
            _family = FicheOptions.dressing;
            _model = null;
            _doors = null;
          }),
        ),
      ],
    );
  }

  Widget _stepDimensions() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        _header(
          '2',
          'Dimensions (en cm)',
          'Saisissez les mesures. Le devis sera confirmé par INTERCOCINA.',
        ),
        _panel([
          const SizedBox(
            height: 150,
            width: double.infinity,
            child: CustomPaint(painter: _CabinetMeasurePainter()),
          ),
          const SizedBox(height: 8),
          Text(
            'H hauteur · L largeur · P profondeur',
            style: AppTypography.caption,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _heightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Hauteur (H) cm',
              suffixText: 'cm',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _widthController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Largeur (L) cm',
              suffixText: 'cm',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _depthController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Profondeur (P) cm',
              suffixText: 'cm',
            ),
          ),
        ]),
      ],
    );
  }

  Widget _stepInstallation() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        _header('3', 'Installation', 'Le meuble est encastré ou en pose libre.'),
        _photoChoice(
          label: 'Encastré',
          subtitle: 'Intégré dans la niche ou le mur',
          image: Brand.hingedOpenAsset,
          selected: _installation == 'Encastré',
          onTap: () => setState(() => _installation = 'Encastré'),
        ),
        _photoChoice(
          label: 'Pose libre',
          subtitle: 'Posé contre le mur, sans encastrement',
          image: Brand.slidingOpenAsset,
          selected: _installation == 'Pose libre',
          onTap: () => setState(() => _installation = 'Pose libre'),
        ),
      ],
    );
  }

  String _imageForModel(String model) {
    switch (model) {
      case 'Dressing sans porte':
        return Brand.dressingAsset;
      case 'Dressing porte vitrine':
      case 'Placard porte vitrine':
        return Brand.vitrineAsset;
      case 'Placard portes coulissantes':
        return Brand.slidingAsset;
      case 'Placard abattable':
        return Brand.hingedAsset;
      default:
        return Brand.heroAsset;
    }
  }

  Widget _stepPorte() {
    final models = FicheOptions.modelsFor(_family);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        _header(
          '4',
          'Porte',
          _family == FicheOptions.dressing
              ? 'Pour un dressing : sans porte ou porte vitrine.'
              : 'Pour un placard : coulissantes, abattable ou vitrine.',
        ),
        if (_family == null)
          Text(
            'Revenez à l\'étape 1 et choisissez le type de projet.',
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
        ...models.map(
          (model) => _photoChoice(
            label: model,
            subtitle: FicheOptions.doorLabel(model),
            image: _imageForModel(model),
            selected: _model == model,
            onTap: () => setState(() {
              _model = model;
              if (model == 'Dressing sans porte') {
                _doors = 0;
              } else if (_doors == 0) {
                _doors = null;
              }
            }),
          ),
        ),
        if (_model == 'Dressing sans porte')
          _panel([
            Text('Sans porte', style: AppTypography.subtitle),
            const SizedBox(height: 4),
            Text(
              'Ce dressing n’a pas de porte. Le nombre de portes est 0.',
              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
            ),
          ])
        else if (_needsDoorCount)
          _doorCountPanel(),
      ],
    );
  }

  Widget _doorCountPanel() {
    final count = _doors ?? 0;
    return _panel([
      Text('Nombre de portes', style: AppTypography.subtitle),
      const SizedBox(height: 4),
      Text(
        'Indiquez combien de portes vous souhaitez.',
        style: AppTypography.caption,
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          _stepperButton(
            icon: Icons.remove,
            onTap: count > 1 ? () => setState(() => _doors = count - 1) : null,
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  _doors == null ? '—' : '$_doors',
                  style: AppTypography.display,
                ),
                Text(
                  _doors == null
                      ? 'Choisissez le nombre'
                      : (_doors == 1 ? '1 porte' : '$_doors portes'),
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          _stepperButton(
            icon: Icons.add,
            onTap: () => setState(() => _doors = count + 1),
          ),
        ],
      ),
      const SizedBox(height: 14),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var n = 1; n <= 6; n++)
            ChoiceChip(
              label: Text('$n'),
              selected: _doors == n,
              onSelected: (_) => setState(() => _doors = n),
            ),
        ],
      ),
    ]);
  }

  Widget _stepperButton({required IconData icon, required VoidCallback? onTap}) {
    return Material(
      color: onTap == null ? AppColors.background : AppColors.ink,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(icon, color: onTap == null ? AppColors.brandGreyLight : Colors.white),
        ),
      ),
    );
  }

  Widget _stepCouleur() {
    final colors = IntercocinaColors.filtered(
      gamme: _colorGamme,
      query: _colorSearchController.text,
    );
    final selected = _pickingExterior ? _colorExterior : _colorInterior;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        _header(
          '5',
          'La couleur',
          'Touchez une couleur INTERCOCINA. Les teintes à l’écran peuvent légèrement différer de l’échantillon réel.',
        ),
        Row(
          children: [
            Expanded(
              child: _colorSideCard(
                title: 'Intérieur',
                color: _colorInterior,
                active: !_pickingExterior,
                onTap: () => setState(() => _pickingExterior = false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _colorSideCard(
                title: 'Extérieur',
                color: _colorExterior,
                active: _pickingExterior,
                onTap: () => setState(() => _pickingExterior = true),
              ),
            ),
          ],
        ),
        if (_colorInterior != null) ...[
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() {
                _colorExterior = _colorInterior;
                _pickingExterior = true;
              }),
              child: const Text('Même couleur à l’extérieur'),
            ),
          ),
        ],
        const SizedBox(height: 8),
        TextField(
          controller: _colorSearchController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Rechercher une couleur',
            hintText: 'Nom, code ou gamme',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: IntercocinaColors.gammes.map((gamme) {
            return ChoiceChip(
              label: Text(gamme),
              selected: _colorGamme == gamme,
              onSelected: (_) => setState(() => _colorGamme = gamme),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Text(
          '${colors.length} couleur${colors.length > 1 ? 's' : ''}',
          style: AppTypography.caption,
        ),
        const SizedBox(height: 10),
        if (colors.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'Aucune couleur ne correspond à cette recherche.',
              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: colors.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (context, index) {
              final color = colors[index];
              final isSelected = selected?.asset == color.asset;
              return _colorTile(color, isSelected);
            },
          ),
      ],
    );
  }

  Widget _colorSideCard({
    required String title,
    required IntercocinaColor? color,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active ? AppColors.brandRed : AppColors.border,
              width: active ? 1.8 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.caption),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  height: 54,
                  width: double.infinity,
                  child: color == null
                      ? ColoredBox(
                          color: AppColors.background,
                          child: Center(
                            child: Text('À choisir', style: AppTypography.caption),
                          ),
                        )
                      : Image.asset(color.asset, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                color == null ? '—' : color.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.subtitle.copyWith(fontSize: 14),
              ),
              Text(
                color == null ? 'Touchez pour choisir' : '${color.code} · ${color.gamme}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _colorTile(IntercocinaColor color, bool selected) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() {
          if (_pickingExterior) {
            _colorExterior = color;
          } else {
            _colorInterior = color;
            if (_colorExterior == null) _pickingExterior = true;
          }
        }),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.brandRed : AppColors.border,
              width: selected ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(color.asset, fit: BoxFit.cover),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.brandRed,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          color.code,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    if (selected)
                      const Positioned(
                        right: 8,
                        top: 8,
                        child: Icon(Icons.check_circle, color: Colors.white),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      color.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.subtitle.copyWith(fontSize: 14),
                    ),
                    Text(color.gamme, style: AppTypography.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepAmenagements() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        _header('6', 'Aménagements', 'Indiquez les options souhaitées.'),
        _panel([
        _yesNo(
          label: 'LED',
          value: _led,
          onChanged: (v) => setState(() => _led = v),
        ),
        Text('Tapajunta', style: AppTypography.subtitle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: FicheOptions.tapajunta.map((size) {
            return ChoiceChip(
              label: Text(size),
              selected: _tapajunta == size,
              onSelected: (_) => setState(() => _tapajunta = size),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        _yesNo(
          label: 'Débord',
          value: _debord,
          onChanged: (v) => setState(() => _debord = v),
        ),
        if (_debord == true) ...[
          TextField(
            controller: _debordCombienController,
            decoration: const InputDecoration(labelText: 'Oui, combien ?'),
          ),
          const SizedBox(height: 12),
        ],
        _yesNo(
          label: 'Socalo',
          value: _socalo,
          onChanged: (v) => setState(() => _socalo = v),
        ),
        if (_socalo == true) ...[
          TextField(
            controller: _socaloCmController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Mesure du socalo (cm)'),
          ),
          const SizedBox(height: 12),
        ],
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Cajón'),
          value: _cajon,
          onChanged: (v) => setState(() => _cajon = v ?? false),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Oculta'),
          value: _oculta,
          onChanged: (v) => setState(() => _oculta = v ?? false),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Sola'),
          value: _sola,
          onChanged: (v) => setState(() => _sola = v ?? false),
        ),
        ]),
      ],
    );
  }

  Widget _stepPlan() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        _header(
          '7',
          'Plan — aménagement intérieur souhaité',
          'Le plan est optionnel. Vous pouvez aussi le préciser dans les remarques.',
        ),
        PlanSketchPad(
          strokes: _strokes,
          onChanged: (strokes) => setState(() => _strokes = strokes),
        ),
      ],
    );
  }

  Widget _stepRemarques() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        _header('8', 'Remarques', 'Ajoutez une remarque, puis vérifiez la fiche.'),
        _panel([
        TextField(
          controller: _notesController,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Remarques',
            alignLabelWithHint: true,
          ),
        ),
        ]),
        const SizedBox(height: 16),
        _panel([
        Text('Récapitulatif', style: AppTypography.subtitle),
        const SizedBox(height: 8),
        _recap('Client', _nameController.text.trim()),
        if (_phoneController.text.trim().isNotEmpty)
          _recap('Téléphone', _phoneController.text.trim()),
        _recap('Type', _model ?? '—'),
        _recap(
          'Dimensions',
          'H ${_heightController.text} × L ${_widthController.text} × P ${_depthController.text} cm',
        ),
        _recap('Installation', _installation ?? '—'),
        _recap(
          'Portes',
          _model == 'Dressing sans porte'
              ? 'Sans porte'
              : (_doors == null ? '—' : '$_doors'),
        ),
        _recap('Couleur int.', _colorInterior?.label ?? ''),
        _recap('Couleur ext.', _colorExterior?.label ?? ''),
        ]),
        const SizedBox(height: 8),
        Text(
          'Aucun prix n\'est calculé dans l\'application. INTERCOCINA établira le devis officiel.',
          style: AppTypography.caption,
        ),
      ],
    );
  }

  Widget _recap(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label, style: AppTypography.caption)),
          Expanded(
            child: Text(value.isEmpty ? '—' : value, style: AppTypography.body),
          ),
        ],
      ),
    );
  }
}

class _CabinetMeasurePainter extends CustomPainter {
  const _CabinetMeasurePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = AppColors.brandGrey
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final accent = Paint()
      ..color = AppColors.brandRed
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final rect = Rect.fromLTWH(size.width * 0.28, 18, size.width * 0.42, size.height - 42);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      stroke,
    );
    canvas.drawLine(
      Offset(rect.left + rect.width * 0.5, rect.top),
      Offset(rect.left + rect.width * 0.5, rect.bottom),
      stroke,
    );

    canvas.drawLine(Offset(rect.left - 16, rect.top), Offset(rect.left - 16, rect.bottom), accent);
    canvas.drawLine(Offset(rect.left, rect.bottom + 14), Offset(rect.right, rect.bottom + 14), accent);
    canvas.drawLine(
      Offset(rect.right + 10, rect.bottom),
      Offset(rect.right + 28, rect.bottom - 16),
      accent,
    );

    _label(canvas, 'H', Offset(rect.left - 34, rect.center.dy - 8));
    _label(canvas, 'L', Offset(rect.center.dx - 6, rect.bottom + 18));
    _label(canvas, 'P', Offset(rect.right + 30, rect.bottom - 28));
  }

  void _label(Canvas canvas, String text, Offset offset) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: AppColors.brandRed,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
