// community.jsx — community feed, photo upload/compose, post detail.
// Server integration lives in CommunityAPI (bottom): set SERVER_BASE to go live.

// ─── Silhouette foregrounds so gradient "photos" read as real shots ──
const SILHOUETTES = {
  mountains: 'M0,100 L0,62 L14,46 L26,58 L40,34 L54,54 L66,40 L80,60 L92,48 L100,58 L100,100 Z',
  city:      'M0,100 L0,74 L8,74 L8,60 L16,60 L16,70 L24,70 L24,52 L32,52 L32,68 L44,68 L44,58 L52,58 L52,46 L60,46 L60,64 L72,64 L72,54 L80,54 L80,70 L90,70 L90,62 L100,62 L100,100 Z',
  lake:      'M0,100 L0,78 L100,78 L100,100 Z',
  trees:     'M0,100 L0,80 L8,80 L11,64 L14,80 L24,80 L28,60 L32,80 L46,80 L50,68 L54,80 L70,80 L74,58 L78,80 L100,80 L100,100 Z',
};

function PhotoTile({ post, t, radius = 0, height, fit = false }) {
  // user-uploaded real image
  if (post.image) {
    return (
      <div style={{ position: 'relative', width: '100%', height, borderRadius: radius,
                    overflow: 'hidden', background: '#000' }}>
        <img src={post.image} alt="" style={{ width: '100%', height: '100%',
              objectFit: fit ? 'contain' : 'cover', display: 'block' }}/>
      </div>
    );
  }
  // generated sky "photo" with a horizon silhouette
  const sil = SILHOUETTES[post.scene || 'mountains'];
  return (
    <SkyScene phase={post.phase} skin={t.skin} radius={radius} showSun={post.sun !== false}
              style={{ height, width: '100%' }}>
      <svg viewBox="0 0 100 100" preserveAspectRatio="none"
           style={{ position: 'absolute', inset: 0, width: '100%', height: '100%' }}>
        <path d={sil} fill="rgba(6,8,16,0.82)"/>
      </svg>
    </SkyScene>
  );
}

function ScoreBadge({ rating, label, t }) {
  return (
    <div style={{ display: 'inline-flex', alignItems: 'center', gap: 6, padding: '5px 10px',
                  borderRadius: 100, background: 'rgba(0,0,0,0.4)',
                  backdropFilter: 'blur(8px)', WebkitBackdropFilter: 'blur(8px)' }}>
      <Rating value={rating} style="stars" size={11} color="#ffd27a"/>
      <span style={{ fontSize: 11.5, color: '#fff', fontWeight: 600 }}>{label}</span>
    </div>
  );
}

function Avatar({ name, color, size = 34 }) {
  return (
    <div style={{ width: size, height: size, borderRadius: size/2, flexShrink: 0,
                  background: color, color: '#fff', display: 'grid', placeItems: 'center',
                  fontSize: size*0.4, fontWeight: 700,
                  fontFamily: '"SF Pro Display", system-ui' }}>
      {name.slice(0, 1)}
    </div>
  );
}

// ─── FEED ──────────────────────────────────────────────────────────────
function ScreenCommunity({ t, nav, posts, onLike }) {
  if (!posts.length) {
    return (
      <div style={{ paddingBottom: 116 }}>
        <CommunityHeader t={t} nav={nav}/>
        <div style={{ margin: '40px 16px', padding: '44px 24px', textAlign: 'center',
                      background: t.card, border: `0.5px dashed ${t.cardBorder}`, borderRadius: 22 }}>
          <div style={{ width: 54, height: 54, borderRadius: 16, margin: '0 auto 14px',
                        display: 'grid', placeItems: 'center', background: t.accentSoft, color: t.accent }}>
            <GIcon name="spark" size={28}/>
          </div>
          <div style={{ fontSize: 16, color: t.text, fontWeight: 600 }}>还没有作品</div>
          <div style={{ fontSize: 13, color: t.muted, marginTop: 5, lineHeight: 1.5 }}>
            成为第一个分享好光的人。
          </div>
          <button onClick={() => nav('compose')} style={{ marginTop: 16, background: t.accent,
            color: '#fff', border: 0, borderRadius: 100, padding: '10px 20px', fontSize: 14,
            fontWeight: 700, cursor: 'pointer' }}>发布作品</button>
        </div>
      </div>
    );
  }
  return (
    <div style={{ paddingBottom: 116 }}>
      <CommunityHeader t={t} nav={nav}/>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 18, marginTop: 6 }}>
        {posts.map(p => (
          <PostCard key={p.id} post={p} t={t} nav={nav} onLike={onLike}/>
        ))}
      </div>
      <div style={{ textAlign: 'center', padding: '22px', fontSize: 12, color: t.faint }}>
        — 已经到底了 —
      </div>
    </div>
  );
}

