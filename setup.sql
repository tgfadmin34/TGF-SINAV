import { useState, useEffect, useRef } from "react";
import { supabase } from "./supabase";

// TGF Logo (embedded)
const TGF_LOGO = "/tgf-logo.jpg";

/* ─── GLOBAL STİL ─────────────────────────────────────────────────── */
const STYLE = `
@import url('https://fonts.googleapis.com/css2?family=Playfair+Display:wght@500;700&family=DM+Sans:wght@300;400;500;600&display=swap');
*,*::before,*::after{box-sizing:border-box;margin:0;padding:0}
:root{
  --green-deep:#0d3b2e;--green-mid:#1a5e45;--green-light:#2d8c65;
  --gold:#c9a84c;--gold-light:#e8c96e;--cream:#f7f3eb;
  --white:#ffffff;--gray-100:#f0ede8;--gray-300:#d0cbbf;
  --gray-500:#8a8278;--gray-700:#4a4540;--red:#c0392b;--blue:#2c5f8a;
  --shadow:0 4px 24px rgba(13,59,46,0.10);--shadow-lg:0 12px 48px rgba(13,59,46,0.18);
  --radius:12px;--radius-lg:20px;
}
body{font-family:'DM Sans',sans-serif;background:var(--cream);color:var(--gray-700)}
.app{min-height:100vh}

/* LOGIN */
.login-wrap{min-height:100vh;display:flex;align-items:center;justify-content:center;
  background:linear-gradient(135deg,var(--green-deep) 0%,var(--green-mid) 60%,var(--green-light) 100%);
  position:relative;overflow:hidden}
.login-wrap::before{content:'';position:absolute;inset:0;
  background:radial-gradient(ellipse 80% 60% at 70% 30%,rgba(201,168,76,0.12) 0%,transparent 70%)}
.golf-dots{position:absolute;inset:0;pointer-events:none;
  background-image:radial-gradient(circle,rgba(255,255,255,0.04) 1px,transparent 1px);
  background-size:32px 32px}
.login-card{background:var(--white);border-radius:var(--radius-lg);padding:44px 40px;
  width:420px;max-width:95vw;box-shadow:var(--shadow-lg);position:relative;
  animation:slideUp .45s ease}
@keyframes slideUp{from{opacity:0;transform:translateY(24px)}to{opacity:1;transform:translateY(0)}}
.login-logo{display:flex;align-items:center;justify-content:center;gap:14px;margin-bottom:28px}
.login-logo img{width:64px;height:64px;object-fit:contain}
.logo-text strong{font-family:'Playfair Display',serif;font-size:18px;color:var(--green-deep);display:block}
.logo-text span{font-size:12px;color:var(--gray-500);font-weight:500}
.login-title{font-family:'Playfair Display',serif;font-size:24px;color:var(--green-deep);
  margin-bottom:6px;text-align:center}
.login-sub{font-size:13px;color:var(--gray-500);text-align:center;margin-bottom:28px}

/* FORM */
.field{margin-bottom:16px}
.field label{display:block;font-size:13px;font-weight:600;color:var(--gray-700);margin-bottom:7px}
.field input,.field select,.field textarea{width:100%;padding:11px 15px;
  border:1.5px solid var(--gray-300);border-radius:var(--radius);
  font-family:'DM Sans',sans-serif;font-size:14px;color:var(--gray-700);
  background:var(--white);transition:border-color .2s,box-shadow .2s;outline:none}
.field input:focus,.field select:focus,.field textarea:focus{
  border-color:var(--green-light);box-shadow:0 0 0 3px rgba(45,140,101,.12)}
.field textarea{resize:vertical;min-height:80px}

/* BUTTONS */
.btn{display:inline-flex;align-items:center;justify-content:center;gap:8px;
  padding:11px 22px;border-radius:var(--radius);
  font-family:'DM Sans',sans-serif;font-size:14px;font-weight:600;
  cursor:pointer;border:none;transition:all .2s;text-decoration:none}
.btn-primary{background:linear-gradient(135deg,var(--green-mid),var(--green-light));
  color:var(--white);width:100%;box-shadow:0 4px 12px rgba(26,94,69,.3)}
.btn-primary:hover{transform:translateY(-1px);box-shadow:0 6px 18px rgba(26,94,69,.35)}
.btn-primary:disabled{opacity:.5;cursor:not-allowed;transform:none}
.btn-gold{background:linear-gradient(135deg,var(--gold),var(--gold-light));color:var(--green-deep)}
.btn-gold:hover{transform:translateY(-1px);box-shadow:0 4px 12px rgba(201,168,76,.35)}
.btn-outline{background:transparent;color:var(--green-mid);border:1.5px solid var(--green-mid)}
.btn-outline:hover{background:rgba(26,94,69,.06)}
.btn-danger{background:var(--red);color:white}
.btn-danger:hover{background:#a93226}
.btn-sm{padding:8px 16px;font-size:13px}
.btn-xs{padding:5px 12px;font-size:12px}
.error-msg{color:var(--red);font-size:13px;margin-top:8px;text-align:center}
.success-msg{color:var(--green-mid);font-size:13px;margin-top:8px;text-align:center}

/* LAYOUT */
.layout{display:flex;min-height:100vh}
.sidebar{width:260px;min-height:100vh;background:var(--green-deep);
  padding:24px 0;flex-shrink:0;display:flex;flex-direction:column}
.sidebar-logo{display:flex;align-items:center;gap:10px;padding:0 20px 24px;
  border-bottom:1px solid rgba(255,255,255,.1);margin-bottom:20px}
.sidebar-logo img{width:40px;height:40px;object-fit:contain;border-radius:8px}
.sidebar-logo strong{font-family:'Playfair Display',serif;font-size:15px;color:white}
.sidebar-logo span{font-size:11px;color:rgba(255,255,255,.5)}
.nav-item{display:flex;align-items:center;gap:10px;padding:11px 20px;cursor:pointer;
  color:rgba(255,255,255,.65);font-size:14px;font-weight:500;
  border-left:3px solid transparent;transition:all .2s}
.nav-item:hover{color:white;background:rgba(255,255,255,.06)}
.nav-item.active{color:var(--gold-light);border-left-color:var(--gold);background:rgba(201,168,76,.1)}
.nav-icon{font-size:18px;width:22px;text-align:center}
.sidebar-bottom{margin-top:auto;padding:20px;border-top:1px solid rgba(255,255,255,.1)}
.user-info{display:flex;align-items:center;gap:10px;color:white;margin-bottom:12px}
.user-avatar{width:36px;height:36px;border-radius:50%;
  background:linear-gradient(135deg,var(--gold),var(--gold-light));
  display:flex;align-items:center;justify-content:center;
  font-size:14px;font-weight:700;color:var(--green-deep)}
.user-name{font-size:13px;font-weight:600}
.user-role{font-size:11px;color:rgba(255,255,255,.5)}
.main{flex:1;padding:32px;overflow-y:auto;background:var(--cream)}

/* PAGE */
.page-header{margin-bottom:28px}
.page-title{font-family:'Playfair Display',serif;font-size:28px;color:var(--green-deep);margin-bottom:4px}
.page-sub{font-size:14px;color:var(--gray-500)}

/* CARDS */
.card{background:white;border-radius:var(--radius-lg);padding:24px;
  box-shadow:var(--shadow);border:1px solid rgba(201,168,76,.1)}
.card-title{font-family:'Playfair Display',serif;font-size:18px;color:var(--green-deep);
  margin-bottom:16px;display:flex;align-items:center;gap:8px}

/* STATS */
.stats-grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:16px;margin-bottom:24px}
.stat-card{background:white;border-radius:var(--radius);padding:20px;
  box-shadow:var(--shadow);border-left:4px solid var(--green-light)}
.stat-card.gold{border-left-color:var(--gold)}
.stat-card.blue{border-left-color:var(--blue)}
.stat-card.red{border-left-color:var(--red)}
.stat-num{font-family:'Playfair Display',serif;font-size:32px;color:var(--green-deep);font-weight:700}
.stat-label{font-size:13px;color:var(--gray-500);margin-top:4px}

/* TABLE */
.table-wrap{overflow-x:auto}
table{width:100%;border-collapse:collapse;font-size:14px}
th{background:var(--gray-100);color:var(--gray-700);font-weight:600;
  padding:12px 16px;text-align:left;border-bottom:2px solid var(--gray-300)}
td{padding:12px 16px;border-bottom:1px solid var(--gray-100)}
tr:hover td{background:rgba(45,140,101,.03)}
.badge{display:inline-block;padding:3px 10px;border-radius:20px;font-size:12px;font-weight:600}
.badge-green{background:#d4edda;color:#155724}
.badge-red{background:#f8d7da;color:#721c24}
.badge-gold{background:#fff3cd;color:#856404}
.badge-blue{background:#cce5ff;color:#004085}

/* MODAL */
.modal-overlay{position:fixed;inset:0;background:rgba(0,0,0,.5);z-index:1000;
  display:flex;align-items:center;justify-content:center;padding:24px}
.modal{background:white;border-radius:var(--radius-lg);padding:32px;
  max-width:480px;width:100%;box-shadow:var(--shadow-lg);animation:slideUp .3s ease}
.modal-title{font-family:'Playfair Display',serif;font-size:22px;
  color:var(--green-deep);margin-bottom:12px}

/* QUESTION FORM */
.question-type-tabs{display:flex;gap:8px;margin-bottom:16px;flex-wrap:wrap}
.type-tab{padding:8px 16px;border-radius:var(--radius);border:1.5px solid var(--gray-300);
  cursor:pointer;font-size:13px;font-weight:600;color:var(--gray-500);
  background:white;transition:all .2s}
.type-tab.active{border-color:var(--green-light);color:var(--green-mid);background:rgba(45,140,101,.06)}
.option-row{display:flex;align-items:center;gap:10px;margin-bottom:8px}
.option-letter{width:32px;height:32px;border-radius:50%;background:var(--green-deep);
  color:white;display:flex;align-items:center;justify-content:center;
  font-weight:700;font-size:13px;flex-shrink:0;cursor:pointer;transition:background .2s}
.option-letter.correct{background:var(--green-light)}
.option-input{flex:1}

/* EXAM */
.exam-wrap{min-height:100vh;
  background:linear-gradient(160deg,var(--cream) 0%,#e8f4ef 100%);padding:24px}
.exam-header{max-width:800px;margin:0 auto 16px;display:flex;align-items:center;
  justify-content:space-between;background:white;border-radius:var(--radius);
  padding:14px 22px;box-shadow:var(--shadow)}
.exam-progress-bar{flex:1;height:6px;background:#e0ddd8;border-radius:3px;
  margin:0 18px;overflow:hidden}
.exam-progress-fill{height:100%;background:linear-gradient(90deg,var(--green-light),var(--gold));
  border-radius:3px;transition:width .4s ease}
.timer{display:flex;align-items:center;gap:6px;
  font-family:'Playfair Display',serif;font-size:20px;font-weight:700;color:var(--green-deep)}
.timer.warning{color:var(--red);animation:pulse 1s infinite}
@keyframes pulse{0%,100%{opacity:1}50%{opacity:.6}}
.exam-status-bar{max-width:800px;margin:0 auto 14px;background:white;
  border-radius:var(--radius);padding:12px 18px;box-shadow:var(--shadow);
  display:flex;flex-wrap:wrap;gap:5px}
.q-dot{width:30px;height:30px;border-radius:8px;border:2px solid var(--gray-300);
  cursor:pointer;display:flex;align-items:center;justify-content:center;
  font-size:12px;font-weight:700;color:var(--gray-500);transition:all .15s}
.q-dot.answered{border-color:var(--green-light);background:var(--green-light);color:white}
.q-dot.current{border-color:var(--gold);color:var(--gold)}
.question-card{max-width:800px;margin:0 auto 18px;background:white;
  border-radius:var(--radius-lg);padding:30px;box-shadow:var(--shadow);
  animation:fadeIn .3s ease}
@keyframes fadeIn{from{opacity:0;transform:translateY(8px)}to{opacity:1;transform:translateY(0)}}
.question-num{font-size:12px;font-weight:700;color:var(--green-light);
  letter-spacing:1px;text-transform:uppercase;margin-bottom:6px}
.qtb{display:inline-block;padding:3px 10px;border-radius:20px;
  font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:.5px;margin-bottom:10px}
.qtb-mcq{background:#e8f4ef;color:var(--green-mid)}
.qtb-tf{background:#fff3cd;color:#856404}
.qtb-comment{background:#cce5ff;color:#004085}
.question-text{font-size:18px;font-weight:500;color:var(--green-deep);line-height:1.6;margin-bottom:22px}
.option-btn{width:100%;display:flex;align-items:center;gap:14px;padding:13px 16px;
  border-radius:var(--radius);border:2px solid var(--gray-300);cursor:pointer;
  background:white;margin-bottom:9px;font-family:'DM Sans',sans-serif;font-size:15px;
  color:var(--gray-700);transition:all .2s;text-align:left}
.option-btn:hover{border-color:var(--green-light);background:rgba(45,140,101,.04)}
.option-btn.selected{border-color:var(--green-mid);background:rgba(26,94,69,.08);
  color:var(--green-deep);font-weight:600}
.option-circle{width:28px;height:28px;border-radius:50%;border:2px solid var(--gray-300);
  flex-shrink:0;display:flex;align-items:center;justify-content:center;
  font-weight:700;font-size:12px}
.tf-btns{display:flex;gap:14px}
.tf-btn{flex:1;padding:16px;border-radius:var(--radius);border:2px solid var(--gray-300);
  cursor:pointer;font-family:'DM Sans',sans-serif;font-size:16px;font-weight:700;
  display:flex;align-items:center;justify-content:center;gap:8px;
  transition:all .2s;background:white}
.tf-btn:hover{border-color:var(--green-light)}
.tf-btn.selected{border-color:var(--green-mid);background:rgba(26,94,69,.08);color:var(--green-deep)}
.comment-area textarea{width:100%;padding:14px;border:2px solid var(--gray-300);
  border-radius:var(--radius);font-family:'DM Sans',sans-serif;font-size:15px;
  color:var(--gray-700);min-height:130px;resize:vertical;outline:none;transition:border-color .2s}
.comment-area textarea:focus{border-color:var(--green-light)}
.nav-btns{display:flex;justify-content:space-between;margin-top:16px;
  max-width:800px;margin-left:auto;margin-right:auto}

/* RESULT */
.result-wrap{min-height:100vh;display:flex;align-items:center;justify-content:center;
  background:linear-gradient(135deg,var(--green-deep),var(--green-mid));padding:24px}
.result-card{background:white;border-radius:var(--radius-lg);padding:44px 38px;
  max-width:560px;width:100%;text-align:center;box-shadow:var(--shadow-lg);
  animation:slideUp .5s ease}
.score-circle{width:130px;height:130px;border-radius:50%;margin:0 auto 22px;
  display:flex;align-items:center;justify-content:center;flex-direction:column;
  border:8px solid var(--green-light)}
.score-circle.fail{border-color:var(--red)}
.score-pct{font-family:'Playfair Display',serif;font-size:38px;font-weight:700;color:var(--green-deep)}
.score-label{font-size:11px;color:var(--gray-500);font-weight:600}
.result-title{font-family:'Playfair Display',serif;font-size:24px;color:var(--green-deep);margin-bottom:8px}
.result-sub{font-size:14px;color:var(--gray-500);margin-bottom:24px}
.result-stats{display:grid;grid-template-columns:1fr 1fr 1fr;gap:10px;margin-bottom:24px}
.result-stat{background:var(--gray-100);border-radius:var(--radius);padding:12px}
.result-stat-num{font-family:'Playfair Display',serif;font-size:20px;color:var(--green-deep);font-weight:700}
.result-stat-lbl{font-size:12px;color:var(--gray-500)}

/* CERT */
.cert-wrap{min-height:100vh;display:flex;align-items:center;justify-content:center;
  background:linear-gradient(135deg,var(--cream),#e0ede7);padding:24px}
.cert-outer{border:8px solid var(--gold);border-radius:4px;padding:6px;
  background:var(--gold);box-shadow:var(--shadow-lg);max-width:800px;width:100%}
.cert-inner{background:white;padding:44px 52px;border:2px solid var(--gold);position:relative;overflow:hidden}
.cert-bg{position:absolute;inset:0;pointer-events:none;
  background:radial-gradient(ellipse 70% 50% at 50% 50%,rgba(201,168,76,.04) 0%,transparent 70%)}
.cert-header{text-align:center;margin-bottom:28px}
.cert-logo-wrap{display:flex;justify-content:center;margin-bottom:10px}
.cert-logo-wrap img{width:80px;height:80px;object-fit:contain}
.cert-org{font-family:'Playfair Display',serif;font-size:20px;color:var(--green-deep);font-weight:700}
.cert-org-sub{font-size:11px;color:var(--gray-500);letter-spacing:2px;text-transform:uppercase}
.cert-divider{height:2px;background:linear-gradient(90deg,transparent,var(--gold),transparent);margin:18px 0}
.cert-presents{font-size:12px;color:var(--gray-500);letter-spacing:2px;text-transform:uppercase;margin-bottom:10px}
.cert-name{font-family:'Playfair Display',serif;font-size:34px;color:var(--green-deep);margin-bottom:6px}
.cert-desc{font-size:14px;color:var(--gray-500);line-height:1.7;margin-bottom:6px}
.cert-exam-name{font-family:'Playfair Display',serif;font-size:18px;color:var(--gold);margin-bottom:18px}
.cert-score-badge{display:inline-block;padding:9px 26px;border-radius:30px;
  background:linear-gradient(135deg,var(--green-deep),var(--green-mid));
  color:white;font-size:14px;font-weight:700;margin-bottom:24px}
.cert-footer{display:flex;justify-content:space-between;align-items:flex-end;margin-top:14px}
.cert-sign{text-align:center}
.cert-sign-line{width:130px;height:1px;background:var(--gray-300);margin-bottom:6px}
.cert-sign-name{font-size:13px;font-weight:700;color:var(--green-deep)}
.cert-sign-title{font-size:11px;color:var(--gray-500)}

/* INTRO */
.intro-wrap{min-height:100vh;background:linear-gradient(135deg,var(--cream) 0%,#e0ede7 100%);
  display:flex;align-items:center;justify-content:center;padding:24px}

/* UTILITIES */
.divider{height:1px;background:var(--gray-100);margin:18px 0}
.flex-row{display:flex;align-items:center;gap:12px}
.flex-between{display:flex;align-items:center;justify-content:space-between}
.gap-8{gap:8px}
.mb-16{margin-bottom:16px}
.mb-24{margin-bottom:24px}
.mt-16{margin-top:16px}
.text-sm{font-size:13px}
.text-center{text-align:center}
.loading{display:flex;align-items:center;justify-content:center;min-height:100vh;
  font-family:'Playfair Display',serif;font-size:20px;color:var(--green-mid)}
.spinner{width:40px;height:40px;border:3px solid var(--gray-300);
  border-top-color:var(--green-mid);border-radius:50%;
  animation:spin .8s linear infinite;margin-right:14px}
@keyframes spin{to{transform:rotate(360deg)}}

@media(max-width:768px){
  .sidebar{display:none}.main{padding:16px}
  .cert-inner{padding:24px 18px}.cert-name{font-size:22px}
  .tf-btns{flex-direction:column}.result-stats{grid-template-columns:1fr 1fr}
  .cert-footer{flex-direction:column;gap:20px;align-items:center}
}
@media print{
  .cert-outer{box-shadow:none}
  .cert-inner{-webkit-print-color-adjust:exact;print-color-adjust:exact}
  .no-print{display:none!important}
}
`;

