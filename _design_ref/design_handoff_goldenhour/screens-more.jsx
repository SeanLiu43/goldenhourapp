// screens-more.jsx — Locations, Location/Day detail, Settings.

// ─── LOCATIONS ─────────────────────────────────────────────────────────
function ScreenLocations({ t, nav, emptyFavs }) {
  const A = window.ASTRO;
  const cur = A.LOCATIONS.find(l => l.current);
  const favs = emptyFavs ? [] : A.LOCATIONS.filter(l => !l.current);
  return (
    <div style={{ paddingBottom: 116 }}>
      <PageHeader t={t} kicker="多地点" title="地点"/>

      {/* search */}
      <div style={{ margin: '14px 16px 0' }}>
        <button onClick={() => nav('search')} style={{
          width: '100%', display: 'flex', alignItems: 'center', gap: 10, cursor: 'pointer',
          padding: '12px 14px', background: t.card, border: `0.5px solid ${t.cardBorder}`,
          borderRadius: 14, color: t.muted, textAlign: 'left' }}>
          <GIcon name="search" size={18} color={t.faint}/>
          <span style={{ fontSize: 15 }}>搜索城市 / 地点添加</span>
        </button>
      </div>

      <SubHead t={t} label="当前位置"/>
      <div style={{ margin: '0 16px' }}>
        <LocationCard t={t} loc={cur} onClick={() => nav('today')}/>
      </div>

      <SubHead t={t} label="收藏地点" trailing={emptyFavs ? '' : `${favs.length} 个`}/>
      {emptyFavs ? (
        <div style={{ margin: '0 16px', padding: '34px 24px', textAlign: 'center',
                      background: t.card, border: `0.5px dashed ${t.cardBorder}`, borderRadius: 22 }}>
          <div style={{ width: 50, height: 50, borderRadius: 16, margin: '0 auto 14px',
                        display: 'grid', placeItems: 'center', background: t.accentSoft,
                        color: t.accent }}>
            <GIcon name="plus" size={26}/>
          </div>
          <div style={{ fontSize: 15.5, color: t.text, fontWeight: 600 }}>还没有收藏地点</div>
          <div style={{ fontSize: 13, color: t.muted, marginTop: 5, lineHeight: 1.5,
                        textWrap: 'pretty' }}>
            添加常去的拍摄点或旅行目的地，提前掌握每天的光线评分。
          </div>
          <button onClick={() => nav('search')} style={{
            marginTop: 16, background: t.accent, color: '#fff', border: 0, borderRadius: 100,
            padding: '10px 20px', fontSize: 14, fontWeight: 700, cursor: 'pointer' }}>
            搜索地点
          </button>
        </div>
      ) : (
        <div style={{ margin: '0 16px', display: 'flex', flexDirection: 'column', gap: 9 }}>
          {favs.map(l => <LocationCard key={l.id} t={t} loc={l} onClick={() => nav('locationDetail', l.id)}/>)}
        </div>
      )}
    </div>
  );
}

