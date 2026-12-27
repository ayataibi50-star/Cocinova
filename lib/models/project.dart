class Project {
  const Project({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.progress,
    required this.date,
    this.widthCm,
    this.heightCm,
    this.depthCm,
    this.doors,
    this.doorType,
    this.finish,
    this.color,
    this.notes,
    this.ownerEmail,
    this.adminReply,
    this.clientNumber,
    this.clientPhone,
    this.family,
    this.model,
    this.installation,
    this.colorInterior,
    this.colorExterior,
    this.led,
    this.tapajunta,
    this.debord,
    this.debordCombien,
    this.socalo,
    this.socaloCm,
    this.cajon,
    this.oculta,
    this.sola,
    this.planSketch,
  });

  final String id;
  final String name;
  final String type;
  final String status;
  final double progress;
  final String date;
  final double? widthCm;
  final double? heightCm;
  final double? depthCm;
  final int? doors;
  final String? doorType;
  final String? finish;
  final String? color;
  final String? notes;

  /// Client who created the request. `null` = shared demo sample.
  final String? ownerEmail;

  /// Last answer written by the INTERCOCINA team.
  final String? adminReply;

  // Fields from the paper fiche client.
  final String? clientNumber;
  final String? clientPhone;
  final String? family;
  final String? model;
  final String? installation;
  final String? colorInterior;
  final String? colorExterior;
  final bool? led;
  final String? tapajunta;
  final bool? debord;
  final String? debordCombien;
  final bool? socalo;
  final String? socaloCm;
  final bool? cajon;
  final bool? oculta;
  final bool? sola;

  /// Interior plan drawn by the client, stored as JSON strokes.
  final String? planSketch;

  Project copyWith({
    String? status,
    double? progress,
    String? adminReply,
  }) {
    return Project(
      id: id,
      name: name,
      type: type,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      date: date,
      widthCm: widthCm,
      heightCm: heightCm,
      depthCm: depthCm,
      doors: doors,
      doorType: doorType,
      finish: finish,
      color: color,
      notes: notes,
      ownerEmail: ownerEmail,
      adminReply: adminReply ?? this.adminReply,
      clientNumber: clientNumber,
      clientPhone: clientPhone,
      family: family,
      model: model,
      installation: installation,
      colorInterior: colorInterior,
      colorExterior: colorExterior,
      led: led,
      tapajunta: tapajunta,
      debord: debord,
      debordCombien: debordCombien,
      socalo: socalo,
      socaloCm: socaloCm,
      cajon: cajon,
      oculta: oculta,
      sola: sola,
      planSketch: planSketch,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'type': type,
        'status': status,
        'progress': progress,
        'date': date,
        'widthCm': widthCm,
        'heightCm': heightCm,
        'depthCm': depthCm,
        'doors': doors,
        'doorType': doorType,
        'finish': finish,
        'color': color,
        'notes': notes,
        'ownerEmail': ownerEmail,
        'adminReply': adminReply,
        'clientNumber': clientNumber,
        'clientPhone': clientPhone,
        'family': family,
        'model': model,
        'installation': installation,
        'colorInterior': colorInterior,
        'colorExterior': colorExterior,
        'led': led,
        'tapajunta': tapajunta,
        'debord': debord,
        'debordCombien': debordCombien,
        'socalo': socalo,
        'socaloCm': socaloCm,
        'cajon': cajon,
        'oculta': oculta,
        'sola': sola,
        'planSketch': planSketch,
      };

  factory Project.fromMap(Map<String, dynamic> map) => Project(
        id: map['id']?.toString() ?? '',
        name: map['name']?.toString() ?? '',
        type: map['type']?.toString() ?? '',
        status: map['status']?.toString() ?? 'Brouillon',
        progress: (map['progress'] as num?)?.toDouble() ?? 0,
        date: map['date']?.toString() ?? '',
        widthCm: (map['widthCm'] as num?)?.toDouble(),
        heightCm: (map['heightCm'] as num?)?.toDouble(),
        depthCm: (map['depthCm'] as num?)?.toDouble(),
        doors: (map['doors'] as num?)?.toInt(),
        doorType: map['doorType']?.toString(),
        finish: map['finish']?.toString(),
        color: map['color']?.toString(),
        notes: map['notes']?.toString(),
        ownerEmail: map['ownerEmail']?.toString(),
        adminReply: map['adminReply']?.toString(),
        clientNumber: map['clientNumber']?.toString(),
        clientPhone: map['clientPhone']?.toString(),
        family: map['family']?.toString(),
        model: map['model']?.toString(),
        installation: map['installation']?.toString(),
        colorInterior: map['colorInterior']?.toString(),
        colorExterior: map['colorExterior']?.toString(),
        led: map['led'] as bool?,
        tapajunta: map['tapajunta']?.toString(),
        debord: map['debord'] as bool?,
        debordCombien: map['debordCombien']?.toString(),
        socalo: map['socalo'] as bool?,
        socaloCm: map['socaloCm']?.toString(),
        cajon: map['cajon'] as bool?,
        oculta: map['oculta'] as bool?,
        sola: map['sola'] as bool?,
        planSketch: map['planSketch']?.toString(),
      );
}
