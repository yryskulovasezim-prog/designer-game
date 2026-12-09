(function () {
  window.DreamSpace = window.DreamSpace || {};

  const ROOM_TEMPLATES = {
    bedroom: { label: 'Спальня', icon: '🛏️', gridW: 8, gridD: 7, door: { side: 'bottom', pos: 1 }, windows: [{ pos: 3, w: 2 }] },
    living: { label: 'Гостиная', icon: '🛋️', gridW: 10, gridD: 7, door: { side: 'bottom', pos: 1 }, windows: [{ pos: 4, w: 3 }] },
    kitchen: { label: 'Кухня', icon: '🍳', gridW: 8, gridD: 6, door: { side: 'bottom', pos: 6 }, windows: [{ pos: 2, w: 2 }] },
    bathroom: { label: 'Ванная', icon: '🛁', gridW: 7, gridD: 6, door: { side: 'bottom', pos: 1 }, windows: [{ pos: 4, w: 1 }] },
    nursery: { label: 'Детская', icon: '🧸', gridW: 8, gridD: 7, door: { side: 'bottom', pos: 6 }, windows: [{ pos: 2, w: 2 }] },
    home_office: { label: 'Домашний кабинет', icon: '💻', gridW: 8, gridD: 6, door: { side: 'bottom', pos: 1 }, windows: [{ pos: 3, w: 2 }] },
    balcony: { label: 'Уютная лоджия', icon: '🪴', gridW: 7, gridD: 4, door: { side: 'bottom', pos: 1 }, windows: [{ pos: 1, w: 5 }] },
    studio: { label: 'Квартира-студия', icon: '🏡', gridW: 10, gridD: 8, door: { side: 'bottom', pos: 1 }, windows: [{ pos: 5, w: 3 }] },
    house: { label: 'Загородная гостиная', icon: '🌲', gridW: 11, gridD: 8, door: { side: 'bottom', pos: 2 }, windows: [{ pos: 5, w: 3 }] },
    cafe: { label: 'Кофейня', icon: '☕', gridW: 10, gridD: 7, door: { side: 'bottom', pos: 4 }, windows: [{ pos: 2, w: 3 }] },
    office: { label: 'Творческий офис', icon: '📐', gridW: 10, gridD: 7, door: { side: 'bottom', pos: 1 }, windows: [{ pos: 4, w: 3 }] },
    hotel: { label: 'Номер бутик-отеля', icon: '🛎️', gridW: 9, gridD: 7, door: { side: 'bottom', pos: 1 }, windows: [{ pos: 4, w: 3 }] }
  };

  // 24 Unique Clients & Projects
  const CLIENTS = [
    {
      id: 'cl_polina',
      name: 'Полина Ветрова',
      age: 26,
      occupation: 'Иллюстратор детских книг',
      personality: 'Мечтательная, любит утренний чай и акварель',
      lifestyle: 'Работает дома, обожает живые растения и мягкий свет',
      minLevel: 1,
      roomType: 'bedroom',
      title: 'Утренняя спальня с ноткой весны',
      preferredStyle: 'Сканди',
      preferredColors: ['cream', 'sage', 'warm_wood'],
      forbiddenColors: ['charcoal'],
      budget: 78000,
      designerFee: 16500,
      deadlineDays: 4,
      requirements: [
        { type: 'subType', value: 'bed', label: 'Двуспальная кровать' },
        { type: 'subType', value: 'nightstand', label: 'Прикроватная тумба' },
        { type: 'category', value: 'lighting', label: 'Тёплое освещение' },
        { type: 'subType', value: 'plant', label: 'Живое растение' },
        { type: 'subType', value: 'rug', label: 'Мягкий ковёр' }
      ],
      portrait: { skin: '#FCE0D2', hair: '#C87B55', hairStyle: 'wavy', shirt: '#A9C2A5', glasses: false, accessory: 'beret', bg: '#F7E7DA' },
      dialogue: [
        'Привет! Мне хочется просыпаться в комнате, где пахнет свежестью и ничего не давит на глаза.',
        'Обожаю светлое дерево, кремовый текстиль и спокойный шалфей. Тёмных мрачных углов, пожалуйста, избегайте!'
      ],
      twist: {
        text: 'Ой, забыла сказать! Ко мне переезжает рыжий кот Персик — добавьте лежанку для котика, доплачу +5 000 ₽ к бюджету!',
        addReq: { type: 'subType', value: 'pet_bed', label: 'Лежанка для котика' },
        budgetDelta: 5000
      }
    },
    {
      id: 'cl_artem',
      name: 'Артём Соколов',
      age: 31,
      occupation: 'Разработчик и любитель винила',
      personality: 'Спокойный перфекционист, ценит тишину и эргономику',
      lifestyle: 'Работает удалённо, по вечерам слушает пластинки',
      minLevel: 1,
      roomType: 'home_office',
      title: 'Спокойный кабинет для глубокого фокуса',
      preferredStyle: 'Japandi',
      preferredColors: ['warm_wood', 'cream', 'sage'],
      forbiddenColors: ['pink'],
      budget: 68000,
      designerFee: 15000,
      deadlineDays: 4,
      requirements: [
        { type: 'subType', value: 'desk', label: 'Рабочий стол' },
        { type: 'subTypeAny', values: ['office_chair', 'chair'], label: 'Удобный стул или кресло' },
        { type: 'subType', value: 'bookshelf', label: 'Стеллаж для книг и папок' },
        { type: 'subTypeAny', values: ['lamp_desk', 'lamp_floor'], label: 'Лампа для работы' }
      ],
      portrait: { skin: '#F6D3BE', hair: '#4B3A32', hairStyle: 'short', shirt: '#7A6356', glasses: true, accessory: 'headphones', bg: '#E6ECE4' },
      dialogue: [
        'Здравствуйте! Мне нужен домашний кабинет без визуального шума — смесь японского уюта и скандинавской логики.',
        'Главное — правильный свет на столе и чтобы к стеллажу и окну был свободный проход.'
      ],
      twist: {
        text: 'Решил порадовать себя проигрывателем винила! Если поставите его на стол или тумбу, добавлю +10 000 ₽ к бюджету.',
        addReq: { type: 'subType', value: 'decor_table', label: 'Винил или настольный декор' },
        budgetDelta: 10000
      }
    },
    {
      id: 'cl_masha',
      name: 'Мария и Денис',
      age: 29,
      occupation: 'Пекарь и архитектор-стажёр',
      personality: 'Тёплые, гостеприимные, часто зовут друзей на ужин',
      lifestyle: 'Ценят уют, запах корицы и живую керамику',
      minLevel: 1,
      roomType: 'kitchen',
      title: 'Солнечная кухня-пекарня',
      preferredStyle: 'Коттеджкор',
      preferredColors: ['sage', 'cream', 'warm_wood'],
      forbiddenColors: ['charcoal'],
      budget: 84000,
      designerFee: 18500,
      deadlineDays: 5,
      requirements: [
        { type: 'subType', value: 'kitchen_unit', label: 'Кухонный гарнитур с мойкой' },
        { type: 'subType', value: 'stove', label: 'Плита с духовкой' },
        { type: 'subType', value: 'fridge', label: 'Холодильник' },
        { type: 'subTypeAny', values: ['dining_table', 'cafe_table'], label: 'Обеденный стол' },
        { type: 'subTypeAny', values: ['chair', 'stool'], label: 'Стул к столу' }
      ],
      portrait: { skin: '#FADAC8', hair: '#8D5236', hairStyle: 'bun', shirt: '#E49373', glasses: false, accessory: 'apron', bg: '#FBF0D9' },
      dialogue: [
        'Мы обожаем печь пироги по воскресеньям! Хотим кухню, как в уютном загородном домике.',
        'Обязательно нужна хорошая духовка, шалфейные или кремовые оттенки и место, где можно сесть с чашкой чая.'
      ]
    },
    {
      id: 'cl_olga',
      name: 'Ольга Лисицына',
      age: 34,
      occupation: 'Владелица цветочной лавки',
      personality: 'Творческая, обожает текстуры ротанга и ручную керамику',
      lifestyle: 'Собирает винтажные коврики и выращивает монстеры',
      minLevel: 1,
      roomType: 'balcony',
      title: 'Зимний сад на лоджии',
      preferredStyle: 'Бохо',
      preferredColors: ['peach', 'warm_wood', 'sage'],
      forbiddenColors: [],
      budget: 42000,
      designerFee: 11500,
      deadlineDays: 3,
      requirements: [
        { type: 'subTypeAny', values: ['armchair', 'sofa', 'bench'], label: 'Уютное место для отдыха' },
        { type: 'subType', value: 'plant', label: 'Минимум два растения' },
        { type: 'subType', value: 'rug', label: 'Плетёный или мягкий коврик' },
        { type: 'category', value: 'lighting', label: 'Гирлянда или тёплая лампа' }
      ],
      portrait: { skin: '#F4CEB8', hair: '#5A3A2E', hairStyle: 'braids', shirt: '#DFB553', glasses: false, accessory: 'earrings', bg: '#FCE6DC' },
      dialogue: [
        'У меня пустует длинная лоджия с прекрасными окнами. Хочу превратить её в крошечный оазис!',
        'Плетёное кресло, коврик, много зелени и огонёчки на вечер — больше мне ничего не нужно.'
      ]
    },
    {
      id: 'cl_nikita',
      name: 'Никита Громов',
      age: 24,
      occupation: 'Начинающий фотограф',
      personality: 'Энергичный, бюджет ограничен, но вкус отличный',
      lifestyle: 'Снимает первую квартиру-студию, принимает гостей',
      minLevel: 1,
      roomType: 'studio',
      title: 'Первая умная студия с бюджетом',
      preferredStyle: 'Сканди',
      preferredColors: ['cream', 'warm_wood', 'yellow'],
      forbiddenColors: [],
      budget: 88000,
      designerFee: 17500,
      deadlineDays: 5,
      requirements: [
        { type: 'subTypeAny', values: ['bed', 'bed_single'], label: 'Спальное место' },
        { type: 'subType', value: 'sofa', label: 'Зона дивана' },
        { type: 'subTypeAny', values: ['desk', 'coffee_table'], label: 'Стол для ноутбука или гостей' },
        { type: 'subType', value: 'wardrobe', label: 'Шкаф для одежды' }
      ],
      portrait: { skin: '#F5D6C3', hair: '#3B302C', hairStyle: 'curly', shirt: '#71946D', glasses: false, accessory: 'camera', bg: '#EDE7DC' },
      dialogue: [
        'Студия одна, а нужно уместить и спальню, и гостиную, и место для обработки фото!',
        'Бюджет строго ограничен, так что ищите умные бюджетные решения, без перерасхода.'
      ]
    },
    {
      id: 'cl_elena',
      name: 'Елена Морозова',
      age: 38,
      occupation: 'Преподаватель йоги',
      personality: 'Гармоничная, чувствительна к запахам и свету',
      lifestyle: 'Принимает тёплую ванну со свечами после занятий',
      minLevel: 1,
      roomType: 'bathroom',
      title: 'Спа-ванная в духе дзен',
      preferredStyle: 'Japandi',
      preferredColors: ['cream', 'sage', 'warm_wood'],
      forbiddenColors: ['pink'],
      budget: 76000,
      designerFee: 16500,
      deadlineDays: 4,
      requirements: [
        { type: 'subTypeAny', values: ['bathtub', 'shower'], label: 'Ванна или душ' },
        { type: 'subType', value: 'vanity', label: 'Тумба с раковиной' },
        { type: 'subType', value: 'toilet', label: 'Компакт-санузел' },
        { type: 'subType', value: 'mirror', label: 'Зеркало над раковиной' },
        { type: 'subType', value: 'plant', label: 'Зелень в ванной' }
      ],
      portrait: { skin: '#F7D9C6', hair: '#9A6949', hairStyle: 'bun', shirt: '#9FB9C4', glasses: false, accessory: 'scarf', bg: '#E3EFE0' },
      dialogue: [
        'Хочу, чтобы ванная ощущалась как маленький тихий спа-салон: тёплое дерево, камень, мягкое зеркало и зелень.',
        'Пожалуйста, не ставьте всё впритык — важно свободно выходить из ванны.'
      ]
    },
    {
      id: 'cl_kate',
      name: 'Катя и малыш Тима',
      age: 30,
      occupation: 'Редактор журнала',
      personality: 'Заботливая, любит пастельные цвета и безопасные материалы',
      lifestyle: 'Много читает ребёнку на ночь, хранит массу игрушек',
      minLevel: 2,
      roomType: 'nursery',
      title: 'Сказочная детская «Облачко»',
      preferredStyle: 'Сканди',
      preferredColors: ['yellow', 'cream', 'peach'],
      forbiddenColors: ['charcoal'],
      budget: 74000,
      designerFee: 17000,
      deadlineDays: 5,
      requirements: [
        { type: 'subType', value: 'crib', label: 'Детская кроватка' },
        { type: 'subType', value: 'toy_storage', label: 'Стеллаж для игрушек' },
        { type: 'subType', value: 'rug', label: 'Мягкий игровой ковёр' },
        { type: 'subTypeAny', values: ['armchair', 'pouf'], label: 'Кресло или пуф для мамы' },
        { type: 'category', value: 'lighting', label: 'Ночник или гирлянда' }
      ],
      portrait: { skin: '#FDE2D4', hair: '#D29B63', hairStyle: 'ponytail', shirt: '#F3D68C', glasses: true, accessory: 'none', bg: '#FBF0CF' },
      dialogue: [
        'Нашему Тимоше скоро годик, и мы оформляем его первую комнату! Хочется тепла, мягкого ковра и гирлянды.',
        'Пробка или тёплое дерево на полу будут очень кстати.'
      ],
      twist: {
        text: 'Малыш в восторге от палаток! Если получится добавить игровой вигвам, я увеличу бюджет на +8 000 ₽.',
        addReq: { type: 'subType', value: 'toy_tent', label: 'Игровой вигвам' },
        budgetDelta: 8000
      }
    },
    {
      id: 'cl_victoria',
      name: 'Виктория Шарм',
      age: 42,
      occupation: 'Искусствовед и коллекционер',
      personality: 'Требовательная, но щедрая; обожает симметрию',
      lifestyle: 'Принимает гостей в гостиной с картинами и антиквариатом',
      minLevel: 2,
      roomType: 'living',
      title: 'Гостиная в духе тихого Парижа',
      preferredStyle: 'Классика',
      preferredColors: ['cream', 'pink', 'dark_wood'],
      forbiddenColors: ['charcoal'],
      budget: 135000,
      designerFee: 28000,
      deadlineDays: 5,
      requirements: [
        { type: 'subType', value: 'sofa', label: 'Элегантный диван' },
        { type: 'subType', value: 'armchair', label: 'Мягкое кресло' },
        { type: 'subType', value: 'coffee_table', label: 'Журнальный столик' },
        { type: 'subType', value: 'painting', label: 'Картина на стену' },
        { type: 'subType', value: 'curtain', label: 'Портьеры на окно' }
      ],
      portrait: { skin: '#F9DDD0', hair: '#523A32', hairStyle: 'bob', shirt: '#C5838B', glasses: true, accessory: 'pearls', bg: '#F8E4E6' },
      dialogue: [
        'Дорогая студия, я жду от вас вкуса и пропорций. Никакой дешёвой суеты — благородный паркет, молдинги или нежная роза.',
        'И обязательно текстиль на окна и правильный ковёр под диваном!'
      ]
    },
    {
      id: 'cl_roman',
      name: 'Роман Белов',
      age: 35,
      occupation: 'Основатель инди-кофейни',
      personality: 'Прямолинейный, мечтает о самой душевной кофейне в районе',
      lifestyle: 'Варит спешелти, печёт круассаны с 7 утра',
      minLevel: 2,
      roomType: 'cafe',
      title: 'Кофейня «Тёплый кардамон»',
      preferredStyle: 'Лофт',
      preferredColors: ['terracotta', 'dark_wood', 'cream'],
      forbiddenColors: ['pink'],
      budget: 145000,
      designerFee: 32000,
      deadlineDays: 6,
      requirements: [
        { type: 'subType', value: 'cafe_counter', label: 'Стойка бариста' },
        { type: 'subType', value: 'appliance', label: 'Кофемашина на стойке' },
        { type: 'subType', value: 'cafe_table', label: 'Столики для гостей' },
        { type: 'subTypeAny', values: ['chair', 'stool'], label: 'Стулья или табуреты' },
        { type: 'subType', value: 'plant', label: 'Зелень в зале' }
      ],
      portrait: { skin: '#EFC7AF', hair: '#3B2B23', hairStyle: 'short', shirt: '#A87143', glasses: false, accessory: 'beanie', bg: '#F2E3D4' },
      dialogue: [
        'Нам нужен не холодный фастфуд, а место, где хочется сидеть в дождь с книжкой и латте.',
        'Кирпич или дерево, стойка бариста с кофемашиной и пару уютных столиков у окна!'
      ]
    },
    {
      id: 'cl_alina',
      name: 'Алина Новикова',
      age: 28,
      occupation: 'Флорист и керамист',
      personality: 'Нежная, ценит несовершенство ручной работы',
      lifestyle: 'Лепит чашки, сушит лаванду, спит в льняном белье',
      minLevel: 2,
      roomType: 'bedroom',
      title: 'Спальня «Тихая глина»',
      preferredStyle: 'Japandi',
      preferredColors: ['terracotta', 'cream', 'warm_wood'],
      forbiddenColors: ['blue'],
      budget: 92000,
      designerFee: 21000,
      deadlineDays: 4,
      requirements: [
        { type: 'subType', value: 'bed', label: 'Низкая деревянная кровать' },
        { type: 'subType', value: 'dresser', label: 'Комод' },
        { type: 'subType', value: 'mirror', label: 'Зеркало' },
        { type: 'subType', value: 'curtain', label: 'Льняные шторы' }
      ],
      portrait: { skin: '#F7D7C4', hair: '#6B4938', hairStyle: 'wavy', shirt: '#D99E82', glasses: false, accessory: 'hairpin', bg: '#F6E6DC' },
      dialogue: [
        'Мне близка эстетика ваби-саби: тёплая глина, натуральный лён, никаких кричащих цветов.',
        'Очень хочу, чтобы утром солнечный свет красиво ложился через полупрозрачные шторы.'
      ]
    },
    {
      id: 'cl_boris',
      name: 'Борис и Светлана',
      age: 48,
      occupation: 'Врачи, строят дачу мечты',
      personality: 'Рассудительные, любят натуральное дерево и большой стол',
      lifestyle: 'По выходным собирают всю семью на ужин у камина',
      minLevel: 3,
      roomType: 'house',
      title: 'Загородная гостиная-столовая',
      preferredStyle: 'Коттеджкор',
      preferredColors: ['warm_wood', 'sage', 'cream'],
      forbiddenColors: [],
      budget: 155000,
      designerFee: 34000,
      deadlineDays: 6,
      requirements: [
        { type: 'subType', value: 'sofa', label: 'Большой семейный диван' },
        { type: 'subType', value: 'dining_table', label: 'Обеденный стол' },
        { type: 'subType', value: 'chair', label: 'Стулья к столу' },
        { type: 'subType', value: 'rug', label: 'Уютный ковёр' },
        { type: 'subType', value: 'lamp_floor', label: 'Торшер для чтения' }
      ],
      portrait: { skin: '#F4D0BC', hair: '#8B7D74', hairStyle: 'short', shirt: '#71946D', glasses: true, accessory: 'none', bg: '#E6EFE3' },
      dialogue: [
        'Мы наконец достроили гостиную в загородном доме! Места много — важно грамотно разделить зону отдыха с диваном и столовую зону.',
        'Хочется ощущения настоящего деревянного уюта без вычурности.'
      ]
    },
    {
      id: 'cl_diana',
      name: 'Диана Ким',
      age: 33,
      occupation: 'Арт-директор бутик-отеля',
      personality: 'Визионер, ценит детали, которые запоминаются гостям',
      lifestyle: 'Путешествует по небольшим дизайнерским отелям Европы и Азии',
      minLevel: 3,
      roomType: 'hotel',
      title: 'Люкс №4 для бутик-отеля «Мелисса»',
      preferredStyle: 'Модерн',
      preferredColors: ['sage', 'cream', 'yellow'],
      forbiddenColors: [],
      budget: 148000,
      designerFee: 35000,
      deadlineDays: 5,
      requirements: [
        { type: 'subType', value: 'bed', label: 'Просторная кровать' },
        { type: 'subType', value: 'armchair', label: 'Дизайнерское кресло' },
        { type: 'subType', value: 'console', label: 'Консоль или тумба' },
        { type: 'subType', value: 'mirror', label: 'Эффектное зеркало' },
        { type: 'subType', value: 'painting', label: 'Авторское искусство' }
      ],
      portrait: { skin: '#FCE1CF', hair: '#2E2623', hairStyle: 'bob', shirt: '#9CB697', glasses: false, accessory: 'earrings', bg: '#E9F1E7' },
      dialogue: [
        'Гости нашего отеля выбирают нас глазами. Нам нужен современный, тёплый и фотогеничный номер!',
        'Сочетание шалфея, травертина или дерева и латунных акцентов сработает идеально.'
      ]
    },
    {
      id: 'cl_max',
      name: 'Максим и бюро «Лист»',
      age: 32,
      occupation: 'Руководитель дизайн-студии полиграфии',
      personality: 'Любит командную работу, кофе и открытые полки с образцами',
      lifestyle: 'В офисе постоянно придумывают книги и открытки',
      minLevel: 3,
      roomType: 'office',
      title: 'Творческий офис у окна',
      preferredStyle: 'Модерн',
      preferredColors: ['warm_wood', 'cream', 'sage'],
      forbiddenColors: [],
      budget: 138000,
      designerFee: 30000,
      deadlineDays: 6,
      requirements: [
        { type: 'subType', value: 'desk', label: 'Рабочий стол' },
        { type: 'subType', value: 'office_chair', label: 'Эргономичное кресло' },
        { type: 'subType', value: 'sofa', label: 'Диван для переговоров' },
        { type: 'subType', value: 'bookshelf', label: 'Стеллаж для образцов' },
        { type: 'subType', value: 'plant', label: 'Крупное растение' }
      ],
      portrait: { skin: '#F6D5C0', hair: '#6A4C3C', hairStyle: 'curly', shirt: '#C99363', glasses: true, accessory: 'none', bg: '#F7EFE2' },
      dialogue: [
        'Нашим ребятам нужен офис, который вдохновляет, а не усыпляет: зона переговоров с мягким диваном, удобные столы и много воздуха.',
        'Кофемашина на тумбе или острове будет огромным плюсом!'
      ]
    },
    {
      id: 'cl_vera',
      name: 'Вера Серебрякова',
      age: 27,
      occupation: 'Виолончелистка',
      personality: 'Чуткая, любит приглушённые тёплые тона и мягкую акустику',
      lifestyle: 'Репетирует дома и любит читать на мягком ковре',
      minLevel: 1,
      roomType: 'living',
      title: 'Камерная гостиная с хорошей акустикой',
      preferredStyle: 'Бохо',
      preferredColors: ['peach', 'cream', 'terracotta'],
      forbiddenColors: ['charcoal'],
      budget: 95000,
      designerFee: 21500,
      deadlineDays: 5,
      requirements: [
        { type: 'subType', value: 'sofa', label: 'Мягкий диван' },
        { type: 'subType', value: 'rug', label: 'Плотный ковёр для акустики' },
        { type: 'subType', value: 'curtain', label: 'Шторы на окно' },
        { type: 'subType', value: 'bookshelf', label: 'Стеллаж для нот и книг' }
      ],
      portrait: { skin: '#FCE0D0', hair: '#4A312A', hairStyle: 'braids', shirt: '#E2B3B7', glasses: false, accessory: 'hairpin', bg: '#FCEAE4' },
      dialogue: [
        'В пустой комнате звук слишком гулкий, поэтому мне обязательно нужны текстиль, шторы и ковёр!',
        'А ещё люблю персиковые и терракотовые оттенки — они согревают даже в ноябре.'
      ]
    },
    {
      id: 'cl_ilya',
      name: 'Илья Воронцов',
      age: 36,
      occupation: 'Архитектор-минималист',
      personality: 'Ценит воздух, пустое пространство и идеальные линии',
      lifestyle: 'Никакого лишнего хлама — только нужное и красивое',
      minLevel: 2,
      roomType: 'living',
      title: 'Воздушная гостиная «Чистый лист»',
      preferredStyle: 'Минимализм',
      preferredColors: ['cream', 'warm_wood'],
      forbiddenColors: ['pink', 'yellow'],
      budget: 89000,
      designerFee: 20500,
      deadlineDays: 4,
      requirements: [
        { type: 'subType', value: 'sofa', label: 'Лаконичный диван' },
        { type: 'subType', value: 'coffee_table', label: 'Журнальный столик' },
        { type: 'subType', value: 'console', label: 'Низкая консоль' },
        { type: 'subType', value: 'lamp_floor', label: 'Торшер' }
      ],
      portrait: { skin: '#F5D4BF', hair: '#5C544F', hairStyle: 'short', shirt: '#EAE3D6', glasses: true, accessory: 'none', bg: '#F2EDE4' },
      dialogue: [
        'Меньше предметов — выше качество каждого. Не перегружайте комнату мелким декором!',
        'Оставьте широкие проходы и спокойную светлую палитру.'
      ]
    },
    {
      id: 'cl_nina',
      name: 'Нина Птицына',
      age: 54,
      occupation: 'Кондитер-технолог',
      personality: 'Добрая, обожает винтажные чайные сервизы и цветы',
      lifestyle: 'Угощает соседей меренгами и выращивает фиалки',
      minLevel: 2,
      roomType: 'kitchen',
      title: 'Кухня в тонах ванили и розы',
      preferredStyle: 'Коттеджкор',
      preferredColors: ['cream', 'pink', 'yellow'],
      forbiddenColors: ['charcoal'],
      budget: 88000,
      designerFee: 20000,
      deadlineDays: 5,
      requirements: [
        { type: 'subType', value: 'kitchen_unit', label: 'Кухонный гарнитур' },
        { type: 'subType', value: 'stove', label: 'Плита с духовкой' },
        { type: 'subType', value: 'dining_table', label: 'Стол для чаепитий' },
        { type: 'subType', value: 'curtain', label: 'Уютные шторки' }
      ],
      portrait: { skin: '#F9DBCA', hair: '#B39887', hairStyle: 'bun', shirt: '#E7BFC3', glasses: true, accessory: 'pearls', bg: '#F9ECEB' },
      dialogue: [
        'Хочу, чтобы на кухне было светло и по-домашнему нарядно: нежные шторки, красивая плита и чайный столик.',
        'Чайный сервиз на столе порадует меня до слёз!'
      ]
    },
    {
      id: 'cl_timur',
      name: 'Тимур Асанов',
      age: 29,
      occupation: 'Геймдизайнер',
      personality: 'Ночная сова, любит тёплый локальный свет вместо люстр',
      lifestyle: 'Рисует концепты до полуночи с кружкой какао',
      minLevel: 2,
      roomType: 'studio',
      title: 'Творческая студия «Ночной фонарь»',
      preferredStyle: 'Лофт',
      preferredColors: ['dark_wood', 'terracotta', 'charcoal'],
      forbiddenColors: ['pink'],
      budget: 112000,
      designerFee: 24500,
      deadlineDays: 5,
      requirements: [
        { type: 'subType', value: 'bed', label: 'Кровать' },
        { type: 'subType', value: 'desk', label: 'Стол для работы' },
        { type: 'subType', value: 'office_chair', label: 'Удобное кресло' },
        { type: 'subType', value: 'bookshelf', label: 'Стеллаж' },
        { type: 'category', value: 'lighting', label: 'Несколько источников света' }
      ],
      portrait: { skin: '#EFC9B1', hair: '#2D2522', hairStyle: 'short', shirt: '#B9764E', glasses: false, accessory: 'headphones', bg: '#EBE0D5' },
      dialogue: [
        'Люблю атмосферу тёплого лофта: дерево, металл, кирпичная стена и мягкий вечерний свет от ламп.',
        'Главное — не забыть нормальную кровать и удобное рабочее место.'
      ]
    },
    {
      id: 'cl_sofia',
      name: 'София Лебедева',
      age: 23,
      occupation: 'Студентка архитектуры',
      personality: 'Пытливая, знает все тренды, но стипендия скромная',
      lifestyle: 'Чертёжные тубусы, книги и мечты о своём бюро',
      minLevel: 1,
      roomType: 'home_office',
      title: 'Студенческий уголок со вкусом',
      preferredStyle: 'Сканди',
      preferredColors: ['cream', 'sage', 'warm_wood'],
      forbiddenColors: [],
      budget: 46000,
      designerFee: 12000,
      deadlineDays: 3,
      requirements: [
        { type: 'subType', value: 'desk', label: 'Стол' },
        { type: 'subTypeAny', values: ['chair', 'office_chair'], label: 'Стул' },
        { type: 'subType', value: 'bookshelf', label: 'Полки или стеллаж' },
        { type: 'subType', value: 'lamp_desk', label: 'Настольная лампа' }
      ],
      portrait: { skin: '#FCE2D4', hair: '#7D4E38', hairStyle: 'ponytail', shirt: '#F4C4AE', glasses: true, accessory: 'beret', bg: '#F4ECE1' },
      dialogue: [
        'Бюджет очень скромный — всего 46 000 ₽ на всё! Но я верю, что даже с бюджетными позициями можно сделать стильно.',
        'Покажите, как красиво работают базовые светлые материалы!'
      ]
    },
    {
      id: 'cl_gleb',
      name: 'Глеб и Анна',
      age: 37,
      occupation: 'Ветврачи',
      personality: 'Практичные, у них две собаки, нужен износостойкий пол',
      lifestyle: 'Возвращаются поздно, любят валяться на большом диване',
      minLevel: 3,
      roomType: 'house',
      title: 'Гостиная для семьи с питомцами',
      preferredStyle: 'Бохо',
      preferredColors: ['warm_wood', 'terracotta', 'sage'],
      forbiddenColors: [],
      budget: 142000,
      designerFee: 31000,
      deadlineDays: 6,
      requirements: [
        { type: 'subType', value: 'sofa', label: 'Удобный диван' },
        { type: 'subType', value: 'armchair', label: 'Кресло' },
        { type: 'subType', value: 'coffee_table', label: 'Столик' },
        { type: 'subType', value: 'pet_bed', label: 'Лежанка для питомца' },
        { type: 'subType', value: 'plant', label: 'Растения' }
      ],
      portrait: { skin: '#F2CDB6', hair: '#6A4735', hairStyle: 'wavy', shirt: '#C99363', glasses: false, accessory: 'scarf', bg: '#F5E8DC' },
      dialogue: [
        'Нам нужен тёплый, живой дом, где не страшно жить с собаками: практичный пол, уютный диван и своя лежанка в углу.',
        'Будет здорово добавить плетёные фактуры и растения.'
      ]
    },
    {
      id: 'cl_ksenia',
      name: 'Ксения Радуга',
      age: 29,
      occupation: 'Создательница свечей',
      personality: 'Эстетка, обожает пастель и круглые зеркала',
      lifestyle: 'Снимает рилсы дома, важно красивое оформление стен',
      minLevel: 2,
      roomType: 'bathroom',
      title: 'Пудровая ванная для релакса',
      preferredStyle: 'Классика',
      preferredColors: ['pink', 'cream', 'yellow'],
      forbiddenColors: ['charcoal'],
      budget: 96000,
      designerFee: 22000,
      deadlineDays: 4,
      requirements: [
        { type: 'subType', value: 'bathtub', label: 'Красивая ванна' },
        { type: 'subType', value: 'vanity', label: 'Раковина с тумбой' },
        { type: 'subType', value: 'toilet', label: 'Санузел' },
        { type: 'subType', value: 'mirror', label: 'Зеркало' },
        { type: 'subType', value: 'sconce', label: 'Настенное бра у зеркала' }
      ],
      portrait: { skin: '#FDE3D5', hair: '#D9A773', hairStyle: 'wavy', shirt: '#E2B3B7', glasses: false, accessory: 'earrings', bg: '#F8E4E6' },
      dialogue: [
        'Я делаю ароматические свечи и мечтаю о ванной на ножках, мягком пудровом оттенке стен и красивом бра у зеркала.',
        'Свет вокруг зеркала очень важен!'
      ]
    },
    {
      id: 'cl_mark',
      name: 'Марк и Лиза',
      age: 31,
      occupation: 'Книжный блогер и бариста',
      personality: 'Обожают читать вдвоём на балконе и пить матча',
      lifestyle: 'Маленькая лоджия должна стать их любимой кофейней на двоих',
      minLevel: 1,
      roomType: 'balcony',
      title: 'Кофейная лоджия на рассвете',
      preferredStyle: 'Japandi',
      preferredColors: ['warm_wood', 'cream', 'sage'],
      forbiddenColors: ['pink'],
      budget: 48000,
      designerFee: 12500,
      deadlineDays: 3,
      requirements: [
        { type: 'subTypeAny', values: ['cafe_table', 'coffee_table'], label: 'Кофейный столик' },
        { type: 'subTypeAny', values: ['chair', 'armchair', 'stool'], label: 'Удобные сиденья' },
        { type: 'subType', value: 'plant', label: 'Зелень' },
        { type: 'subType', value: 'rug', label: 'Коврик для тепла ног' }
      ],
      portrait: { skin: '#F7DAC8', hair: '#5A3E31', hairStyle: 'short', shirt: '#71946D', glasses: true, accessory: 'none', bg: '#E6EFE3' },
      dialogue: [
        'Мы хотим завтракать на лоджии с видом на деревья! Поставьте аккуратный столик, удобные стулья и пару растений.',
        'Стиль спокойный, природный, чтобы отдыхали глаза.'
      ]
    },
    {
      id: 'cl_zoya',
      name: 'Зоя Андреевна',
      age: 61,
      occupation: 'Пианистка и педагог',
      personality: 'Тёплая, интеллигентная, бережёт семейные альбомы',
      lifestyle: 'Принимает учеников дома, ценит порядок и мягкий свет',
      minLevel: 2,
      roomType: 'bedroom',
      title: 'Уютная спальня-библиотека',
      preferredStyle: 'Классика',
      preferredColors: ['cream', 'warm_wood', 'yellow'],
      forbiddenColors: ['charcoal'],
      budget: 98000,
      designerFee: 22000,
      deadlineDays: 5,
      requirements: [
        { type: 'subType', value: 'bed', label: 'Удобная кровать' },
        { type: 'subType', value: 'bookshelf', label: 'Шкаф или стеллаж для книг' },
        { type: 'subType', value: 'armchair', label: 'Кресло для чтения' },
        { type: 'subType', value: 'lamp_floor', label: 'Торшер у кресла' }
      ],
      portrait: { skin: '#FCE1D2', hair: '#C8BEB7', hairStyle: 'bun', shirt: '#DFB553', glasses: true, accessory: 'pearls', bg: '#FBF0CF' },
      dialogue: [
        'В моей спальне всегда много нот и романов. Очень прошу удобное кресло с хорошим торшером и благородный тёплый пол.',
        'Обожаю кремовые и медовые оттенки!'
      ]
    },
    {
      id: 'cl_egor',
      name: 'Егор Миронов',
      age: 34,
      occupation: 'Владелец дизайн-отеля',
      personality: 'Ценит долговечность и уютный минимализм',
      lifestyle: 'Хочет номер для уставших путешественников',
      minLevel: 3,
      roomType: 'hotel',
      title: 'Тихий номер «Кедр и лён»',
      preferredStyle: 'Japandi',
      preferredColors: ['warm_wood', 'cream', 'terracotta'],
      forbiddenColors: ['pink'],
      budget: 132000,
      designerFee: 29500,
      deadlineDays: 5,
      requirements: [
        { type: 'subType', value: 'bed', label: 'Кровать-подиум или двуспальная' },
        { type: 'subType', value: 'nightstand', label: 'Прикроватная тумба' },
        { type: 'subType', value: 'desk', label: 'Консоль или рабочий столик' },
        { type: 'subType', value: 'curtain', label: 'Льняные шторы' },
        { type: 'category', value: 'lighting', label: 'Мягкий многоуровневый свет' }
      ],
      portrait: { skin: '#F2CCB5', hair: '#3F3129', hairStyle: 'short', shirt: '#A87143', glasses: false, accessory: 'none', bg: '#F3E8DC' },
      dialogue: [
        'Путешественник после перелёта мечтает о тишине: тёплая фактура дерева, льняные шторы, приглушённый свет у кровати и место для ноутбука.',
        'Никакого лишнего визуального шума!'
      ]
    },
    {
      id: 'cl_lida',
      name: 'Лида и кофейня «Корица»',
      age: 28,
      occupation: 'Шеф-кондитер',
      personality: 'Улыбчивая, печёт булочки с кардамоном каждое утро',
      lifestyle: 'Хочет сладкое розово-кремовое кафе с живыми цветами',
      minLevel: 2,
      roomType: 'cafe',
      title: 'Булочная-кофейня «Корица»',
      preferredStyle: 'Коттеджкор',
      preferredColors: ['pink', 'cream', 'peach'],
      forbiddenColors: ['charcoal'],
      budget: 128000,
      designerFee: 28500,
      deadlineDays: 5,
      requirements: [
        { type: 'subType', value: 'cafe_counter', label: 'Витрина и стойка' },
        { type: 'subType', value: 'cafe_table', label: 'Столики для гостей' },
        { type: 'subType', value: 'chair', label: 'Уютные стулья' },
        { type: 'subType', value: 'curtain', label: 'Милые шторки' },
        { type: 'subType', value: 'plant', label: 'Живые растения' }
      ],
      portrait: { skin: '#FCE0D3', hair: '#B86E4B', hairStyle: 'braids', shirt: '#E2B3B7', glasses: false, accessory: 'apron', bg: '#FCEAE4' },
      dialogue: [
        'Мечтаю о маленькой кондитерской, похожей на шкатулку с пирожными: тёплый свет, нежно-розовые или персиковые нотки и много уюта!',
        'Обязательно украсьте зал растениями и шторками.'
      ]
    }
  ];

  // Quick Daily Design Consultations (mini-puzzles in studio!)
  const CONSULTATIONS = [
    {
      id: 'cons_1',
      clientName: 'Инга (онлайн-вопрос)',
      question: 'У меня узкая тёмная прихожая. Какой приём визуально расширит её без перепланировки?',
      options: [
        { text: 'Покрасить стены в тёмно-серый и повесить плотные шторы', ok: false, why: 'Тёмные тона без света ещё сильнее сожмут узкое помещение.' },
        { text: 'Светлые стены, большое зеркало и тёплое настенное бра', ok: true, why: 'Верно! Зеркало удваивает перспективу и отражает тёплый свет, а светлые стены раздвигают границы.' },
        { text: 'Поставить массивный чёрный шкаф во всю длину', ok: false, why: 'Глубокий тёмный шкаф «съест» проход и создаст ощущение коридора-тоннеля.' }
      ],
      rewardMoney: 3200,
      rewardXp: 35
    },
    {
      id: 'cons_2',
      clientName: 'Павел (вопрос в чате)',
      question: 'Купили ковёр 120×170 см под большой трёхместный диван, но комната кажется раздробленной. Почему?',
      options: [
        { text: 'Ковёр слишком маленький — он «плавает» островком перед диваном', ok: true, why: 'Точно! Передние ножки дивана и кресел должны стоять на ковре, чтобы объединять мебель в единую группу.' },
        { text: 'Нужно повернуть диван спиной к входу', ok: false, why: 'Поворот дивана спиной ко входу ухудшит эргономику и психологический комфорт.' },
        { text: 'Дело только в том, что ковёр светлый', ok: false, why: 'Цвет не виноват — проблема именно в масштабе и пропорциях ковра относительно дивана.' }
      ],
      rewardMoney: 3500,
      rewardXp: 40
    },
    {
      id: 'cons_3',
      clientName: 'Ася (экспресс-разбор)',
      question: 'В комнате белые стены, белый диван, белый стол и белый ковёр. Выглядит как больница, а не уют. Что добавить?',
      options: [
        { text: 'Разные тактильные фактуры: тёплое дерево, лён, джут, керамику и зелень', ok: true, why: 'Да! В светлом монохроме уют создаётся именно игрой фактур (гладкое + шершавое + мягкое + живое).' },
        { text: 'Добавить ещё одну яркую холодную светодиодную люстру 6000K', ok: false, why: 'Холодный свет 6000K усилит «стерильный» эффект вместо уюта.' },
        { text: 'Заставить всё пластиковыми стульями', ok: false, why: 'Гладкий пластик добавит ещё больше холодности.' }
      ],
      rewardMoney: 3200,
      rewardXp: 35
    },
    {
      id: 'cons_4',
      clientName: 'Олег (совет по эргономике)',
      question: 'Сколько минимум сантиметров свободного прохода нужно оставить между краем стола и стеной/шкафом?',
      options: [
        { text: '30 см — лишь бы боком пройти', ok: false, why: 'При 30 см невозможно даже отодвинуть стул и комфортно сесть.' },
        { text: '75–90 см, чтобы свободно сидеть на стуле и проходить позади', ok: true, why: 'Правильно! 75–90 см обеспечивают комфортное выдвижение стула и свободный проход.' },
        { text: '2 метра минимум в любой комнате', ok: false, why: '2 метра — избыточно для типовой квартиры и мешает зонированию.' }
      ],
      rewardMoney: 3400,
      rewardXp: 40
    },
    {
      id: 'cons_5',
      clientName: 'Лера (палитра)',
      question: 'Как работает классическая формула 60-30-10 в интерьере?',
      options: [
        { text: '60% основной фоновый цвет, 30% вторичный (мебель/текстиль), 10% яркий акцент', ok: true, why: 'Идеально! Такое соотношение даёт глазу спокойный фон и выразительные, не утомляющие акценты.' },
        { text: '60% яркого неона, 30% чёрного, 10% белого', ok: false, why: '60% яркого цвета быстро утомит нервную систему.' },
        { text: 'Все три цвета делятся строго поровну по 33%', ok: false, why: 'Равные доли лишают интерьер иерархии — цвета начинают спорить друг с другом.' }
      ],
      rewardMoney: 3600,
      rewardXp: 45
    }
  ];

  function createProjectFromClient(client, currentDay, uidFn) {
    const tpl = ROOM_TEMPLATES[client.roomType];
    return {
      id: uidFn('proj'),
      clientId: client.id,
      title: client.title,
      roomType: client.roomType,
      roomLabel: tpl.label,
      roomIcon: tpl.icon,
      gridW: tpl.gridW,
      gridD: tpl.gridD,
      door: Object.assign({}, tpl.door),
      windows: tpl.windows.map(function (w) { return Object.assign({}, w); }),
      preferredStyle: client.preferredStyle,
      preferredColors: client.preferredColors.slice(),
      forbiddenColors: (client.forbiddenColors || []).slice(),
      budget: client.budget,
      designerFee: client.designerFee,
      acceptedDay: currentDay,
      deadlineDay: currentDay + client.deadlineDays,
      deadlineDaysTotal: client.deadlineDays,
      requirements: client.requirements.map(function (r) { return Object.assign({}, r); }),
      twistApplied: false,
      twistMessage: null,
      roomState: {
        wallFinishId: 'wall_cream_silk',
        floorFinishId: 'floor_light_oak',
        placedItems: [] // { uid, itemId, gx, gy, rot, parentUid }
      }
    };
  }

  window.DreamSpace.Clients = {
    ROOM_TEMPLATES,
    CLIENTS,
    CONSULTATIONS,
    createProjectFromClient
  };
})();