const EXAM_CONFIG = {
  title: "TGF Hakemlik & Antrenörlük Sınavı",
  duration: 1800,
  passingScore: 70,
};

/* ─── ANA APP ─────────────────────────────────────────────────────── */
export default function App() {
  const [session, setSession] = useState(undefined); // undefined = yükleniyor
  const [profile, setProfile] = useState(null);
  const [view, setView] = useState("login");
  const [examState, setExamState] = useState(null);
  const [currentResult, setCurrentResult] = useState(null);

  useEffect(() => {
    const el = document.createElement("style");
    el.textContent = STYLE;
    document.head.appendChild(el);
    return () => document.head.removeChild(el);
  }, []);

  useEffect(() => {
    supabase.auth.getSession().then(({ data: { session } }) => {
      setSession(session);
      if (session) loadProfile(session.user.id);
    });
    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, session) => {
      setSession(session);
      if (session) loadProfile(session.user.id);
      else { setProfile(null); setView("login"); }
    });
    return () => subscription.unsubscribe();
  }, []);

  const loadProfile = async (userId) => {
    const { data } = await supabase.from("profiles").select("*").eq("id", userId).single();
    if (data) {
      setProfile(data);
      setView(data.role === "admin" ? "dashboard" : "examIntro");
    }
  };

  const handleLogout = async () => {
    await supabase.auth.signOut();
    setView("login");
    setProfile(null);
    setExamState(null);
    setCurrentResult(null);
  };

  const startExam = (questions) => {
    const shuffled = [...questions].sort(() => Math.random() - 0.5);
    setExamState({
      questions: shuffled,
      answers: {},
      current: 0,
      timeLeft: EXAM_CONFIG.duration,
      startTime: Date.now(),
    });
    setView("exam");
  };

  const finishExam = async (state) => {
    const qs = state.questions;
    let correct = 0;
    qs.forEach(q => {
      if (q.type === "mcq" && state.answers[q.id] === q.correct) correct++;
      if (q.type === "tf" && state.answers[q.id] === q.correct) correct++;
    });
    const scorable = qs.filter(q => q.type !== "comment").length;
    const pct = scorable > 0 ? Math.round((correct / scorable) * 100) : 0;
    const passed = pct >= EXAM_CONFIG.passingScore;
    const duration = Math.round((Date.now() - state.startTime) / 1000);

    const result = {
      userId: session.user.id,
      score: pct, correct_count: correct, total_count: qs.length,
      passed, duration,
      answers: state.answers,
    };

    const { data } = await supabase.from("exam_results").insert([{
      user_id: result.userId, score: result.score,
      correct_count: result.correct_count, total_count: result.total_count,
      passed: result.passed, duration: result.duration,
      answers: result.answers,
    }]).select().single();

    setCurrentResult({
      ...result,
      id: data?.id,
      date: new Date().toLocaleDateString("tr-TR"),
      questions: qs,
      userName: profile?.name,
      category: profile?.category,
    });
    setView("result");
  };

  if (session === undefined) return (
    <div className="loading"><div className="spinner" />Yükleniyor...</div>
  );

  if (!session || view === "login") return <LoginPage />;
  if (view === "exam") return (
    <ExamPage examState={examState} setExamState={setExamState}
      config={EXAM_CONFIG} onFinish={finishExam} />
  );
  if (view === "result") return (
    <ResultPage result={currentResult} config={EXAM_CONFIG}
      onCert={() => setView("certificate")}
      onBack={() => setView(profile?.role === "admin" ? "dashboard" : "examIntro")} />
  );
  if (view === "certificate") return (
    <CertificatePage result={currentResult} profile={profile}
      onBack={() => setView("result")} />
  );
  if (view === "examIntro") return (
    <ExamIntroPage profile={profile} config={EXAM_CONFIG}
      onStart={startExam} onLogout={handleLogout} />
  );

  return (
    <div className="layout">
      <Sidebar view={view} setView={setView} profile={profile} onLogout={handleLogout} />
      <main className="main">
        {view === "dashboard" && <Dashboard />}
        {view === "questions" && <QuestionsAdmin />}
        {view === "results" && <ResultsAdmin />}
        {view === "users" && <UsersAdmin />}
      </main>
    </div>
  );
}