function CommunityHeader({ t, nav }) {
  return (
    <div style={{ padding: `${t.padTop}px 22px 8px`, display: 'flex',
                  justifyContent: 'space-between', alignItems: 'flex-end' }}>
      <div>
        <div style={{ fontSize: 12.5, color: t.muted, letterSpacing: 0.6,
                      textTransform: 'uppercase', fontWeight: 600 }}>同好的好光</div>
        <h1 style={{ fontFamily: t.display, fontSize: 34 * t.fs, fontWeight: 700,
                     margin: '5px 0 0', color: t.text, letterSpacing: -0.8 }}>社区</h1>
      </div>
      <button onClick={() => nav('compose')} style={{ display: 'flex', alignItems: 'center',
        gap: 6, background: t.accent, color: '#fff', border: 0, borderRadius: 100,
        padding: '9px 15px', fontSize: 14, fontWeight: 700, cursor: 'pointer' }}>
        <GIcon name="plus" size={17} stroke={2.4}/> 发布
      </button>
    </div>
  );
}

function PostCard({ post, t, nav, onLike }) {
  return (
    <div>
      {/* author row */}
      <div style={{ display: 'flex', alignItems: 'center', gap: 10, padding: '0 18px 10px' }}>
        <Avatar name={post.author} color={post.color}/>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ fontSize: 14.5, color: t.text, fontWeight: 600 }}>{post.author}</div>
          <div style={{ fontSize: 12, color: t.muted, display: 'flex', alignItems: 'center', gap: 5 }}>
            <GIcon name="pin" size={12} color={t.faint}/>{post.location} · {post.timeAgo}
          </div>
        </div>
        <GIcon name="info" size={18} color={t.faint}/>
      </div>

      {/* photo */}
      <button onClick={() => nav('postDetail', post.id)} style={{ display: 'block', width: '100%',
        border: 0, padding: 0, cursor: 'pointer', background: 'transparent', position: 'relative' }}>
        <PhotoTile post={post} t={t} height={post.tall ? 420 : 320}/>
        <div style={{ position: 'absolute', left: 14, bottom: 14 }}>
          <ScoreBadge rating={post.rating} label={post.phaseLabel} t={t}/>
        </div>
      </button>

      {/* actions + caption */}
      <div style={{ padding: '12px 18px 0' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 18 }}>
          <button onClick={() => onLike(post.id)} style={{ display: 'flex', alignItems: 'center',
            gap: 6, background: 'transparent', border: 0, cursor: 'pointer', padding: 0,
            color: post.liked ? '#ff6b6b' : t.text }}>
            <Heart filled={post.liked} size={23}/>
            <span style={{ fontSize: 14, fontWeight: 600, fontVariantNumeric: 'tabular-nums' }}>
              {post.likes}
            </span>
          </button>
          <div style={{ display: 'flex', alignItems: 'center', gap: 6, color: t.text }}>
            <GIcon name="feedback" size={21}/>
            <span style={{ fontSize: 14, fontWeight: 600 }}>{post.comments}</span>
          </div>
        </div>
        <div style={{ fontSize: 14.5, color: t.text, lineHeight: 1.5, marginTop: 9,
                      textWrap: 'pretty' }}>
          <b style={{ fontWeight: 700 }}>{post.author}</b>　{post.caption}
        </div>
      </div>
    </div>
  );
}