function LocationCard({ t, loc, onClick }) {
  return (
    <button onClick={onClick} style={{
      width: '100%', textAlign: 'left', cursor: 'pointer', border: 0, padding: 0,
      borderRadius: 18, overflow: 'hidden', position: 'relative', display: 'block',
      boxShadow: `inset 0 0 0 0.5px ${t.cardBorder}` }}>
      <div style={{ position: 'absolute', inset: 0 }}>
        <SkyScene phase={loc.phase} skin={t.skin} radius={18} showSun={false} style={{ height: '100%' }}/>
        <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(90deg, rgba(8,10,20,0.62), rgba(8,10,20,0.32))' }}/>
      </div>
      <div style={{ position: 'relative', padding: '15px 17px', display: 'flex',
                    alignItems: 'center', gap: 12 }}>
        <div style={{ flex: 1 }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
            {loc.current && <GIcon name="crosshair" size={15} color="#ffd98a"/>}
            <span style={{ fontSize: 16.5, fontWeight: 700, color: '#fff', letterSpacing: -0.3 }}>
              {loc.name}
            </span>
          </div>
          <div style={{ fontSize: 12.5, color: 'rgba(255,255,255,0.74)', marginTop: 2 }}>{loc.region}</div>
        </div>
        <div style={{ textAlign: 'right' }}>
          <Rating value={loc.rating} style={t.ratingStyle} size={13} color="#ffd98a"/>
          <div style={{ fontSize: 11.5, color: 'rgba(255,255,255,0.82)', marginTop: 5,
                        fontVariantNumeric: 'tabular-nums' }}>
            {loc.next} · {loc.count}
          </div>
        </div>
        <GIcon name="chevron" size={16} color="rgba(255,255,255,0.6)" stroke={2.2}/>
      </div>
    </button>
  );
}

// ─── SEARCH (add location) ───────────────────────────────────────────
function ScreenSearch({ t, nav }) {
  const A = window.ASTRO;
  return (
    <div style={{ paddingBottom: 40 }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 10, padding: `${t.padTop}px 16px 8px` }}>
        <div style={{ flex: 1, display: 'flex', alignItems: 'center', gap: 9, padding: '11px 13px',
                      background: t.card, border: `0.5px solid ${t.cardBorder}`, borderRadius: 12 }}>
          <GIcon name="search" size={18} color={t.faint}/>
          <span style={{ fontSize: 15, color: t.text }}>盐<span style={{
            display: 'inline-block', width: 1.5, height: 17, background: t.accent,
            marginLeft: 1, transform: 'translateY(3px)' }}/></span>
        </div>
        <button onClick={() => nav('locations')} style={{ background: 'transparent', border: 0,
          color: t.accent, fontSize: 15.5, fontWeight: 600, cursor: 'pointer' }}>取消</button>
      </div>
      <div style={{ padding: '14px 26px 8px', fontSize: 12.5, color: t.muted, letterSpacing: 0.5,
                    textTransform: 'uppercase', fontWeight: 700 }}>搜索结果</div>
      <div style={{ margin: '0 16px', background: t.card, border: `0.5px solid ${t.cardBorder}`,
                    borderRadius: 18, overflow: 'hidden' }}>
        {A.SEARCH_RESULTS.map((r, i) => (
          <button key={r.id} onClick={() => nav('locations')} style={{
            width: '100%', textAlign: 'left', cursor: 'pointer', background: 'transparent',
            border: 0, display: 'flex', alignItems: 'center', gap: 12, padding: '14px 18px',
            borderBottom: i < A.SEARCH_RESULTS.length - 1 ? `0.5px solid ${t.cardBorder}` : 0 }}>
            <GIcon name="pin" size={19} color={t.muted}/>
            <div style={{ flex: 1 }}>
              <div style={{ fontSize: 15.5, color: t.text, fontWeight: 600 }}>{r.name}</div>
              <div style={{ fontSize: 12.5, color: t.muted, marginTop: 1 }}>{r.region}</div>
            </div>
            <div style={{ width: 28, height: 28, borderRadius: 14, background: t.accentSoft,
                          color: t.accent, display: 'grid', placeItems: 'center' }}>
              <GIcon name="plus" size={17}/>
            </div>
          </button>
        ))}
      </div>
    </div>
  );
}