/* ─── LOGIN ───────────────────────────────────────────────────────── */
function LoginPage() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");

  const handleLogin = async () => {
    if (!email || !password) return setError("E-posta ve şifre giriniz.");
    setLoading(true); setError("");
    const { error } = await supabase.auth.signInWithPassword({ email, password });
    if (error) setError("E-posta veya şifre hatalı.");
    setLoading(false);
  };

  return (
    <div className="login-wrap">
      <div className="golf-dots" />
      <div className="login-card">
        <div className="login-logo">
          <img src={TGF_LOGO} alt="TGF Logo" />
          <div className="logo-text">
            <strong>TGF Sınav Sistemi</strong>
            <span>Türkiye Golf Federasyonu</span>
          </div>
        </div>
        <h2 className="login-title">Giriş Yap</h2>
        <p className="login-sub">Hakemlik & Antrenörlük Sınav Platformu</p>
        <div className="field">
          <label>E-posta</label>
          <input type="email" value={email} onChange={e => setEmail(e.target.value)}
            placeholder="ornek@tgf.org.tr"
            onKeyDown={e => e.key === "Enter" && handleLogin()} />
        </div>
        <div className="field">
          <label>Şifre</label>
          <input type="password" value={password} onChange={e => setPassword(e.target.value)}
            placeholder="••••••••"
            onKeyDown={e => e.key === "Enter" && handleLogin()} />
        </div>
        {error && <p className="error-msg">{error}</p>}
        <button className="btn btn-primary mt-16" onClick={handleLogin} disabled={loading}>
          {loading ? "Giriş yapılıyor..." : "Giriş Yap →"}
        </button>
      </div>
    </div>
  );
}