function Heart({ filled, size = 22 }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" style={{ display: 'block' }}>
      <path d="M12 20s-7-4.6-9.3-9C1.2 8 2.6 4.8 6 4.8c2 0 3.2 1.3 4 2.5.8-1.2 2-2.5 4-2.5 3.4 0 4.8 3.2 3.3 6.2C19 15.4 12 20 12 20z"
            fill={filled ? '#ff6b6b' : 'none'} stroke={filled ? '#ff6b6b' : 'currentColor'}
            strokeWidth="1.7" strokeLinejoin="round"/>
    </svg>
  );
}

// ─── COMPOSE / UPLOAD ───────────────────────────────────────────────────
function ScreenCompose({ t, nav, onPublish }) {
  const A = window.ASTRO;
  const fileRef = React.useRef(null);
  const [img, setImg] = React.useState(null);
  const [caption, setCaption] = React.useState('');
  const [busy, setBusy] = React.useState(false);

  function pick() { fileRef.current && fileRef.current.click(); }
  function onFile(e) {
    const f = e.target.files && e.target.files[0];
    if (!f) return;
    const rd = new FileReader();
    rd.onload = () => setImg(rd.result);
    rd.readAsDataURL(f);
  }
  async function publish() {
    if (!img || busy) return;
    setBusy(true);
    await onPublish({
      image: img, caption: caption.trim() || '好光不等人。',
      location: '北京 · 朝阳区', phase: 'goldenEve', phaseLabel: '日落',
      rating: 4,
    });
    nav('community');
  }

  return (
    <div style={{ paddingBottom: 40 }}>
      {/* bar */}
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between',
                    padding: `${t.padTop}px 18px 10px` }}>
        <button onClick={() => nav('community')} style={{ background: 'transparent', border: 0,
          color: t.muted, fontSize: 15.5, fontWeight: 600, cursor: 'pointer' }}>取消</button>
        <span style={{ fontSize: 16, fontWeight: 700, color: t.text }}>发布作品</span>
        <button onClick={publish} disabled={!img} style={{ background: 'transparent', border: 0,
          color: img ? t.accent : t.faint, fontSize: 15.5, fontWeight: 700,
          cursor: img ? 'pointer' : 'default' }}>{busy ? '发布中…' : '发布'}</button>
      </div>

      {/* image slot */}
      <input ref={fileRef} type="file" accept="image/*" onChange={onFile} style={{ display: 'none' }}/>
      <div style={{ margin: '8px 16px 0' }}>
        {img ? (
          <div style={{ position: 'relative', borderRadius: 20, overflow: 'hidden' }}>
            <img src={img} alt="" style={{ width: '100%', display: 'block', maxHeight: 420,
                  objectFit: 'cover' }}/>
            <button onClick={pick} style={{ position: 'absolute', right: 12, bottom: 12,
              background: 'rgba(0,0,0,0.5)', backdropFilter: 'blur(8px)',
              WebkitBackdropFilter: 'blur(8px)', color: '#fff', border: 0, borderRadius: 100,
              padding: '8px 14px', fontSize: 13, fontWeight: 600, cursor: 'pointer',
              display: 'flex', alignItems: 'center', gap: 6 }}>
              <GIcon name="eye" size={15}/> 更换照片
            </button>
          </div>
        ) : (
          <button onClick={pick} style={{ width: '100%', aspectRatio: '4 / 3', cursor: 'pointer',
            border: `1.5px dashed ${t.cardBorder}`, borderRadius: 20, background: t.card,
            display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
            gap: 12, color: t.muted }}>
            <div style={{ width: 58, height: 58, borderRadius: 18, display: 'grid',
                          placeItems: 'center', background: t.accentSoft, color: t.accent }}>
              <GIcon name="plus" size={30} stroke={1.8}/>
            </div>
            <div style={{ fontSize: 15.5, color: t.text, fontWeight: 600 }}>选择照片</div>
            <div style={{ fontSize: 12.5, color: t.muted }}>从相册上传你的日出日落作品</div>
          </button>
        )}
      </div>

      {/* caption */}
      <div style={{ margin: '14px 16px 0' }}>
        <textarea value={caption} onChange={e => setCaption(e.target.value)}
          placeholder="说点什么…例如这场光的故事、机位、参数"
          rows={3} style={{ width: '100%', boxSizing: 'border-box', resize: 'none',
            background: t.card, border: `0.5px solid ${t.cardBorder}`, borderRadius: 16,
            padding: '14px 16px', color: t.text, fontSize: 15, lineHeight: 1.5,
            fontFamily: 'inherit', outline: 'none' }}/>
      </div>

      {/* auto-attached light condition — the on-brand bit */}
      <div style={{ margin: '12px 16px 0', padding: '14px 16px', background: t.card,
                    border: `0.5px solid ${t.cardBorder}`, borderRadius: 16 }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 12 }}>
          <GIcon name="spark" size={16} color={t.accent}/>
          <span style={{ fontSize: 13, color: t.text, fontWeight: 700 }}>自动附带拍摄条件</span>
          <span style={{ fontSize: 11, color: t.faint, marginLeft: 'auto' }}>来自天时记录</span>
        </div>
        <div style={{ display: 'flex', gap: 10 }}>
          <CondChip t={t} icon="pin" label="北京 · 朝阳区"/>
          <CondChip t={t} icon="sunset" label="日落 18:42"/>
          <CondChip t={t} label="★★★★" rating/>
        </div>
        <div style={{ fontSize: 11.5, color: t.muted, marginTop: 11, lineHeight: 1.5 }}>
          作品会标注当时的光线评分，方便同好判断这场光的成色。
        </div>
      </div>
    </div>
  );
}