// ─── DETAIL (location or forecast day) ───────────────────────────────
function ScreenDetail({ t, nav, locId, dayId }) {
  const A = window.ASTRO;
  const loc = locId ? A.LOCATIONS.find(l => l.id === locId) : null;
  const day = (dayId != null) ? A.FORECAST.find(d => d.id === dayId) : null;
  const title = loc ? loc.name : (day ? `${day.label} ${day.date}` : '详情');
  const region = loc ? loc.region : '北京 · 朝阳区';
  const rating = loc ? loc.rating : (day ? day.rating : 4);
  const phase = loc ? loc.phase : (day ? day.phase : 'goldenEve');
  const ssTime = day ? day.ss : '18:42';

  return (
    <div style={{ paddingBottom: 60 }}>
      {/* hero with back */}
      <div style={{ margin: '0' }}>
        <SkyScene phase={phase} skin={t.skin} radius={0} style={{ minHeight: 348 }}>
          <div style={{ minHeight: 348, boxSizing: 'border-box', display: 'flex',
                        flexDirection: 'column',
                        justifyContent: 'space-between', padding: `${t.padTop - 8}px 20px 22px`, gap: 16 }}>
            <div style={{ display: 'flex', justifyContent: 'space-between' }}>
              <button onClick={() => nav(loc ? 'locations' : 'forecast')} style={{
                width: 38, height: 38, borderRadius: 19, border: 0, cursor: 'pointer',
                background: 'rgba(0,0,0,0.28)', backdropFilter: 'blur(8px)',
                WebkitBackdropFilter: 'blur(8px)', color: '#fff', display: 'grid', placeItems: 'center' }}>
                <GIcon name="back" size={20}/>
              </button>
              {loc && !loc.current && (
                <button style={{ height: 38, padding: '0 15px', borderRadius: 19, border: 0,
                  cursor: 'pointer', background: 'rgba(0,0,0,0.28)', backdropFilter: 'blur(8px)',
                  WebkitBackdropFilter: 'blur(8px)', color: '#fff', fontSize: 13.5, fontWeight: 600,
                  display: 'flex', alignItems: 'center', gap: 6 }}>
                  <GIcon name="bell" size={16}/> 提醒
                </button>
              )}
            </div>
            <div>
              <div style={{ fontFamily: t.display, fontSize: 30, fontWeight: 700, color: '#fff',
                            letterSpacing: -0.6, textShadow: '0 2px 16px rgba(0,0,0,0.3)' }}>{title}</div>
              <div style={{ fontSize: 13.5, color: 'rgba(255,255,255,0.8)', marginTop: 3 }}>{region}</div>
              <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginTop: 14,
                            background: 'rgba(0,0,0,0.26)', backdropFilter: 'blur(10px)',
                            WebkitBackdropFilter: 'blur(10px)', borderRadius: 16, padding: '12px 15px' }}>
                <Rating value={rating} style={t.ratingStyle} size={16} color="#ffd27a"/>
                <div style={{ width: 1, height: 26, background: 'rgba(255,255,255,0.22)' }}/>
                <div style={{ fontSize: 13, color: '#fff', fontWeight: 500, lineHeight: 1.35,
                              textWrap: 'pretty' }}>{A.ADVICE[rating]}</div>
              </div>
            </div>
          </div>
        </SkyScene>
      </div>

      {/* times */}
      <SubHead t={t} label={day ? '当天时刻' : '今日时刻'}/>
      <div style={{ margin: '0 16px', background: t.card, border: `0.5px solid ${t.cardBorder}`,
                    borderRadius: 22, padding: '6px 0' }}>
        {A.TODAY_EVENTS.map((e, i) => (
          <div key={e.id} style={{ display: 'flex', alignItems: 'center', gap: 14, padding: '12px 18px',
                        borderBottom: i < A.TODAY_EVENTS.length - 1 ? `0.5px solid ${t.cardBorder}` : 0 }}>
            <div style={{ width: 32, height: 32, borderRadius: 9, flexShrink: 0, display: 'grid',
                          placeItems: 'center',
                          background: e.kind === 'gold' ? 'rgba(245,184,96,0.16)'
                                    : e.kind === 'blue' ? 'rgba(120,140,220,0.16)' : 'rgba(255,255,255,0.07)',
                          color: e.kind === 'gold' ? t.gold : e.kind === 'blue' ? '#9fb0e8' : t.text }}>
              <GIcon name={e.icon} size={18}/>
            </div>
            <div style={{ flex: 1, fontSize: 15, color: t.text, fontWeight: 600 }}>{e.name}</div>
            <div style={{ fontFamily: t.display, fontSize: 15, color: t.text, fontWeight: 600,
                          fontVariantNumeric: 'tabular-nums' }}>{fmtTime(e.t, t.is12)}</div>
          </div>
        ))}
      </div>

      <SubHead t={t} label="天气摘要" trailing="支撑评分"/>
      <WeatherCard t={t} scenario="ok"/>

      {loc && !loc.current && (
        <div style={{ padding: '22px 16px 0' }}>
          <button style={{ width: '100%', padding: '14px', borderRadius: 16, border: 0,
            background: 'rgba(220,90,90,0.12)', color: '#e57373', fontSize: 15, fontWeight: 600,
            cursor: 'pointer' }}>移除此收藏地点</button>
        </div>
      )}
    </div>
  );
}

