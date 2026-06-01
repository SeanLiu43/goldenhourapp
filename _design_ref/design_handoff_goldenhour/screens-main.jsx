// screens-main.jsx — Today home + Forecast. The Today hero is the showpiece.

// time formatting (handles "HH:MM" and "HH:MM – HH:MM")
function fmtOne(hhmm, is12) {
  if (!is12) return hhmm;
  let [h, m] = hhmm.split(':').map(Number);
  const ap = h >= 12 ? 'PM' : 'AM';
  h = h % 12; if (h === 0) h = 12;
  return `${h}:${String(m).padStart(2, '0')} ${ap}`;
}
function fmtTime(str, is12) {
  if (str.includes('–')) return str.split('–').map(s => fmtOne(s.trim(), is12)).join(' – ');
  return fmtOne(str, is12);
}

// ─── header shared by tabbed screens ────────────────────────────────
function PageHeader({ t, kicker, title, right }) {
  return (
    <div style={{ padding: `${t.padTop}px 22px 4px` }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-end' }}>
        <div>
          {kicker && <div style={{ fontSize: 12.5, color: t.muted, letterSpacing: 0.6,
                          textTransform: 'uppercase', fontWeight: 600 }}>{kicker}</div>}
          <h1 style={{ fontFamily: t.display, fontSize: 34 * t.fs, fontWeight: 700,
                       margin: '5px 0 0', color: t.text, letterSpacing: -0.8 }}>{title}</h1>
        </div>
        {right}
      </div>
    </div>
  );
}

// ─── TODAY ───────────────────────────────────────────────────────────
function ScreenToday({ t, nav, scenario }) {
  const A = window.ASTRO;
  const polar = scenario === 'polarDay' || scenario === 'polarNight';

  // live countdown
  const [rem, setRem] = React.useState(2 * 3600 + 13 * 60 + 40);
  React.useEffect(() => {
    const id = setInterval(() => setRem(r => (r > 0 ? r - 1 : 0)), 1000);
    return () => clearInterval(id);
  }, []);
  const hh = String(Math.floor(rem / 3600)).padStart(2, '0');
  const mm = String(Math.floor((rem % 3600) / 60)).padStart(2, '0');
  const ss = String(rem % 60).padStart(2, '0');

  const locName = scenario === 'denied' ? '定位未开启' : '北京 · 朝阳区';

  return (
    <div style={{ paddingBottom: 116 }}>
      {/* location switcher */}
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between',
                    padding: `${t.padTop}px 20px 12px` }}>
        <button onClick={() => nav('locations')} style={{
          display: 'flex', alignItems: 'center', gap: 7, background: 'transparent',
          border: 0, color: t.text, cursor: 'pointer', padding: 0 }}>
          <GIcon name="pin" size={18} color={t.accent}/>
          <span style={{ fontSize: 17, fontWeight: 600, letterSpacing: -0.3 }}>{locName}</span>
          <GIcon name="chevron" size={15} color={t.faint} stroke={2.4}/>
        </button>
        <div style={{ fontSize: 13.5, color: t.muted, fontWeight: 500 }}>5月29日 周四</div>
      </div>

      {/* HERO */}
      {scenario === 'denied' ? (
        <DeniedHero t={t} nav={nav}/>
      ) : polar ? (
        <PolarHero t={t} night={scenario === 'polarNight'}/>
      ) : (
        <div style={{ margin: '0 16px' }}>
          <SkyScene phase={t.scenarioPhase || A.HERO.phase} skin={t.skin} radius={26}
                    style={{ minHeight: 392 }}>
            <div style={{ minHeight: 392, boxSizing: 'border-box', display: 'flex',
                          flexDirection: 'column',
                          justifyContent: 'space-between', padding: '20px 22px 20px', gap: 18 }}>
              {/* top: next-moment chip */}
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
                <div style={{ display: 'inline-flex', alignItems: 'center', gap: 7,
                              padding: '7px 13px', borderRadius: 100,
                              background: 'rgba(0,0,0,0.22)', backdropFilter: 'blur(8px)',
                              WebkitBackdropFilter: 'blur(8px)' }}>
                  <GIcon name="sunset" size={16} color="#fff"/>
                  <span style={{ fontSize: 13, color: '#fff', fontWeight: 600, letterSpacing: 0.2 }}>
                    下一刻 · {A.HERO.label}
                  </span>
                </div>
                <div style={{ textAlign: 'right' }}>
                  <div style={{ fontFamily: t.display, fontSize: 22, fontWeight: 700,
                                color: '#fff', letterSpacing: -0.5,
                                textShadow: '0 1px 12px rgba(0,0,0,0.35)' }}>
                    {fmtTime(A.HERO.time, t.is12)}
                  </div>
                </div>
              </div>

              {/* center: countdown */}
              <div style={{ textAlign: 'center', marginTop: -8 }}>
                <div style={{ fontSize: 12.5, color: 'rgba(255,255,255,0.82)', fontWeight: 600,
                              letterSpacing: 1.4, textTransform: 'uppercase',
                              textShadow: '0 1px 8px rgba(0,0,0,0.3)' }}>
                  距日落还有
                </div>
                <div style={{ fontFamily: t.display, fontVariantNumeric: 'tabular-nums',
                              fontSize: 62 * t.fs, fontWeight: 700, color: '#fff',
                              letterSpacing: -2.5, lineHeight: 1.04, marginTop: 4,
                              textShadow: '0 2px 20px rgba(0,0,0,0.32)' }}>
                  {hh}<span style={{ opacity: 0.62 }}>:</span>{mm}<span style={{ opacity: 0.62 }}>:</span>{ss}
                </div>
              </div>

              {/* bottom: rating + advice on scrim */}
              <div style={{ background: 'rgba(0,0,0,0.26)', backdropFilter: 'blur(10px)',
                            WebkitBackdropFilter: 'blur(10px)', borderRadius: 18,
                            padding: '13px 15px', display: 'flex', alignItems: 'center', gap: 13 }}>
                <div style={{ flexShrink: 0 }}>
                  <Rating value={A.HERO.rating} style={t.ratingStyle} size={17} color="#ffd27a"/>
                </div>
                <div style={{ width: 1, height: 28, background: 'rgba(255,255,255,0.22)' }}/>
                <div style={{ fontSize: 13.5, color: '#fff', lineHeight: 1.35, fontWeight: 500,
                              textWrap: 'pretty' }}>
                  {A.ADVICE[A.HERO.rating]}
                </div>
              </div>
            </div>
          </SkyScene>
        </div>
      )}

      {/* today timeline */}
      {!polar && scenario !== 'denied' && (
        <>
          <SubHead t={t} label="今日时刻"/>
          <div style={{ margin: '0 16px', background: t.card, border: `0.5px solid ${t.cardBorder}`,
                        borderRadius: 22, padding: '6px 0' }}>
            {A.TODAY_EVENTS.map((e, i) => {
              const passed = e.min < A.NOW_MIN && !e.t.includes('–');
              const isNext = e.id === 'ge';
              return (
                <div key={e.id} style={{ display: 'flex', alignItems: 'center', gap: 14,
                              padding: '13px 18px', position: 'relative',
                              borderBottom: i < A.TODAY_EVENTS.length - 1 ? `0.5px solid ${t.cardBorder}` : 0 }}>
                  <div style={{ width: 34, height: 34, borderRadius: 10, flexShrink: 0,
                                display: 'grid', placeItems: 'center',
                                background: e.kind === 'gold' ? 'rgba(245,184,96,0.16)'
                                          : e.kind === 'blue' ? 'rgba(120,140,220,0.16)'
                                          : 'rgba(255,255,255,0.07)',
                                color: e.kind === 'gold' ? t.gold
                                      : e.kind === 'blue' ? '#9fb0e8' : t.text }}>
                    <GIcon name={e.icon} size={19}/>
                  </div>
                  <div style={{ flex: 1, opacity: passed ? 0.45 : 1 }}>
                    <div style={{ fontSize: 15.5, color: t.text, fontWeight: 600,
                                  letterSpacing: -0.2 }}>{e.name}</div>
                    <div style={{ fontSize: 12, color: t.muted, marginTop: 1 }}>{e.en}</div>
                  </div>
                  {isNext && <span style={{ fontSize: 10.5, fontWeight: 700, color: t.accent,
                                  background: t.accentSoft, padding: '3px 8px', borderRadius: 100,
                                  letterSpacing: 0.4 }}>即将开始</span>}
                  <div style={{ fontFamily: t.display, fontSize: 15, color: t.text, fontWeight: 600,
                                fontVariantNumeric: 'tabular-nums', opacity: passed ? 0.5 : 1,
                                letterSpacing: -0.2 }}>{fmtTime(e.t, t.is12)}</div>
                </div>
              );
            })}
          </div>

          {/* weather summary supporting the score */}
          <SubHead t={t} label="天气摘要" trailing="支撑评分"/>
          <WeatherCard t={t} scenario={scenario}/>
        </>
      )}
    </div>
  );
}

