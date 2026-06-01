// app.jsx — 天时 / GoldenHour shell: theme, routing, tab bar, tweaks.

const TWEAK_DEFAULTS = /*EDITMODE-BEGIN*/{
  "accent": "#f5b860",
  "skin": "classic",
  "ratingStyle": "stars",
  "density": "regular",
  "is12": false,
  "fontScale": 1,
  "scenario": "normal"
}/*EDITMODE-END*/;

function buildTheme(tw) {
  const padTop = tw.density === 'compact' ? 50 : tw.density === 'comfy' ? 64 : 56;
  const a = tw.accent;
  const h = a.replace('#', '');
  const r = parseInt(h.substr(0,2),16), g = parseInt(h.substr(2,2),16), b = parseInt(h.substr(4,2),16);
  return {
    bg: '#080b15',
    card: 'rgba(255,255,255,0.052)',
    cardBorder: 'rgba(255,255,255,0.09)',
    text: '#f4f1ea',
    muted: 'rgba(244,241,234,0.56)',
    faint: 'rgba(244,241,234,0.34)',
    accent: a,
    accentSoft: `rgba(${r},${g},${b},0.16)`,
    gold: '#f5b860',
    display: '"SF Pro Display", -apple-system, system-ui, sans-serif',
    padTop,
    fs: tw.fontScale,
    is12: tw.is12,
    skin: tw.skin,
    ratingStyle: tw.ratingStyle,
    scenarioPhase: null,
  };
}

const TABS = [
  { id: 'today',     label: '今日', icon: 'sun' },
  { id: 'forecast',  label: '预报', icon: 'calendar' },
  { id: 'community', label: '社区', icon: 'spark' },
  { id: 'locations', label: '地点', icon: 'pin' },
  { id: 'settings',  label: '设置', icon: 'gear' },
];

function TabBar({ t, current, onChange }) {
  return (
    <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, zIndex: 40,
                  paddingBottom: 26, paddingTop: 8,
                  background: 'linear-gradient(180deg, rgba(8,11,21,0), rgba(8,11,21,0.86) 38%)',
                  backdropFilter: 'blur(20px)', WebkitBackdropFilter: 'blur(20px)',
                  display: 'flex', justifyContent: 'space-around', alignItems: 'flex-start' }}>
      {TABS.map(tab => {
        const active = current === tab.id;
        return (
          <button key={tab.id} onClick={() => onChange(tab.id)} style={{
            background: 'transparent', border: 0, padding: '4px 8px', cursor: 'pointer',
            display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4,
            color: active ? t.accent : t.muted, minWidth: 50 }}>
            <GIcon name={tab.icon} size={24} stroke={active ? 2 : 1.7}/>
            <span style={{ fontSize: 10, fontWeight: active ? 700 : 500, letterSpacing: 0.3 }}>
              {tab.label}
            </span>
          </button>
        );
      })}
    </div>
  );
}