function CondChip({ t, icon, label, rating }) {
  return (
    <div style={{ flex: 1, display: 'flex', flexDirection: 'column', gap: 6, padding: '10px 12px',
                  background: 'rgba(255,255,255,0.05)', borderRadius: 12 }}>
      {icon && <GIcon name={icon} size={16} color={t.muted}/>}
      {rating ? <Rating value={4} style="stars" size={12}/> :
        <span style={{ fontSize: 12.5, color: t.text, fontWeight: 600,
                       overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{label}</span>}
    </div>
  );
}

// ─── POST DETAIL ────────────────────────────────────────────────────────
function ScreenPostDetail({ t, nav, posts, onLike }) {
  const post = posts.find(p => p.id === window.__ghPost) || posts[0];
  if (!post) { nav('community'); return null; }
  return (
    <div style={{ paddingBottom: 40 }}>
      <div style={{ position: 'relative' }}>
        <PhotoTile post={post} t={t} height={460} fit={!!post.image}/>
        <button onClick={() => nav('community')} style={{ position: 'absolute', top: t.padTop - 6,
          left: 16, width: 38, height: 38, borderRadius: 19, border: 0, cursor: 'pointer',
          background: 'rgba(0,0,0,0.4)', backdropFilter: 'blur(8px)',
          WebkitBackdropFilter: 'blur(8px)', color: '#fff', display: 'grid', placeItems: 'center' }}>
          <GIcon name="back" size={20}/>
        </button>
        <div style={{ position: 'absolute', left: 16, bottom: 16 }}>
          <ScoreBadge rating={post.rating} label={post.phaseLabel} t={t}/>
        </div>
      </div>

      <div style={{ padding: '16px 20px 0', display: 'flex', alignItems: 'center', gap: 11 }}>
        <Avatar name={post.author} color={post.color} size={42}/>
        <div style={{ flex: 1 }}>
          <div style={{ fontSize: 16, color: t.text, fontWeight: 700 }}>{post.author}</div>
          <div style={{ fontSize: 12.5, color: t.muted, display: 'flex', alignItems: 'center', gap: 5 }}>
            <GIcon name="pin" size={12} color={t.faint}/>{post.location} · {post.timeAgo}
          </div>
        </div>
        <button onClick={() => onLike(post.id)} style={{ display: 'flex', alignItems: 'center',
          gap: 6, background: post.liked ? 'rgba(255,107,107,0.14)' : t.card,
          border: `0.5px solid ${post.liked ? 'rgba(255,107,107,0.4)' : t.cardBorder}`,
          borderRadius: 100, padding: '8px 14px', cursor: 'pointer',
          color: post.liked ? '#ff6b6b' : t.text }}>
          <Heart filled={post.liked} size={18}/>
          <span style={{ fontSize: 14, fontWeight: 700 }}>{post.likes}</span>
        </button>
      </div>

      <div style={{ padding: '16px 20px 0', fontSize: 15.5, color: t.text, lineHeight: 1.6,
                    textWrap: 'pretty' }}>
        {post.caption}
      </div>

      {/* condition recap */}
      <div style={{ margin: '18px 16px 0', padding: '14px 16px', background: t.card,
                    border: `0.5px solid ${t.cardBorder}`, borderRadius: 16, display: 'flex',
                    gap: 10 }}>
        <CondChip t={t} icon="pin" label={post.location}/>
        <CondChip t={t} icon="sunset" label={post.phaseLabel}/>
        <CondChip t={t} label="rating" rating/>
      </div>
    </div>
  );
}

// ─── SERVER INTEGRATION LAYER ───────────────────────────────────────────
// Point SERVER_BASE at your API to go live. Empty string = local prototype mode.
const SERVER_BASE = ''; // e.g. 'https://your-server.com'

const SEED_POSTS = [
  { id: 'p1', author: '林深', color: '#c5683f', location: '草原天路 · 张家口', timeAgo: '2 小时前',
    phase: 'goldenEve', phaseLabel: '日落', scene: 'mountains', rating: 5,
    caption: '等了一周终于赶上火烧云，整片天烧起来的时候全场都在惊呼。', likes: 248, comments: 31, tall: true },
  { id: 'p2', author: '海岸线', color: '#3f7fc5', location: '燕儿岛 · 青岛', timeAgo: '5 小时前',
    phase: 'blueMorn', phaseLabel: '蓝调', scene: 'lake', rating: 4, sun: false,
    caption: '清晨五点的蓝调时刻，海面安静得像一块玻璃。', likes: 132, comments: 12 },
  { id: 'p3', author: '南舟', color: '#6b8a4a', location: '洱海 · 大理', timeAgo: '昨天',
    phase: 'goldenMorn', phaseLabel: '晨光', scene: 'trees', rating: 4,
    caption: '晨光黄金时刻，逆光下的树影。', likes: 96, comments: 8 },
  { id: 'p4', author: '陈一', color: '#8a5aa8', location: '朝阳区 · 北京', timeAgo: '昨天',
    phase: 'blueEve', phaseLabel: '蓝调', scene: 'city', rating: 3, sun: false,
    caption: '城市蓝调，CBD 的灯一盏盏亮起来。', likes: 74, comments: 5 },
];

const CommunityAPI = {
  async fetchFeed() {
    if (SERVER_BASE) {
      try {
        const r = await fetch(`${SERVER_BASE}/api/feed`);
        if (r.ok) return await r.json();
      } catch (e) { console.warn('feed fetch failed, using local', e); }
    }
    return SEED_POSTS;
  },
  async uploadPost(data) {
    const post = {
      id: 'u' + Date.now(), author: '我', color: '#f5b860', timeAgo: '刚刚',
      comments: 0, likes: 0, liked: false, scene: 'mountains', ...data,
    };
    if (SERVER_BASE) {
      try {
        // Your server should accept the image (data URL or multipart) + meta,
        // persist it, and return the created post record.
        const r = await fetch(`${SERVER_BASE}/api/posts`, {
          method: 'POST', headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(post),
        });
        if (r.ok) return await r.json();
      } catch (e) { console.warn('upload failed, keeping local', e); }
    }
    return post;
  },
  async like(id, liked) {
    if (SERVER_BASE) {
      try { await fetch(`${SERVER_BASE}/api/posts/${id}/like`, { method: liked ? 'POST' : 'DELETE' }); }
      catch (e) { console.warn('like sync failed', e); }
    }
  },
};

Object.assign(window, {
  ScreenCommunity, ScreenCompose, ScreenPostDetail, CommunityAPI,
});
