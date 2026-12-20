import 'dart:ui';

/// Idiomas del juego. Por defecto se usa el idioma del celular; si no está
/// en la lista, inglés.
///
/// Orden de cada traducción en [_t]:
///   en, es, fr, ar, pt, zh, ja, ko, ru, de, it
class L {
  static const codes = ['en', 'es', 'fr', 'ar', 'pt', 'zh', 'ja', 'ko', 'ru', 'de', 'it'];

  /// Nombre de cada idioma en su propio idioma (para el selector).
  static const names = {
    'en': 'English',
    'es': 'Español',
    'fr': 'Français',
    'ar': 'العربية',
    'pt': 'Português',
    'zh': '中文',
    'ja': '日本語',
    'ko': '한국어',
    'ru': 'Русский',
    'de': 'Deutsch',
    'it': 'Italiano',
  };

  static String code = 'en';

  static bool get rtl => code == 'ar';

  /// Idioma del celular si lo tenemos; si no, inglés.
  static String deviceLanguage() {
    for (final loc in PlatformDispatcher.instance.locales) {
      if (codes.contains(loc.languageCode)) return loc.languageCode;
    }
    return 'en';
  }

  /// [chosen] vacío = automático (idioma del celular).
  static void apply(String chosen) => code = codes.contains(chosen) ? chosen : deviceLanguage();
}

/// Traduce [key] al idioma actual, reemplazando {n}, {b}, etc.
String tr(String key, [Map<String, Object> args = const {}]) {
  final list = _t[key];
  if (list == null) return key;
  var s = list[L.codes.indexOf(L.code)];
  args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
  return s;
}