function WeatherCard({ t, scenario }) {
  const W = window.ASTRO.WEATHER;
  if (scenario === 'loading') {
    return (
      <div style={{ margin: '0 16px', background: t.card, border: `0.5px solid ${t.cardBorder}`,
                    borderRadius: 22, padding: '26px 18px', textAlign: 'center' }}>
        <div className="gh-pulse" style={{ display: 'inline-flex', gap: 6, marginBottom: 12 }}>
          {[0,1,2].map(i => <span key={i} style={{ width: 8, height: 8, borderRadius: 4,
            background: t.accent, animationDelay: `${i*0.15}s` }} className="gh-dot"/>)}
        </div>
        <div style={{ fontSize: 14, color: t.muted }}>正在获取天气数据…</div>
        <div style={{ fontSize: 12, color: t.faint, marginTop: 4 }}>时刻已离线算出，评分需联网刷新</div>
      </div>
    );
  }
  if (scenario === 'failed') {
    return (
      <div style={{ margin: '0 16px', background: t.card, border: `0.5px solid ${t.cardBorder}`,
                    borderRadius: 22, padding: '22px 18px', display: 'flex', gap: 14,
                    alignItems: 'center' }}>
        <div style={{ width: 40, height: 40, borderRadius: 12, flexShrink: 0, display: 'grid',
                      placeItems: 'center', background: 'rgba(220,150,90,0.16)', color: '#e0a35c' }}>
          <GIcon name="warn" size={22}/>
        </div>
        <div style={{ flex: 1 }}>
          <div style={{ fontSize: 14.5, color: t.text, fontWeight: 600 }}>天气加载失败</div>
          <div style={{ fontSize: 12.5, color: t.muted, marginTop: 2 }}>无网络连接 · 时刻仍可离线查看</div>
        </div>
        <button style={{ background: t.accentSoft, color: t.accent, border: 0, borderRadius: 100,
                         padding: '8px 14px', fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>
          重试
        </button>
      </div>
    );
  }
  const layers = [
    { k: '高空云', v: W.high, good: true,  note: '可被染红 · 加分' },
    { k: '中空云', v: W.mid,  good: null,  note: '影响有限' },
    { k: '低空云', v: W.low,  good: false, note: '遮挡地平线 · 减分' },
  ];
  return (
    <div style={{ margin: '0 16px', background: t.card, border: `0.5px solid ${t.cardBorder}`,
                  borderRadius: 22, padding: '16px 18px' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 13 }}>
        {layers.map(l => (
          <div key={l.k} style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
            <div style={{ width: 52, fontSize: 13, color: t.text, fontWeight: 600 }}>{l.k}</div>
            <div style={{ flex: 1, height: 7, borderRadius: 4, background: 'rgba(255,255,255,0.08)',
                          overflow: 'hidden' }}>
              <div style={{ width: `${l.v}%`, height: '100%', borderRadius: 4,
                background: l.good === true ? t.gold : l.good === false ? '#8b94a3' : '#b9a07a' }}/>
            </div>
            <div style={{ width: 34, textAlign: 'right', fontSize: 13, color: t.text,
                          fontVariantNumeric: 'tabular-nums', fontWeight: 600 }}>{l.v}%</div>
          </div>
        ))}
      </div>
      <div style={{ height: 0.5, background: t.cardBorder, margin: '15px 0 13px' }}/>
      <div style={{ display: 'flex', justifyContent: 'space-between' }}>
        {[
          { icon: 'eye', label: '能见度', val: `${W.visibility} km` },
          { icon: 'wind', label: '风速', val: `${W.wind} km/h` },
          { icon: 'sun', label: '气温', val: `${W.temp}°` },
        ].map(m => (
          <div key={m.label} style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
            <GIcon name={m.icon} size={17} color={t.muted}/>
            <div>
              <div style={{ fontSize: 14, color: t.text, fontWeight: 600,
                            fontVariantNumeric: 'tabular-nums' }}>{m.val}</div>
              <div style={{ fontSize: 10.5, color: t.faint }}>{m.label}</div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}

// ─── special heroes ──────────────────────────────────────────────────
function DeniedHero({ t, nav }) {
  return (
    <div style={{ margin: '0 16px' }}>
      <SkyScene phase="night" skin={t.skin} radius={26} showSun={false} style={{ height: 300 }}>
        <div style={{ height: '100%', display: 'flex', flexDirection: 'column',
                      alignItems: 'center', justifyContent: 'center', textAlign: 'center',
                      padding: '0 32px' }}>
          <div style={{ width: 56, height: 56, borderRadius: 18, display: 'grid', placeItems: 'center',
                        background: 'rgba(255,255,255,0.1)', color: '#fff', marginBottom: 16 }}>
            <GIcon name="pin" size={28}/>
          </div>
          <div style={{ fontFamily: t.display, fontSize: 21, fontWeight: 700, color: '#fff',
                        letterSpacing: -0.4 }}>定位权限已关闭</div>
          <div style={{ fontSize: 13.5, color: 'rgba(255,255,255,0.72)', marginTop: 8,
                        lineHeight: 1.5, textWrap: 'pretty' }}>
            开启定位后即可显示当前位置的日出日落与光线评分，也可手动搜索添加地点。
          </div>
          <button onClick={() => nav('locations')} style={{
            marginTop: 20, background: '#fff', color: '#16203f', border: 0, borderRadius: 100,
            padding: '11px 22px', fontSize: 14.5, fontWeight: 700, cursor: 'pointer' }}>
            手动添加地点
          </button>
        </div>
      </SkyScene>
    </div>
  );
}

function PolarHero({ t, night }) {
  return (
    <div style={{ margin: '0 16px' }}>
      <SkyScene phase={night ? 'night' : 'day'} skin={t.skin} radius={26}
                showSun={!night} style={{ height: 300 }}>
        <div style={{ height: '100%', display: 'flex', flexDirection: 'column',
                      alignItems: 'center', justifyContent: 'center', textAlign: 'center',
                      padding: '0 32px' }}>
          <div style={{ fontFamily: t.display, fontSize: 26, fontWeight: 700,
                        color: night ? '#fff' : '#16203f', letterSpacing: -0.5 }}>
            {night ? '极夜' : '极昼'}
          </div>
          <div style={{ fontSize: 14, color: night ? 'rgba(255,255,255,0.78)' : 'rgba(20,30,60,0.7)',
                        marginTop: 10, lineHeight: 1.5, textWrap: 'pretty' }}>
            {night
              ? '当前纬度今日太阳不会升起，没有日出与日落时刻。蓝调微光预计出现在正午前后。'
              : '当前纬度今日太阳不会落下，全天有光。黄金时刻会贴着地平线长时间停留。'}
          </div>
        </div>
      </SkyScene>
    </div>
  );
}

// ─── FORECAST ──────────────────────────────────────────────────────────
function ScreenForecast({ t, nav }) {
  const A = window.ASTRO;
  const best = Math.max(...A.FORECAST.map(d => d.rating));
  return (
    <div style={{ paddingBottom: 116 }}>
      <PageHeader t={t} kicker="未来 7 天" title="预报"/>
      <div style={{ padding: '4px 22px 14px', fontSize: 13.5, color: t.muted, lineHeight: 1.5 }}>
        提前规划出片日 — 评分越高越值得专程前往。
      </div>
      <div style={{ margin: '0 16px', display: 'flex', flexDirection: 'column', gap: 9 }}>
        {A.FORECAST.map(d => {
          const isBest = d.rating === best;
          return (
            <button key={d.id} onClick={() => nav('dayDetail', d.id)} style={{
              textAlign: 'left', cursor: 'pointer', border: 0, padding: 0,
              borderRadius: 18, overflow: 'hidden', position: 'relative',
              background: isBest ? 'transparent' : t.card,
              boxShadow: isBest ? `0 0 0 1px ${t.gold}55` : `inset 0 0 0 0.5px ${t.cardBorder}` }}>
              {isBest && (
                <div style={{ position: 'absolute', inset: 0 }}>
                  <SkyScene phase={d.phase} skin={t.skin} radius={18} showSun={false}
                            style={{ height: '100%' }}/>
                  <div style={{ position: 'absolute', inset: 0, background: 'rgba(10,12,24,0.34)' }}/>
                </div>
              )}
              <div style={{ position: 'relative', display: 'flex', alignItems: 'center',
                            padding: '15px 17px', gap: 12 }}>
                <div style={{ width: 50 }}>
                  <div style={{ fontSize: 15.5, fontWeight: 700, color: isBest ? '#fff' : t.text,
                                letterSpacing: -0.2 }}>{d.label}</div>
                  <div style={{ fontSize: 11.5, color: isBest ? 'rgba(255,255,255,0.7)' : t.muted,
                                marginTop: 1, fontVariantNumeric: 'tabular-nums' }}>{d.date}</div>
                </div>
                <div style={{ flex: 1, display: 'flex', gap: 16 }}>
                  {[['sunrise', d.sr], ['sunset', d.ss]].map(([ic, val]) => (
                    <div key={ic} style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
                      <GIcon name={ic} size={16} color={isBest ? 'rgba(255,255,255,0.85)' : t.muted}/>
                      <span style={{ fontSize: 13.5, color: isBest ? '#fff' : t.text,
                                     fontVariantNumeric: 'tabular-nums', fontWeight: 600,
                                     fontFamily: t.display }}>{fmtTime(val, t.is12)}</span>
                    </div>
                  ))}
                </div>
                <Rating value={d.rating} style={t.ratingStyle} size={14}
                        color={isBest ? '#ffd98a' : undefined}/>
                {isBest && <span style={{ position: 'absolute', top: 10, right: 14, fontSize: 10,
                              fontWeight: 700, color: '#16203f', background: '#ffd98a',
                              padding: '2px 7px', borderRadius: 100, letterSpacing: 0.3 }}>最佳</span>}
              </div>
            </button>
          );
        })}
      </div>
      <div style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '18px 26px',
                    color: t.faint, fontSize: 12 }}>
        <GIcon name="info" size={14}/>
        <span>评分基于云层分布与能见度预测，越临近越准确。</span>
      </div>
    </div>
  );
}

function SubHead({ t, label, trailing }) {
  return (
    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline',
                  padding: '24px 24px 11px' }}>
      <div style={{ fontSize: 13, color: t.muted, letterSpacing: 0.6, textTransform: 'uppercase',
                    fontWeight: 700 }}>{label}</div>
      {trailing && <div style={{ fontSize: 11.5, color: t.faint, letterSpacing: 0.3 }}>{trailing}</div>}
    </div>
  );
}

Object.assign(window, { ScreenToday, ScreenForecast, fmtTime, PageHeader, SubHead, WeatherCard });