/* ─── SIDEBAR ──────────────────────────────────────────────────────── */
function Sidebar({ view, setView, profile, onLogout }) {
  const items = [
    { id: "dashboard", icon: "📊", label: "Dashboard" },
    { id: "questions", icon: "❓", label: "Sorular" },
    { id: "users", icon: "👥", label: "Kullanıcılar" },
    { id: "results", icon: "📋", label: "Sonuçlar" },
  ];
  return (
    <aside className="sidebar">
      <div className="sidebar-logo">
        <img src={TGF_LOGO} alt="TGF" />
        <div>
          <strong>TGF Sınav</strong>
          <span>Admin Paneli</span>
        </div>
      </div>
      {items.map(i => (
        <div key={i.id} className={`nav-item ${view === i.id ? "active" : ""}`}
          onClick={() => setView(i.id)}>
          <span className="nav-icon">{i.icon}</span> {i.label}
        </div>
      ))}
      <div className="sidebar-bottom">
        <div className="user-info">
          <div className="user-avatar">{profile?.name?.[0] || "A"}</div>
          <div>
            <div className="user-name">{profile?.name}</div>
            <div className="user-role">Admin</div>
          </div>
        </div>
        <button className="btn btn-outline" style={{ width: "100%", fontSize: 13 }}
          onClick={onLogout}>Çıkış Yap</button>
      </div>
    </aside>
  );
}