const Map<String, List<String>> _t = {
  // ---------------- Menú ----------------
  'subtitle': [
    "Tap when the dot passes the glowing zone",
    "Toca cuando el punto pase por la zona brillante",
    "Touche quand le point passe dans la zone lumineuse",
    "المس عندما تمر النقطة بالمنطقة المضيئة",
    "Toque quando o ponto passar pela zona brilhante",
    "当光点经过发光区域时点击",
    "光るゾーンを点が通る瞬間にタップ",
    "점이 빛나는 구역을 지날 때 탭하세요",
    "Нажми, когда точка в светящейся зоне",
    "Tippe, wenn der Punkt die Leuchtzone passiert",
    "Tocca quando il punto passa nella zona luminosa",
  ],
  'tap_start': ["Tap to start", "Toca para empezar", "Touche pour jouer", "المس للبدء", "Toque para começar", "点击开始", "タップでスタート", "탭하여 시작", "Нажми, чтобы начать", "Tippe zum Starten", "Tocca per iniziare"],
  'tap_retry': ["Tap to retry", "Toca para reintentar", "Touche pour rejouer", "المس لإعادة المحاولة", "Toque para tentar de novo", "点击重试", "タップでリトライ", "탭하여 다시 시작", "Нажми, чтобы повторить", "Tippe für neuen Versuch", "Tocca per riprovare"],
  'record': ["BEST", "RÉCORD", "RECORD", "الأفضل", "RECORDE", "最高分", "ベスト", "최고 기록", "РЕКОРД", "REKORD", "RECORD"],
  'record_n': ["BEST {n}", "RÉCORD {n}", "RECORD {n}", "الأفضل {n}", "RECORDE {n}", "最高分 {n}", "ベスト {n}", "최고 {n}", "РЕКОРД {n}", "REKORD {n}", "RECORD {n}"],
  'sfx': ["Sound effects", "Efectos", "Effets sonores", "المؤثرات", "Efeitos", "音效", "効果音", "효과음", "Эффекты", "Effekte", "Effetti"],
  'music': ["Music", "Música", "Musique", "الموسيقى", "Música", "音乐", "音楽", "음악", "Музыка", "Musik", "Musica"],
  'vibration': ["Vibration", "Vibración", "Vibration", "الاهتزاز", "Vibração", "振动", "振動", "진동", "Вибрация", "Vibration", "Vibrazione"],
  'language': ["Language", "Idioma", "Langue", "اللغة", "Idioma", "语言", "言語", "언어", "Язык", "Sprache", "Lingua"],
  'auto_lang': ["Automatic (phone language)", "Automático (idioma del celular)", "Automatique (langue du téléphone)", "تلقائي (لغة الهاتف)", "Automático (idioma do celular)", "自动（手机语言）", "自動（端末の言語）", "자동 (휴대폰 언어)", "Авто (язык телефона)", "Automatisch (Handysprache)", "Automatica (lingua del telefono)"],
  'shop': ["Shop", "Tienda", "Boutique", "المتجر", "Loja", "商店", "ショップ", "상점", "Магазин", "Shop", "Negozio"],
  'missions': ["Missions", "Misiones", "Missions", "المهام", "Missões", "任务", "ミッション", "미션", "Задания", "Missionen", "Missioni"],
  'daily': ["Daily", "Diario", "Quotidien", "يومي", "Diário", "每日", "デイリー", "일일", "Ежедневно", "Täglich", "Giornaliero"],
  'missions_progress': ["Daily missions  {n}/3", "Misiones diarias  {n}/3", "Missions du jour  {n}/3", "المهام اليومية  {n}/3", "Missões diárias  {n}/3", "每日任务  {n}/3", "デイリーミッション  {n}/3", "일일 미션  {n}/3", "Задания дня  {n}/3", "Tagesmissionen  {n}/3", "Missioni giornaliere  {n}/3"],

  // ---------------- Fin de partida ----------------
  'new_record': ["NEW RECORD!", "¡NUEVO RÉCORD!", "NOUVEAU RECORD !", "رقم قياسي جديد!", "NOVO RECORDE!", "新纪录！", "新記録！", "신기록!", "НОВЫЙ РЕКОРД!", "NEUER REKORD!", "NUOVO RECORD!"],
  'points': ["{n} points", "{n} puntos", "{n} points", "{n} نقطة", "{n} pontos", "{n} 分", "{n} ポイント", "{n}점", "{n} очков", "{n} Punkte", "{n} punti"],
  'almost': ["SO CLOSE!", "¡CASI!", "PRESQUE !", "اقتربت!", "QUASE!", "差一点！", "惜しい！", "아깝다!", "ПОЧТИ!", "FAST!", "QUASI!"],
  'almost_sub': ["By a hair · {n} points", "Te faltó un pelo · {n} puntos", "À un cheveu · {n} points", "بفارق شعرة · {n} نقطة", "Por um fio · {n} pontos", "只差一点点 · {n} 分", "あと少し · {n} ポイント", "아슬아슬 · {n}점", "На волоске · {n} очков", "Um Haaresbreite · {n} Punkte", "Per un pelo · {n} punti"],
  'game_over': ["GAME OVER", "FIN", "FIN", "انتهت", "FIM", "结束", "ゲームオーバー", "게임 오버", "КОНЕЦ", "ENDE", "FINE"],
  'over_sub': ["Best: {b} · {n} more to beat it", "Récord: {b} · Te faltan {n} para superarlo", "Record : {b} · Encore {n} pour le battre", "الأفضل: {b} · ينقصك {n} لتتجاوزه", "Recorde: {b} · Faltam {n} para superar", "最高分：{b} · 还差 {n} 分超越", "ベスト：{b} · あと {n} で更新", "최고: {b} · {n}점 더 필요", "Рекорд: {b} · Ещё {n}, чтобы побить", "Rekord: {b} · Noch {n} bis zum Rekord", "Record: {b} · Ne mancano {n} per batterlo"],
  'menu': ["Menu", "Menú", "Menu", "القائمة", "Menu", "菜单", "メニュー", "메뉴", "Меню", "Menü", "Menu"],
  'mission_done': ["✓ Mission: {m}  +{n}", "✓ Misión: {m}  +{n}", "✓ Mission : {m}  +{n}", "✓ مهمة: {m}  +{n}", "✓ Missão: {m}  +{n}", "✓ 任务：{m}  +{n}", "✓ ミッション：{m}  +{n}", "✓ 미션: {m}  +{n}", "✓ Задание: {m}  +{n}", "✓ Mission: {m}  +{n}", "✓ Missione: {m}  +{n}"],
  'badge': ["Badge unlocked: {n} points", "Insignia desbloqueada: {n} puntos", "Badge débloqué : {n} points", "شارة جديدة: {n} نقطة", "Insígnia desbloqueada: {n} pontos", "解锁徽章：{n} 分", "バッジ獲得：{n} ポイント", "배지 획득: {n}점", "Значок открыт: {n} очков", "Abzeichen freigeschaltet: {n} Punkte", "Medaglia sbloccata: {n} punti"],
  'level_up': ["LEVEL UP! {n}", "¡SUBISTE A NIVEL {n}!", "NIVEAU {n} ATTEINT !", "وصلت إلى المستوى {n}!", "SUBIU PARA O NÍVEL {n}!", "升到 {n} 级！", "レベル{n}にアップ！", "레벨 {n} 달성!", "УРОВЕНЬ {n}!", "LEVEL {n} ERREICHT!", "SALITO AL LIVELLO {n}!"],
  'copied': ["Copied! Paste it anywhere", "¡Copiado! Pégalo donde quieras", "Copié ! Colle-le où tu veux", "تم النسخ! الصقه أينما تريد", "Copiado! Cole onde quiser", "已复制！随处粘贴", "コピーしました！好きな所に貼ってね", "복사됨! 원하는 곳에 붙여넣기", "Скопировано! Вставь куда угодно", "Kopiert! Füg es überall ein", "Copiato! Incollalo dove vuoi"],
  'challenge': ["CHALLENGE FRIENDS", "RETA A TUS AMIGOS", "DÉFIE TES AMIS", "تحدَّ أصدقاءك", "DESAFIE SEUS AMIGOS", "挑战好友", "友達に挑戦", "친구에게 도전", "БРОСЬ ВЫЗОВ ДРУЗЬЯМ", "FORDERE FREUNDE HERAUS", "SFIDA GLI AMICI"],
  'level': ["LEVEL {n}", "NIVEL {n}", "NIVEAU {n}", "المستوى {n}", "NÍVEL {n}", "等级 {n}", "レベル {n}", "레벨 {n}", "УРОВЕНЬ {n}", "LEVEL {n}", "LIVELLO {n}"],
  'xp_left': ["{n} XP to level {l}", "Faltan {n} XP para el nivel {l}", "Encore {n} XP pour le niveau {l}", "ينقصك {n} XP للمستوى {l}", "Faltam {n} XP para o nível {l}", "还差 {n} XP 升到 {l} 级", "レベル{l}まであと {n} XP", "레벨 {l}까지 {n} XP", "До уровня {l}: {n} XP", "Noch {n} XP bis Level {l}", "Mancano {n} XP al livello {l}"],

  // ---------------- Vidas y anuncio ----------------
  'next_life_in': ["+1 in {t}", "+1 en {t}", "+1 dans {t}", "+1 خلال {t}", "+1 em {t}", "{t} 后 +1", "{t} で +1", "{t} 후 +1", "+1 через {t}", "+1 in {t}", "+1 tra {t}"],
  'no_lives': ["OUT OF LIVES!", "¡SIN VIDAS!", "PLUS DE VIES !", "نفدت الأرواح!", "SEM VIDAS!", "生命用完了！", "ライフ切れ！", "목숨 없음!", "НЕТ ЖИЗНЕЙ!", "KEINE LEBEN!", "VITE FINITE!"],
  'next_life': ["Next life in", "Próxima vida en", "Prochaine vie dans", "الروح التالية خلال", "Próxima vida em", "下一条生命", "次のライフまで", "다음 목숨까지", "Следующая жизнь через", "Nächstes Leben in", "Prossima vita tra"],
  'ready': ["Ready!", "¡Listo!", "Prêt !", "جاهز!", "Pronto!", "好了！", "準備OK！", "준비 완료!", "Готово!", "Bereit!", "Pronto!"],
  'regen_info': ["You get 1 life back every {n} minutes", "Se recupera 1 vida cada {n} minutos", "1 vie revient toutes les {n} minutes", "تستعيد روحًا كل {n} دقائق", "Recupera 1 vida a cada {n} minutos", "每 {n} 分钟恢复 1 条生命", "{n}分ごとにライフが1回復", "{n}분마다 목숨 1개 회복", "1 жизнь восстанавливается каждые {n} мин", "Alle {n} Minuten 1 Leben zurück", "Recuperi 1 vita ogni {n} minuti"],
  'watch_ad': ["WATCH AD  =  +1 LIFE", "VER ANUNCIO  =  +1 VIDA", "VOIR UNE PUB  =  +1 VIE", "شاهد إعلانًا  =  +1 روح", "VER ANÚNCIO  =  +1 VIDA", "看广告  =  +1 生命", "広告を見る  =  +1 ライフ", "광고 보기  =  +1 목숨", "СМОТРЕТЬ РЕКЛАМУ  =  +1 ЖИЗНЬ", "WERBUNG ANSEHEN  =  +1 LEBEN", "GUARDA PUBBLICITÀ  =  +1 VITA"],
  'wait': ["Wait", "Esperar", "Attendre", "انتظر", "Esperar", "等待", "待つ", "기다리기", "Подождать", "Warten", "Aspetta"],
  'ad': ["AD", "ANUNCIO", "PUBLICITÉ", "إعلان", "ANÚNCIO", "广告", "広告", "광고", "РЕКЛАМА", "WERBUNG", "PUBBLICITÀ"],
  'ad_placeholder': ["(the real ad will show here)", "(aquí se mostrará el anuncio real)", "(la vraie pub s'affichera ici)", "(سيظهر الإعلان الحقيقي هنا)", "(o anúncio real aparecerá aqui)", "（此处将显示真实广告）", "（ここに実際の広告が表示されます）", "(여기에 실제 광고가 표시됩니다)", "(здесь будет настоящая реклама)", "(hier erscheint die echte Werbung)", "(qui apparirà la pubblicità reale)"],
  'plus_life': ["+1 LIFE", "+1 VIDA", "+1 VIE", "+1 روح", "+1 VIDA", "+1 生命", "+1 ライフ", "+1 목숨", "+1 ЖИЗНЬ", "+1 LEBEN", "+1 VITA"],
  'reward_in': ["Reward in {n} s", "Recompensa en {n} s", "Récompense dans {n} s", "المكافأة خلال {n} ث", "Recompensa em {n} s", "{n} 秒后获得奖励", "あと{n}秒で報酬", "{n}초 후 보상", "Награда через {n} с", "Belohnung in {n} s", "Ricompensa tra {n} s"],
  'close_no_reward': ["Close without reward", "Cerrar sin recompensa", "Fermer sans récompense", "إغلاق بدون مكافأة", "Fechar sem recompensa", "关闭（无奖励）", "報酬なしで閉じる", "보상 없이 닫기", "Закрыть без награды", "Ohne Belohnung schließen", "Chiudi senza ricompensa"],

  // ---------------- Paneles ----------------
  'close': ["Close", "Cerrar", "Fermer", "إغلاق", "Fechar", "关闭", "閉じる", "닫기", "Закрыть", "Schließen", "Chiudi"],
  'missions_today': ["TODAY'S MISSIONS", "MISIONES DE HOY", "MISSIONS DU JOUR", "مهام اليوم", "MISSÕES DE HOJE", "今日任务", "今日のミッション", "오늘의 미션", "ЗАДАНИЯ НА СЕГОДНЯ", "HEUTIGE MISSIONEN", "MISSIONI DI OGGI"],
  'missions_renew': ["New ones every day", "Se renuevan cada día", "Renouvelées chaque jour", "تتجدد كل يوم", "Renovam todo dia", "每天更新", "毎日更新", "매일 갱신", "Обновляются каждый день", "Jeden Tag neu", "Si rinnovano ogni giorno"],
  'daily_streak': ["DAILY STREAK", "RACHA DIARIA", "SÉRIE QUOTIDIENNE", "السلسلة اليومية", "SEQUÊNCIA DIÁRIA", "每日连签", "連続ログイン", "연속 출석", "ЕЖЕДНЕВНАЯ СЕРИЯ", "TÄGLICHE SERIE", "SERIE GIORNALIERA"],
  'daily_info': ["Come back every day. Miss one and you restart at day 1.", "Entra cada día. Si faltas uno, vuelves al día 1.", "Reviens chaque jour. Un jour manqué et tu repars au jour 1.", "ادخل كل يوم. إذا فاتك يوم تعود لليوم 1.", "Entre todo dia. Se faltar um, volta ao dia 1.", "每天回来。断签一天就从第 1 天开始。", "毎日ログインしよう。1日休むと1日目に戻ります。", "매일 들어오세요. 하루라도 빠지면 1일차로 돌아가요.", "Заходи каждый день. Пропустишь — начнёшь с 1-го дня.", "Komm jeden Tag. Verpasst du einen, startest du bei Tag 1.", "Entra ogni giorno. Se ne salti uno, ricominci dal giorno 1."],
  'coins_won': ["+{n} coins", "+{n} monedas", "+{n} pièces", "+{n} عملة", "+{n} moedas", "+{n} 金币", "+{n} コイン", "+{n} 코인", "+{n} монет", "+{n} Münzen", "+{n} monete"],
  'special_skin': ["Special skin: {s}!", "¡Skin especial: {s}!", "Skin spécial : {s} !", "مظهر خاص: {s}!", "Skin especial: {s}!", "特别皮肤：{s}！", "特別スキン：{s}！", "특별 스킨: {s}!", "Особый скин: {s}!", "Spezial-Skin: {s}!", "Skin speciale: {s}!"],
  'claim_day': ["Claim day {n}", "Cobrar día {n}", "Récupérer jour {n}", "استلم اليوم {n}", "Resgatar dia {n}", "领取第 {n} 天", "{n}日目を受け取る", "{n}일차 받기", "Забрать день {n}", "Tag {n} abholen", "Riscuoti giorno {n}"],
  'come_back': ["Come back tomorrow!", "¡Vuelve mañana!", "Reviens demain !", "عُد غدًا!", "Volte amanhã!", "明天再来！", "また明日！", "내일 또 와요!", "Возвращайся завтра!", "Komm morgen wieder!", "Torna domani!"],
  'day': ["Day {n}", "Día {n}", "Jour {n}", "اليوم {n}", "Dia {n}", "第 {n} 天", "{n}日目", "{n}일차", "День {n}", "Tag {n}", "Giorno {n}"],
  'plus_aurora': ["+ Aurora skin", "+ skin Aurora", "+ skin Aurora", "+ مظهر أورورا", "+ skin Aurora", "+ 极光皮肤", "+ オーロラスキン", "+ 오로라 스킨", "+ скин «Аврора»", "+ Aurora-Skin", "+ skin Aurora"],
  'cheat_title': ["Modified data", "Datos modificados", "Données modifiées", "بيانات معدّلة", "Dados modificados", "数据被篡改", "データの改ざん", "데이터 변조", "Данные изменены", "Daten verändert", "Dati modificati"],
  'cheat_body': [
    "We detected unauthorized changes. Anything earned by cheating doesn't count.",
    "Detectamos cambios no permitidos en el juego. Lo obtenido con trampas no cuenta.",
    "Nous avons détecté des modifications interdites. Ce qui est obtenu en trichant ne compte pas.",
    "اكتشفنا تغييرات غير مسموح بها. ما تحصل عليه بالغش لا يُحتسب.",
    "Detectamos alterações não permitidas. O que for obtido com trapaça não conta.",
    "检测到未经允许的修改。作弊获得的内容不计入。",
    "不正な変更を検出しました。チートで得たものは無効です。",
    "허용되지 않은 변경이 감지되었습니다. 치트로 얻은 것은 무효입니다.",
    "Обнаружены недопустимые изменения. Всё, полученное читами, не засчитывается.",
    "Unerlaubte Änderungen erkannt. Was durch Schummeln erreicht wurde, zählt nicht.",
    "Abbiamo rilevato modifiche non consentite. Ciò che ottieni barando non conta.",
  ],
  'ok': ["Got it", "Entendido", "Compris", "فهمت", "Entendi", "知道了", "了解", "확인", "Понятно", "Verstanden", "Capito"],
  'break_title': ["You've been playing a while. Take a break?", "Llevas un buen rato, ¿un descanso?", "Ça fait un moment… une pause ?", "تلعب منذ فترة، ما رأيك باستراحة؟", "Já faz um tempo, que tal uma pausa?", "玩了好一会儿了，休息一下？", "だいぶ遊んだね。ひと休みする？", "꽤 오래 했어요. 잠깐 쉴까요?", "Ты играешь уже долго. Передохнёшь?", "Du spielst schon eine Weile. Pause?", "Giochi da un po', fai una pausa?"],
  'break_body': [
    "Stretch, drink some water and come back whenever you like. Your progress is saved.",
    "Estira, toma agua y vuelve cuando quieras. Tu progreso está guardado.",
    "Étire-toi, bois de l'eau et reviens quand tu veux. Ta progression est sauvegardée.",
    "تمدّد واشرب الماء وعُد متى شئت. تقدّمك محفوظ.",
    "Alongue-se, beba água e volte quando quiser. Seu progresso está salvo.",
    "伸个懒腰、喝点水，随时回来。进度已保存。",
    "ストレッチして水を飲んで、いつでも戻ってきてね。進行状況は保存済みです。",
    "스트레칭하고 물 마시고 언제든 돌아오세요. 진행 상황은 저장되었어요.",
    "Потянись, выпей воды и возвращайся, когда захочешь. Прогресс сохранён.",
    "Streck dich, trink Wasser und komm wieder, wann du willst. Dein Fortschritt ist gespeichert.",
    "Sgranchisciti, bevi un po' d'acqua e torna quando vuoi. I progressi sono salvati.",
  ],

  // ---------------- Tienda ----------------
  'shop_title': ["SHOP", "TIENDA", "BOUTIQUE", "المتجر", "LOJA", "商店", "ショップ", "상점", "МАГАЗИН", "SHOP", "NEGOZIO"],
  'in_use': ["IN USE", "EN USO", "UTILISÉ", "مستخدم", "EM USO", "使用中", "使用中", "사용 중", "ВЫБРАНО", "AKTIV", "IN USO"],
  'use': ["Use", "Usar", "Utiliser", "استخدم", "Usar", "使用", "使う", "사용", "Выбрать", "Benutzen", "Usa"],
  'streak7': ["7-day streak", "Racha de 7 días", "Série de 7 jours", "سلسلة 7 أيام", "Sequência de 7 dias", "连签 7 天", "7日連続", "7일 연속", "Серия 7 дней", "7-Tage-Serie", "Serie di 7 giorni"],
  'cat_dot': ["Dot", "Punto", "Point", "النقطة", "Ponto", "光点", "ドット", "점", "Точка", "Punkt", "Punto"],
  'cat_trail': ["Trail", "Estela", "Traînée", "الأثر", "Rastro", "拖尾", "軌跡", "궤적", "След", "Spur", "Scia"],
  'cat_theme': ["Background", "Fondo", "Fond", "الخلفية", "Fundo", "背景", "背景", "배경", "Фон", "Hintergrund", "Sfondo"],
  'cat_sound': ["Sound", "Sonido", "Son", "الصوت", "Som", "音效", "サウンド", "사운드", "Звук", "Sound", "Suono"],
  'skin_dot_pink': ["Pink", "Rosa", "Rose", "وردي", "Rosa", "粉色", "ピンク", "핑크", "Розовый", "Pink", "Rosa"],
  'skin_dot_lime': ["Lime green", "Verde lima", "Vert citron", "أخضر ليموني", "Verde-limão", "青柠绿", "ライムグリーン", "라임 그린", "Лаймовый", "Limettengrün", "Verde lime"],
  'skin_dot_violet': ["Violet", "Violeta", "Violet", "بنفسجي", "Violeta", "紫罗兰", "バイオレット", "바이올렛", "Фиолетовый", "Violett", "Viola"],
  'skin_dot_gold': ["Gold", "Oro", "Or", "ذهبي", "Ouro", "金色", "ゴールド", "골드", "Золото", "Gold", "Oro"],
  'skin_dot_rainbow': ["Rainbow", "Arcoíris", "Arc-en-ciel", "قوس قزح", "Arco-íris", "彩虹", "レインボー", "무지개", "Радуга", "Regenbogen", "Arcobaleno"],
  'skin_dot_aurora': ["Aurora (7-day streak)", "Aurora (racha 7 días)", "Aurore (série 7 jours)", "أورورا (سلسلة 7 أيام)", "Aurora (sequência 7 dias)", "极光（连签 7 天）", "オーロラ（7日連続）", "오로라 (7일 연속)", "Аврора (серия 7 дней)", "Aurora (7-Tage-Serie)", "Aurora (serie 7 giorni)"],
  'skin_trail_classic': ["Classic", "Clásica", "Classique", "كلاسيكي", "Clássico", "经典", "クラシック", "클래식", "Классика", "Klassisch", "Classica"],
  'skin_trail_sparks': ["Sparks", "Chispas", "Étincelles", "شرارات", "Faíscas", "火花", "スパーク", "불꽃 튀김", "Искры", "Funken", "Scintille"],
  'skin_trail_fire': ["Fire", "Fuego", "Feu", "نار", "Fogo", "火焰", "ファイア", "불꽃", "Огонь", "Feuer", "Fuoco"],
  'skin_trail_comet': ["Comet", "Cometa", "Comète", "مذنّب", "Cometa", "彗星", "コメット", "혜성", "Комета", "Komet", "Cometa"],
  'skin_theme_neon': ["Neon", "Neón", "Néon", "نيون", "Neon", "霓虹", "ネオン", "네온", "Неон", "Neon", "Neon"],
  'skin_theme_ocean': ["Ocean", "Océano", "Océan", "محيط", "Oceano", "海洋", "オーシャン", "바다", "Океан", "Ozean", "Oceano"],
  'skin_theme_sunset': ["Sunset", "Atardecer", "Coucher de soleil", "غروب", "Pôr do sol", "日落", "サンセット", "노을", "Закат", "Sonnenuntergang", "Tramonto"],
  'skin_theme_galaxy': ["Galaxy", "Galaxia", "Galaxie", "مجرة", "Galáxia", "银河", "ギャラクシー", "은하", "Галактика", "Galaxie", "Galassia"],
  'skin_sound_synth': ["Synth", "Sintetizador", "Synthé", "سينث", "Sintetizador", "合成器", "シンセ", "신스", "Синтезатор", "Synth", "Sintetizzatore"],
  'skin_sound_piano': ["Piano", "Piano", "Piano", "بيانو", "Piano", "钢琴", "ピアノ", "피아노", "Пианино", "Klavier", "Pianoforte"],
  'skin_sound_marimba': ["Marimba", "Marimba", "Marimba", "ماريمبا", "Marimba", "马林巴", "マリンバ", "마림바", "Маримба", "Marimba", "Marimba"],
  'skin_sound_8bit': ["8-bit", "8-bit", "8-bit", "8-بت", "8-bit", "8 位", "8ビット", "8비트", "8-бит", "8-Bit", "8-bit"],

  // ---------------- En el juego ----------------
  'fx_gold': ["GOLD! +3", "¡DORADO! +3", "OR ! +3", "ذهبي! +3", "DOURADO! +3", "金色！+3", "ゴールド！+3", "골드! +3", "ЗОЛОТО! +3", "GOLD! +3", "ORO! +3"],
  'fx_perfect': ["PERFECT!", "¡PERFECTO!", "PARFAIT !", "ممتاز!", "PERFEITO!", "完美！", "パーフェクト！", "퍼펙트!", "ИДЕАЛЬНО!", "PERFEKT!", "PERFETTO!"],
  'fx_fever': ["FEVER! COINS x2", "¡FIEBRE! MONEDAS x2", "FIÈVRE ! PIÈCES x2", "حُمّى! العملات x2", "FEBRE! MOEDAS x2", "狂热！金币 x2", "フィーバー！コイン x2", "피버! 코인 x2", "ЛИХОРАДКА! МОНЕТЫ x2", "FIEBER! MÜNZEN x2", "FEBBRE! MONETE x2"],
  'fx_combo': ["COMBO x{n}", "COMBO x{n}", "COMBO x{n}", "كومبو x{n}", "COMBO x{n}", "连击 x{n}", "コンボ x{n}", "콤보 x{n}", "КОМБО x{n}", "COMBO x{n}", "COMBO x{n}"],
  'fx_badge': ["BADGE {n}! +{n}", "¡INSIGNIA {n}! +{n}", "BADGE {n} ! +{n}", "شارة {n}! +{n}", "INSÍGNIA {n}! +{n}", "徽章 {n}！+{n}", "バッジ {n}！+{n}", "배지 {n}! +{n}", "ЗНАЧОК {n}! +{n}", "ABZEICHEN {n}! +{n}", "MEDAGLIA {n}! +{n}"],
  'streak_hud': ["streak {n}", "racha {n}", "série {n}", "سلسلة {n}", "sequência {n}", "连击 {n}", "連続 {n}", "연속 {n}", "серия {n}", "Serie {n}", "serie {n}"],
  'share_record': ["New PULSO record: {n} points! 🔥", "¡Nuevo récord en PULSO: {n} puntos! 🔥", "Nouveau record sur PULSO : {n} points ! 🔥", "رقم قياسي جديد في PULSO: {n} نقطة! 🔥", "Novo recorde no PULSO: {n} pontos! 🔥", "PULSO 新纪录：{n} 分！🔥", "PULSOで新記録：{n}ポイント！🔥", "PULSO 신기록: {n}점! 🔥", "Новый рекорд в PULSO: {n} очков! 🔥", "Neuer PULSO-Rekord: {n} Punkte! 🔥", "Nuovo record su PULSO: {n} punti! 🔥"],
  'share_almost': ["So close! I got {n} in PULSO and missed by a hair 😤", "¡Casi! Hice {n} en PULSO y me faltó un pelo 😤", "Presque ! J'ai fait {n} sur PULSO, à un cheveu 😤", "اقتربت! سجلت {n} في PULSO وفاتني بفارق شعرة 😤", "Quase! Fiz {n} no PULSO e faltou um fio 😤", "差一点！我在 PULSO 得了 {n} 分 😤", "惜しい！PULSOで{n}ポイント、あと少しだった 😤", "아깝다! PULSO에서 {n}점, 아슬아슬했어 😤", "Почти! Набрал {n} в PULSO, не хватило чуть-чуть 😤", "Fast! {n} Punkte in PULSO, knapp daneben 😤", "Quasi! Ho fatto {n} su PULSO, per un pelo 😤"],
  'share_normal': ["I scored {n} points in PULSO ⚡", "Hice {n} puntos en PULSO ⚡", "J'ai fait {n} points sur PULSO ⚡", "سجلت {n} نقطة في PULSO ⚡", "Fiz {n} pontos no PULSO ⚡", "我在 PULSO 得了 {n} 分 ⚡", "PULSOで{n}ポイント獲得 ⚡", "PULSO에서 {n}점 달성 ⚡", "Я набрал {n} очков в PULSO ⚡", "Ich habe {n} Punkte in PULSO ⚡", "Ho fatto {n} punti su PULSO ⚡"],
  'share_tail': ["One tap, zero mercy. Can you beat me? 👀", "Un solo toque, cero piedad. ¿Me superas? 👀", "Un seul toucher, zéro pitié. Tu me bats ? 👀", "لمسة واحدة، بلا رحمة. هل تتفوق عليّ؟ 👀", "Um toque, zero piedade. Consegue me superar? 👀", "一次点击，毫不留情。你能超过我吗？👀", "ワンタップ、容赦なし。私に勝てる？👀", "탭 한 번, 자비 없음. 날 이길 수 있어? 👀", "Одно касание, ноль пощады. Побьёшь меня? 👀", "Ein Tipp, null Gnade. Schlägst du mich? 👀", "Un tocco, zero pietà. Riesci a battermi? 👀"],
  'share_stats': ["Level {l} · Best {b}", "Nivel {l} · Récord {b}", "Niveau {l} · Record {b}", "المستوى {l} · الأفضل {b}", "Nível {l} · Recorde {b}", "等级 {l} · 最高分 {b}", "レベル {l} · ベスト {b}", "레벨 {l} · 최고 {b}", "Уровень {l} · Рекорд {b}", "Level {l} · Rekord {b}", "Livello {l} · Record {b}"],

  // ---------------- Niveles y mundos ----------------
  'world_1': ["Neon", "Neón", "Néon", "نيون", "Neon", "霓虹", "ネオン", "네온", "Неон", "Neon", "Neon"],
  'world_2': ["Ocean", "Océano", "Océan", "المحيط", "Oceano", "海洋", "オーシャン", "바다", "Океан", "Ozean", "Oceano"],
  'world_3': ["Jungle", "Selva", "Jungle", "الغابة", "Selva", "丛林", "ジャングル", "정글", "Джунгли", "Dschungel", "Giungla"],
  'world_4': ["Sunset", "Atardecer", "Crépuscule", "الغروب", "Pôr do sol", "日落", "サンセット", "노을", "Закат", "Abendrot", "Tramonto"],
  'world_5': ["Volcano", "Volcán", "Volcan", "البركان", "Vulcão", "火山", "火山", "화산", "Вулкан", "Vulkan", "Vulcano"],
  'world_6': ["Ice", "Hielo", "Glace", "الجليد", "Gelo", "冰原", "アイス", "얼음", "Лёд", "Eis", "Ghiaccio"],
  'world_7': ["Galaxy", "Galaxia", "Galaxie", "المجرة", "Galáxia", "银河", "ギャラクシー", "은하", "Галактика", "Galaxie", "Galassia"],
  'world_8': ["Aurora", "Aurora", "Aurore", "الشفق", "Aurora", "极光", "オーロラ", "오로라", "Сияние", "Polarlicht", "Aurora"],
  'world_9': ["Gold", "Dorado", "Doré", "الذهبي", "Dourado", "黄金", "ゴールド", "황금", "Золото", "Gold", "Dorato"],
  'world_10': ["Legend", "Leyenda", "Légende", "الأسطورة", "Lenda", "传奇", "レジェンド", "전설", "Легенда", "Legende", "Leggenda"],
  'level_world': ["LEVEL {n} · {w}", "NIVEL {n} · {w}", "NIVEAU {n} · {w}", "المستوى {n} · {w}", "NÍVEL {n} · {w}", "等级 {n} · {w}", "レベル {n} · {w}", "레벨 {n} · {w}", "УРОВЕНЬ {n} · {w}", "LEVEL {n} · {w}", "LIVELLO {n} · {w}"],
  'max_level': ["MAX LEVEL", "NIVEL MÁX", "NIVEAU MAX", "أقصى مستوى", "NÍVEL MÁX", "满级", "最大レベル", "최고 레벨", "МАКС. УРОВЕНЬ", "MAX-LEVEL", "LIVELLO MAX"],
  'new_world': ["NEW WORLD!", "¡NUEVO MUNDO!", "NOUVEAU MONDE !", "عالم جديد!", "NOVO MUNDO!", "新世界！", "新しいワールド！", "새로운 월드!", "НОВЫЙ МИР!", "NEUE WELT!", "NUOVO MONDO!"],
  'level_up_title': ["LEVEL UP!", "¡SUBISTE DE NIVEL!", "NIVEAU SUPÉRIEUR !", "مستوى جديد!", "SUBIU DE NÍVEL!", "升级了！", "レベルアップ！", "레벨 업!", "НОВЫЙ УРОВЕНЬ!", "LEVEL UP!", "SALITO DI LIVELLO!"],
  'world_progress': ["World {n} · {w} · {s}/10", "Mundo {n} · {w} · {s}/10", "Monde {n} · {w} · {s}/10", "العالم {n} · {w} · {s}/10", "Mundo {n} · {w} · {s}/10", "世界 {n} · {w} · {s}/10", "ワールド {n} · {w} · {s}/10", "월드 {n} · {w} · {s}/10", "Мир {n} · {w} · {s}/10", "Welt {n} · {w} · {s}/10", "Mondo {n} · {w} · {s}/10"],
  'new_ring': ["New ring unlocked!", "¡Aro nuevo desbloqueado!", "Nouvel anneau débloqué !", "حلقة جديدة مفتوحة!", "Novo anel desbloqueado!", "解锁新光环！", "新しいリングを解放！", "새 링 잠금 해제!", "Новое кольцо открыто!", "Neuer Ring freigeschaltet!", "Nuovo anello sbloccato!"],
  'awesome': ["AWESOME!", "¡GENIAL!", "GÉNIAL !", "رائع!", "INCRÍVEL!", "太棒了！", "やったね！", "최고!", "КРУТО!", "KLASSE!", "FANTASTICO!"],

  // ---------------- Misiones ----------------
  'm_perfects': ["Get {n} PERFECTS in one game", "Consigue {n} PERFECTOS en una partida", "Fais {n} PARFAITS en une partie", "احصل على {n} ممتاز في جولة واحدة", "Consiga {n} PERFEITOS em uma partida", "单局获得 {n} 次完美", "1ゲームでパーフェクト{n}回", "한 판에 퍼펙트 {n}번", "Сделай {n} ИДЕАЛЬНО за игру", "Schaffe {n} PERFEKT in einem Spiel", "Fai {n} PERFETTO in una partita"],
  'm_score': ["Reach {n} points", "Llega a {n} puntos", "Atteins {n} points", "اوصل إلى {n} نقطة", "Chegue a {n} pontos", "达到 {n} 分", "{n}ポイントに到達", "{n}점 달성", "Набери {n} очков", "Erreiche {n} Punkte", "Arriva a {n} punti"],
  'm_golds': ["Catch {n} gold zones", "Atrapa {n} zonas doradas", "Attrape {n} zones dorées", "التقط {n} منطقة ذهبية", "Pegue {n} zonas douradas", "抓住 {n} 个金色区域", "ゴールドゾーンを{n}回キャッチ", "골드 구역 {n}개 잡기", "Поймай {n} золотые зоны", "Triff {n} Goldzonen", "Prendi {n} zone d'oro"],
  'm_combo': ["Make a combo of {n}", "Haz un combo de {n}", "Fais un combo de {n}", "حقق كومبو {n}", "Faça um combo de {n}", "达成 {n} 连击", "{n}コンボを達成", "{n} 콤보 달성", "Сделай комбо {n}", "Schaffe eine {n}er-Combo", "Fai una combo da {n}"],
};

/// Para las pruebas: comprueba que cada clave tenga los 11 idiomas.
Iterable<String> get missingTranslations =>
    _t.entries.where((e) => e.value.length != L.codes.length).map((e) => e.key);
