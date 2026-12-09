(function () {
  window.DreamSpace = window.DreamSpace || {};

  const QUESTS = [
    // Daily Quests (refresh every day if claimed/new day)
    {
      id: 'q_daily_lesson',
      kind: 'daily',
      title: 'Утренняя насмотренность',
      desc: 'Пройдите любой урок или тест в Академии дизайна.',
      target: 1,
      rewardMoney: 2500,
      rewardXp: 50,
      rewardRep: 2
    },
    {
      id: 'q_daily_textures',
      kind: 'daily',
      title: 'Мастер фактур',
      desc: 'Сдайте проект, используя минимум 3 разных материала (дерево, ткань, керамика, металл и др.).',
      target: 1,
      rewardMoney: 4000,
      rewardXp: 65,
      rewardRep: 3
    },
    {
      id: 'q_daily_budget',
      kind: 'daily',
      title: 'Мудрая смета',
      desc: 'Завершите проект строго в рамках бюджета клиента.',
      target: 1,
      rewardMoney: 3500,
      rewardXp: 60,
      rewardRep: 2
    },

    // Weekly Quests
    {
      id: 'q_weekly_bedroom',
      kind: 'weekly',
      title: 'Неделя сладких снов',
      desc: 'Оформите и сдайте проект спальни или номера отеля.',
      target: 1,
      rewardMoney: 7500,
      rewardXp: 110,
      rewardRep: 5
    },
    {
      id: 'q_weekly_japandi',
      kind: 'weekly',
      title: 'Гармония Japandi',
      desc: 'Выполните 1 проект в стиле Japandi с оценкой выше 4.0★.',
      target: 1,
      rewardMoney: 9000,
      rewardXp: 130,
      rewardRep: 6
    },
    {
      id: 'q_weekly_highstar',
      kind: 'weekly',
      title: 'Признание клиентов',
      desc: 'Получите оценку 4.2★ и выше в 2 завершённых проектах.',
      target: 2,
      rewardMoney: 11000,
      rewardXp: 160,
      rewardRep: 8
    },

    // Career Milestones
    {
      id: 'q_career_first',
      kind: 'career',
      title: 'Первый ключ от мечты',
      desc: 'Завершите свой самый первый интерьерный проект.',
      target: 1,
      rewardMoney: 5000,
      rewardXp: 100,
      rewardRep: 4
    },
    {
      id: 'q_career_five',
      kind: 'career',
      title: 'Уверенная рука',
      desc: 'Соберите 5 завершённых проектов в вашем Портфолио.',
      target: 5,
      rewardMoney: 18000,
      rewardXp: 260,
      rewardRep: 12
    },
    {
      id: 'q_career_academy',
      kind: 'career',
      title: 'Диплом Академии DreamSpace',
      desc: 'Пройдите 5 уроков в Академии дизайна.',
      target: 5,
      rewardMoney: 15000,
      rewardXp: 240,
      rewardRep: 10
    },
    {
      id: 'q_career_studio_glow',
      kind: 'career',
      title: 'Студия с обложки',
      desc: 'Приобретите 3 улучшения для своей собственной студии.',
      target: 3,
      rewardMoney: 14000,
      rewardXp: 200,
      rewardRep: 10
    }
  ];

  const STUDIO_UPGRADES = [
    {
      id: 'upg_moodboard',
      name: 'Мудборд с тканями и выкрасами',
      price: 12000,
      minLevel: 1,
      icon: '📌',
      bonusLabel: '+6% к оценке цветовой гармонии и вдохновение',
      desc: 'Настенная пробковая доска с образцами льна, дерева и палитрами красок.'
    },
    {
      id: 'upg_plants',
      name: 'Оранжерея в студии (монстера и фикус)',
      price: 15000,
      minLevel: 1,
      icon: '🪴',
      bonusLabel: '+1 новый клиент в день и +2 репутации сразу',
      desc: 'Живые растения в терракоте оживляют студию и впечатляют заказчиков.'
    },
    {
      id: 'upg_coffee_station',
      name: 'Кофейный уголок с рожковой машиной',
      price: 18500,
      minLevel: 1,
      icon: '☕',
      bonusLabel: '+10% к гонорару дизайнера на всех проектах',
      desc: 'Клиенты дольше общаются за капучино и охотнее соглашаются на авторский надзор.'
    },
    {
      id: 'upg_rug_lamp',
      name: 'Вязаный ковёр и тёплый торшер «Луна»',
      price: 21000,
      minLevel: 2,
      icon: '🛋️',
      bonusLabel: 'Снижает стоимость доставки мебели на 25%',
      desc: 'Студия становится образцом уюта для съёмок и встреч.'
    },
    {
      id: 'upg_vip_catalog',
      name: 'Договор с шоурумами (VIP-скидка)',
      price: 28000,
      minLevel: 2,
      icon: '🏷️',
      bonusLabel: '−8% на всю мебель и отделку для проектов',
      desc: 'Дизайнерская скидка у поставщиков экономит бюджеты и повышает прибыль.'
    },
    {
      id: 'upg_garland_window',
      name: 'Витражное окно и гирлянда «Огоньки»',
      price: 24000,
      minLevel: 3,
      icon: '✨',
      bonusLabel: '+15% XP за каждый завершённый проект',
      desc: 'Волшебный тёплый свет над вашим рабочим столом.'
    }
  ];

  const EMPLOYEES = [
    {
      id: 'emp_artem_buyer',
      name: 'Елисей (Закупщик и логист)',
      role: 'Логистика',
      hireCost: 14000,
      dailySalary: 950,
      minLevel: 2,
      icon: '📦',
      bonusLabel: 'Доставка на проекты дешевле на 45% + защита от наценок',
      desc: 'Торгуется с поставщиками и собирает заказы в одну машину.'
    },
    {
      id: 'emp_mila_intern',
      name: 'Мила (Младший декоратор)',
      role: 'Декор и подбор',
      hireCost: 16000,
      dailySalary: 1100,
      minLevel: 2,
      icon: '🎨',
      bonusLabel: '+12% к итоговому гонорару и бонус к уюту',
      desc: 'Помогает готовить сметы и подбирает текстильные сочетания.'
    },
    {
      id: 'emp_kira_stylist',
      name: 'Кира (Арт-стилист)',
      role: 'Стилизация',
      hireCost: 24000,
      dailySalary: 1600,
      minLevel: 3,
      icon: '🖼️',
      bonusLabel: '+8% к финальному рейтингу проекта и +1 клиент в день',
      desc: 'Доводит композицию до журнального блеска.'
    }
  ];

  const DAILY_EVENTS = [
    {
      id: 'ev_sale_lighting',
      title: 'Ярмарка тёплого света',
      desc: 'Магазин светильников дарит −25% на все лампы, торшеры и гирлянды сегодня!',
      discountCategory: 'lighting',
      discountPercent: 25
    },
    {
      id: 'ev_sale_textile',
      title: 'Неделя льна и шерсти',
      desc: 'Скидка −25% на ковры, шторы и уютный текстиль!',
      discountCategory: 'textile',
      discountPercent: 25
    },
    {
      id: 'ev_sale_decor',
      title: 'Цветочный базар у канала',
      desc: 'Сегодня −30% на все растения, картины и зеркала!',
      discountCategory: 'decor',
      discountPercent: 30
    },
    {
      id: 'ev_sale_seating',
      title: 'Сезонная распродажа диванов',
      desc: 'Скидка −20% на диваны, кресла и пуфы!',
      discountCategory: 'seating',
      discountPercent: 20
    },
    {
      id: 'ev_magazine',
      title: 'Публикация в журнале «Тёплый дом»',
      desc: 'Редакция отметила вашу студию! Вы получили +4 репутации и премию 4 500 ₽.',
      bonusMoney: 4500,
      bonusRep: 4
    },
    {
      id: 'ev_tax_supplies',
      title: 'Обновление каталогов и образцов',
      desc: 'Вы обновили веера красок Pantone и образцы тканей: расходы студии −1 800 ₽.',
      bonusMoney: -1800,
      bonusRep: 1
    },
    {
      id: 'ev_sale_finishes',
      title: 'День красок и паркета',
      desc: 'Скидка −25% на всю отделку стен и напольные покрытия!',
      discountCategory: 'finishes',
      discountPercent: 25
    }
  ];

  window.DreamSpace.QuestsData = {
    QUESTS,
    STUDIO_UPGRADES,
    EMPLOYEES,
    DAILY_EVENTS
  };
})();
