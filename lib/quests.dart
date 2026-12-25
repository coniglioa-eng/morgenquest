import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;

class QuestItem {
  final String title;
  final String category;
  const QuestItem(this.title, this.category);
}

class ActiveQuest {
  final String date; // YYYY-MM-DD
  final int index;
  final String title;
  final String category;
  const ActiveQuest({
    required this.date,
    required this.index,
    required this.title,
    required this.category,
  });
}

const List<QuestItem> questPool = [
  QuestItem("Trink deinen Kaffee oder Tee an einem Ort, an dem du noch nie warst.", "Genuss"),
  QuestItem("Fotografiere das erste natürliche Licht, das heute in deine Wohnung fällt.", "Licht"),
  QuestItem("Mach ein Foto von etwas in deiner Lieblingsfarbe, das dir heute begegnet.", "Farbe"),
  QuestItem("Öffne das Fenster und zeig deinen ersten Blick nach draußen.", "Ausblick"),
  QuestItem("Such dir heute Morgen ein Blatt oder einen Stein mit einer spannenden Form.", "Natur"),
  QuestItem("Fotografiere deinen Frühstücksplatz, bevor du den ersten Bissen nimmst.", "Genuss"),
  QuestItem("Geh fünf Minuten nach draußen und mach ein Foto vom Himmel genau über dir.", "Natur"),
  QuestItem("Zeig ein Buch, eine Zeitschrift oder einen Satz, der dich heute inspiriert.", "Gedanken"),
  QuestItem("Fotografiere deinen eigenen Schatten im Morgenlicht.", "Licht"),
  QuestItem("Mach ein Foto von deiner Lieblingstasse und verrate, warum sie es ist.", "Zuhause"),
  QuestItem("Finde ein Muster (Fliesen, Holz, Rinde, Stoff) in deiner Nähe.", "Detail"),
  QuestItem("Zeig eine Ecke in deiner Wohnung, die dich heute besonders beruhigt.", "Zuhause"),
  QuestItem("Fotografiere etwas, das älter ist als du selbst.", "Entdeckung"),
  QuestItem("Such dir auf deinem Weg ein kleines Zeichen von Jahreszeit.", "Natur"),
  QuestItem("Mach ein Foto von deinen Schuhen an dem Ort, an dem dein Tag startet.", "Unterwegs"),
  QuestItem("Entdecke ein Fenster oder eine Tür, an der du sonst einfach vorbeigehst.", "Stadt"),
  QuestItem("Fotografiere ein Glas Wasser im Licht – einfach und erfrischend.", "Genuss"),
  QuestItem("Finde draußen etwas, das wächst, obwohl man es dort kaum erwartet.", "Natur"),
  QuestItem("Mach ein Foto von dem, was heute zuerst auf deinem Tisch liegt.", "Alltag"),
  QuestItem("Zeig ein freundliches Detail in deiner Nachbarschaft.", "Stadt"),
  QuestItem("Fotografiere eine Spiegelung – in einer Pfütze, Scheibe oder Tasse.", "Licht"),
  QuestItem("Mach ein Foto von deiner Hand neben etwas sehr Kleinem.", "Detail"),
  QuestItem("Finde heute drei runde Dinge und fotografiere sie zusammen.", "Kreativ"),
  QuestItem("Zeig deinen Arbeits- oder Leseplatz genau so, wie er jetzt ist.", "Alltag"),
  QuestItem("Fotografiere eine Wolkenform oder einen klaren blauen Himmel.", "Natur"),
  QuestItem("Mach ein Foto von einem Gegenstand, der eine schöne Erinnerung trägt.", "Zuhause"),
  QuestItem("Such dir draußen eine Bank, auf der du gerne fünf Minuten sitzen würdest.", "Pause"),
  QuestItem("Fotografiere ein Schild, einen Aufkleber oder eine Hausnummer mit Charme.", "Stadt"),
  QuestItem("Zeig eine Pflanze – ob Zimmerpflanze, Baum oder Moos auf der Mauer.", "Natur"),
  QuestItem("Mach ein Foto von etwas Weichem, das zu deinem Morgen passt.", "Zuhause"),
  QuestItem("Finde eine gerade Linie, die in die Ferne führt (Weg, Zaun, Geländer).", "Perspektive"),
  QuestItem("Fotografiere dein Morgenritual aus einer ungewöhnlichen Perspektive.", "Kreativ"),
  QuestItem("Zeig etwas Warmes: Dampf, Sonnenfleck, Schal oder Lampe.", "Stimmung"),
  QuestItem("Mach ein Foto von einem Tier, einer Spur oder einem Vogelhäuschen.", "Natur"),
  QuestItem("Finde heute etwas Glänzendes oder Metallisches im Morgenlicht.", "Licht"),
  QuestItem("Fotografiere einen Briefkasten, einen Wegweiser oder eine Haltestelle.", "Unterwegs"),
  QuestItem("Zeig eine Obst- oder Gemüsesorte, die du heute essen möchtest.", "Genuss"),
  QuestItem("Mach ein Foto von einer Treppe, die nach oben oder unten führt.", "Perspektive"),
  QuestItem("Finde draußen ein kleines Stück Ruhe mitten im Alltag.", "Pause"),
  QuestItem("Fotografiere deinen Schlüsselbund an einem unerwarteten Ort.", "Kreativ"),
  QuestItem("Zeig einen Baum, an dem du regelmäßig vorbeigehst.", "Natur"),
  QuestItem("Mach ein Foto von einer Farbe, die heute für dich 'Guten Morgen' sagt.", "Farbe"),
  QuestItem("Fotografiere ein Geräusch – zeig uns, was du gerade hörst.", "Sinne"),
  QuestItem("Such dir ein kleines Detail an deinem Fahrrad, Auto oder Rucksack.", "Unterwegs"),
  QuestItem("Zeig ein Foto, das genau 1 Meter vor deinen Füßen entsteht.", "Perspektive"),
  QuestItem("Finde etwas, das aus Holz gemacht ist und eine schöne Maserung hat.", "Detail"),
  QuestItem("Fotografiere ein Café, eine Bäckerei oder ein Schaufenster von außen.", "Stadt"),
  QuestItem("Mach ein Foto von deiner aktuellen Wetterlage – ehrlich und ungeschönt.", "Wetter"),
  QuestItem("Zeig einen Gegenstand, ohne den dein Morgen nicht rund läuft.", "Alltag"),
  QuestItem("Finde zwei Dinge, die denselben Farbton haben, obwohl sie ganz verschieden sind.", "Farbe"),
  QuestItem("Fotografiere eine Aussicht, wenn du einfach nach links schaust.", "Ausblick"),
  QuestItem("Mach ein Foto von einem Schattenwurf an einer Wand.", "Licht"),
  QuestItem("Zeig ein kleines Chaos, das dir eigentlich sympathisch ist.", "Ehrlich"),
  QuestItem("Finde eine Blume oder ein grünes Blatt am Wegesrand.", "Natur"),
  QuestItem("Fotografiere etwas, das du heute zum ersten Mal bewusst bemerkst.", "Achtsamkeit"),
  QuestItem("Zeig deinen Ausblick aus der Froschperspektive (Handy nah am Boden).", "Perspektive"),
  QuestItem("Mach ein Foto von deiner Jacke oder deinem Pullover des Tages.", "Alltag"),
  QuestItem("Finde eine Brücke, einen Steg oder eine Straßenkreuzung.", "Stadt"),
  QuestItem("Fotografiere ein Stück Papier mit einem Wort, das heute zu dir passt.", "Gedanken"),
  QuestItem("Zeig einen Ort, an dem du gern einfach mal tief durchatmest.", "Pause"),
  QuestItem("Mach ein Foto von deiner Uhr oder dem Morgenlicht ohne auf die Zeit zu hetzen.", "Achtsamkeit"),
  QuestItem("Finde draußen etwas Blaues und etwas Warmes in einem Bild.", "Farbe"),
  QuestItem("Fotografiere eine Kante zwischen Licht und Schatten.", "Licht"),
  QuestItem("Zeig uns einen kleinen Moment, für den du heute Morgen dankbar bist.", "Achtsamkeit"),
];