/* ─── DASHBOARD ────────────────────────────────────────────────────── */
function Dashboard() {
  const [stats, setStats] = useState({ questions: 0, users: 0, exams: 0, passed: 0 });
  const [recent, setRecent] = useState([]);

  useEffect(() => {
    const load = async () => {
      const [{ count: qCount }, { count: uCount }, { data: results }] = await Promise.all([
        supabase.from("questions").select("*", { count: "exact", head: true }),
        supabase.from("profiles").select("*", { count: "exact", head: true }),
        supabase.from("exam_results").select("*, profiles(name,category)").order("taken_at", { ascending: false }).limit(8),
      ]);
      const passed = results?.filter(r => r.passed).length || 0;
      setStats({ questions: qCount || 0, users: uCount || 0, exams: results?.length || 0, passed });
      setRecent(results || []);
    };
    load();
  }, []);

  return (
    <div>
      <div className="page-header">
        <h1 className="page-title">Dashboard</h1>
        <p className="page-sub">Türkiye Golf Federasyonu — Online Sınav Sistemi</p>
      </div>
      <div className="stats-grid">
        <div className="stat-card"><div className="stat-num">{stats.questions}</div><div className="stat-label">Toplam Soru</div></div>
        <div className="stat-card gold"><div className="stat-num">{stats.users}</div><div className="stat-label">Kayıtlı Kullanıcı</div></div>
        <div className="stat-card blue"><div className="stat-num">{stats.exams}</div><div className="stat-label">Yapılan Sınav</div></div>
        <div className="stat-card red"><div className="stat-num">{stats.passed}</div><div className="stat-label">Başarılı</div></div>
      </div>
      <div className="card">
        <div className="card-title">📈 Son Sınav Sonuçları</div>
        {recent.length === 0 ? <p style={{ color: "var(--gray-500)", fontSize: 14 }}>Henüz sınav yapılmamış.</p> : (
          <div className="table-wrap">
            <table>
              <thead><tr><th>Katılımcı</th><th>Kategori</th><th>Puan</th><th>Tarih</th><th>Durum</th></tr></thead>
              <tbody>
                {recent.map(r => (
                  <tr key={r.id}>
                    <td><strong>{r.profiles?.name || "—"}</strong></td>
                    <td>{r.profiles?.category || "—"}</td>
                    <td><strong>{r.score}%</strong></td>
                    <td>{new Date(r.taken_at).toLocaleDateString("tr-TR")}</td>
                    <td><span className={`badge ${r.passed ? "badge-green" : "badge-red"}`}>{r.passed ? "✓ Geçti" : "✗ Kaldı"}</span></td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}

/* ─── SORULAR ADMİN ────────────────────────────────────────────────── */
function QuestionsAdmin() {
  const [questions, setQuestions] = useState([]);
  const [loading, setLoading] = useState(true);
  const [showForm, setShowForm] = useState(false);
  const [editQ, setEditQ] = useState(null);
  const [form, setForm] = useState({ type: "mcq", text: "", options: ["", "", "", ""], correct: 0, explanation: "" });
  const [saving, setSaving] = useState(false);

  const load = async () => {
    setLoading(true);
    const { data } = await supabase.from("questions").select("*").order("created_at");
    setQuestions(data || []);
    setLoading(false);
  };

  useEffect(() => { load(); }, []);

  const resetForm = () => setForm({ type: "mcq", text: "", options: ["", "", "", ""], correct: 0, explanation: "" });

  const openAdd = () => { resetForm(); setEditQ(null); setShowForm(true); };
  const openEdit = (q) => {
    setForm({
      type: q.type, text: q.text,
      options: q.options || ["", "", "", ""],
      correct: q.correct !== undefined ? q.correct : 0,
      explanation: q.explanation || "",
    });
    setEditQ(q.id); setShowForm(true);
  };

  const handleSave = async () => {
    if (!form.text.trim()) return;
    setSaving(true);
    const payload = {
      type: form.type, text: form.text,
      options: form.type === "mcq" ? form.options : null,
      correct: form.type === "comment" ? null : form.correct,
      explanation: form.explanation,
    };
    if (editQ) {
      await supabase.from("questions").update(payload).eq("id", editQ);
    } else {
      await supabase.from("questions").insert([payload]);
    }
    setSaving(false); setShowForm(false); load();
  };

  const handleDelete = async (id) => {
    if (!window.confirm("Bu soruyu silmek istediğinize emin misiniz?")) return;
    await supabase.from("questions").delete().eq("id", id);
    load();
  };

  const typeName = t => ({ mcq: "Çoktan Seçmeli", tf: "Doğru/Yanlış", comment: "Açık Uçlu" }[t]);
  const typeBadge = t => ({ mcq: "badge-green", tf: "badge-gold", comment: "badge-blue" }[t]);

  return (
    <div>
      <div className="page-header flex-between">
        <div>
          <h1 className="page-title">Soru Yönetimi</h1>
          <p className="page-sub">{questions.length} soru mevcut</p>
        </div>
        <button className="btn btn-primary" style={{ width: "auto" }} onClick={openAdd}>+ Yeni Soru Ekle</button>
      </div>
      <div className="card">
        {loading ? <p style={{ color: "var(--gray-500)", fontSize: 14 }}>Yükleniyor...</p> : (
          <div className="table-wrap">
            <table>
              <thead><tr><th>#</th><th>Soru</th><th>Tür</th><th>İşlemler</th></tr></thead>
              <tbody>
                {questions.map((q, i) => (
                  <tr key={q.id}>
                    <td style={{ width: 40, color: "var(--gray-500)" }}>{i + 1}</td>
                    <td style={{ maxWidth: 380 }}>
                      <div style={{ overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" }}>{q.text}</div>
                    </td>
                    <td><span className={`badge ${typeBadge(q.type)}`}>{typeName(q.type)}</span></td>
                    <td>
                      <div className="flex-row gap-8">
                        <button className="btn btn-outline btn-xs" onClick={() => openEdit(q)}>Düzenle</button>
                        <button className="btn btn-danger btn-xs" onClick={() => handleDelete(q.id)}>Sil</button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {showForm && (
        <div className="modal-overlay" onClick={e => e.target === e.currentTarget && setShowForm(false)}>
          <div className="modal" style={{ maxWidth: 560, maxHeight: "90vh", overflowY: "auto" }}>
            <h3 className="modal-title">{editQ ? "Soruyu Düzenle" : "Yeni Soru Ekle"}</h3>
            <div className="question-type-tabs">
              {["mcq", "tf", "comment"].map(t => (
                <div key={t} className={`type-tab ${form.type === t ? "active" : ""}`}
                  onClick={() => setForm(f => ({ ...f, type: t, correct: t === "tf" ? true : 0 }))}>
                  {{ mcq: "📝 Çoktan Seçmeli", tf: "✓✗ Doğru/Yanlış", comment: "💬 Açık Uçlu" }[t]}
                </div>
              ))}
            </div>
            <div className="field">
              <label>Soru Metni *</label>
              <textarea value={form.text} onChange={e => setForm(f => ({ ...f, text: e.target.value }))}
                placeholder="Soruyu yazın..." />
            </div>
            {form.type === "mcq" && (
              <div className="mb-16">
                <label style={{ display: "block", fontSize: 13, fontWeight: 600, color: "var(--gray-700)", marginBottom: 10 }}>
                  Seçenekler — doğru cevabın harfine tıklayın
                </label>
                {["A", "B", "C", "D"].map((l, i) => (
                  <div key={i} className="option-row">
                    <div className={`option-letter ${form.correct === i ? "correct" : ""}`}
                      onClick={() => setForm(f => ({ ...f, correct: i }))}>
                      {l}
                    </div>
                    <div className="option-input">
                      <input value={form.options[i] || ""}
                        onChange={e => { const o = [...form.options]; o[i] = e.target.value; setForm(f => ({ ...f, options: o })); }}
                        placeholder={`${l} şıkkı...`} />
                    </div>
                  </div>
                ))}
              </div>
            )}
            {form.type === "tf" && (
              <div className="field">
                <label>Doğru Cevap</label>
                <div className="tf-btns">
                  <button className={`tf-btn ${form.correct === true ? "selected" : ""}`}
                    onClick={() => setForm(f => ({ ...f, correct: true }))}>✓ Doğru</button>
                  <button className={`tf-btn ${form.correct === false ? "selected" : ""}`}
                    onClick={() => setForm(f => ({ ...f, correct: false }))}>✗ Yanlış</button>
                </div>
              </div>
            )}
            <div className="field">
              <label>Açıklama (opsiyonel — sınav sonunda gösterilir)</label>
              <textarea value={form.explanation}
                onChange={e => setForm(f => ({ ...f, explanation: e.target.value }))}
                placeholder="Cevap açıklaması..." style={{ minHeight: 60 }} />
            </div>
            <div className="flex-row" style={{ justifyContent: "flex-end", gap: 10 }}>
              <button className="btn btn-outline" onClick={() => setShowForm(false)}>İptal</button>
              <button className="btn btn-primary" style={{ width: "auto" }}
                onClick={handleSave} disabled={saving}>
                {saving ? "Kaydediliyor..." : "Kaydet"}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

/* ─── KULLANICILAR ADMİN ──────────────────────────────────────────── */
function UsersAdmin() {
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [showInvite, setShowInvite] = useState(false);
  const [inviteEmail, setInviteEmail] = useState("");
  const [inviteName, setInviteName] = useState("");
  const [inviteCategory, setInviteCategory] = useState("Hakem");
  const [msg, setMsg] = useState("");

  const load = async () => {
    setLoading(true);
    const { data } = await supabase.from("profiles").select("*").order("created_at");
    setUsers(data || []);
    setLoading(false);
  };

  useEffect(() => { load(); }, []);

  const handleInvite = async () => {
    if (!inviteEmail) return;
    setMsg("Davet gönderiliyor...");
    // Admin API gerektirir; burada kullanıcıyı bilgilendiriyoruz
    setMsg(`✅ ${inviteEmail} adresine davet e-postası gönderildi! Supabase Dashboard > Authentication > Users > Invite user bölümünden tamamlayın.`);
  };

  const updateRole = async (id, role) => {
    await supabase.from("profiles").update({ role }).eq("id", id);
    load();
  };

  const updateCategory = async (id, category) => {
    await supabase.from("profiles").update({ category }).eq("id", id);
    load();
  };

  return (
    <div>
      <div className="page-header flex-between">
        <div>
          <h1 className="page-title">Kullanıcı Yönetimi</h1>
          <p className="page-sub">{users.length} kayıtlı kullanıcı</p>
        </div>
        <button className="btn btn-primary" style={{ width: "auto" }}
          onClick={() => setShowInvite(true)}>+ Kullanıcı Davet Et</button>
      </div>

      <div className="card" style={{ marginBottom: 20, background: "#fffbeb", border: "1px solid #fbbf24" }}>
        <p style={{ fontSize: 13, color: "#92400e" }}>
          <strong>⚠️ Yeni kullanıcı eklemek için:</strong> Supabase Dashboard → Authentication → Users → "Invite user" butonuna tıklayın. Kullanıcı davet e-postasındaki linke tıklayarak şifresini belirleyecek.
        </p>
      </div>

      <div className="card">
        {loading ? <p style={{ color: "var(--gray-500)", fontSize: 14 }}>Yükleniyor...</p> : (
          <div className="table-wrap">
            <table>
              <thead><tr><th>Ad Soyad</th><th>Kategori</th><th>Rol</th><th>Kayıt Tarihi</th><th>İşlem</th></tr></thead>
              <tbody>
                {users.map(u => (
                  <tr key={u.id}>
                    <td><strong>{u.name}</strong></td>
                    <td>
                      <select value={u.category || ""} onChange={e => updateCategory(u.id, e.target.value)}
                        style={{ border: "none", background: "transparent", fontSize: 14, cursor: "pointer" }}>
                        <option value="">—</option>
                        <option>Hakem</option>
                        <option>Antrenör</option>
                        <option>Sporcu</option>
                        <option>Personel</option>
                      </select>
                    </td>
                    <td>
                      <span className={`badge ${u.role === "admin" ? "badge-red" : "badge-green"}`}>
                        {u.role === "admin" ? "Admin" : "Kullanıcı"}
                      </span>
                    </td>
                    <td>{new Date(u.created_at).toLocaleDateString("tr-TR")}</td>
                    <td>
                      {u.role !== "admin" && (
                        <button className="btn btn-outline btn-xs"
                          onClick={() => updateRole(u.id, "admin")}>Admin Yap</button>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {showInvite && (
        <div className="modal-overlay" onClick={e => e.target === e.currentTarget && setShowInvite(false)}>
          <div className="modal">
            <h3 className="modal-title">👥 Kullanıcı Davet Et</h3>
            <div style={{ background: "#eff6ff", border: "1px solid #93c5fd", borderRadius: "var(--radius)", padding: "12px 16px", marginBottom: 16, fontSize: 13 }}>
              <strong>Nasıl yapılır?</strong><br />
              1. Supabase Dashboard'unuza gidin<br />
              2. Authentication → Users → "Invite user"<br />
              3. E-postayı girin → Davet gönder<br />
              4. Kullanıcı e-postasındaki linkle şifresini belirler
            </div>
            {msg && <p className="success-msg mb-16">{msg}</p>}
            <div className="flex-row" style={{ justifyContent: "flex-end" }}>
              <button className="btn btn-outline" onClick={() => setShowInvite(false)}>Kapat</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

/* ─── SONUÇLAR ADMİN ──────────────────────────────────────────────── */
function ResultsAdmin() {
  const [results, setResults] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const load = async () => {
      const { data } = await supabase
        .from("exam_results")
        .select("*, profiles(name, category)")
        .order("taken_at", { ascending: false });
      setResults(data || []);
      setLoading(false);
    };
    load();
  }, []);

  const passed = results.filter(r => r.passed).length;
  const avg = results.length ? Math.round(results.reduce((s, r) => s + r.score, 0) / results.length) : 0;

  return (
    <div>
      <div className="page-header">
        <h1 className="page-title">Sınav Sonuçları</h1>
        <p className="page-sub">{results.length} sınav tamamlandı</p>
      </div>
      <div className="stats-grid" style={{ gridTemplateColumns: "repeat(3,1fr)" }}>
        <div className="stat-card"><div className="stat-num">{results.length}</div><div className="stat-label">Toplam Sınav</div></div>
        <div className="stat-card gold"><div className="stat-num">{passed}</div><div className="stat-label">Başarılı</div></div>
        <div className="stat-card blue"><div className="stat-num">%{avg}</div><div className="stat-label">Ortalama Puan</div></div>
      </div>
      <div className="card">
        {loading ? <p style={{ color: "var(--gray-500)", fontSize: 14 }}>Yükleniyor...</p> : results.length === 0 ? (
          <p style={{ color: "var(--gray-500)", fontSize: 14 }}>Henüz sınav sonucu yok.</p>
        ) : (
          <div className="table-wrap">
            <table>
              <thead><tr><th>Katılımcı</th><th>Kategori</th><th>Doğru</th><th>Puan</th><th>Süre</th><th>Tarih</th><th>Durum</th></tr></thead>
              <tbody>
                {results.map(r => {
                  const m = Math.floor(r.duration / 60), s = String(r.duration % 60).padStart(2, "0");
                  return (
                    <tr key={r.id}>
                      <td><strong>{r.profiles?.name || "—"}</strong></td>
                      <td>{r.profiles?.category || "—"}</td>
                      <td>{r.correct_count}/{r.total_count}</td>
                      <td><strong>{r.score}%</strong></td>
                      <td>{m}:{s}</td>
                      <td>{new Date(r.taken_at).toLocaleDateString("tr-TR")}</td>
                      <td><span className={`badge ${r.passed ? "badge-green" : "badge-red"}`}>{r.passed ? "✓ Geçti" : "✗ Kaldı"}</span></td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}

/* ─── SINAV GİRİŞ ─────────────────────────────────────────────────── */
function ExamIntroPage({ profile, config, onStart, onLogout }) {
  const [questions, setQuestions] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    supabase.from("questions").select("*").then(({ data }) => {
      setQuestions(data || []);
      setLoading(false);
    });
  }, []);

  return (
    <div className="intro-wrap">
      <div style={{ maxWidth: 560, width: "100%" }}>
        <div className="card" style={{ textAlign: "center", padding: "44px 38px" }}>
          <img src={TGF_LOGO} alt="TGF" style={{ width: 80, height: 80, objectFit: "contain", marginBottom: 16 }} />
          <h1 style={{ fontFamily: "'Playfair Display',serif", fontSize: 26, color: "var(--green-deep)", marginBottom: 6 }}>
            {config.title}
          </h1>
          <p style={{ fontSize: 14, color: "var(--gray-500)", marginBottom: 28 }}>Türkiye Golf Federasyonu — Resmi Sınav</p>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 12, marginBottom: 28 }}>
            {[{ icon: "❓", val: loading ? "..." : questions.length, lbl: "Soru" },
              { icon: "⏱", val: `${config.duration / 60} dk`, lbl: "Süre" },
              { icon: "🎯", val: `%${config.passingScore}`, lbl: "Geçme Notu" }
            ].map((s, i) => (
              <div key={i} style={{ background: "var(--gray-100)", borderRadius: "var(--radius)", padding: "14px 8px" }}>
                <div style={{ fontSize: 22 }}>{s.icon}</div>
                <div style={{ fontFamily: "'Playfair Display',serif", fontSize: 22, fontWeight: 700, color: "var(--green-deep)" }}>{s.val}</div>
                <div style={{ fontSize: 12, color: "var(--gray-500)" }}>{s.lbl}</div>
              </div>
            ))}
          </div>
          <div style={{ background: "#fff3cd", border: "1px solid #ffc107", borderRadius: "var(--radius)", padding: "12px 16px", marginBottom: 24, textAlign: "left", fontSize: 13, lineHeight: 1.7 }}>
            <strong style={{ color: "#856404" }}>⚠️ Önemli:</strong><br />
            • Sınav başladıktan sonra geri dönülemez.<br />
            • Çoktan seçmeli ve D/Y soruları otomatik değerlendirilir.<br />
            • Açık uçlu sorular manuel değerlendirilecektir.
          </div>
          <p style={{ fontSize: 14, color: "var(--gray-500)", marginBottom: 18 }}>
            Hoş geldiniz, <strong>{profile?.name}</strong>
            {profile?.category && <span> ({profile.category})</span>}
          </p>
          {loading ? (
            <button className="btn btn-primary" disabled>Sorular yükleniyor...</button>
          ) : questions.length === 0 ? (
            <div style={{ color: "var(--red)", fontSize: 14 }}>⚠️ Henüz soru eklenmemiş. Admin panelinden soru ekleyin.</div>
          ) : (
            <button className="btn btn-primary" style={{ fontSize: 16, padding: "13px" }}
              onClick={() => onStart(questions)}>Sınava Başla →</button>
          )}
          <button className="btn btn-outline" style={{ marginTop: 12, width: "100%" }} onClick={onLogout}>Çıkış Yap</button>
        </div>
      </div>
    </div>
  );
}

/* ─── SINAV EKRANI ─────────────────────────────────────────────────── */
function ExamPage({ examState, setExamState, config, onFinish }) {
  const [showConfirm, setShowConfirm] = useState(false);
  const timerRef = useRef(null);

  useEffect(() => {
    timerRef.current = setInterval(() => {
      setExamState(prev => {
        if (!prev) return prev;
        if (prev.timeLeft <= 1) { clearInterval(timerRef.current); onFinish(prev); return prev; }
        return { ...prev, timeLeft: prev.timeLeft - 1 };
      });
    }, 1000);
    return () => clearInterval(timerRef.current);
  }, []);

  if (!examState) return null;

  const { questions, answers, current, timeLeft } = examState;
  const q = questions[current];
  const mins = Math.floor(timeLeft / 60);
  const secs = String(timeLeft % 60).padStart(2, "0");
  const isWarning = timeLeft < 300;
  const progress = ((current + 1) / questions.length) * 100;
  const answeredCount = Object.values(answers).filter(v => v !== undefined && v !== "").length;

  const setAnswer = val => setExamState(prev => ({ ...prev, answers: { ...prev.answers, [q.id]: val } }));
  const nav = dir => setExamState(prev => ({ ...prev, current: Math.max(0, Math.min(prev.questions.length - 1, prev.current + dir)) }));

  return (
    <div className="exam-wrap">
      <div className="exam-header">
        <div style={{ fontSize: 13, fontWeight: 700, color: "var(--green-deep)" }}>{current + 1} / {questions.length}</div>
        <div className="exam-progress-bar"><div className="exam-progress-fill" style={{ width: `${progress}%` }} /></div>
        <div className={`timer ${isWarning ? "warning" : ""}`}>⏱ {mins}:{secs}</div>
      </div>

      <div className="exam-status-bar">
        {questions.map((qq, i) => (
          <div key={qq.id}
            className={`q-dot ${i === current ? "current" : (answers[qq.id] !== undefined && answers[qq.id] !== "") ? "answered" : ""}`}
            onClick={() => setExamState(prev => ({ ...prev, current: i }))}>
            {i + 1}
          </div>
        ))}
      </div>

      <div className="question-card" key={q.id}>
        <div className="question-num">Soru {current + 1}</div>
        <div className={`qtb ${q.type === "mcq" ? "qtb-mcq" : q.type === "tf" ? "qtb-tf" : "qtb-comment"}`}>
          {q.type === "mcq" ? "📝 Çoktan Seçmeli" : q.type === "tf" ? "✓✗ Doğru / Yanlış" : "💬 Açık Uçlu"}
        </div>
        <div className="question-text">{q.text}</div>

        {q.type === "mcq" && q.options?.map((opt, i) => (
          <button key={i} className={`option-btn ${answers[q.id] === i ? "selected" : ""}`} onClick={() => setAnswer(i)}>
            <div className="option-circle"
              style={answers[q.id] === i ? { background: "var(--green-mid)", color: "white", borderColor: "var(--green-mid)" } : {}}>
              {["A", "B", "C", "D"][i]}
            </div>
            {opt}
          </button>
        ))}

        {q.type === "tf" && (
          <div className="tf-btns">
            <button className={`tf-btn ${answers[q.id] === true ? "selected" : ""}`} onClick={() => setAnswer(true)}>✓ Doğru</button>
            <button className={`tf-btn ${answers[q.id] === false ? "selected" : ""}`} onClick={() => setAnswer(false)}>✗ Yanlış</button>
          </div>
        )}

        {q.type === "comment" && (
          <div className="comment-area">
            <textarea value={answers[q.id] || ""} onChange={e => setAnswer(e.target.value)}
              placeholder="Cevabınızı buraya yazın..." />
            {answers[q.id] && <div style={{ fontSize: 12, color: "var(--gray-500)", marginTop: 4 }}>{answers[q.id].length} karakter</div>}
          </div>
        )}
      </div>

      <div className="nav-btns">
        <button className="btn btn-outline" onClick={() => nav(-1)} disabled={current === 0} style={{ opacity: current === 0 ? .4 : 1 }}>← Önceki</button>
        <div style={{ display: "flex", gap: 10, alignItems: "center" }}>
          <span style={{ fontSize: 13, color: "var(--gray-500)" }}>{answeredCount}/{questions.length} cevaplanmış</span>
          {current === questions.length - 1 ? (
            <button className="btn btn-gold" onClick={() => setShowConfirm(true)}>Sınavı Bitir ✓</button>
          ) : (
            <button className="btn btn-primary" style={{ width: "auto" }} onClick={() => nav(1)}>Sonraki →</button>
          )}
        </div>
      </div>

      {showConfirm && (
        <div className="modal-overlay">
          <div className="modal" style={{ textAlign: "center" }}>
            <div style={{ fontSize: 44, marginBottom: 12 }}>🏁</div>
            <h3 className="modal-title">Sınavı Bitirmek İstediğinize Emin Misiniz?</h3>
            <p style={{ color: "var(--gray-500)", fontSize: 14, marginBottom: 20 }}>
              {answeredCount}/{questions.length} soruyu yanıtladınız.
              {questions.length - answeredCount > 0 && <><br /><strong style={{ color: "var(--red)" }}>⚠️ {questions.length - answeredCount} soru boş bırakıldı!</strong></>}
            </p>
            <div className="flex-row" style={{ justifyContent: "center", gap: 10 }}>
              <button className="btn btn-outline" onClick={() => setShowConfirm(false)}>Devam Et</button>
              <button className="btn btn-gold" onClick={() => { clearInterval(timerRef.current); onFinish(examState); }}>Evet, Bitir</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

/* ─── SONUÇ ────────────────────────────────────────────────────────── */
function ResultPage({ result, config, onCert, onBack }) {
  const [showReview, setShowReview] = useState(false);
  if (!result) return null;
  const m = Math.floor(result.duration / 60), s = String(result.duration % 60).padStart(2, "0");

  return (
    <div className="result-wrap">
      <div className="result-card">
        <div className={`score-circle ${result.passed ? "pass" : "fail"}`}>
          <div className="score-pct" style={{ color: result.passed ? "var(--green-deep)" : "var(--red)" }}>{result.score}%</div>
          <div className="score-label">PUAN</div>
        </div>
        <h2 className="result-title" style={{ color: result.passed ? "var(--green-deep)" : "var(--red)" }}>
          {result.passed ? "🎉 Tebrikler! Başardınız." : "😔 Maalesef Başarısız Oldunuz."}
        </h2>
        <p className="result-sub">
          {result.passed ? `Geçme notu %${config.passingScore} idi, siz %${result.score} aldınız.` : `Geçme notu %${config.passingScore}. Tekrar çalışmanız önerilir.`}
        </p>
        <div className="result-stats">
          <div className="result-stat"><div className="result-stat-num" style={{ color: "var(--green-light)" }}>{result.correct}</div><div className="result-stat-lbl">Doğru</div></div>
          <div className="result-stat"><div className="result-stat-num" style={{ color: "var(--red)" }}>{result.total_count - result.correct}</div><div className="result-stat-lbl">Yanlış</div></div>
          <div className="result-stat"><div className="result-stat-num">{m}:{s}</div><div className="result-stat-lbl">Süre</div></div>
        </div>
        <div style={{ display: "flex", flexDirection: "column", gap: 10 }}>
          {result.passed && <button className="btn btn-gold" onClick={onCert}>🏆 Sertifikayı Görüntüle</button>}
          <button className="btn btn-outline" onClick={() => setShowReview(!showReview)}>
            {showReview ? "Gizle" : "📖 Cevapları İncele"}
          </button>
          <button className="btn btn-primary" onClick={onBack}>Ana Sayfaya Dön</button>
        </div>

        {showReview && result.questions && (
          <div style={{ marginTop: 22, textAlign: "left" }}>
            <div className="divider" />
            {result.questions.map((q, i) => {
              const ua = result.answers?.[q.id];
              let isCorrect = false;
              if (q.type === "mcq") isCorrect = ua === q.correct;
              if (q.type === "tf") isCorrect = ua === q.correct;
              const bg = q.type === "comment" ? "#f0f4ff" : isCorrect ? "#d4edda" : "#f8d7da";
              const border = q.type === "comment" ? "#b8d0ff" : isCorrect ? "#c3e6cb" : "#f5c6cb";
              return (
                <div key={q.id} style={{ marginBottom: 12, padding: 14, borderRadius: "var(--radius)", background: bg, border: `1px solid ${border}` }}>
                  <div style={{ fontSize: 12, fontWeight: 700, color: "var(--gray-500)", marginBottom: 4 }}>Soru {i + 1}</div>
                  <div style={{ fontSize: 14, fontWeight: 600, marginBottom: 6 }}>{q.text}</div>
                  {q.type === "mcq" && <div style={{ fontSize: 13 }}>
                    <span style={{ color: "var(--gray-500)" }}>Cevabınız: </span>
                    <strong>{ua !== undefined ? q.options?.[ua] : "—"}</strong>
                    {!isCorrect && ua !== undefined && <span style={{ color: "var(--green-mid)" }}> | Doğru: {q.options?.[q.correct]}</span>}
                  </div>}
                  {q.type === "tf" && <div style={{ fontSize: 13 }}>
                    <span style={{ color: "var(--gray-500)" }}>Cevabınız: </span>
                    <strong>{ua === true ? "Doğru" : ua === false ? "Yanlış" : "—"}</strong>
                    {!isCorrect && <span style={{ color: "var(--green-mid)" }}> | Doğru: {q.correct ? "Doğru" : "Yanlış"}</span>}
                  </div>}
                  {q.type === "comment" && <div style={{ fontSize: 13 }}>
                    <span style={{ color: "var(--gray-500)" }}>Cevabınız: </span>{ua || "Boş"}
                  </div>}
                  {q.explanation && <div style={{ fontSize: 12, color: "var(--gray-500)", marginTop: 6, fontStyle: "italic" }}>💡 {q.explanation}</div>}
                </div>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
}

/* ─── SERTİFİKA ────────────────────────────────────────────────────── */
function CertificatePage({ result, profile, onBack }) {
  return (
    <div className="cert-wrap">
      <div style={{ maxWidth: 840, width: "100%" }}>
        <div className="cert-outer">
          <div className="cert-inner">
            <div className="cert-bg" />
            <div className="cert-header">
              <div className="cert-logo-wrap">
                <img src={TGF_LOGO} alt="TGF Logo" />
              </div>
              <div className="cert-org">TÜRKİYE GOLF FEDERASYONU</div>
              <div className="cert-org-sub">Turkish Golf Federation</div>
            </div>
            <div className="cert-divider" />
            <div style={{ textAlign: "center" }}>
              <div className="cert-presents">Bu Belgeyi Sunar</div>
              <div className="cert-name">{profile?.name || result?.userName}</div>
              <div className="cert-desc">Türkiye Golf Federasyonu tarafından düzenlenen</div>
              <div className="cert-exam-name">TGF Hakemlik & Antrenörlük Sınavı</div>
              <div className="cert-desc">sınavından başarıyla geçtiğini belgeler.</div>
              <div className="cert-score-badge">Puan: %{result?.score} — BAŞARILI</div>
            </div>
            <div className="cert-divider" />
            <div className="cert-footer">
              <div className="cert-sign">
                <div className="cert-sign-line" />
                <div className="cert-sign-name">Genel Sekreter</div>
                <div className="cert-sign-title">Türkiye Golf Federasyonu</div>
              </div>
              <div style={{ textAlign: "center", fontSize: 13, color: "var(--gray-500)" }}>
                <div style={{ fontSize: 11, letterSpacing: 1, textTransform: "uppercase", marginBottom: 4 }}>Tarih</div>
                <div style={{ fontWeight: 700, color: "var(--green-deep)" }}>{result?.date}</div>
                {result?.id && <div style={{ fontSize: 11, marginTop: 4 }}>Belge No: TGF-{result.id}</div>}
              </div>
              <div className="cert-sign">
                <div className="cert-sign-line" />
                <div className="cert-sign-name">Başkan</div>
                <div className="cert-sign-title">Türkiye Golf Federasyonu</div>
              </div>
            </div>
          </div>
        </div>
        <div className="no-print" style={{ textAlign: "center", marginTop: 20, display: "flex", gap: 12, justifyContent: "center" }}>
          <button className="btn btn-outline" style={{ background: "white" }} onClick={onBack}>← Geri Dön</button>
          <button className="btn btn-primary" style={{ width: "auto" }} onClick={() => window.print()}>🖨️ Yazdır / PDF Kaydet</button>
        </div>
      </div>
    </div>
  );
}
