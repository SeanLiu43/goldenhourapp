// astro.jsx — invented but plausible astronomical + forecast data.

// Rating → human advice (5 tiers from the brief)
const ADVICE = {
  5: '云层完美，极可能出火烧云，强烈建议出门',
  4: '高空有云、地平线干净，日落值得一拍',
  3: '云量一般，可碰碰运气',
  2: '低云偏厚遮地平线，光线一般',
  1: '阴天 / 能见度差，不建议专门跑',
};

// Today's events for the primary location, ordered through the day.
// "now" is fixed at 16:28 so the next key moment is the evening golden window.
const NOW_MIN = 16 * 60 + 28; // 16:28

const TODAY_EVENTS = [
  { id: 'bm', name: '晨光蓝调', en: 'Blue Hour', icon: 'moon',    t: '04:42', min: 282, kind: 'blue' },
  { id: 'sr', name: '日出',     en: 'Sunrise',   icon: 'sunrise', t: '05:18', min: 318, kind: 'sun' },
  { id: 'gm', name: '晨光黄金时刻', en: 'Golden Hour', icon: 'sun', t: '05:18 – 06:02', min: 340, kind: 'gold' },
  { id: 'ge', name: '昏光黄金时刻', en: 'Golden Hour', icon: 'sun', t: '17:58 – 18:42', min: 1078, kind: 'gold' },
  { id: 'ss', name: '日落',     en: 'Sunset',    icon: 'sunset',  t: '18:42', min: 1122, kind: 'sun' },
  { id: 'be', name: '昏光蓝调', en: 'Blue Hour', icon: 'moon',    t: '18:42 – 19:14', min: 1122, kind: 'blue' },
];

// The hero — next key moment
const HERO = {
  label: '日落',
  en: 'Sunset',
  time: '18:42',
  targetMin: 1122,        // 18:42
  rating: 4,
  phase: 'goldenEve',
};

// Layered cloud + visibility supporting the score
const WEATHER = {
  high: 58,   // high cirrus — good, can be lit
  mid: 22,
  low: 12,    // low thick cloud — bad, blocks horizon
  visibility: 24,  // km
  temp: 21,
  wind: 9,
};

const FORECAST = [
  { id: 0, label: '今天', date: '5/29', dow: '周四', sr: '05:18', ss: '18:42', rating: 4, phase: 'goldenEve' },
  { id: 1, label: '明天', date: '5/30', dow: '周五', sr: '05:17', ss: '18:43', rating: 3, phase: 'goldenEve' },
  { id: 2, label: '周六', date: '5/31', dow: '周六', sr: '05:17', ss: '18:44', rating: 5, phase: 'goldenEve' },
  { id: 3, label: '周日', date: '6/1',  dow: '周日', sr: '05:16', ss: '18:44', rating: 2, phase: 'overcast' },
  { id: 4, label: '周一', date: '6/2',  dow: '周一', sr: '05:16', ss: '18:45', rating: 3, phase: 'goldenEve' },
  { id: 5, label: '周二', date: '6/3',  dow: '周二', sr: '05:15', ss: '18:46', rating: 4, phase: 'goldenEve' },
  { id: 6, label: '周三', date: '6/4',  dow: '周三', sr: '05:15', ss: '18:47', rating: 2, phase: 'overcast' },
];

const LOCATIONS = [
  { id: 'cur', name: '朝阳区', region: '北京', current: true,  rating: 4, next: '日落', count: '02:13', phase: 'goldenEve' },
  { id: 'zjk', name: '草原天路', region: '张家口 · 河北', rating: 5, next: '日落', count: '02:14', phase: 'goldenEve' },
  { id: 'qd',  name: '燕儿岛', region: '青岛 · 山东', rating: 3, next: '日出', count: '12:50', phase: 'blueMorn' },
  { id: 'dali', name: '洱海', region: '大理 · 云南', rating: 4, next: '日落', count: '02:31', phase: 'goldenEve' },
];

const SEARCH_RESULTS = [
  { id: 's1', name: '茶卡盐湖', region: '海西 · 青海' },
  { id: 's2', name: '黄山', region: '黄山 · 安徽' },
  { id: 's3', name: '元阳梯田', region: '红河 · 云南' },
];

window.ASTRO = {
  ADVICE, NOW_MIN, TODAY_EVENTS, HERO, WEATHER, FORECAST, LOCATIONS, SEARCH_RESULTS,
};