// ─── SETTINGS ──────────────────────────────────────────────────────────
function ScreenSettings({ t, nav, settings, setSettings }) {
  const s = settings;
  const set = (k, v) => setSettings({ ...s, [k]: v });
  const Row = ({ icon, label, detail, children, last, onClick }) => (
    <div onClick={onClick} style={{ display: 'flex', alignItems: 'center', gap: 12,
                  padding: '13px 16px', cursor: onClick ? 'pointer' : 'default',
                  borderBottom: last ? 0 : `0.5px solid ${t.cardBorder}` }}>
      {icon && <div style={{ width: 30, height: 30, borderRadius: 8, flexShrink: 0, display: 'grid',
                    placeItems: 'center', background: t.accentSoft, color: t.accent }}>
        <GIcon name={icon} size={18}/></div>}
      <div style={{ flex: 1, fontSize: 15.5, color: t.text }}>{label}</div>
      {detail && <span style={{ fontSize: 14.5, color: t.muted, marginRight: 2 }}>{detail}</span>}
      {children}
    </div>
  );
  const Toggle = ({ on, onClick }) => (
    <button onClick={onClick} style={{ width: 50, height: 30, borderRadius: 15, border: 0,
      cursor: 'pointer', background: on ? t.accent : 'rgba(255,255,255,0.16)', position: 'relative',
      transition: 'background .2s', flexShrink: 0 }}>
      <span style={{ position: 'absolute', top: 3, left: on ? 23 : 3, width: 24, height: 24,
        borderRadius: 12, background: '#fff', transition: 'left .2s',
        boxShadow: '0 1px 3px rgba(0,0,0,0.3)' }}/>
    </button>
  );

  return (
    <div style={{ paddingBottom: 116 }}>
      <PageHeader t={t} kicker="偏好" title="设置"/>

      {/* notifications */}
      <SubHead t={t} label="推送提醒"/>
      <div style={{ margin: '0 16px', background: t.card, border: `0.5px solid ${t.cardBorder}`,
                    borderRadius: 18, overflow: 'hidden' }}>
        <Row icon="bell" label="高分时提醒">
          <Toggle on={s.notify} onClick={() => set('notify', !s.notify)}/>
        </Row>
        <div style={{ padding: '14px 18px', opacity: s.notify ? 1 : 0.4,
                      pointerEvents: s.notify ? 'auto' : 'none',
                      borderBottom: `0.5px solid ${t.cardBorder}` }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center',
                        marginBottom: 12 }}>
            <span style={{ fontSize: 14.5, color: t.text }}>评分阈值</span>
            <Rating value={s.threshold} style="stars" size={15}/>
          </div>
          <input type="range" min="2" max="5" step="1" value={s.threshold}
                 onChange={e => set('threshold', +e.target.value)}
                 style={{ width: '100%', accentColor: t.accent }}/>
          <div style={{ fontSize: 12, color: t.muted, marginTop: 6 }}>
            仅当预测 ≥ {s.threshold} 星时推送，避免打扰。
          </div>
        </div>
        <Row label="提醒提前量" detail={`日落前 ${s.lead} 小时`} last
             onClick={() => set('lead', s.lead === 1 ? 2 : 1)}>
          <GIcon name="chevron" size={16} color={t.faint} stroke={2}/>
        </Row>
      </div>

      {/* format */}
      <SubHead t={t} label="格式与单位"/>
      <div style={{ margin: '0 16px', background: t.card, border: `0.5px solid ${t.cardBorder}`,
                    borderRadius: 18, overflow: 'hidden' }}>
        <Row label="时间格式">
          <Segmented t={t} value={s.fmt} options={[['24h','24 小时'],['12h','12 小时']]}
                     onChange={v => set('fmt', v)}/>
        </Row>
        <Row label="温度单位" last>
          <Segmented t={t} value={s.unit} options={[['c','°C'],['f','°F']]}
                     onChange={v => set('unit', v)}/>
        </Row>
      </div>

      {/* about */}
      <SubHead t={t} label="关于"/>
      <div style={{ margin: '0 16px', background: t.card, border: `0.5px solid ${t.cardBorder}`,
                    borderRadius: 18, overflow: 'hidden' }}>
        <Row icon="info" label="数据来源说明" onClick={() => {}}>
          <GIcon name="chevron" size={16} color={t.faint} stroke={2}/>
        </Row>
        <Row icon="feedback" label="反馈与建议" onClick={() => {}}>
          <GIcon name="chevron" size={16} color={t.faint} stroke={2}/>
        </Row>
        <Row icon="spark" label="关于 天时" detail="v1.0" last onClick={() => {}}>
          <GIcon name="chevron" size={16} color={t.faint} stroke={2}/>
        </Row>
      </div>

      <div style={{ textAlign: 'center', padding: '22px', fontSize: 12, color: t.faint,
                    lineHeight: 1.6 }}>
        天文时刻本地计算 · 完全免费 · 无广告无内购<br/>
        天气数据来自 Open-Meteo
      </div>
    </div>
  );
}

function Segmented({ t, value, options, onChange }) {
  return (
    <div style={{ display: 'flex', background: 'rgba(255,255,255,0.08)', borderRadius: 9,
                  padding: 2, gap: 2 }}>
      {options.map(([v, label]) => (
        <button key={v} onClick={() => onChange(v)} style={{
          border: 0, cursor: 'pointer', padding: '6px 12px', borderRadius: 7, fontSize: 13,
          fontWeight: 600, background: value === v ? t.accent : 'transparent',
          color: value === v ? '#fff' : t.muted }}>{label}</button>
      ))}
    </div>
  );
}

Object.assign(window, { ScreenLocations, ScreenSearch, ScreenDetail, ScreenSettings });
