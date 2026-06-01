// onboarding.jsx — 3-step intro: value → location permission → notifications.

function Onboarding({ t, onDone }) {
  const [step, setStep] = React.useState(0);
  const next = () => (step < 2 ? setStep(step + 1) : onDone());

  return (
    <div style={{ position: 'absolute', inset: 0, overflow: 'hidden' }}>
      <SkyScene phase="goldenEve" skin={t.skin} radius={0} style={{ height: '100%' }}>
        <div style={{ height: '100%', display: 'flex', flexDirection: 'column',
                      padding: `${t.padTop + 8}px 30px 40px` }}>
          {step === 0 && <OnbValue t={t}/>}
          {step === 1 && <OnbPermission t={t}
            icon="pin" title="开启定位"
            body="用于计算你所在位置的日出、日落与黄金时刻。时刻完全本地计算，无网络也能查看。"
            primary="允许使用定位" secondary={null}/>}
          {step === 2 && <OnbPermission t={t}
            icon="bell" title="高分时提醒你"
            body="只有当某场日出 / 日落预测为高分（如 ★★★★ 以上）时才推送，绝不打扰。"
            primary="开启通知" secondary="以后再说"/>}

          {/* progress dots + cta */}
          <div style={{ marginTop: 'auto' }}>
            <div style={{ display: 'flex', justifyContent: 'center', gap: 7, marginBottom: 22 }}>
              {[0,1,2].map(i => (
                <span key={i} style={{ width: i === step ? 22 : 7, height: 7, borderRadius: 4,
                  background: i === step ? '#fff' : 'rgba(255,255,255,0.4)', transition: 'all .25s' }}/>
              ))}
            </div>
            <button onClick={next} style={{ width: '100%', padding: '15px', borderRadius: 16,
              border: 0, cursor: 'pointer', background: '#fff', color: '#1a2240',
              fontSize: 16, fontWeight: 700, letterSpacing: 0.2 }}>
              {step === 0 ? '开始' : step === 1 ? '允许使用定位' : '开启通知'}
            </button>
            {step === 2 && (
              <button onClick={onDone} style={{ width: '100%', padding: '13px', marginTop: 8,
                border: 0, background: 'transparent', color: 'rgba(255,255,255,0.85)',
                fontSize: 14.5, fontWeight: 600, cursor: 'pointer' }}>以后再说</button>
            )}
          </div>
        </div>
      </SkyScene>
    </div>
  );
}

function OnbValue({ t }) {
  return (
    <div style={{ flex: 1, display: 'flex', flexDirection: 'column', justifyContent: 'center' }}>
      <div style={{ display: 'inline-flex', alignItems: 'center', gap: 7, alignSelf: 'flex-start',
                    padding: '7px 14px', borderRadius: 100, background: 'rgba(0,0,0,0.22)',
                    backdropFilter: 'blur(8px)', WebkitBackdropFilter: 'blur(8px)', marginBottom: 22 }}>
        <GIcon name="spark" size={16} color="#ffd98a"/>
        <span style={{ fontSize: 13, color: '#fff', fontWeight: 600 }}>天时 · GoldenHour</span>
      </div>
      <h1 style={{ fontFamily: t.display, fontSize: 40, fontWeight: 800, color: '#fff',
                   margin: 0, lineHeight: 1.12, letterSpacing: -1,
                   textShadow: '0 2px 24px rgba(0,0,0,0.3)' }}>
        别白跑，<br/>也别错过好光。
      </h1>
      <p style={{ fontSize: 16, color: 'rgba(255,255,255,0.88)', marginTop: 18, lineHeight: 1.6,
                  fontWeight: 500, textWrap: 'pretty', maxWidth: 300 }}>
        不只告诉你日出日落的时间——还结合云层与能见度，预测这场光线<b>值不值得专程跑一趟</b>。
      </p>
      <div style={{ marginTop: 26, display: 'flex', gap: 22 }}>
        {[['sunset','黄金时刻'],['spark','火烧云预测'],['calendar','7 天预报']].map(([ic, lb]) => (
          <div key={lb} style={{ display: 'flex', flexDirection: 'column', gap: 7 }}>
            <GIcon name={ic} size={22} color="#ffd98a"/>
            <span style={{ fontSize: 12.5, color: 'rgba(255,255,255,0.85)', fontWeight: 600 }}>{lb}</span>
          </div>
        ))}
      </div>
    </div>
  );
}

function OnbPermission({ t, icon, title, body }) {
  return (
    <div style={{ flex: 1, display: 'flex', flexDirection: 'column', justifyContent: 'center',
                  textAlign: 'center', alignItems: 'center' }}>
      <div style={{ width: 86, height: 86, borderRadius: 28, display: 'grid', placeItems: 'center',
                    background: 'rgba(255,255,255,0.16)', backdropFilter: 'blur(10px)',
                    WebkitBackdropFilter: 'blur(10px)', color: '#fff', marginBottom: 28,
                    boxShadow: '0 8px 30px rgba(0,0,0,0.2)' }}>
        <GIcon name={icon} size={42} stroke={1.6}/>
      </div>
      <h2 style={{ fontFamily: t.display, fontSize: 28, fontWeight: 700, color: '#fff', margin: 0,
                   letterSpacing: -0.6, textShadow: '0 2px 16px rgba(0,0,0,0.3)' }}>{title}</h2>
      <p style={{ fontSize: 15.5, color: 'rgba(255,255,255,0.88)', marginTop: 14, lineHeight: 1.6,
                  fontWeight: 500, textWrap: 'pretty', maxWidth: 290 }}>{body}</p>
    </div>
  );
}

window.Onboarding = Onboarding;
