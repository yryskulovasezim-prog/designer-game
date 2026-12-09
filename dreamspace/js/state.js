(function () {
  window.DreamSpace = window.DreamSpace || {};

  const STORAGE_KEY = 'dreamspace_save_v1';

  const SEASONS = ['Весна', 'Лето', 'Осень', 'Зима'];
  const WEEKDAYS = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

  const AVATARS = [
    { id: 'aria', name: 'Алиса', hair: '#7D4E38', shirt: '#E49373', glasses: false },
    { id: 'lev', name: 'Лев', hair: '#4B382F', shirt: '#71946D', glasses: true },
    { id: 'maya', name: 'Майя', hair: '#C98A5B', shirt: '#DFB553', glasses: false },
    { id: 'tim', name: 'Тим', hair: '#3B302C', shirt: '#C5838B', glasses: true }
  ];

  function createInitialState() {
    return {
      version: 1,
      player: {
        name: 'Алиса',
        avatarId: 'aria',
        level: 1,
        xp: 0,
        balance: 42000,
        savings: 15000,
        reputation: 12,
        soundEnabled: true,
        lastCatPetDay: 0,
        lastConsultDay: 0
      },
      day: 1,
      activeRoute: 'studio', // studio | projects | editor | catalog | finances | portfolio | quests | academy
      activeProjectId: null,
      incomingLeads: [],
      activeProjects: [],
      completedPortfolio: [],
      unlockedItems: [], // extra special items unlocked via quests/academy
      purchasedStudioUpgrades: [],
      hiredEmployees: [],
      completedLessons: [],
      lessonQuizDone: {},
      questsProgress: {}, // id -> { progress, claimed, dayAssigned }
      dailyDiscounts: {
        day: 1,
        category: 'textile',
        percent: 20,
        label: 'Скидка −20% на ковры и текстиль'
      },
      transactions: [
        {
          id: 'init-1',
          day: 1,
          type: 'income',
          title: 'Стартовый капитал студии «DreamSpace»',
          amount: 42000
        }
      ],
      notifications: [
        {
          id: 'welcome-1',
          day: 1,
          text: 'Добро пожаловать в вашу уютную студию! Нажмите на тетрадь на столе, чтобы взять первый заказ.',
          read: false
        }
      ],
      dailyEvent: null,
      stats: {
        projectsCompleted: 0,
        totalProfit: 0,
        bestRating: 0,
        fiveStarCount: 0,
        texturesMaxUsed: 0
      }
    };
  }

  function xpForNextLevel(level) {
    return Math.round(120 + (level - 1) * 85 + Math.pow(level - 1, 1.35) * 30);
  }

  function formatMoney(amount) {
    const n = Math.round(Number(amount) || 0);
    return n.toLocaleString('ru-RU') + ' ₽';
  }

  function formatCalendar(day) {
    const d = Math.max(1, day);
    const weekday = WEEKDAYS[(d - 1) % 7];
    const seasonIndex = Math.floor(((d - 1) / 14)) % 4;
    const dayInSeason = ((d - 1) % 14) + 1;
    return {
      day: d,
      weekday,
      season: SEASONS[seasonIndex],
      label: `День ${d} (${weekday}) • ${SEASONS[seasonIndex]}, ${dayInSeason}`
    };
  }

  function loadState() {
    try {
      if (typeof localStorage === 'undefined') return createInitialState();
      const raw = localStorage.getItem(STORAGE_KEY);
      if (!raw) return createInitialState();
      const parsed = JSON.parse(raw);
      if (!parsed || typeof parsed !== 'object') return createInitialState();
      const base = createInitialState();
      return {
        ...base,
        ...parsed,
        player: { ...base.player, ...(parsed.player || {}) },
        stats: { ...base.stats, ...(parsed.stats || {}) },
        dailyDiscounts: { ...base.dailyDiscounts, ...(parsed.dailyDiscounts || {}) }
      };
    } catch (e) {
      console.warn('Ошибка чтения сохранения:', e);
      return createInitialState();
    }
  }

  function saveState(state) {
    try {
      if (typeof localStorage === 'undefined') return;
      localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
    } catch (e) {
      console.warn('Ошибка сохранения:', e);
    }
  }

  function resetState() {
    try {
      if (typeof localStorage !== 'undefined') {
        localStorage.removeItem(STORAGE_KEY);
      }
    } catch (e) {
      // ignore
    }
    return createInitialState();
  }

  function uid(prefix) {
    return (prefix || 'id') + '_' + Math.random().toString(36).slice(2, 9);
  }

  window.DreamSpace.State = {
    AVATARS,
    createInitialState,
    loadState,
    saveState,
    resetState,
    xpForNextLevel,
    formatMoney,
    formatCalendar,
    uid
  };
})();
