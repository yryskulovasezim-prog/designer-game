(function () {
  window.DreamSpace = window.DreamSpace || {};

  const STYLES = [
    'Japandi', 'Сканди', 'Бохо', 'Минимализм',
    'Лофт', 'Коттеджкор', 'Классика', 'Модерн'
  ];

  const COLOR_LABELS = {
    cream: 'Кремовый',
    warm_wood: 'Светлое дерево',
    dark_wood: 'Тёмное дерево',
    sage: 'Шалфейный',
    peach: 'Персиковый',
    pink: 'Пыльная роза',
    yellow: 'Горчичный / жёлтый',
    charcoal: 'Графитовый',
    terracotta: 'Терракотовый',
    blue: 'Пыльно-голубой'
  };

  const CATEGORIES = [
    { id: 'finishes', label: 'Стены и пол', icon: '🎨' },
    { id: 'seating', label: 'Диваны и кресла', icon: '🛋️' },
    { id: 'beds', label: 'Кровати', icon: '🛏️' },
    { id: 'tables', label: 'Столы и стулья', icon: '🪑' },
    { id: 'storage', label: 'Шкафы и полки', icon: '🗄️' },
    { id: 'kitchen_bath', label: 'Кухня и ванная', icon: '🛁' },
    { id: 'lighting', label: 'Освещение', icon: '💡' },
    { id: 'textile', label: 'Ковры и шторы', icon: '🧶' },
    { id: 'decor', label: 'Растения и декор', icon: '🌿' }
  ];

  const WALL_FINISHES = [
    {
      id: 'wall_cream_silk', name: 'Краска «Тёплый крем»', category: 'finishes', subType: 'wall',
      layer: 'wall_finish', price: 2400, tier: 'budget', style: 'Сканди', colorFamily: 'cream',
      colorHex: '#F7EFE2', accentHex: '#E9DCC8', material: 'матовая краска', quality: 3, unlockLevel: 1,
      pattern: 'solid', desc: 'Универсальный мягкий кремовый тон, зрительно расширяет комнату.'
    },
    {
      id: 'wall_sage_matte', name: 'Штукатурка «Шалфейный сад»', category: 'finishes', subType: 'wall',
      layer: 'wall_finish', price: 4200, tier: 'mid', style: 'Japandi', colorFamily: 'sage',
      colorHex: '#C7D6C2', accentHex: '#A3B99D', material: 'минеральная штукатурка', quality: 4, unlockLevel: 1,
      pattern: 'plaster', desc: 'Успокаивающий природный оттенок зелёного чая с бархатной фактурой.'
    },
    {
      id: 'wall_peach_blush', name: 'Краска «Персиковый рассвет»', category: 'finishes', subType: 'wall',
      layer: 'wall_finish', price: 3200, tier: 'budget', style: 'Бохо', colorFamily: 'peach',
      colorHex: '#F4D5C6', accentHex: '#E5B49D', material: 'матовая краска', quality: 3, unlockLevel: 1,
      pattern: 'solid', desc: 'Наполняет северные комнаты мягким солнечным теплом.'
    },
    {
      id: 'wall_dusty_rose', name: 'Краска «Пыльная роза»', category: 'finishes', subType: 'wall',
      layer: 'wall_finish', price: 4600, tier: 'mid', style: 'Классика', colorFamily: 'pink',
      colorHex: '#E8CACD', accentHex: '#CF9EA4', material: 'шёлк-мат', quality: 4, unlockLevel: 1,
      pattern: 'solid', desc: 'Деликатный пудровый тон для спален, будуаров и романтичных гостиных.'
    },
    {
      id: 'wall_scandi_white', name: 'Краска «Сканди молоко»', category: 'finishes', subType: 'wall',
      layer: 'wall_finish', price: 2200, tier: 'budget', style: 'Минимализм', colorFamily: 'cream',
      colorHex: '#FAF7F1', accentHex: '#EAE3D6', material: 'акриловая краска', quality: 3, unlockLevel: 1,
      pattern: 'solid', desc: 'Чистый светлый фон для акцентов из дерева и живых растений.'
    },
    {
      id: 'wall_cottage_floral', name: 'Обои «Луговые травы»', category: 'finishes', subType: 'wall',
      layer: 'wall_finish', price: 5800, tier: 'mid', style: 'Коттеджкор', colorFamily: 'sage',
      colorHex: '#EFE9D8', accentHex: '#92AD89', material: 'бумажные обои', quality: 4, unlockLevel: 1,
      pattern: 'floral', desc: 'Нежный ботанический рисунок в духе загородного домика.'
    },
    {
      id: 'wall_wabi_clay', name: 'Глина «Ваби-саби охра»', category: 'finishes', subType: 'wall',
      layer: 'wall_finish', price: 7900, tier: 'premium', style: 'Japandi', colorFamily: 'terracotta',
      colorHex: '#E2C3AA', accentHex: '#C59A7B', material: 'глиняная штукатурка', quality: 5, unlockLevel: 2,
      pattern: 'plaster', desc: 'Тактильная фактура ручного нанесения с тёплым песочным оттенком.'
    },
    {
      id: 'wall_wood_slats', name: 'Деревянные рейки «Тёплый дуб»', category: 'finishes', subType: 'wall',
      layer: 'wall_finish', price: 9600, tier: 'premium', style: 'Модерн', colorFamily: 'warm_wood',
      colorHex: '#DFC5A7', accentHex: '#B6895E', material: 'дубовый шпон', quality: 5, unlockLevel: 2,
      pattern: 'slats', desc: 'Акустические вертикальные рейки, придающие комнате глубину и ритм.'
    },
    {
      id: 'wall_loft_brick', name: 'Кирпич «Тёплый лофт»', category: 'finishes', subType: 'wall',
      layer: 'wall_finish', price: 7200, tier: 'mid', style: 'Лофт', colorFamily: 'terracotta',
      colorHex: '#D59B84', accentHex: '#A76A54', material: 'клинкер', quality: 4, unlockLevel: 2,
      pattern: 'brick', desc: 'Состаренная кирпичная кладка с мягким терракотовым подтоном.'
    },
    {
      id: 'wall_classic_molding', name: 'Молдинги «Парижский крем»', category: 'finishes', subType: 'wall',
      layer: 'wall_finish', price: 10500, tier: 'premium', style: 'Классика', colorFamily: 'cream',
      colorHex: '#F3EBDC', accentHex: '#D8C8B0', material: 'гипс и краска', quality: 5, unlockLevel: 3,
      pattern: 'molding', desc: 'Элегантные декоративные рамки на стенах для утончённого интерьера.'
    },
    {
      id: 'wall_mist_blue', name: 'Краска «Утренний туман»', category: 'finishes', subType: 'wall',
      layer: 'wall_finish', price: 3800, tier: 'mid', style: 'Сканди', colorFamily: 'blue',
      colorHex: '#D2E0E5', accentHex: '#9FB9C4', material: 'матовая краска', quality: 4, unlockLevel: 1,
      pattern: 'solid', desc: 'Прохладный, но мягкий серо-голубой оттенок для ванных и кабинетов.'
    },
    {
      id: 'wall_butter_stripe', name: 'Обои «Ванильная полоска»', category: 'finishes', subType: 'wall',
      layer: 'wall_finish', price: 4900, tier: 'mid', style: 'Коттеджкор', colorFamily: 'yellow',
      colorHex: '#F7E7BD', accentHex: '#E1C57B', material: 'флизелин', quality: 4, unlockLevel: 2,
      pattern: 'stripe', desc: 'Тонкая сливочная полоска, визуально приподнимающая потолок.'
    }
  ];

  const FLOOR_FINISHES = [
    {
      id: 'floor_light_oak', name: 'Паркет «Светлый дуб»', category: 'finishes', subType: 'floor',
      layer: 'floor_finish', price: 5400, tier: 'mid', style: 'Сканди', colorFamily: 'warm_wood',
      colorHex: '#DFBE94', accentHex: '#C59E6E', material: 'дуб', quality: 4, unlockLevel: 1,
      pattern: 'planks', desc: 'Тёплая паркетная доска с мягким медовым рисунком.'
    },
    {
      id: 'floor_bleached_pine', name: 'Доска «Белёная сосна»', category: 'finishes', subType: 'floor',
      layer: 'floor_finish', price: 3200, tier: 'budget', style: 'Минимализм', colorFamily: 'cream',
      colorHex: '#EAD8BE', accentHex: '#D4BC9A', material: 'сосна', quality: 3, unlockLevel: 1,
      pattern: 'planks', desc: 'Лёгкий светлый пол, идеальный для небольших пространств.'
    },
    {
      id: 'floor_walnut_herringbone', name: 'Ёлочка «Грецкий орех»', category: 'finishes', subType: 'floor',
      layer: 'floor_finish', price: 11200, tier: 'premium', style: 'Классика', colorFamily: 'dark_wood',
      colorHex: '#A77751', accentHex: '#845937', material: 'массив ореха', quality: 5, unlockLevel: 2,
      pattern: 'herringbone', desc: 'Благородная французская ёлочка из тёмного ореха.'
    },
    {
      id: 'floor_terrazzo', name: 'Плитка «Терраццо крем»', category: 'finishes', subType: 'floor',
      layer: 'floor_finish', price: 6800, tier: 'mid', style: 'Модерн', colorFamily: 'cream',
      colorHex: '#EFE5D6', accentHex: '#C99363', material: 'терраццо', quality: 4, unlockLevel: 1,
      pattern: 'terrazzo', desc: 'Игривая каменная крошка в пастельных тонах для кухонь, кафе и ванных.'
    },
    {
      id: 'floor_sage_tile', name: 'Плитка «Шалфей и глина»', category: 'finishes', subType: 'floor',
      layer: 'floor_finish', price: 5900, tier: 'mid', style: 'Коттеджкор', colorFamily: 'sage',
      colorHex: '#CBD6C4', accentHex: '#9EB096', material: 'керамика', quality: 4, unlockLevel: 1,
      pattern: 'tile', desc: 'Матовая квадратная плитка ручной работы с мягкими швами.'
    },
    {
      id: 'floor_marble', name: 'Мрамор «Тёплый калакатта»', category: 'finishes', subType: 'floor',
      layer: 'floor_finish', price: 12500, tier: 'premium', style: 'Классика', colorFamily: 'cream',
      colorHex: '#F3EEE6', accentHex: '#CFC4B4', material: 'мрамор', quality: 5, unlockLevel: 3,
      pattern: 'marble', desc: 'Изысканный светлый мрамор с мягкими золотистыми прожилками.'
    },
    {
      id: 'floor_concrete', name: 'Наливной пол «Тёплый бетон»', category: 'finishes', subType: 'floor',
      layer: 'floor_finish', price: 4800, tier: 'budget', style: 'Лофт', colorFamily: 'charcoal',
      colorHex: '#BFB7AC', accentHex: '#9C9488', material: 'микроцемент', quality: 3, unlockLevel: 1,
      pattern: 'plaster', desc: 'Гладкий индустриальный пол без швов.'
    },
    {
      id: 'floor_cork', name: 'Пробковый пол «Карамель»', category: 'finishes', subType: 'floor',
      layer: 'floor_finish', price: 5100, tier: 'mid', style: 'Japandi', colorFamily: 'warm_wood',
      colorHex: '#CE9F72', accentHex: '#AE7F52', material: 'пробка', quality: 4, unlockLevel: 1,
      pattern: 'cork', desc: 'Тёплый, бесшумный и мягкий для ног — находка для детских и спален.'
    },
    {
      id: 'floor_patchwork', name: 'Плитка «Винтажный пэчворк»', category: 'finishes', subType: 'floor',
      layer: 'floor_finish', price: 6400, tier: 'mid', style: 'Бохо', colorFamily: 'peach',
      colorHex: '#EAD4C3', accentHex: '#C5838B', material: 'керамогранит', quality: 4, unlockLevel: 2,
      pattern: 'patchwork', desc: 'Уютный геометрический узор в приглушённых пряных тонах.'
    }
  ];

  // Helper to construct furniture items cleanly
  function f(obj) {
    return Object.assign({
      layer: 'floor',
      canHoldSurface: false,
      unlockLevel: 1,
      quality: 3,
      w: 2,
      d: 2
    }, obj);
  }

  const FURNITURE_ITEMS = [
    // ================= SEATING (Диваны и кресла) =================
    f({
      id: 'sofa_scandi_cream', name: 'Диван «Облако» букле', category: 'seating', subType: 'sofa',
      price: 22000, tier: 'mid', w: 4, d: 2, style: 'Сканди', colorFamily: 'cream',
      colorHex: '#F4EDE1', accentHex: '#D8B998', material: 'букле', quality: 4, sprite: 'sofa_boucle',
      desc: 'Мягкий трёхместный диван с округлыми подлокотниками и ножками из бука.'
    }),
    f({
      id: 'sofa_sage_velvet', name: 'Диван «Мята и латунь»', category: 'seating', subType: 'sofa',
      price: 29500, tier: 'premium', w: 4, d: 2, style: 'Модерн', colorFamily: 'sage',
      colorHex: '#9CB697', accentHex: '#D7B365', material: 'бархат', quality: 5, unlockLevel: 2, sprite: 'sofa_velvet',
      desc: 'Элегантный бархатный диван глубокого шалфейного тона с подушками.'
    }),
    f({
      id: 'sofa_japandi_low', name: 'Низкий диван «Киото»', category: 'seating', subType: 'sofa',
      price: 26000, tier: 'premium', w: 4, d: 2, style: 'Japandi', colorFamily: 'warm_wood',
      colorHex: '#E7DAC7', accentHex: '#9E734B', material: 'лён и ясень', quality: 5, unlockLevel: 2, sprite: 'sofa_japandi',
      desc: 'Лаконичная деревянная платформа и плотные льняные подушки.'
    }),
    f({
      id: 'sofa_compact_peach', name: 'Диванчик «Персик» 2-местный', category: 'seating', subType: 'sofa',
      price: 13500, tier: 'budget', w: 3, d: 2, style: 'Бохо', colorFamily: 'peach',
      colorHex: '#EDBAA4', accentHex: '#B68158', material: 'рогожка', quality: 3, sprite: 'sofa_compact',
      desc: 'Компактный уютный диван для небольших гостиных, студий и балконов.'
    }),
    f({
      id: 'sofa_loft_leather', name: 'Диван «Карамель» кожаный', category: 'seating', subType: 'sofa',
      price: 32000, tier: 'premium', w: 4, d: 2, style: 'Лофт', colorFamily: 'terracotta',
      colorHex: '#B9764E', accentHex: '#5A4134', material: 'экокожа', quality: 5, unlockLevel: 3, sprite: 'sofa_leather',
      desc: 'Тёплый коньячный оттенок кожи с прострочкой и стальным каркасом.'
    }),
    f({
      id: 'sofa_cottage_floral', name: 'Диван «Прованс» с оборкой', category: 'seating', subType: 'sofa',
      price: 19500, tier: 'mid', w: 4, d: 2, style: 'Коттеджкор', colorFamily: 'pink',
      colorHex: '#E9C6C9', accentHex: '#F6EFE4', material: 'хлопок', quality: 4, sprite: 'sofa_cottage',
      desc: 'Уютный диван с мягкой юбкой и вышитыми подушками.'
    }),
    f({
      id: 'chair_rattan_peacock', name: 'Плетёное кресло «Лагуна»', category: 'seating', subType: 'armchair',
      price: 8900, tier: 'mid', w: 2, d: 2, style: 'Бохо', colorFamily: 'warm_wood',
      colorHex: '#D8A66E', accentHex: '#FAF0E1', material: 'ротанг', quality: 4, sprite: 'chair_rattan',
      desc: 'Воздушное кресло из натурального ротанга с мягкой кремовой подушкой.'
    }),
    f({
      id: 'chair_boucle_egg', name: 'Кресло-кокон «Зефир»', category: 'seating', subType: 'armchair',
      price: 12400, tier: 'mid', w: 2, d: 2, style: 'Модерн', colorFamily: 'cream',
      colorHex: '#F7F1E7', accentHex: '#8E6A4E', material: 'букле', quality: 4, sprite: 'chair_boucle',
      desc: 'Округлые формы, в которых хочется свернуться с книгой и чаем.'
    }),
    f({
      id: 'chair_classic_rose', name: 'Кресло с ушками «Марсель»', category: 'seating', subType: 'armchair',
      price: 15800, tier: 'premium', w: 2, d: 2, style: 'Классика', colorFamily: 'pink',
      colorHex: '#DDA5AC', accentHex: '#8A5F42', material: 'велюр', quality: 5, unlockLevel: 2, sprite: 'chair_wing',
      desc: 'Классический силуэт с каретной стяжкой в оттенке пыльной розы.'
    }),
    f({
      id: 'chair_yellow_accent', name: 'Кресло «Солнечный мёд»', category: 'seating', subType: 'armchair',
      price: 7400, tier: 'budget', w: 2, d: 2, style: 'Сканди', colorFamily: 'yellow',
      colorHex: '#EAC56A', accentHex: '#B68A5C', material: 'вельвет', quality: 3, sprite: 'chair_accent',
      desc: 'Яркий, но мягкий акцент для чтения у окна.'
    }),
    f({
      id: 'pouf_knitted', name: 'Вязаный пуф «Косичка»', category: 'seating', subType: 'pouf',
      price: 3200, tier: 'budget', w: 1, d: 1, style: 'Бохо', colorFamily: 'cream',
      colorHex: '#F2E7D5', accentHex: '#D5BFA0', material: 'хлопковый шнур', quality: 3, sprite: 'pouf_knit',
      desc: 'Занимает минимум места, служит подставкой для ног или доп. сиденьем.'
    }),
    f({
      id: 'bench_hallway', name: 'Банкетка «Уют» с подушкой', category: 'seating', subType: 'bench',
      price: 6200, tier: 'budget', w: 2, d: 1, style: 'Сканди', colorFamily: 'sage',
      colorHex: '#B7CBB2', accentHex: '#C8986B', material: 'бук и лён', quality: 3, sprite: 'bench_wood',
      desc: 'Скамья с мягким сиденьем — идеально в прихожую, спальню или к окну.'
    }),

    // ================= BEDS (Кровати) =================
    f({
      id: 'bed_scandi_double', name: 'Кровать «Осло» двуспальная', category: 'beds', subType: 'bed',
      price: 24000, tier: 'mid', w: 3, d: 4, style: 'Сканди', colorFamily: 'cream',
      colorHex: '#F4ECE0', accentHex: '#CCA072', material: 'дуб и хлопок', quality: 4, sprite: 'bed_scandi',
      desc: 'Светлый деревянный каркас и мягкое изголовье со стеганым одеялом.'
    }),
    f({
      id: 'bed_japandi_platform', name: 'Кровать-подиум «Дзен»', category: 'beds', subType: 'bed',
      price: 28500, tier: 'premium', w: 3, d: 4, style: 'Japandi', colorFamily: 'warm_wood',
      colorHex: '#BA8B5E', accentHex: '#EDE4D5', material: 'ясень и лён', quality: 5, unlockLevel: 2, sprite: 'bed_japandi',
      desc: 'Низкая широкая кровать с реечным изголовьем и льняным бельём.'
    }),
    f({
      id: 'bed_cottage_sage', name: 'Кованая кровать «Шалфей»', category: 'beds', subType: 'bed',
      price: 18500, tier: 'mid', w: 3, d: 4, style: 'Коттеджкор', colorFamily: 'sage',
      colorHex: '#B5C8B0', accentHex: '#F6EEDF', material: 'металл и ситец', quality: 4, sprite: 'bed_cottage',
      desc: 'Ажурная спинка и стёганое лоскутное покрывало.'
    }),
    f({
      id: 'bed_single_peach', name: 'Кровать односпальная «Утро»', category: 'beds', subType: 'bed_single',
      price: 11800, tier: 'budget', w: 2, d: 4, style: 'Минимализм', colorFamily: 'peach',
      colorHex: '#F1C7B4', accentHex: '#D8B18B', material: 'берёза', quality: 3, sprite: 'bed_single',
      desc: 'Лёгкая кровать для студии, гостевой комнаты или подростка.'
    }),
    f({
      id: 'bed_nursery_crib', name: 'Детская кроватка «Облачко»', category: 'beds', subType: 'crib',
      price: 13400, tier: 'mid', w: 2, d: 3, style: 'Сканди', colorFamily: 'yellow',
      colorHex: '#F7E3AC', accentHex: '#D7AE7F', material: 'массив бука', quality: 4, sprite: 'bed_crib',
      desc: 'Безопасная кроватка с закруглёнными бортиками и мягким балдахином.'
    }),
    f({
      id: 'bed_classic_velvet', name: 'Кровать «Амелия» велюр', category: 'beds', subType: 'bed',
      price: 34000, tier: 'premium', w: 3, d: 4, style: 'Классика', colorFamily: 'pink',
      colorHex: '#DFB0B6', accentHex: '#DFB553', material: 'велюр', quality: 5, unlockLevel: 3, sprite: 'bed_classic',
      desc: 'Высокое мягкое изголовье и роскошное покрывало с кистями.'
    }),
    f({
      id: 'bed_loft_metal', name: 'Кровать «Бруклин» металл', category: 'beds', subType: 'bed',
      price: 14800, tier: 'budget', w: 3, d: 4, style: 'Лофт', colorFamily: 'charcoal',
      colorHex: '#6B605A', accentHex: '#D39E72', material: 'сталь и хлопок', quality: 3, sprite: 'bed_loft',
      desc: 'Чёткие тёмные линии в сочетании с тёплым терракотовым пледом.'
    }),

    // ================= TABLES & CHAIRS (Столы и стулья) =================
    f({
      id: 'table_coffee_oak', name: 'Журнальный столик «Капля»', category: 'tables', subType: 'coffee_table',
      price: 5800, tier: 'budget', w: 2, d: 1, canHoldSurface: true, style: 'Сканди', colorFamily: 'warm_wood',
      colorHex: '#D6AA7A', accentHex: '#B68454', material: 'дуб', quality: 3, sprite: 'table_coffee_oval',
      desc: 'Округлый столик без острых углов — удобно ставить чашки и вазы.'
    }),
    f({
      id: 'table_coffee_marble', name: 'Столик «Травертин» круглый', category: 'tables', subType: 'coffee_table',
      price: 11200, tier: 'premium', w: 2, d: 2, canHoldSurface: true, style: 'Модерн', colorFamily: 'cream',
      colorHex: '#EFE6D8', accentHex: '#C79B68', material: 'травертин', quality: 5, unlockLevel: 2, sprite: 'table_round_stone',
      desc: 'Скульптурная опора и натуральный пористый камень.'
    }),
    f({
      id: 'table_coffee_japandi', name: 'Чайный столик «Татами»', category: 'tables', subType: 'coffee_table',
      price: 7600, tier: 'mid', w: 2, d: 2, canHoldSurface: true, style: 'Japandi', colorFamily: 'dark_wood',
      colorHex: '#9F714B', accentHex: '#7A5334', material: 'орех', quality: 4, sprite: 'table_low_japandi',
      desc: 'Низкий прямоугольный столик с аккуратной полкой для книг.'
    }),
    f({
      id: 'desk_scandi_work', name: 'Письменный стол «Студио»', category: 'tables', subType: 'desk',
      price: 11500, tier: 'mid', w: 3, d: 2, canHoldSurface: true, style: 'Сканди', colorFamily: 'warm_wood',
      colorHex: '#DFB788', accentHex: '#F4EDE1', material: 'ясень', quality: 4, sprite: 'desk_scandi',
      desc: 'Удобная столешница 150×80 см с двумя белыми ящиками для мелочей.'
    }),
    f({
      id: 'desk_compact_white', name: 'Стол «Лайт» компактный', category: 'tables', subType: 'desk',
      price: 6900, tier: 'budget', w: 2, d: 1, canHoldSurface: true, style: 'Минимализм', colorFamily: 'cream',
      colorHex: '#F7F1E5', accentHex: '#C79C6D', material: 'ЛДСП и бук', quality: 3, sprite: 'desk_compact',
      desc: 'Поместится даже в маленькую спальню или на утеплённый балкон.'
    }),
    f({
      id: 'desk_loft_steel', name: 'Стол «Индустриал»', category: 'tables', subType: 'desk',
      price: 14200, tier: 'mid', w: 3, d: 2, canHoldSurface: true, style: 'Лофт', colorFamily: 'dark_wood',
      colorHex: '#9C6C49', accentHex: '#564C47', material: 'дуб и металл', quality: 4, sprite: 'desk_loft',
      desc: 'Широкая столешница на чёрных П-образных опорах.'
    }),
    f({
      id: 'dining_table_family', name: 'Обеденный стол «Трапеза»', category: 'tables', subType: 'dining_table',
      price: 17500, tier: 'mid', w: 3, d: 2, canHoldSurface: true, style: 'Коттеджкор', colorFamily: 'warm_wood',
      colorHex: '#CFA070', accentHex: '#F5ECE0', material: 'массив сосны', quality: 4, sprite: 'table_dining',
      desc: 'Просторный стол на 4–6 персон для семейных ужинов.'
    }),
    f({
      id: 'cafe_table_bistro', name: 'Столик бистро «Круассан»', category: 'tables', subType: 'cafe_table',
      price: 6800, tier: 'mid', w: 2, d: 2, canHoldSurface: true, style: 'Классика', colorFamily: 'cream',
      colorHex: '#F4EDE2', accentHex: '#C9985A', material: 'мрамор и латунь', quality: 4, sprite: 'table_bistro',
      desc: 'Круглый кофейный столик на изящной центральной ножке.'
    }),
    f({
      id: 'chair_work_ergo', name: 'Рабочее кресло «Фокус»', category: 'tables', subType: 'office_chair',
      price: 9400, tier: 'mid', w: 1, d: 1, style: 'Модерн', colorFamily: 'sage',
      colorHex: '#9AB396', accentHex: '#6E5A4F', material: 'ткань и металл', quality: 4, sprite: 'chair_ergo',
      desc: 'Поддержка поясницы и мягкое тканевое сиденье в спокойном шалфее.'
    }),
    f({
      id: 'chair_wishbone', name: 'Стул «Вишбоун» плетёный', category: 'tables', subType: 'chair',
      price: 5600, tier: 'mid', w: 1, d: 1, style: 'Japandi', colorFamily: 'warm_wood',
      colorHex: '#D7A878', accentHex: '#EFE2CB', material: 'бук и шнур', quality: 4, sprite: 'chair_wishbone',
      desc: 'Иконический силуэт с Y-образной спинкой и бумажным шнуром.'
    }),
    f({
      id: 'chair_wood_simple', name: 'Стул «Берёзка»', category: 'tables', subType: 'chair',
      price: 2900, tier: 'budget', w: 1, d: 1, style: 'Сканди', colorFamily: 'cream',
      colorHex: '#EDE2D0', accentHex: '#C89E71', material: 'берёза', quality: 3, sprite: 'chair_simple',
      desc: 'Лёгкий и прочный стул на каждый день.'
    }),
    f({
      id: 'stool_bar_caramel', name: 'Барный табурет «Корица»', category: 'tables', subType: 'stool',
      price: 4200, tier: 'budget', w: 1, d: 1, style: 'Лофт', colorFamily: 'terracotta',
      colorHex: '#C2825D', accentHex: '#5A4A42', material: 'кожа и сталь', quality: 3, sprite: 'stool_bar',
      desc: 'Удобен для барной стойки, кухонного острова или кофейни.'
    }),

    // ================= STORAGE (Шкафы, комоды, тумбы, полки) =================
    f({
      id: 'wardrobe_scandi', name: 'Шкаф «Нордик» 2-дверный', category: 'storage', subType: 'wardrobe',
      price: 18900, tier: 'mid', w: 3, d: 1, style: 'Сканди', colorFamily: 'cream',
      colorHex: '#F3ECE0', accentHex: '#C89D70', material: 'МДФ и дуб', quality: 4, sprite: 'wardrobe_cream',
      desc: 'Вместительный платяной шкаф с деревянными ручками.'
    }),
    f({
      id: 'wardrobe_rattan', name: 'Шкаф «Тропик» с ротангом', category: 'storage', subType: 'wardrobe',
      price: 25400, tier: 'premium', w: 3, d: 1, style: 'Бохо', colorFamily: 'warm_wood',
      colorHex: '#D8AB7B', accentHex: '#E9D3B0', material: 'ясень и ротанг', quality: 5, unlockLevel: 2, sprite: 'wardrobe_rattan',
      desc: 'Дверцы с плетёными вставками пропускают воздух и выглядят воздушно.'
    }),
    f({
      id: 'dresser_sage', name: 'Комод «Прованс» шалфейный', category: 'storage', subType: 'dresser',
      price: 12800, tier: 'mid', w: 2, d: 1, canHoldSurface: true, style: 'Коттеджкор', colorFamily: 'sage',
      colorHex: '#AEC3A9', accentHex: '#DFB553', material: 'массив сосны', quality: 4, sprite: 'dresser_sage',
      desc: 'Три глубоких ящика с латунными ручками. Сверху поместится зеркало или ваза.'
    }),
    f({
      id: 'tv_console_japandi', name: 'Тумба «Бамбук» длинная', category: 'storage', subType: 'console',
      price: 13600, tier: 'mid', w: 3, d: 1, canHoldSurface: true, style: 'Japandi', colorFamily: 'warm_wood',
      colorHex: '#C79667', accentHex: '#946B45', material: 'бамбук и дуб', quality: 4, sprite: 'console_wood',
      desc: 'Низкая тумба с раздвижными реечными дверцами.'
    }),
    f({
      id: 'nightstand_cozy', name: 'Прикроватная тумба «Сон»', category: 'storage', subType: 'nightstand',
      price: 4400, tier: 'budget', w: 1, d: 1, canHoldSurface: true, style: 'Сканди', colorFamily: 'cream',
      colorHex: '#F3EAE0', accentHex: '#CA9E70', material: 'берёза', quality: 3, sprite: 'nightstand',
      desc: 'Для будильника, книги и тёплой настольной лампы.'
    }),
    f({
      id: 'bookshelf_arch', name: 'Стеллаж «Арка» открытый', category: 'storage', subType: 'bookshelf',
      price: 11900, tier: 'mid', w: 2, d: 1, style: 'Бохо', colorFamily: 'peach',
      colorHex: '#EFC9B7', accentHex: '#C99363', material: 'ротанг и дерево', quality: 4, sprite: 'shelf_arch',
      desc: 'Арочный силуэт для любимых книг, свечей и кашпо.'
    }),
    f({
      id: 'bookshelf_loft', name: 'Стеллаж «Лофт-сетка»', category: 'storage', subType: 'bookshelf',
      price: 8200, tier: 'budget', w: 2, d: 1, style: 'Лофт', colorFamily: 'charcoal',
      colorHex: '#5C504A', accentHex: '#C59264', material: 'сталь и сосна', quality: 3, sprite: 'shelf_loft',
      desc: 'Прочный открытый стеллаж для книг, коробок и папок.'
    }),
    f({
      id: 'toy_chest_nursery', name: 'Стеллаж для игрушек «Мишка»', category: 'storage', subType: 'toy_storage',
      price: 7400, tier: 'budget', w: 2, d: 1, canHoldSurface: true, style: 'Сканди', colorFamily: 'yellow',
      colorHex: '#F3DC9F', accentHex: '#D5A978', material: 'берёза и текстиль', quality: 4, sprite: 'toy_storage',
      desc: 'Низкие открытые ячейки и корзины на уровне роста ребёнка.'
    }),

    // ================= KITCHEN & BATHROOM (Кухня и ванная) =================
    f({
      id: 'kitchen_unit_sage', name: 'Кухонный модуль «Шалфей»', category: 'kitchen_bath', subType: 'kitchen_unit',
      price: 26500, tier: 'mid', w: 3, d: 1, canHoldSurface: true, style: 'Коттеджкор', colorFamily: 'sage',
      colorHex: '#ACC2A7', accentHex: '#F3ECE0', material: 'МДФ и массив', quality: 4, sprite: 'kitchen_sage',
      desc: 'Тумбы с раковиной и деревянной столешницей в уютном стиле кантри.'
    }),
    f({
      id: 'kitchen_unit_scandi', name: 'Кухонный гарнитур «Молочный»', category: 'kitchen_bath', subType: 'kitchen_unit',
      price: 21000, tier: 'budget', w: 3, d: 1, canHoldSurface: true, style: 'Сканди', colorFamily: 'cream',
      colorHex: '#F7F1E6', accentHex: '#CFA576', material: 'эмаль и дуб', quality: 3, sprite: 'kitchen_cream',
      desc: 'Светлая компактная кухня со встроенной мойкой.'
    }),
    f({
      id: 'kitchen_stove', name: 'Плита с духовкой «Ретро-крем»', category: 'kitchen_bath', subType: 'stove',
      price: 16500, tier: 'mid', w: 2, d: 1, style: 'Коттеджкор', colorFamily: 'cream',
      colorHex: '#F4EBDC', accentHex: '#D6AC5B', material: 'эмаль и латунь', quality: 4, sprite: 'stove_retro',
      desc: 'Уютная плита с окошком духовки и латунными ручками.'
    }),
    f({
      id: 'kitchen_fridge', name: 'Холодильник «Ретро-мята»', category: 'kitchen_bath', subType: 'fridge',
      price: 19800, tier: 'mid', w: 1, d: 1, style: 'Сканди', colorFamily: 'sage',
      colorHex: '#B6D0BF', accentHex: '#DDD5C7', material: 'эмалированная сталь', quality: 4, sprite: 'fridge_retro',
      desc: 'Округлый холодильник нежного мятного цвета — звезда любой кухни.'
    }),
    f({
      id: 'kitchen_island', name: 'Кухонный остров «Пекарня»', category: 'kitchen_bath', subType: 'island',
      price: 22000, tier: 'premium', w: 3, d: 2, canHoldSurface: true, style: 'Модерн', colorFamily: 'warm_wood',
      colorHex: '#E9DFCF', accentHex: '#B88455', material: 'дуб и кварц', quality: 5, unlockLevel: 2, sprite: 'kitchen_island',
      desc: 'Дополнительная рабочая поверхность и место для завтраков.'
    }),
    f({
      id: 'cafe_counter', name: 'Стойка бариста «Эспрессо»', category: 'kitchen_bath', subType: 'cafe_counter',
      price: 27000, tier: 'premium', w: 4, d: 2, canHoldSurface: true, style: 'Лофт', colorFamily: 'dark_wood',
      colorHex: '#8E6242', accentHex: '#E5DAC8', material: 'орех и мрамор', quality: 5, unlockLevel: 2, sprite: 'cafe_counter',
      desc: 'Витрина для выпечки и просторная стойка под кофемашину.'
    }),
    f({
      id: 'bath_clawfoot', name: 'Ванна на львиных лапах', category: 'kitchen_bath', subType: 'bathtub',
      price: 26000, tier: 'premium', w: 3, d: 2, style: 'Классика', colorFamily: 'cream',
      colorHex: '#FAF6EE', accentHex: '#D7B365', material: 'акрил и латунь', quality: 5, sprite: 'bath_clawfoot',
      desc: 'Романтичная отдельно стоящая ванна с латунным смесителем.'
    }),
    f({
      id: 'bath_modern_tub', name: 'Ванна «Дзен-камень»', category: 'kitchen_bath', subType: 'bathtub',
      price: 18500, tier: 'mid', w: 3, d: 2, style: 'Japandi', colorFamily: 'cream',
      colorHex: '#F0EAE0', accentHex: '#B88B5E', material: 'искусственный камень', quality: 4, sprite: 'bath_modern',
      desc: 'Лаконичная матовая чаша с деревянной полкой для свечей.'
    }),
    f({
      id: 'bath_shower', name: 'Душевая кабина «Стекло»', category: 'kitchen_bath', subType: 'shower',
      price: 15200, tier: 'mid', w: 2, d: 2, style: 'Минимализм', colorFamily: 'blue',
      colorHex: '#DCE9ED', accentHex: '#635A54', material: 'закалённое стекло', quality: 4, sprite: 'bath_shower',
      desc: 'Компактная душевая зона с тонким чёрным профилем.'
    }),
    f({
      id: 'bath_vanity', name: 'Тумба с раковиной «Олива»', category: 'kitchen_bath', subType: 'vanity',
      price: 11800, tier: 'mid', w: 2, d: 1, canHoldSurface: true, style: 'Сканди', colorFamily: 'warm_wood',
      colorHex: '#CFA174', accentHex: '#FAF7F1', material: 'тик и керамика', quality: 4, sprite: 'bath_vanity',
      desc: 'Влагостойкая деревянная тумба с накладной керамической чашей.'
    }),
    f({
      id: 'bath_toilet', name: 'Унитаз «Компакт»', category: 'kitchen_bath', subType: 'toilet',
      price: 6800, tier: 'budget', w: 1, d: 1, style: 'Минимализм', colorFamily: 'cream',
      colorHex: '#FAF7F2', accentHex: '#D8CFC2', material: 'фарфор', quality: 3, sprite: 'bath_toilet',
      desc: 'Аккуратный современный сантехнический модуль.'
    }),

    // ================= LIGHTING (Освещение) =================
    f({
      id: 'lamp_floor_arc', name: 'Торшер «Луна» с абажуром', category: 'lighting', subType: 'lamp_floor',
      price: 6200, tier: 'mid', w: 1, d: 1, style: 'Сканди', colorFamily: 'cream',
      colorHex: '#FBF3DF', accentHex: '#D1A068', material: 'лён и дуб', quality: 4, sprite: 'lamp_floor_linen',
      desc: 'Даёт мягкий рассеянный тёплый свет 2700K для зоны отдыха.'
    }),
    f({
      id: 'lamp_floor_brass', name: 'Торшер «Сфера» латунный', category: 'lighting', subType: 'lamp_floor',
      price: 9800, tier: 'premium', w: 1, d: 1, style: 'Модерн', colorFamily: 'yellow',
      colorHex: '#FFF1C7', accentHex: '#C99B47', material: 'латунь и матовое стекло', quality: 5, unlockLevel: 2, sprite: 'lamp_floor_globe',
      desc: 'Изящный шарообразный плафон на тонкой золотистой стойке.'
    }),
    f({
      id: 'lamp_table_mushroom', name: 'Лампа «Грибочек» терракота', category: 'lighting', subType: 'lamp_table',
      layer: 'surface', price: 3600, tier: 'mid', w: 1, d: 1, style: 'Модерн', colorFamily: 'peach',
      colorHex: '#EC9D7E', accentHex: '#F9E8C8', material: 'керамика', quality: 4, sprite: 'lamp_mushroom',
      desc: 'Трендовая настольная лампа для тумбочки, полки или комода.'
    }),
    f({
      id: 'lamp_desk_sage', name: 'Лампа «Архитектор» шалфей', category: 'lighting', subType: 'lamp_desk',
      layer: 'surface', price: 3200, tier: 'budget', w: 1, d: 1, style: 'Сканди', colorFamily: 'sage',
      colorHex: '#9AB595', accentHex: '#F9E7B6', material: 'металл', quality: 4, sprite: 'lamp_desk',
      desc: 'Направленный свет для рабочего стола без бликов на экране.'
    }),
    f({
      id: 'lamp_paper_lantern', name: 'Подвес «Акари» рисовый', category: 'lighting', subType: 'lamp_ceiling',
      layer: 'wall_decor', price: 4500, tier: 'budget', w: 1, d: 1, style: 'Japandi', colorFamily: 'cream',
      colorHex: '#FAF1DD', accentHex: '#C7A97C', material: 'рисовая бумага', quality: 4, sprite: 'lamp_paper',
      desc: 'Воздушный бумажный фонарь с невероятно мягким свечением.'
    }),
    f({
      id: 'lamp_rattan_pendant', name: 'Абажур «Плетёная корзина»', category: 'lighting', subType: 'lamp_ceiling',
      layer: 'wall_decor', price: 5400, tier: 'mid', w: 1, d: 1, style: 'Бохо', colorFamily: 'warm_wood',
      colorHex: '#D8A874', accentHex: '#FCE8B2', material: 'бамбук', quality: 4, sprite: 'lamp_rattan',
      desc: 'Отбрасывает тёплые узорчатые тени вечером.'
    }),
    f({
      id: 'lamp_sconce_brass', name: 'Настенное бра «Свеча»', category: 'lighting', subType: 'sconce',
      layer: 'wall_decor', price: 3900, tier: 'mid', w: 1, d: 1, style: 'Классика', colorFamily: 'yellow',
      colorHex: '#F8DF98', accentHex: '#C99B47', material: 'латунь и ткань', quality: 4, sprite: 'lamp_sconce',
      desc: 'Камерный вечерний свет у кровати, зеркала или дивана.'
    }),
    f({
      id: 'lamp_fairy_lights', name: 'Тёплая гирлянда «Огоньки»', category: 'lighting', subType: 'fairy_lights',
      layer: 'wall_decor', price: 1800, tier: 'budget', w: 2, d: 1, style: 'Коттеджкор', colorFamily: 'yellow',
      colorHex: '#FCE394', accentHex: '#B68A62', material: 'нить и LED', quality: 3, sprite: 'lamp_fairy',
      desc: 'Добавляет волшебства за копейки — идеально для спален, детских и балконов.'
    }),

    // ================= RUGS, CURTAINS & TEXTILES (Ковры, шторы, текстиль) =================
    f({
      id: 'rug_jute_round', name: 'Джутовый ковёр «Солнце»', category: 'textile', subType: 'rug',
      layer: 'rug', price: 4200, tier: 'budget', w: 3, d: 2, style: 'Бохо', colorFamily: 'warm_wood',
      colorHex: '#DFBC8C', accentHex: '#C29A63', material: 'джут', quality: 3, sprite: 'rug_jute',
      desc: 'Натуральное плетение, даёт отличную природную фактуру полу.'
    }),
    f({
      id: 'rug_cream_plush', name: 'Ковёр «Зефирный ворс»', category: 'textile', subType: 'rug',
      layer: 'rug', price: 6900, tier: 'mid', w: 4, d: 3, style: 'Сканди', colorFamily: 'cream',
      colorHex: '#F6EFE3', accentHex: '#DDD0BD', material: 'шерсть', quality: 4, sprite: 'rug_plush',
      desc: 'Мягкий объёмный ковёр, объединяющий диванную группу.'
    }),
    f({
      id: 'rug_persian_peach', name: 'Ковёр «Винтаж Терракота»', category: 'textile', subType: 'rug',
      layer: 'rug', price: 10400, tier: 'premium', w: 4, d: 3, style: 'Бохо', colorFamily: 'terracotta',
      colorHex: '#E0A18B', accentHex: '#9EB399', material: 'шерсть и шёлк', quality: 5, unlockLevel: 2, sprite: 'rug_persian',
      desc: 'Тонкий восточный орнамент в приглушённых пряно-пастельных тонах.'
    }),
    f({
      id: 'rug_sage_geo', name: 'Ковёр «Мягкая геометрия»', category: 'textile', subType: 'rug',
      layer: 'rug', price: 5800, tier: 'mid', w: 3, d: 2, style: 'Модерн', colorFamily: 'sage',
      colorHex: '#C5D4BF', accentHex: '#F4EDE0', material: 'хлопок', quality: 4, sprite: 'rug_geo',
      desc: 'Абстрактные линии шалфея и крема для современного интерьера.'
    }),
    f({
      id: 'rug_nursery_cloud', name: 'Коврик «Лужайка» детский', category: 'textile', subType: 'rug',
      layer: 'rug', price: 4600, tier: 'budget', w: 3, d: 2, style: 'Сканди', colorFamily: 'yellow',
      colorHex: '#F5E4AE', accentHex: '#E8B8A2', material: 'гипоаллергенный хлопок', quality: 4, sprite: 'rug_cloud',
      desc: 'Мягкое место для игр на полу.'
    }),
    f({
      id: 'curtain_linen_cream', name: 'Шторы «Лён на рассвете»', category: 'textile', subType: 'curtain',
      layer: 'window_decor', price: 4800, tier: 'mid', w: 2, d: 1, style: 'Japandi', colorFamily: 'cream',
      colorHex: '#F4EBDC', accentHex: '#D8C7AF', material: 'лён', quality: 4, sprite: 'curtain_linen',
      desc: 'Лёгкий полупрозрачный лён красиво рассеивает дневной свет.'
    }),
    f({
      id: 'curtain_sage_velvet', name: 'Портьеры «Шалфейный бархат»', category: 'textile', subType: 'curtain',
      layer: 'window_decor', price: 7900, tier: 'premium', w: 2, d: 1, style: 'Классика', colorFamily: 'sage',
      colorHex: '#9EB798', accentHex: '#7A9674', material: 'бархат', quality: 5, sprite: 'curtain_velvet',
      desc: 'Плотные портьеры с благородными складками и защитой от утреннего солнца.'
    }),
    f({
      id: 'curtain_pink_cafe', name: 'Шторы «Розовый ситец»', category: 'textile', subType: 'curtain',
      layer: 'window_decor', price: 3600, tier: 'budget', w: 2, d: 1, style: 'Коттеджкор', colorFamily: 'pink',
      colorHex: '#E7BFC3', accentHex: '#F6EEE6', material: 'хлопок', quality: 3, sprite: 'curtain_cottage',
      desc: 'Уютные шторки с подхватами и тонким кантом.'
    }),
    f({
      id: 'curtain_blinds_wood', name: 'Деревянные жалюзи «Тёплый кедр»', category: 'textile', subType: 'curtain',
      layer: 'window_decor', price: 5200, tier: 'mid', w: 2, d: 1, style: 'Лофт', colorFamily: 'warm_wood',
      colorHex: '#C79667', accentHex: '#93673F', material: 'бамбук', quality: 4, sprite: 'curtain_blinds',
      desc: 'Чёткая графика теней и идеальный контроль света для кабинета.'
    }),
    f({
      id: 'basket_textile_blanket', name: 'Корзина с пледом «Уют»', category: 'textile', subType: 'textile_basket',
      price: 2600, tier: 'budget', w: 1, d: 1, style: 'Сканди', colorFamily: 'peach',
      colorHex: '#E4B89B', accentHex: '#EEB49E', material: 'морская трава и шерсть', quality: 3, sprite: 'basket_blanket',
      desc: 'Тёплый вязаный плед в плетёной корзинке у дивана или кровати.'
    }),

    // ================= PLANTS & DECOR (Растения, картины, зеркала, мелочи) =================
    f({
      id: 'plant_monstera', name: 'Монстера в терракоте', category: 'decor', subType: 'plant',
      price: 3800, tier: 'mid', w: 1, d: 1, style: 'Бохо', colorFamily: 'sage',
      colorHex: '#6F986B', accentHex: '#D18D6D', material: 'живое растение и глина', quality: 4, sprite: 'plant_monstera',
      desc: 'Роскошные резные листья оживляют любой угол.'
    }),
    f({
      id: 'plant_ficus', name: 'Фикус Лирата в кашпо', category: 'decor', subType: 'plant',
      price: 5200, tier: 'premium', w: 1, d: 1, style: 'Сканди', colorFamily: 'sage',
      colorHex: '#7DA276', accentHex: '#ECE3D3', material: 'живое растение и керамика', quality: 5, sprite: 'plant_ficus',
      desc: 'Стройное комнатное деревце, создающее вертикальный акцент.'
    }),
    f({
      id: 'plant_olive_bonsai', name: 'Олива в керамике ваби-саби', category: 'decor', subType: 'plant',
      layer: 'surface', price: 2900, tier: 'mid', w: 1, d: 1, style: 'Japandi', colorFamily: 'sage',
      colorHex: '#91AB89', accentHex: '#D8CEBF', material: 'растение и шамот', quality: 4, sprite: 'plant_bonsai',
      desc: 'Серебристая листва на столе или подоконнике.'
    }),
    f({
      id: 'plant_table_succulent', name: 'Суккулент в чаше «Кроха»', category: 'decor', subType: 'plant',
      layer: 'surface', price: 1200, tier: 'budget', w: 1, d: 1, style: 'Минимализм', colorFamily: 'sage',
      colorHex: '#87AC83', accentHex: '#F0C7B5', material: 'керамика', quality: 3, sprite: 'plant_succulent',
      desc: 'Неприхотливый зелёный штрих для рабочего стола или полки.'
    }),
    f({
      id: 'art_botanical_duo', name: 'Диптих «Гербарий»', category: 'decor', subType: 'painting',
      layer: 'wall_decor', price: 3400, tier: 'budget', w: 2, d: 1, style: 'Коттеджкор', colorFamily: 'sage',
      colorHex: '#EAE3D2', accentHex: '#7F9E78', material: 'дубовая рама', quality: 4, sprite: 'art_botanical',
      desc: 'Пара акварельных иллюстраций с веточками эвкалипта.'
    }),
    f({
      id: 'art_abstract_terracotta', name: 'Полотно «Солнце и глина»', category: 'decor', subType: 'painting',
      layer: 'wall_decor', price: 5800, tier: 'mid', w: 2, d: 1, style: 'Модерн', colorFamily: 'terracotta',
      colorHex: '#F3EAD9', accentHex: '#DA8D6F', material: 'холст и масло', quality: 4, sprite: 'art_abstract',
      desc: 'Мягкие геометрические формы в оттенках персика, охры и крема.'
    }),
    f({
      id: 'art_japandi_ink', name: 'Свиток «Туманные горы»', category: 'decor', subType: 'painting',
      layer: 'wall_decor', price: 6200, tier: 'premium', w: 2, d: 1, style: 'Japandi', colorFamily: 'cream',
      colorHex: '#F5EFE4', accentHex: '#7A7269', material: 'хлопок и бамбук', quality: 5, sprite: 'art_japandi',
      desc: 'Спокойный тушевый пейзаж для тихого созерцания.'
    }),
    f({
      id: 'mirror_arch_brass', name: 'Зеркало «Арка» в латуни', category: 'decor', subType: 'mirror',
      layer: 'wall_decor', price: 6400, tier: 'mid', w: 1, d: 1, style: 'Классика', colorFamily: 'yellow',
      colorHex: '#DDE8EC', accentHex: '#CFA353', material: 'стекло и латунь', quality: 4, sprite: 'mirror_arch',
      desc: 'Отражает свет из окна и визуально удваивает пространство.'
    }),
    f({
      id: 'mirror_round_rattan', name: 'Зеркало «Солнышко» ротанг', category: 'decor', subType: 'mirror',
      layer: 'wall_decor', price: 4100, tier: 'budget', w: 1, d: 1, style: 'Бохо', colorFamily: 'warm_wood',
      colorHex: '#DDE8EC', accentHex: '#D5A26B', material: 'стекло и ротанг', quality: 3, sprite: 'mirror_sun',
      desc: 'Тёплое ажурное обрамление для прихожей, спальни или ванной.'
    }),
    f({
      id: 'decor_books_ceramic', name: 'Стопка книг и ваза', category: 'decor', subType: 'decor_table',
      layer: 'surface', price: 1600, tier: 'budget', w: 1, d: 1, style: 'Сканди', colorFamily: 'peach',
      colorHex: '#E9B9A2', accentHex: '#93AC8D', material: 'бумага и керамика', quality: 3, sprite: 'decor_books',
      desc: 'Маленькая композиция для журнального столика или комода.'
    }),
    f({
      id: 'decor_tea_set', name: 'Керамический чайный набор', category: 'decor', subType: 'decor_table',
      layer: 'surface', price: 2400, tier: 'mid', w: 1, d: 1, style: 'Japandi', colorFamily: 'cream',
      colorHex: '#EFE6D7', accentHex: '#8E6A4C', material: 'керамика', quality: 4, sprite: 'decor_tea',
      desc: 'Чайник и две пиалы ручной лепки на деревянном подносе.'
    }),
    f({
      id: 'decor_espresso', name: 'Кофемашина «Бариста»', category: 'decor', subType: 'appliance',
      layer: 'surface', price: 12500, tier: 'premium', w: 1, d: 1, style: 'Лофт', colorFamily: 'charcoal',
      colorHex: '#635751', accentHex: '#D7B265', material: 'сталь и латунь', quality: 5, sprite: 'decor_espresso',
      desc: 'Незаменима для уютной кухни, офиса или кофейни.'
    }),
    f({
      id: 'decor_cat_bed', name: 'Лежанка для котика «Пончик»', category: 'decor', subType: 'pet_bed',
      price: 2700, tier: 'budget', w: 1, d: 1, style: 'Коттеджкор', colorFamily: 'pink',
      colorHex: '#E6B9BE', accentHex: '#F8EFE6', material: 'мягкий флис', quality: 4, sprite: 'decor_catbed',
      desc: 'Пушистый домик, который обожают все домашние питомцы.'
    }),
    f({
      id: 'decor_vinyl_player', name: 'Проигрыватель винила «Ретро»', category: 'decor', subType: 'decor_table',
      layer: 'surface', price: 8800, tier: 'premium', w: 1, d: 1, style: 'Бохо', colorFamily: 'warm_wood',
      colorHex: '#C59060', accentHex: '#50443E', material: 'орех и винил', quality: 5, unlockLevel: 2, sprite: 'decor_vinyl',
      desc: 'Тёплое ламповое настроение для гостиной или творческого кабинета.'
    }),
    f({
      id: 'decor_nursery_tent', name: 'Игровой вигвам «Сказка»', category: 'decor', subType: 'toy_tent',
      price: 5900, tier: 'mid', w: 2, d: 2, style: 'Бохо', colorFamily: 'cream',
      colorHex: '#F6EDE0', accentHex: '#E59D82', material: 'хлопок и бамбук', quality: 4, sprite: 'decor_tent',
      desc: 'Уютный домик-шалаш с мягким матрасиком для детской.'
    }),
    f({
      id: 'decor_wall_shelf', name: 'Настенная полка с декором', category: 'decor', subType: 'wall_shelf',
      layer: 'wall_decor', price: 2800, tier: 'budget', w: 2, d: 1, style: 'Сканди', colorFamily: 'warm_wood',
      colorHex: '#D2A373', accentHex: '#84A37F', material: 'дуб', quality: 3, sprite: 'wall_shelf',
      desc: 'Лёгкая полочка с мини-вазой и книгами для пустой стены.'
    })
  ];

  const ALL_ITEMS = [].concat(WALL_FINISHES, FLOOR_FINISHES, FURNITURE_ITEMS);
  const ITEMS_BY_ID = {};
  ALL_ITEMS.forEach(function (it) { ITEMS_BY_ID[it.id] = it; });

  function getItemPrice(item, state) {
    let price = item.price;
    if (state && state.dailyDiscounts && state.dailyDiscounts.category === item.category) {
      price = Math.round(price * (1 - state.dailyDiscounts.percent / 100));
    }
    if (state && state.purchasedStudioUpgrades && state.purchasedStudioUpgrades.includes('upg_vip_catalog')) {
      price = Math.round(price * 0.92);
    }
    return price;
  }

  window.DreamSpace.Catalog = {
    STYLES,
    COLOR_LABELS,
    CATEGORIES,
    WALL_FINISHES,
    FLOOR_FINISHES,
    FURNITURE_ITEMS,
    ALL_ITEMS,
    ITEMS_BY_ID,
    getItemPrice
  };
})();