function App() {
  const [tw, setTweak] = useTweaks(TWEAK_DEFAULTS);
  const t = buildTheme(tw);

  const [onboarded, setOnboarded] = React.useState(() => {
    try { return localStorage.getItem('gh_onboarded') === '1'; } catch (e) { return false; }
  });
  const [route, setRoute] = React.useState({ name: 'today', arg: null });
  const [settings, setSettings] = React.useState({
    notify: true, threshold: 4, lead: 1, fmt: '24h', unit: 'c',
  });

  // community posts (seeded from CommunityAPI; uploads prepend)
  const [posts, setPosts] = React.useState([]);
  React.useEffect(() => {
    let alive = true;
    CommunityAPI.fetchFeed().then(f => { if (alive) setPosts(f); });
    return () => { alive = false; };
  }, []);
  const addPost = async (data) => {
    const post = await CommunityAPI.uploadPost(data);
    setPosts(prev => [post, ...prev]);
  };
  const toggleLike = (id) => {
    setPosts(prev => prev.map(p => {
      if (p.id !== id) return p;
      const liked = !p.liked;
      CommunityAPI.like(id, liked);
      return { ...p, liked, likes: p.likes + (liked ? 1 : -1) };
    }));
  };

  // sync time format from settings into theme
  t.is12 = settings.fmt === '12h';

  const nav = (name, arg) => {
    if (name === 'postDetail') window.__ghPost = arg;
    setRoute({ name, arg: arg ?? null });
  };
  const finishOnboarding = () => {
    try { localStorage.setItem('gh_onboarded', '1'); } catch (e) {}
    setOnboarded(true);
  };

  const scenario = tw.scenario;
  // empty-favs scenario hides saved locations
  const emptyFavs = scenario === 'emptyFavs';
  const todayScenario =
    scenario === 'denied' ? 'denied' :
    scenario === 'loading' ? 'loading' :
    scenario === 'failed' ? 'failed' :
    scenario === 'polarDay' ? 'polarDay' :
    scenario === 'polarNight' ? 'polarNight' : 'normal';

  const tabFor = (name) => {
    if (name === 'locationDetail' || name === 'search') return 'locations';
    if (name === 'dayDetail') return 'forecast';
    if (name === 'compose' || name === 'postDetail') return 'community';
    return name;
  };

  let screen;
  switch (route.name) {
    case 'today':     screen = <ScreenToday t={t} nav={nav} scenario={todayScenario}/>; break;
    case 'forecast':  screen = <ScreenForecast t={t} nav={nav}/>; break;
    case 'community': screen = <ScreenCommunity t={t} nav={nav} posts={posts} onLike={toggleLike}/>; break;
    case 'compose':   screen = <ScreenCompose t={t} nav={nav} onPublish={addPost}/>; break;
    case 'postDetail': screen = <ScreenPostDetail t={t} nav={nav} posts={posts} onLike={toggleLike}/>; break;
    case 'locations': screen = <ScreenLocations t={t} nav={nav} emptyFavs={emptyFavs}/>; break;
    case 'search':    screen = <ScreenSearch t={t} nav={nav}/>; break;
    case 'locationDetail': screen = <ScreenDetail t={t} nav={nav} locId={route.arg}/>; break;
    case 'dayDetail': screen = <ScreenDetail t={t} nav={nav} dayId={route.arg}/>; break;
    case 'settings':  screen = <ScreenSettings t={t} nav={nav} settings={settings} setSettings={setSettings}/>; break;
    default:          screen = <ScreenToday t={t} nav={nav} scenario={todayScenario}/>;
  }

  const showTabs = !['search', 'locationDetail', 'dayDetail', 'compose', 'postDetail'].includes(route.name);

  return (
    <div style={{ minHeight: '100vh', display: 'flex', alignItems: 'center', justifyContent: 'center',
                  padding: '36px 20px', background: 'radial-gradient(at 50% 0%, #1a2038, #090b14)',
                  fontFamily: '-apple-system, system-ui, sans-serif' }}>
      <IOSDevice dark={true}>
        <div style={{ position: 'absolute', inset: 0, background: t.bg, overflow: 'hidden' }}>
          {!onboarded ? (
            <Onboarding t={t} onDone={finishOnboarding}/>
          ) : (
            <>
              <div key={route.name + (route.arg ?? '')}
                   style={{ position: 'absolute', inset: 0, overflowY: 'auto',
                            WebkitOverflowScrolling: 'touch' }}>
                {screen}
              </div>
              {showTabs && <TabBar t={t} current={tabFor(route.name)} onChange={nav}/>}
            </>
          )}
        </div>
      </IOSDevice>

      <TweaksPanel>
        <TweakSection label="天空 / Sky"/>
        <TweakRadio label="渐变调色板" value={tw.skin}
                    options={[{value:'classic',label:'经典'},{value:'peach',label:'桃霞'},{value:'cool',label:'冷调'}]}
                    onChange={v => setTweak('skin', v)}/>
        <TweakColor label="强调色" value={tw.accent}
                    options={['#f5b860', '#f08a5d', '#e0623c', '#7a8ad0', '#d4d0c8']}
                    onChange={v => setTweak('accent', v)}/>

        <TweakSection label="评分表达"/>
        <TweakRadio label="样式" value={tw.ratingStyle}
                    options={[{value:'stars',label:'星级'},{value:'bars',label:'色块'},{value:'score',label:'分数'}]}
                    onChange={v => setTweak('ratingStyle', v)}/>

        <TweakSection label="排版"/>
        <TweakRadio label="信息密度" value={tw.density}
                    options={[{value:'compact',label:'紧凑'},{value:'regular',label:'标准'},{value:'comfy',label:'宽松'}]}
                    onChange={v => setTweak('density', v)}/>
        <TweakSlider label="字号" min={0.9} max={1.15} step={0.05} value={tw.fontScale}
                     onChange={v => setTweak('fontScale', v)}/>

        <TweakSection label="演示状态"/>
        <TweakSelect label="场景" value={tw.scenario}
                     options={[{value:'normal',label:'正常'},{value:'loading',label:'天气加载中'},{value:'failed',label:'天气加载失败'},
                               {value:'denied',label:'定位被拒'},{value:'emptyFavs',label:'无收藏地点'},
                               {value:'polarDay',label:'极昼'},{value:'polarNight',label:'极夜'}]}
                     onChange={v => {
                       setTweak('scenario', v);
                       if (['loading','failed','denied','polarDay','polarNight'].includes(v)) nav('today');
                       if (v === 'emptyFavs') nav('locations');
                     }}/>

        <TweakSection label="跳转到屏幕"/>
        <TweakSelect label="屏幕" value={route.name}
                     options={[{value:'today',label:'今日 Today'},{value:'forecast',label:'预报 Forecast'},
                               {value:'community',label:'社区 Community'},{value:'compose',label:'发布作品'},
                               {value:'locations',label:'地点 Locations'},{value:'search',label:'搜索添加'},
                               {value:'locationDetail',label:'地点详情'},{value:'settings',label:'设置 Settings'}]}
                     onChange={v => nav(v, v === 'locationDetail' ? 'zjk' : null)}/>
        <TweakButton label={onboarded ? '重看引导流程' : '引导中'}
                     onClick={() => { try { localStorage.removeItem('gh_onboarded'); } catch(e){}
                                      setOnboarded(false); }}/>
      </TweaksPanel>
    </div>
  );
}

ReactDOM.createRoot(document.getElementById('root')).render(<App/>);