class QuestTime {
  static bool _initialized = false;

  static void init() {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    _initialized = true;
  }

  static tz.TZDateTime nowBerlin() {
    init();
    final berlin = tz.getLocation('Europe/Berlin');
    return tz.TZDateTime.now(berlin);
  }

  /// Vor 08:00 Uhr gilt noch die gestrige Quest.
  static String getActiveQuestDate() {
    final now = nowBerlin();
    DateTime d = DateTime.utc(now.year, now.month, now.day);
    if (now.hour < 8) {
      d = d.subtract(const Duration(days: 1));
    }
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  /// Deterministischer Hash wie in der Web-App (identisch für alle Nutzer weltweit).
  static ActiveQuest getDeterministicQuest(String questDateStr) {
    int hash = 0;
    for (int i = 0; i < questDateStr.length; i++) {
      hash = ((hash << 5) - hash) + questDateStr.codeUnitAt(i);
      hash = hash & 0xFFFFFFFF;
      if (hash > 0x7FFFFFFF) hash -= 0x100000000;
    }
    final idx = hash.abs() % questPool.length;
    final q = questPool[idx];
    return ActiveQuest(
      date: questDateStr,
      index: idx + 1,
      title: q.title,
      category: q.category,
    );
  }

  static int berlinHourFromIso(String iso) {
    init();
    final berlin = tz.getLocation('Europe/Berlin');
    final dt = DateTime.parse(iso);
    return tz.TZDateTime.from(dt, berlin).hour;
  }
}
