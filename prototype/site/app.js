var A=[
{id:"str",n:"Strength",e:"🏋️",bpm:128,mode:"glance",sub:"Dumbbell squat · sets & rests",cues:[
[0,"form","Feet shoulder-width. Brace your trunk before each rep."],[.06,"set","Set 1 starts now. Smooth on the way up, slower on the way down."],[.28,"rest","Rest. Slow breaths in through the nose. Shake out your legs."],
[.36,"set","Set 2. Keep your knees tracking over your toes."],[.58,"rest","Rest. Sip water. Next set is the last."],[.66,"set","Set 3. Same depth as set 1; quality over speed."],[.9,"form","Finished. Walk it out and let your heart rate settle."]]},
{id:"walk",n:"Walking",e:"🚶",bpm:112,mode:"glance",sub:"Pace-matched music",cues:[
[0,"pace","Easy start. Aim for a pace where you can still talk."],[.25,"form","Shoulders back, eyes up, let your arms swing naturally."],[.5,"pace","Halfway. Pick up your pace slightly for two minutes."],[.7,"pace","Back to easy pace. Shorten your stride if you feel it in your shins."],[.92,"form","Almost done. Slow down gradually for the last minute."]]},
{id:"yoga",n:"Yoga",e:"🧘",bpm:58,mode:"dim",sub:"Calm pads · paced poses",cues:[
[0,"breath","Settle in. Breathe in for four, out for six."],[.2,"pose","Cat and cow. Move with your breath, never into pain."],[.4,"pose","Downward dog. Bend your knees if your hamstrings are tight."],[.6,"pose","Low lunge, right side. Keep your front knee over your ankle."],[.75,"pose","Switch to the left side."],[.9,"breath","Lie back. Let your whole body get heavy."]]},
{id:"house",n:"Housework",e:"🧹",bpm:104,mode:"glance",sub:"Chore sprints",cues:[
[0,"plan","Pick one room. Clear surfaces first, floors last."],[.33,"tip","Switch task. Standing straight beats bending, so use a long-handled tool."],[.66,"tip","Final stretch. Put away anything that has no home."],[.93,"plan","Last two minutes: quick reset of the room and you’re done."]]},
{id:"yard",n:"Yard Work",e:"🌿",bpm:100,mode:"glance",sub:"Lift smart, hydrate",cues:[
[0,"safety","Gloves on. Check the area for hazards before you start."],[.3,"safety","Water break. Hydrate before you feel thirsty."],[.55,"form","Lifting: bend your knees, hold the load close, don’t twist."],[.8,"safety","Switch sides or tasks to spread the load on your back."]]},
{id:"drive",n:"Driving",e:"🚗",bpm:0,mode:"voice",sub:"Voice only · eyes on the road",cues:[
[0,"safety","Audio is set. Phone stays put while you drive."],[.5,"tip","Halfway there. Take a break soon if you feel drowsy."],[.92,"tip","Nearly there. Finish your listening when you’ve parked."]]},
{id:"study",n:"Study",e:"📚",bpm:70,mode:"dim",sub:"Focus blocks with breaks",cues:[
[0,"focus","One goal for this block. Say it out loud."],[.45,"break","Break. Stand up, look far away for twenty seconds."],[.55,"focus","Back in. Start with the hardest item."],[.9,"focus","Wrap up. Write down where you’ll resume."]]}];
var LIB={book:[["The Time Machine, Ch. 1–3",34],["Pride and Prejudice, Ch. 5",21],["Moby-Dick, Ch. 1",14],["Dracula, Ch. 2",28],["Walden, Ch. 1",46]],
pod:[["Ad-free interview (sample)",42],["Short history episode",18],["Science roundup",27],["Deep dive",58]]};

var SRC={a:["ACSM position stand: progression models in resistance training",2009],b:["CDC: measuring physical activity intensity (talk test)","web"],c:["WHO guidelines on physical activity and sedentary behaviour",2020],d:["Zaccaro et al.: breath control systematic review, Front Hum Neurosci",2018],e:["NIOSH ergonomic guidelines for manual material handling",2007],f:["NHTSA: drowsy driving","web"],g:["American Optometric Association: 20-20-20 rule","web"],h:["NIOSH: heat stress and hydration","web"]};
var CITE={str:["-","a","a","-","-","a","-"],walk:["b","-","b","-","-"],yoga:["d","-","-","-","-","d"],house:["-","e","-","-"],yard:["-","h","e","e"],drive:["-","f","-"],study:["-","g","-","-"]};

var NEW=[{"id": "run", "n": "Running", "e": "🏃", "bpm": 165, "mode": "glance", "sub": "Cadence-matched music", "cues": [[0, "pace", "Easy start. Run at a pace where you can still talk."], [0.35, "form", "Relaxed shoulders, quick light steps."], [0.7, "pace", "Hold your pace and breathe steadily."], [0.92, "form", "Slow to a walk for the last minute and let your heart rate drop."]]}, {"id": "cyc", "n": "Cycling", "e": "🚴", "bpm": 100, "mode": "glance", "sub": "Spin-matched music", "cues": [[0, "form", "Check your saddle height; knees slightly bent at the bottom."], [0.3, "form", "Relax your hands and shoulders; spin smoothly."], [0.6, "pace", "Pick up the cadence for two minutes."], [0.9, "pace", "Ease off and spin out your legs."]]}, {"id": "box", "n": "Boxing", "e": "🥊", "bpm": 130, "mode": "glance", "sub": "Round-based cues", "cues": [[0, "form", "Stance: feet shoulder-width, hands up by your chin."], [0.2, "form", "Jab, cross, return to guard each time."], [0.55, "pace", "Next round. Add a hook and breathe out on each punch."], [0.9, "pace", "Cool down: shake out your arms and breathe."]]}, {"id": "hiit", "n": "HIIT", "e": "⚡", "bpm": 140, "mode": "glance", "sub": "Work and rest intervals", "cues": [[0, "plan", "Four moves, 30 seconds each. Work hard, then rest 30."], [0.25, "form", "Quality over speed. Reset if your form slips."], [0.6, "pace", "Halfway. Keep your breathing controlled."], [0.92, "form", "Finish easy. Walk and sip water."]]}, {"id": "cook", "n": "Cooking", "e": "🍳", "bpm": 96, "mode": "glance", "sub": "Kitchen time", "cues": [[0, "plan", "Read the recipe through and set out your ingredients first."], [0.3, "safety", "Use a stable cutting board and curl your fingertips when you slice."], [0.6, "safety", "Check the heat and use dry oven mitts."], [0.9, "safety", "Wash hands and boards after raw meat, and chill leftovers within two hours."]]}, {"id": "sleep", "n": "Sleep", "e": "🌙", "bpm": 50, "mode": "dim", "sub": "Rest & unwind", "cues": [[0, "breath", "Dim the lights. Breathe in for four, out for six."], [0.35, "tip", "Let your jaw and shoulders soften."], [0.7, "tip", "No need to try to sleep. Just rest."]]}],EX={"str": [["Dumbbell Squat", "Quads, glutes, hamstrings", "Dumbbells at your sides, feet shoulder-width. Sit your hips back and down until thighs are about parallel, then stand tall.", "Knees tracking over toes, chest up, heels planted.", "3 × 12", "Feet shoulder-width, dumbbells at your sides. Brace your trunk before each rep.", "Set 2. Keep your knees tracking over your toes."], ["Bench Press", "Chest, front shoulders, triceps", "Lie back, feet flat, shoulder blades pinched. Lower to mid-chest, then press until your arms are straight.", "Wrists stacked over elbows; use a spotter or safety rails.", "3 × 8–10", "Lie back, feet flat, shoulder blades pinched together.", "Set 2. Keep your wrists stacked over your elbows."], ["Lat Pulldown", "Lats, upper back, biceps", "Sit with thighs locked under the pad. Pull the bar to your upper chest, driving elbows down, then return slowly.", "Don’t lean far back or yank the bar with momentum.", "3 × 10–12", "Sit tall with your thighs locked under the pad.", "Set 2. Drive your elbows down; don’t lean back to cheat."], ["Dumbbell Curl", "Biceps, forearms", "Stand tall, elbows pinned to your sides. Curl up, pause, then lower for a slow count of three.", "No swinging; keep your shoulders still.", "3 × 12", "Stand tall with your elbows pinned to your sides.", "Set 2. Lower slowly and keep your shoulders still."]], "run": [["Outdoor Run", "Legs, glutes, calves, heart", "Warm up with a brisk walk, then ease into a pace where you can talk. Quick, relaxed steps landing under your hips.", "Traffic and uneven ground; build weekly distance gradually.", "20–40 min easy", "Warm up with two minutes of brisk walking, then ease into an easy run.", "Quick, relaxed steps, landing under your hips."], ["Treadmill Run", "Legs, glutes, calves, heart", "Try a 1% incline to mimic outdoors. Keep your hands off the rails and look ahead.", "Clip on the safety key; don’t grip the rails.", "20–40 min easy", "Clip on the safety key and start at a walking pace.", "Hands off the rails, eyes ahead."]], "cyc": [["Indoor Cycling", "Quads, glutes, calves", "Set the saddle so your knee is slightly bent at the bottom. Hold a smooth cadence of about 80–100 rpm.", "Relax your hands and shoulders; avoid a tight grip.", "30–45 min", "Set the saddle so your knee is slightly bent at the bottom of the stroke.", "Relax your hands and spin smoothly."], ["Outdoor Cycling", "Quads, glutes, calves", "Helmet on, check brakes and tires. Ride with traffic, signal turns, keep a steady cadence.", "Traffic, gravel and wet roads.", "30–60 min", "Helmet on. Check your brakes and tires.", "Ride with traffic and signal your turns."]], "box": [["Shadow Boxing", "Shoulders, core, legs", "Feet shoulder-width, hands by your chin. Throw jab and cross, rotating from the hips, and return hands to guard.", "Don’t lock your elbows at full extension.", "3–5 rounds of 2 min", "Stance: feet shoulder-width, hands up by your chin.", "Rotate from your hips and return to guard."], ["Heavy Bag", "Shoulders, core, legs, grip", "Wrap your hands, glove up, and work 2-minute rounds of combinations with rests between.", "Protect your wrists; stay loose until impact.", "3–5 rounds of 2 min", "Wrap your hands and glove up. Start with easy jabs.", "Stay loose and breathe out on each punch."]], "walk": [["Outdoor Walk", "Legs, glutes, heart", "Walk tall with a natural arm swing at a pace where you can still talk.", "Curbs and uneven ground.", "20–45 min", "Easy start. Walk at a pace where you can still talk.", "Shoulders back, eyes up, arms swinging naturally."], ["Treadmill Walk", "Legs, glutes, heart", "Try a slight incline for extra effort and avoid leaning on the rails.", "Hold the rails only for balance.", "20–45 min", "Start slow, then settle into a steady pace.", "Look ahead and let your arms swing naturally."]], "hiit": [["Bodyweight Circuit", "Full body", "Pick a protocol above, then use movements you can do hard and safely, such as bike or run intervals or full-body moves.", "Quality over speed; stop for sharp pain or dizziness.", "4 moves × 3 rounds", "Four moves: squats, push-ups, mountain climbers, plank. Thirty seconds each.", "Quality over speed. Reset if your form slips."]], "yoga": [["Gentle Yoga", "Whole body, spine, hips", "Flow slowly between poses, matching movement to your breath.", "Never push into pain; use bent knees or blocks.", "20–45 min", "Settle in. Breathe in for four, out for six.", "Cat and cow. Move with your breath, never into pain."], ["Stretching", "Hamstrings, hips, shoulders, back", "Hold each stretch 20–30 seconds, breathing slowly, without bouncing.", "Mild tension only, never sharp pain.", "15–30 min", "Settle in. Breathe slowly and stay relaxed.", "Hamstring stretch. Hold 20 seconds, no bouncing."]]},IM={"str": 0, "run": 0, "cyc": 0, "box": 0, "walk": 0, "hiit": 0, "yoga": 4, "house": 2, "yard": 1, "drive": 3, "study": 5, "cook": 6, "sleep": 7};
var TASKACT={"id": "tasks", "n": "Tasks", "e": "🗂️", "bpm": 70, "mode": "glance", "wl": "Focus", "sub": "Office work, accounts, taxes", "cues": [[0, "focus", "Pick one task and write its first step. Keep your phone out of reach."], [0.2, "focus", "Start with the hardest part while your energy is high."], [0.45, "break", "Break. Stand up, stretch your back, and look at something far away for twenty seconds."], [0.5, "focus", "Back in. Reopen where you stopped and note the next step."], [0.75, "posture", "Posture check: feet flat, screen at eye level, shoulders relaxed."], [0.92, "wrap", "Wrap up. Write down where you’ll resume and what’s left."]]};EX.tasks=[["Office Work", "Deep focus, planning", "Pick one task, close extra tabs, work in a single block, and note your progress at the end.", "Multitasking and notifications.", "25–50 min blocks", "Close extra tabs and silence notifications. One task only.", "Start with the hardest piece. Don’t check messages yet."], ["Reconcile Accounts", "Accuracy, matching", "Match each bank line to a ledger entry, mark it cleared, list the unmatched items, then compare ending balances.", "Transposed digits and duplicates; recheck any difference before adjusting.", "30–60 min", "Open your statement and ledger side by side. Check the starting balances first.", "Match line by line and mark each one cleared. List anything unmatched."], ["File Taxes", "Organization, deadlines", "Gather income forms and receipts, work section by section, and keep a copy of everything you file.", "Verify figures and deadlines with official sources or a professional; this app is not tax advice.", "45–60 min", "Gather your forms and receipts into one place before you start.", "Work section by section. Note any figure you’re unsure about."], ["Inbox & Admin", "Triage, follow-ups", "Sort in one pass: reply if it takes under two minutes, schedule it if longer, archive the rest.", "Rereading; decide once per item.", "15–30 min", "Open your inbox and decide once per message.", "Reply now if it takes under two minutes; otherwise schedule it."]];NEW.push(TASKACT);A=A.concat(NEW);SRC.o=["OSHA: computer workstations eTool","web"];CITE.tasks=["-","-","g","-","o","-"];var STEPS={"house": ["Clear surfaces", "Gather dishes and laundry", "Wipe counters", "Sweep or vacuum", "Final reset"], "cook": ["Read the recipe, set out ingredients", "Prep and chop", "Start the heat", "Plate and serve", "Wash up"], "yard": ["Gear up, check the area", "Mow or rake", "Trim edges", "Haul debris", "Water and put tools away"], "study": ["Set one goal", "Work block 1", "Break", "Work block 2", "Note where to resume"], "tasks:0": ["Define one task", "Close distractions", "Work the hardest part", "Review", "Note next step"], "tasks:1": ["Match starting balances", "Match transactions", "List unmatched items", "Resolve differences", "Confirm ending balance"], "tasks:2": ["Gather forms and receipts", "Enter income", "Enter deductions", "Review totals", "Save a copy"], "tasks:3": ["Archive the obvious", "Reply to quick ones", "Schedule the rest", "Flag follow-ups", "Reach inbox zero"]};
SRC.i=["USDA FSIS: leftovers and food safety","web"];CITE.run=["b","-","-","-"];CITE.cyc=["-","-","-","-"];CITE.box=["-","-","-","-"];CITE.hiit=["-","-","-","-"];CITE.cook=["-","-","-","i"];CITE.sleep=["d","-","-"];

var F=function(d,x){return'<g stroke="#fff" stroke-width="7" stroke-linecap="round" fill="none"><circle cx="'+x[0]+'" cy="'+x[1]+'" r="11" fill="#fff"/><path d="'+d+'"/></g>'};
var ART={
str:["#0f3b44","#07151d",'<g fill="#e6f7f5"><rect x="130" y="96" width="140" height="8" rx="4"/><rect x="112" y="72" width="18" height="56" rx="5"/><rect x="270" y="72" width="18" height="56" rx="5"/><rect x="96" y="82" width="14" height="36" rx="4"/><rect x="290" y="82" width="14" height="36" rx="4"/></g>'],
run:["#ff8a5c","#6a3fa0",F("M198 74L190 116M198 84L224 98L216 120M198 84L172 92L166 114M190 116L216 138L206 166M190 116L168 142L148 152",[202,58])+'<rect y="168" width="400" height="32" fill="#2a1a40" opacity=".6"/>'],
walk:["#7fd3a0","#2b6d68",F("M200 74L200 118M200 84L222 108M200 84L180 108M200 118L214 166M200 118L186 166",[200,58])+'<rect y="168" width="400" height="32" fill="#1d5a50" opacity=".7"/>'],
cyc:["#5cc8ff","#1b4d7a",'<g stroke="#fff" stroke-width="6" fill="none" stroke-linecap="round"><circle cx="140" cy="140" r="34"/><circle cx="270" cy="140" r="34"/><path d="M140 140L190 140L170 100L235 100L270 140M190 140L215 100M170 100L162 90"/><circle cx="205" cy="62" r="11" fill="#fff"/><path d="M205 74L190 100M198 80L238 98"/></g>'],
box:["#5a1520","#1a0b10",'<circle cx="150" cy="105" r="36" fill="#e53b3b"/><circle cx="250" cy="90" r="36" fill="#ff5a4a"/><rect x="135" y="72" width="30" height="12" rx="6" fill="#fff" opacity=".8"/><rect x="235" y="58" width="30" height="12" rx="6" fill="#fff" opacity=".8"/>'],
hiit:["#8a3fc8","#e0457b",'<polygon points="215,30 150,110 195,110 175,175 255,85 207,85" fill="#ffd45a"/>'],
yoga:["#f6a96b","#7b4fa0",'<circle cx="200" cy="120" r="70" fill="#ffd9a8" opacity=".5"/><g fill="#fff"><circle cx="200" cy="76" r="12"/><path d="M200 90L170 140L230 140Z"/><ellipse cx="200" cy="148" rx="56" ry="12"/></g>'],
house:["#6fb5e6","#3a6fa8",'<g fill="none" stroke="#fff" stroke-width="6" stroke-linejoin="round"><path d="M130 110L200 50L270 110V160H130Z"/><rect x="185" y="125" width="30" height="35"/></g><g fill="#fff"><circle cx="300" cy="60" r="5"/><circle cx="320" cy="85" r="3"/><circle cx="105" cy="70" r="4"/></g>'],
yard:["#8fd7ff","#3a9a5a",'<circle cx="200" cy="55" r="26" fill="#ffe27a"/><rect x="95" y="110" width="12" height="50" fill="#5a3b1e"/><circle cx="101" cy="95" r="34" fill="#1f8a4c"/><rect x="290" y="115" width="12" height="45" fill="#5a3b1e"/><circle cx="296" cy="100" r="30" fill="#27a85d"/><rect y="160" width="400" height="40" fill="#1c6b3a"/>'],
drive:["#ff9a5c","#3b2a5e",'<circle cx="200" cy="92" r="30" fill="#ffd27a"/><polygon points="190,100 210,100 330,200 70,200" fill="#2a2f3a"/><path d="M200 105V200" stroke="#ffd45a" stroke-width="4" stroke-dasharray="14 12"/>'],
study:["#3a2a1a","#0e1a22",'<circle cx="300" cy="70" r="46" fill="#ffd27a" opacity=".3"/><circle cx="300" cy="70" r="12" fill="#ffd27a"/><rect x="130" y="80" width="130" height="80" rx="8" fill="#1d2b36" stroke="#fff" stroke-width="5"/><rect x="110" y="165" width="170" height="10" rx="5" fill="#fff"/>'],
cook:["#4a2a14","#150c08",'<ellipse cx="190" cy="130" rx="70" ry="18" fill="#222" stroke="#fff" stroke-width="3"/><rect x="255" y="124" width="60" height="10" rx="5" fill="#222" stroke="#fff" stroke-width="3"/><g fill="none" stroke="#fff" stroke-width="5" stroke-linecap="round" opacity=".8"><path d="M160 105Q150 85 162 70T160 40"/><path d="M195 105Q185 85 197 70T195 40"/><path d="M230 105Q220 85 232 70T230 40"/></g>'],
sleep:["#142a5c","#050a1c",'<circle cx="200" cy="85" r="44" fill="#f5f0c8"/><circle cx="222" cy="75" r="40" fill="#0d1b3d"/><g fill="#fff"><circle cx="90" cy="50" r="3"/><circle cx="130" cy="110" r="2"/><circle cx="300" cy="45" r="3"/><circle cx="330" cy="120" r="2"/><circle cx="260" cy="150" r="2"/></g>']};
function svgUri(id){var a=ART[id],s='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 200" preserveAspectRatio="xMidYMid slice"><defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="'+a[0]+'"/><stop offset="1" stop-color="'+a[1]+'"/></linearGradient></defs><rect width="400" height="200" fill="url(#g)"/>'+a[2]+'</svg>';return"data:image/svg+xml,"+encodeURIComponent(s).replace(/\(/g,"%28").replace(/\)/g,"%29")}

ART.tasks=["#2a3b57","#0e1a2c",'<rect x="140" y="40" width="120" height="130" rx="10" fill="#f3f7fa"/><rect x="170" y="30" width="60" height="22" rx="8" fill="#35e4d4"/><g stroke="#2a3b57" stroke-width="5" stroke-linecap="round" fill="none"><path d="M158 80l8 8 14-16M158 110l8 8 14-16M158 140l8 8 14-16"/><path d="M195 82h50M195 112h50M195 142h50" stroke="#9fb3c2"/></g>'];

/* ===== Ponumika V5 · v6 data: more cardio, reading, meditation ===== */
SRC.m=["Goyal et al.: meditation programs and psychological stress, JAMA Intern Med",2014,"https://doi.org/10.1001/jamainternmed.2013.13018"];
SRC.j=["American Academy of Ophthalmology: 20-20-20 rule for eye strain","web","https://www.aao.org/eye-health/tips-prevention/computer-usage"];
var NEWER=[
{id:"swim",n:"Swimming",e:"🏊",bpm:120,mode:"glance",sub:"Laps, steady or intervals",cues:[[0,"form","Easy first lengths. Long strokes, and breathe out steadily underwater."],[.3,"pace","Count your strokes per length and try to keep the count steady."],[.6,"form","Rotate from the hips, not just the shoulders."],[.85,"pace","Swim easy for the last lengths and let your heart rate settle."]]},
{id:"row",n:"Rowing",e:"🚣",bpm:130,mode:"glance",sub:"Erg or boat, steady or intervals",cues:[[0,"form","Drive with your legs first, then lean back, then pull the handle to your ribs."],[.3,"pace","Aim for a steady stroke rate around 20 to 26 per minute."],[.6,"form","On the way back, arms first, then body, then legs. Keep your chest tall."],[.9,"pace","Ease the stroke rate down for the last minute."]]},
{id:"ell",n:"Elliptical",e:"🦵",bpm:125,mode:"glance",sub:"Low-impact cardio",cues:[[0,"form","Stand tall with a light grip and let your legs set the rhythm."],[.4,"pace","Adjust the resistance so you can still talk in full sentences."],[.7,"form","Try a few minutes in reverse to change which muscles work."],[.92,"pace","Lower the resistance and ease off for a minute."]]},
{id:"stairs",n:"Stair Climber",e:"🪜",bpm:130,mode:"glance",sub:"Stairs or machine",cues:[[0,"form","Step fully onto each stair and keep your hands light on the rails."],[.35,"form","Stand tall with hips under shoulders; avoid leaning on the rails."],[.65,"pace","Hold a pace you can sustain. Slow down if your breathing turns ragged."],[.9,"pace","Slow the steps for a minute to cool down."]]},
{id:"read",n:"Reading",e:"📖",bpm:60,mode:"dim",wl:"Focus",sub:"Quiet reading blocks",cues:[[0,"focus","Silence notifications and pick one thing to read."],[.4,"break","Look up and focus on something far away for twenty seconds."],[.55,"focus","Jot down one idea you want to keep."],[.92,"focus","Mark where you stopped so you can resume easily."]]},
{id:"med",n:"Meditation",e:"🧘‍♂️",bpm:50,mode:"dim",sub:"Timer, bell and guidance",cues:[[0,"settle","Settle in."]]}];
A=A.concat(NEWER);
CITE.swim=["-","-","-","-"];SRC.rb=["British Rowing: technique (legs, body, arms on the drive; reversed on the recovery; recovery about twice the drive)","web","https://www.britishrowing.org/indoor-rowing/go-row-indoor/how-to-indoor-row/british-rowing-technique/"];SRC.rs=["Soper & Hume: towards an ideal rowing technique, Sports Med",2004,"https://doi.org/10.2165/00007256-200434120-00003"];SRC.rc=["Concept2: drive to recovery ratio should be 1:2","web","https://www.concept2.com/indoor-rowers/training/tips-and-general-info/how-to-row-harder"];CITE.row=["rb","-","rb","-"];CITE.ell=["-","b","-","-"];CITE.stairs=["-","-","-","-"];CITE.read=["-","j","-","-"];CITE.med=["m"];
ART.swim=["#2fb6e8","#0b3f7a",'<g fill="none" stroke="#fff" stroke-width="5" stroke-linecap="round" opacity=".7"><path d="M20 140q30-18 60 0t60 0 60 0 60 0 60 0 60 0"/><path d="M0 165q30-18 60 0t60 0 60 0 60 0 60 0 60 0 60 0"/></g><circle cx="230" cy="100" r="13" fill="#fff"/><path d="M210 118q-30 12-70 6M238 112l40-24" stroke="#fff" stroke-width="8" stroke-linecap="round" fill="none"/>'];
ART.row=["#4fa3d1","#17365d",'<g stroke="#fff" stroke-width="6" stroke-linecap="round" fill="none"><path d="M80 130h240l-30 22H110z" fill="#fff" fill-opacity=".25"/><path d="M180 130L240 40M120 80l140 64"/></g><circle cx="190" cy="90" r="12" fill="#fff"/><rect y="168" width="400" height="32" fill="#0f2b4a" opacity=".6"/>'];
ART.ell=["#7a5cff","#2a1a6a",'<g stroke="#fff" stroke-width="6" stroke-linecap="round" fill="none"><ellipse cx="200" cy="145" rx="70" ry="14"/><path d="M160 140l30-90M240 140l-30-90M175 50h50"/></g><circle cx="200" cy="38" r="11" fill="#fff"/>'];
ART.stairs=["#ff7a59","#5a1e55",'<g fill="#fff" opacity=".9"><rect x="90" y="150" width="60" height="14"/><rect x="150" y="130" width="60" height="14"/><rect x="210" y="110" width="60" height="14"/><rect x="270" y="90" width="60" height="14"/></g><circle cx="240" cy="62" r="11" fill="#fff"/><path d="M240 74v30M240 84l-16 14M240 84l16 12M240 104l-10 20M240 104l12 12" stroke="#fff" stroke-width="6" stroke-linecap="round" fill="none"/>'];
ART.read=["#6a4a2a","#1c1209",'<g fill="#fff6e0"><path d="M200 70q-45-20-85-6v90q40-14 85 6z"/><path d="M200 70q45-20 85-6v90q-40-14-85 6z" opacity=".9"/></g><g stroke="#b99a66" stroke-width="3" fill="none"><path d="M130 90q30-8 55 4M130 108q30-8 55 4M215 94q25-12 55-4M215 112q25-12 55-4"/></g><circle cx="320" cy="48" r="16" fill="#ffd27a" opacity=".5"/>'];
ART.med=["#3b2d6e","#0a0a1f",'<circle cx="200" cy="100" r="78" fill="#7a63d8" opacity=".25"/><circle cx="200" cy="100" r="52" fill="#9a86f0" opacity=".25"/><g fill="#fff"><circle cx="200" cy="66" r="13"/><path d="M200 82q-34 12-44 54h88q-10-42-44-54z"/><ellipse cx="200" cy="140" rx="64" ry="12"/></g>'];

/* ===== Ponumika V5 · v7 data: Cleaning, Laundry, Boxing, study evidence, sources ===== */
/* Every source below was resolved against Crossref (DOI) or is a named official page. */
SRC.xs=["Saxbe & Repetti: home environment, mood and cortisol, Pers Soc Psychol Bull",2009,"https://doi.org/10.1177/0146167209352864"];
SRC.xh=["Hanley et al.: washing dishes to wash the dishes (mindfulness, randomized), Mindfulness",2014,"https://doi.org/10.1007/s12671-014-0360-9"];
SRC.xa=["Ainsworth et al.: 2011 Compendium of Physical Activities, Med Sci Sports Exerc",2011,"https://doi.org/10.1249/MSS.0b013e31821ece12"];
SRC.xo=["Longitudinal associations of housework with frailty and mortality in older adults (observational), BMC Geriatrics",2022,"https://doi.org/10.1186/s12877-022-03591-6"];
SRC.xc=["CDC: laundry guidance (follow the care label; hot water not required for ordinary loads)","web","https://www.cdc.gov/mrsa/community/environment/laundry.html"];
SRC.xd=["Dunlosky et al.: effective learning techniques, Psychol Sci Public Interest",2013,"https://doi.org/10.1177/1529100612453266"];
SRC.xe=["Cepeda et al.: distributed practice in verbal recall, Psychol Bull",2006,"https://doi.org/10.1037/0033-2909.132.3.354"];
SRC.xr=["Roediger & Karpicke: test-enhanced learning, Psychol Sci",2006,"https://doi.org/10.1111/j.1467-9280.2006.01693.x"];
SRC.xg=["Ariga & Lleras: brief and rare mental breaks keep you focused, Cognition",2011,"https://doi.org/10.1016/j.cognition.2010.12.007"];
SRC.xw=["Ward et al.: the mere presence of your smartphone and cognitive capacity, JACR",2017,"https://doi.org/10.1086/691462"];
SRC.xk=["Kämpfe et al.: background music and adult listeners (meta-analysis), Psychol Music",2010,"https://doi.org/10.1177/0305735610376261"];
SRC.xb=["Chaabène et al.: amateur boxing, physical and physiological attributes, Sports Med",2014,"https://doi.org/10.1007/s40279-014-0274-7"];
SRC.xl=["Slimani et al.: performance aspects and physiological responses in male amateur boxing, J Strength Cond Res",2017,"https://doi.org/10.1519/jsc.0000000000001643"];
SRC.xi=["Gibala et al.: low-volume high-intensity interval training, J Physiol",2012,"https://doi.org/10.1113/jphysiol.2011.224725"];
SRC.xj=["Jump rope training and physical fitness in young people (systematic review with meta-analysis), J Sports Sci",2022,"https://doi.org/10.1080/02640414.2022.2099161"];
SRC.xm=["Karageorghis & Priest: music in the exercise domain, Int Rev Sport Exerc Psychol",2012,"https://doi.org/10.1080/1750984X.2011.631026"];
SRC.xt=["Terry et al.: effects of music in exercise and sport (meta-analysis), Psychol Bull",2020,"https://doi.org/10.1037/bul0000216"];
SRC.xz=["de Witte et al.: music interventions and stress-related outcomes (meta-analysis), Health Psychol Rev",2019,"https://doi.org/10.1080/17437199.2019.1627897"];
SRC.xp=["Cochrane review: listening to music for insomnia in adults",2022,"https://doi.org/10.1002/14651858.CD010459.pub3"];

A=A.filter(function(a){return["house","box"].indexOf(a.id)<0});
A=A.concat([
{id:"clean",n:"Cleaning",e:"🧹",bpm:104,mode:"glance",sub:"Tidy, dust, mop and reset",cues:[
[0,"plan","Pick one room and clear clutter first. In one home study, a more cluttered home went with a flatter daily cortisol decline."],
[.25,"tip","Work from top to bottom and dry before wet, so dust falls onto surfaces you have not cleaned yet."],
[.45,"mind","Be fully in the task: the warm water, the smell of the soap, the motion. A small randomized trial found mindful dishwashing lowered nervousness."],
[.65,"form","Use long-handled tools, keep your back straight and lift with your knees."],
[.85,"move","This counts as exercise: sweeping, mopping and vacuuming are rated moderate activity."],
[.95,"plan","Last two minutes: put things back where they live and call it done."]]},
{id:"laundry",n:"Laundry",e:"🧺",bpm:96,mode:"glance",sub:"Sort, wash, dry, fold",cues:[
[0,"plan","Sort by colour and fabric, and read the care labels first."],
[.2,"safety","Wash your hands after handling soiled laundry. Hot water is not needed for ordinary loads, so follow the label."],
[.5,"tip","While the cycle runs, do a short task nearby so you can move clothes on as soon as it ends."],
[.7,"move","Fold and put away in one pass. Folding and putting away is light activity, so stand tall."],
[.92,"plan","Clear the lint filter and leave the door open so the drum can air out."]]},
{id:"box",n:"Boxing",e:"🥊",bpm:150,mode:"glance",sub:"Round-based bag and rope workouts",cues:[
[0,"plan","Boxing training runs in timed rounds with short rests, the same rhythm as a fight."],
[.3,"form","Keep your hands up and your chin down between every punch."],
[.6,"pace","Jump rope as a warm-up has small to moderate fitness benefits in young people."],
[.9,"pace","Round-by-round work and rest is interval training, which improves aerobic fitness in a short time."]]}
]);
A.find(function(a){return a.id=="study"}).cues=[
[0,"focus","One goal for this block. Say it out loud, and put your phone out of sight: in experiments, a phone on the desk reduced available attention, though later replications are mixed."],
[.2,"method","Quiz yourself instead of rereading. Practice testing beat restudying for long-term retention."],
[.4,"break","Short break. Stand up and look far away for twenty seconds. In a lab task, brief breaks kept attention from fading."],
[.55,"focus","Back in. Start with the hardest item."],
[.7,"method","Space it out: revisit yesterday's material before starting new material. Spaced study beat massed study across many experiments."],
[.9,"focus","Wrap up. Write down where you will resume."]];
CITE.study=["xw","xr","xg","-","xe","-"];
CITE.clean=["xs","-","xh","e","xa","-"];
CITE.laundry=["xc","xc","-","xa","-"];
CITE.box=["xb","-","xj","xi"];
ART.clean=ART.house;
ART.laundry=["#4aa8ff","#143a7a",'<g fill="none" stroke="#fff" stroke-width="6" stroke-linejoin="round"><rect x="130" y="40" width="140" height="130" rx="14"/><circle cx="200" cy="112" r="38"/><path d="M146 62h30"/></g><path d="M170 118q15-14 30 0t30 0" stroke="#fff" stroke-width="5" fill="none" stroke-linecap="round" opacity=".8"/><g fill="#fff" opacity=".7"><circle cx="300" cy="70" r="6"/><circle cx="318" cy="96" r="4"/><circle cx="96" cy="84" r="5"/></g>'];
A.push({id:"dance",n:"Dance",e:"💃",bpm:124,mode:"glance",sub:"Music you move to",cues:[[0,"form","Start easy and let the music set the pace."],[.35,"pace","Keep moving. Arms and legs together make it a workout."],[.7,"pace","Keep the steps small if you are out of breath."],[.9,"pace","Slow it down for the last minute."]]});

/* ===== Ponumika V5 · core: state, helpers, data loading ===== */
var ORD=["str","run","walk","cyc","row","swim","ell","stairs","box","dance","yoga","clean","laundry","yard","drive","study","read","tasks","med","cook","sleep"];
A=ORD.map(function(id){var a=A.find(function(x){return x.id==id});if(EX[id])a.ex=EX[id];return a});
A[0].ex=null;/* strength uses the planner, not fixed exercises */
var HRACT=["str","run","cyc","row","swim","ell","stairs","box","walk","dance"];
function isIv(){return !!cur&&(cur.id=="hiit"||!!(sel&&sel.iv))}
var YA={},YRT=[],YFL={},YREF={},YATTR="",AUD={books:[],music:[],pods:[]},DB={},DBL=[],EVD={patterns:{}},PROG=[],DATA="loading";
var EQL=[["barbell","Barbell"],["dumbbell","Dumbbell"],["machine","Machine"],["cable","Cable"],["body only","Body only"],["bands","Bands"],["kettlebells","Kettlebell"],["e-z curl bar","EZ bar"],["other","Other"]];
var S={last:{},hist:[],bk:{},bm:[],ls:{},pref:{tf:"full",vr:.95},hr:{max:190},eq:null,lp:null,unit:"lb"};
try{var _s=JSON.parse(localStorage.getItem("clad5"));if(_s)for(var _k in _s)S[_k]=_s[_k]}catch(e){}
S.pref=S.pref||{tf:"full",vr:.95};S.hr=S.hr||{max:190};S.bk=S.bk||{};S.bm=S.bm||[];S.ls=S.ls||{};S.unit=S.unit||"lb";S.hist=S.hist||[];S.last=S.last||{};
if(!S.eq)S.eq=EQL.map(function(x){return x[0]});
function save(){try{localStorage.setItem("clad5",JSON.stringify(S))}catch(e){}}
var $=function(h){document.getElementById("app").innerHTML=h};
var esc=function(t){return String(t==null?"":t).replace(/[&<>"]/g,function(c){return{"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;"}[c]})};
var cur=null,sel={},run=null,ac=null,mus=null,speed=1,sil=null;
var PL={items:[],src:"",goal:"hyp"};
function fmt(s){s=Math.max(0,Math.round(s));return String(Math.floor(s/60)).padStart(2,"0")+":"+String(s%60).padStart(2,"0")}
function lnk(u,t){return'<a href="'+esc(u)+'" target="_blank" rel="noopener noreferrer">'+esc(t)+'</a>'}
function srcLine(s){if(!s)return'<span style="color:var(--warm)">⚠ No source yet: general guidance</span>';
 var u=s[2]||(/doi (\S+)/.exec(s[1]||"")?"https://doi.org/"+/doi (\S+)/.exec(s[1])[1]:null);
 return'Source: '+(u?lnk(u,s[0]):esc(s[0]))+' ('+esc(s[1])+')'}
function X(id){return DB[id]}
function mname(m){return String(m).replace(/_/g," ")}
function load(){return Promise.all(["exercises","evidence","programs","yoga","audio"].map(function(n){return fetch("data/"+n+".json").then(function(r){if(!r.ok)throw 0;return r.json()})})).then(function(r){r[0].ex.forEach(function(e){DB[e.id]=e;DBL.push(e)});EVD=r[1];PROG=r[2];YA=r[3].poses||{};YRT=r[3].routines||[];YFL=r[3].flows||{};YREF=r[3].refs||{};YATTR=r[3].attr||"";AUD=r[4]||{books:[],music:[],pods:[]};DATA="ok"}).catch(function(){DATA="fail"})}
/* ===== audio engine (synthesized music, speech with ducking) ===== */

function note(f,t,d,type,v){var o=ac.createOscillator(),g=ac.createGain();o.type=type;o.frequency.setValueAtTime(f,t);g.gain.setValueAtTime(v,t);g.gain.exponentialRampToValueAtTime(.001,t+d);o.connect(g);g.connect(mus);o.start(t);o.stop(t+d+.05);return o}
function music(bpm){try{ac=ac||new (window.AudioContext||window.webkitAudioContext)();ac.resume();mus=ac.createGain();mus.gain.value=.9;var cp=ac.createDynamicsCompressor();mus.connect(cp);cp.connect(ac.destination);unlock()}catch(e){return}
var calm=bpm<80,st=0,nx=ac.currentTime+.1,sp=60/Math.max(bpm,60)/2,ch=[[220,277.2,329.6],[196,246.9,293.7],[174.6,220,261.6],[196,246.9,293.7]];
run.mt=setInterval(function(){while(nx<ac.currentTime+.3){var bar=Math.floor(st/8)%4;
if(calm){if(st%8==0)ch[bar].forEach(function(f){note(f,nx,sp*8,"sine",.3)})}
else{if(st%2==0){var k=note(180,nx,.18,"triangle",.9);k.frequency.exponentialRampToValueAtTime(70,nx+.15);note(1500,nx,.03,"square",.2)}else note(6000,nx,.03,"square",.1);
if(st%4==0)note(ch[bar][0],nx,sp*3,"triangle",.5);if(st%8==6)note(ch[bar][2]*2,nx,sp,"triangle",.3)}
nx+=sp;st++}},100)}
function duck(on){if(mus)mus.gain.setTargetAtTime(on?.25:.9,ac.currentTime,.12)}
function say(t){duck(1);var end=function(){setTimeout(function(){duck(0)},300)};
try{var u=new SpeechSynthesisUtterance(t);u.rate=(S.pref&&S.pref.vr)||.95;u.onend=end;u.onerror=end;speechSynthesis.cancel();speechSynthesis.speak(u);run.fb=setTimeout(end,9000)}catch(e){setTimeout(end,3500)}}
function unlock(){try{var n=4000,s="",h=[82,73,70,70,0,0,0,0];var b=new ArrayBuffer(44+n),v=new DataView(b),w=function(o,t){for(var i=0;i<t.length;i++)v.setUint8(o+i,t.charCodeAt(i))};w(0,"RIFF");v.setUint32(4,36+n,true);w(8,"WAVEfmt ");v.setUint32(16,16,true);v.setUint16(20,1,true);v.setUint16(22,1,true);v.setUint32(24,8000,true);v.setUint32(28,8000,true);v.setUint16(32,1,true);v.setUint16(34,8,true);w(36,"data");v.setUint32(40,n,true);for(var i=0;i<n;i++)v.setUint8(44+i,128);var u=new Uint8Array(b);for(i=0;i<u.length;i++)s+=String.fromCharCode(u[i]);sil=new Audio("data:audio/wav;base64,"+btoa(s));sil.loop=true;sil.play()}catch(e){}}
function testSound(){stop();try{ac=new (window.AudioContext||window.webkitAudioContext)();ac.resume();mus=ac.createGain();mus.gain.value=.9;mus.connect(ac.destination);unlock();var t=ac.currentTime+.05;[220,277.2,329.6,440].forEach(function(f,i){note(f,t+i*.25,.5,"triangle",.5)});setTimeout(stop,2000)}catch(e){}}
function stop(){if(run){clearInterval(run.id);clearInterval(run.mt);clearTimeout(run.fb)}if(sil)try{sil.pause()}catch(e){}try{speechSynthesis.cancel()}catch(e){}if(ac){try{ac.close()}catch(e){}ac=null;mus=null}}
function bg(a){return"background-image:linear-gradient(0deg,rgba(7,21,29,.75),rgba(7,21,29,.05)),url("+svgUri(a.id)+")"}
function exo(i,d){var e=cur.ex&&cur.ex[sel.ex||0];if(e){if(i==0&&e[5])return[e[5],1];if(i==(cur.ti||1)&&e[6])return[e[6],1]}return[d,0]}
function heroEx(){var e=cur.ex&&cur.ex[sel.ex||0],h='<div class="hero" style="'+bg(cur)+'"><h1 style="margin:0;color:#fff">'+cur.n+'</h1></div>';if(!e)return h;
return h+'<h2>'+(cur.wl?'Task type':'Exercise')+'</h2><div class="row">'+cur.ex.map(function(x,i){return'<button class="'+((sel.ex||0)==i?"on":"")+'" onclick="pick(\'ex\','+i+')">'+x[0]+'</button>'}).join("")+'</div><div class="card"><b>'+e[0]+'</b> · <small>'+e[4]+'</small><p><b>'+(cur.wl||'Works')+':</b> '+e[1]+'<br><b>How:</b> '+e[2]+'<br><b>Watch for:</b> '+e[3]+'</p></div>'}
function tabs(a){return'<div class="row" style="margin-bottom:8px"><button class="'+(a=="t"?"on":"")+'" onclick="home()">Today</button><button class="'+(a=="p"?"on":"")+'" onclick="prog()">Progress</button></div>'}
function skp(k,i){var t=S.pref.tf;return k!="safety"&&((t=="safety")||(t=="light"&&i%2==1))}
function pp(k,v){S.pref[k]=k=="vr"?parseFloat(v):v;save();draw()}
function prefHtml(){var p=S.pref,B=function(k,v,l){return'<button class="'+(p[k]==v?"on":"")+'" onclick="pp(\''+k+'\',\''+v+'\')">'+l+'</button>'};return'<h2>Coaching style</h2><div class="row">'+B("tf","full","All tips")+B("tf","light","Light")+B("tf","safety","Safety only")+'</div><div class="row" style="margin-top:8px">'+B("vr",".85","Slow voice")+B("vr",".95","Normal")+B("vr","1.1","Fast")+'</div>'}
function stepsHtml(){var st=STEPS[run.sk];if(!st)return"";return'<div class="card" id="stp"><small>Steps (tap to check off)</small>'+st.map(function(x,i){return'<div class="fit" onclick="tog('+i+')" style="cursor:pointer"><span>'+(run.sd[i]?"☑":"☐")+" "+x+'</span></div>'}).join("")+'</div>'}
function tog(i){run.sd[i]=!run.sd[i];document.getElementById("stp").outerHTML=stepsHtml()}
function stp(){var st=STEPS[run.sk],r=st?" · "+run.sd.filter(Boolean).length+" of "+st.length+" steps done":"";if(run.lg&&run.lg.length)r+=" · "+run.lg.length+" sets, volume "+run.lg.reduce(function(a,x){return a+x[0]*x[1]},0);return r}
function sugHtml(){var c={},m={};S.hist.slice(-20).forEach(function(h){if(h.id){c[h.id]=(c[h.id]||0)+1;(m[h.id]=m[h.id]||[]).push(h.min)}});var k=Object.keys(c).sort(function(a,b){return c[b]-c[a]})[0];if(!k||c[k]<2||k==S.last.id)return"";var a=A.find(function(x){return x.id==k}),v=m[k].sort(function(x,y){return x-y})[m[k].length>>1],n=[15,30,45,60].reduce(function(p,x){return Math.abs(x-v)<Math.abs(p-v)?x:p});
return'<button class="card" style="width:100%;text-align:left" onclick="sel0(\''+k+'\','+n+')">✨ Suggested: <b>'+a.e+' '+a.n+'</b> · '+n+' min<br><small>Your most-used activity lately</small></button>'}
function sel0(id,m){setup(id);sel.min=m;draw()}
var TR=[["Slow Tide","Local",52,"5A",1.8],["Quiet Hours","Curated",58,"8A",2.2],["Pale Window","Jamendo",62,"11B",2.6],["Rest Day","Curated",64,"7B",2.4],["Low Lamp","Local",66,"3A",3.0],["Soft Focus","Jamendo",70,"6A",3.4],["Warm Up","Curated",96,"2A",3.8],["Easy Rider","Local",92,"8A",4.4],["Porch Light","Jamendo",98,"9B",4.8],["Steady Rain","Curated",108,"10A",5.0],["Sunday Sweep","Local",104,"8B",5.2],["Walk Home","Local",112,"8A",5.6],["Night Drive","Local",124,"8A",7.6],["Pulse Line","Jamendo",128,"9A",7.8],["Iron Hour","Local",132,"8A",8.2],["Final Rep","Jamendo",138,"7A",8.6],["Redline","Local",144,"6A",9.0],["Cadence","Curated",160,"9A",8.0],["Stride","Jamendo",165,"8A",7.4],["Tempo Run","Local",168,"8B",8.4]];
var CV={str:1,run:1,cyc:1,box:1,hiit:1,yoga:2,sleep:2,study:2,tasks:2};
var BK=[["The Art of War","Sun Tzu · LibriVox",0,[8,9,9,10,8,9,10,8,9,8,10,9,11]],["The Time Machine","H. G. Wells · LibriVox",0,[34,28,31,26,30,29,33,27,25,30,28,24]],["Pride and Prejudice","Jane Austen · LibriVox",0,[22,24,21,23,20,25,22,21]],["Walden","H. D. Thoreau · LibriVox",0,[48,41,52,44,39,47]],["Dracula","Bram Stoker · LibriVox",0,[26,30,28,31,27,29,33,25]]];
var POD=[["Sample Show A","Ep. 48 · Guest interview",42],["Sample Show A","Ep. 47 · Short history",18],["Sample Show B","Ep. 210 · Roundup",27],["Sample Show B","Ep. 209 · Deep dive",58],["Sample Show C","Today’s briefing",12]];
var PR=[{n:"Tabata",w:5,r:[["Work",20,"work"],["Rest",10,"rest"]],k:8,c:5,s:["Tabata et al.","1996 · doi 10.1097/00005768-199610000-00018"]},
{n:"Norwegian 4×4",w:10,r:[["Hard effort",240,"work"],["Active recovery",180,"rest"]],k:4,c:5,s:["Helgerud et al.","2007 · doi 10.1249/mss.0b013e3180304570"]},
{n:"Gibala",w:3,r:[["Hard effort",60,"work"],["Recovery",60,"rest"]],k:8,c:2,s:["Gibala et al.","2006 · doi 10.1113/jphysiol.2006.112094"]},
{n:"SIT Wingate",w:3,r:[["All-out sprint",30,"work"],["Recovery",240,"rest"]],k:4,c:3,s:["Sloth et al.","2013 · doi 10.1111/sms.12092"]},
{n:"REHIT",w:2,r:[["All-out sprint",20,"work"],["Recovery",180,"rest"]],k:2,c:2,s:["Metcalfe et al.","2012 · doi 10.1007/s00421-011-2254-z"]},
{n:"Gillen",w:2,r:[["All-out sprint",20,"work"],["Recovery",120,"rest"]],k:3,c:3,s:["Gillen et al.","2016 · doi 10.1371/journal.pone.0154075"]},
{n:"10-20-30",w:5,r:[["Easy",30,"rest"],["Moderate",20,"work"],["Sprint",10,"work"]],k:15,g:5,gs:120,c:2,s:["Gunnarsson & Bangsbo","2012 · doi 10.1152/japplphysiol.00334.2012"]},
{n:"Boxing",w:0,r:[["Round",180,"work"],["Rest",60,"rest"]],k:8,c:0,s:null}];
function dur(x){return x>=60?(x/60)+" minute"+(x>60?"s":""):x+" seconds"}
function hiitP(i){var p=PR[i],t=0,cs=[],add=function(sec,k,x){cs.push({t:t,k:k,x:x,s:null});t+=sec};
if(p.w)add(p.w*60,"warm-up","Warm up for "+p.w+" minutes at an easy pace.");
for(var j=0;j<p.k;j++){p.r.forEach(function(ph){add(ph[1],ph[2],ph[0]+" for "+dur(ph[1])+(ph[2]=="work"?". Round "+(j+1)+" of "+p.k+".":"."))});if(p.g&&(j+1)%p.g==0&&j+1<p.k)add(p.gs,"rest","Set break. Walk and recover for "+dur(p.gs)+".")}
if(p.c)add(p.c*60,"cool-down","Cool down for "+p.c+" minutes. Walk and breathe slowly.");cs[0].s=p.s;return{tot:t,cues:cs}}
function cam(a,b){var d=Math.abs(parseInt(a)-parseInt(b));d=Math.min(d,12-d);return a.slice(-1)==b.slice(-1)?(d==0?"same key":d==1?"adjacent key":"key change"):(d==0?"relative key":"key change")}
function curve(x){var c=CV[cur.id]||0;return c==1?(x<.7?3+5.5*x/.7:8.5-5.5*(x-.7)/.3):c==2?2.8-x:5}
function buildMix(){var b=cur.bpm||60,n=Math.max(1,Math.round(sel.min/4)),u={},out=[],pv=null,i;for(i=0;i<n;i++){var e=curve(n==1?0:i/(n-1)),best=null;TR.forEach(function(t){if(sel.ms!="all"&&t[1]!=sel.ms)return;var sc=Math.abs(t[2]-b)/b*10+Math.abs(t[4]-e)*.6+(u[t[0]]||0)*3;if(!best||sc<best.sc)best={t:t,sc:sc}});
if(!best)best={t:TR[0]};var t=best.t;u[t[0]]=(u[t[0]]||0)+1;out.push({n:t[0],src:t[1],bpm:t[2],key:t[3],en:t[4],why:pv?cam(pv.key,t[3])+", "+Math.round((t[2]-pv.bpm)/pv.bpm*1000)/10+"% tempo, energy "+t[4]:"Opens near "+b+" BPM, energy "+t[4]});pv=out[i]}return out}
function chips(k,vals,lab){return'<div class="row" style="margin:8px 0">'+vals.map(function(v){return'<button class="'+(sel[k]==v?"on":"")+'" onclick="pick(\''+k+'\','+(typeof v=="number"?v:"\'"+v+"\'")+')">'+lab(v)+'</button>'}).join("")+'</div>'}
function chAt(ch,m){var c=0,i=0;while(i<ch.length&&c+ch[i]<=m){c+=ch[i];i++}return i>=ch.length?null:[i+1,Math.round(m-c)]}
function durHtml(){if(cur.id!="hiit")return'<h2>How long?</h2><div class="row">'+[15,30,45,60].map(function(m){return'<button class="'+(sel.min==m?"on":"")+'" onclick="pick(\'min\','+m+')">'+m+'</button>'}).join("")+'</div>';
var p=PR[sel.pr];sel.min=Math.max(1,Math.round(hiitP(sel.pr).tot/60));return'<h2>Protocol</h2><div class="row">'+PR.map(function(x,i){return'<button class="'+(sel.pr==i?"on":"")+'" onclick="pick(\'pr\','+i+')">'+x.n+'</button>'}).join("")+'</div><div class="card"><b>'+p.n+'</b> · about '+sel.min+' min<br><small>'+srcLine(p.s)+'</small><p class="note">All-out protocols are for experienced exercisers and are not medical advice. Structures and citations follow the Cladiron workout app’s protocol list.</p></div>'}
/* ===== Ponumika V5 · strength: planner, suggestions, live editing ===== */
var GOALS={str:{n:"Strength",sets:4,reps:[3,6],iso:[6,10],rest:150},hyp:{n:"Muscle",sets:3,reps:[8,12],iso:[10,15],rest:90},end:{n:"Endurance",sets:2,reps:[12,20],iso:[15,20],rest:60}};
var SLOTS=[["squat","lunge","leg_press","step_up"],["conventional_deadlift","hip_hinge","hip_extension"],["horizontal_press","incline_press"],["horizontal_pull","vertical_pull"],["vertical_press"],["vertical_pull","horizontal_pull"],["elbow_flexion"],["elbow_extension","horizontal_press_triceps_bias"],["shoulder_abduction","reverse_fly","face_pull"],["anti_extension","trunk_flexion"],["plantar_flexion_straight_knee"],["knee_flexion","knee_extension"]];
var MG=[["Chest",["chest"]],["Back",["lats","middle_back"]],["Shoulders",["shoulders"]],["Biceps",["biceps"]],["Triceps",["triceps"]],["Quads",["quadriceps"]],["Hamstrings",["hamstrings"]],["Glutes",["glutes"]],["Calves",["calves"]],["Abs",["abdominals"]]];
var SEED=0,swEq=true,addQ="",addCat="strength",addDone={};
var CIT_URL="https://github.com/johnarleyburns/parso-workout-ios-app/blob/main/docs/CITATIONS.md",REG_URL="https://github.com/johnarleyburns/parso-workout-ios-app/blob/main/CadenceCore/Sources/CadenceCore/Citation.swift",METH_URL="https://github.com/johnarleyburns/free-exercise-db-plusplus/blob/main/docs/METHODOLOGY.md",SCH_URL="https://www.ncbi.nlm.nih.gov/pmc/articles/PMC7927075/";
function hash(s){var h=0;for(var i=0;i<s.length;i++)h=(h*31+s.charCodeAt(i))|0;return Math.abs(h)}
function eqName(k){var m=EQL.find(function(x){return x[0]==k});return(m?m[1]:k||"Body only").toLowerCase()}
function isStretch(id){var e=X(id);return !!e&&e.cat=="stretching"}
function repsTxt(it){if(it.rs)return it.rs.join("/");var r=it.reps||[10,10];return r[0]==r[1]?""+r[0]:r[0]+"–"+r[1]}
function rxTxt(it){return it.sets+" × "+repsTxt(it)+(it.u=="s"?" s":"")}
function thumb(id){return'<div class="thumb" style="background-image:url(img/'+esc(id)+'.jpg)" role="img" aria-label="'+esc(X(id).n)+'"></div>'}
function anim(id){return'<div class="anim" role="img" aria-label="Start and end positions: '+esc(X(id).n)+'" style="background-image:url(img/'+esc(id)+'.jpg)"></div>'}
function mkItem(id,goal){var e=X(id),g=GOALS[goal||PL.goal];
 if(e.cat=="stretching")return{id:id,sets:1,reps:[30,30],u:"s",rest:10,done:[]};
 var c=e.mc=="compound";return{id:id,sets:c?g.sets:Math.max(2,g.sets-1),reps:(c?g.reps:g.iso).slice(),rest:c?g.rest:Math.max(45,g.rest-30),done:[]}}
function okEx(e){return["strength","powerlifting","plyometrics"].indexOf(e.cat)>=0&&e.lv!="expert"&&S.eq.indexOf(e.eq)>=0}
function sgScore(e){return(e.mc=="compound"?3:0)+(e.cf=="high"?1:0)+hash(e.id+":"+SEED)%100/50}
function suggestPlan(goal,mins){var g=GOALS[goal],n=Math.max(2,Math.min(8,Math.floor(mins/(g.sets*2.2+1)))),used={},pats={},items=[];
 for(var round=0;round<2&&items.length<n;round++){
  for(var si=0;si<SLOTS.length&&items.length<n;si++){
   var c=DBL.filter(function(e){var p=e.pt[0]||"";return okEx(e)&&!used[e.id]&&!pats[p]&&SLOTS[si].indexOf(p)>=0});
   if(!c.length)continue;c.sort(function(a,b){return sgScore(b)-sgScore(a)});
   used[c[0].id]=1;pats[c[0].pt[0]]=1;items.push(mkItem(c[0].id,goal))}
  pats={}}
 return items}
function estMin(items){return Math.max(1,Math.round(items.reduce(function(a,it){return a+it.sets*(it.u=="s"?(it.reps[0]+it.rest)/60:(40+it.rest)/60)+.5},0)))}
function cov(items){var m={};items.forEach(function(it){var e=X(it.id);if(!e||e.cat=="stretching")return;e.d.forEach(function(k){m[k]=(m[k]||0)+it.sets});e.i.forEach(function(k){m[k]=(m[k]||0)+it.sets*.5})});
 return MG.map(function(g){return[g[0],Math.max.apply(null,g[1].map(function(k){return m[k]||0}))]})}
var UI={hr:0,cv:0,cvm:"map",cvi:[]};
function covList(items){var c=cov(items);return c.map(function(x){var p=Math.min(100,x[1]/6*100);return'<div style="margin:6px 0"><div class="bar"><span>'+x[0]+'</span><b>'+(Math.round(x[1]*10)/10)+'</b></div><div class="pb"><i style="width:'+p+'%"></i></div></div>'}).join("")+'<small>Effective sets: DB++ credit direct 1.0, indirect 0.5, stabilizer 0. '+lnk(METH_URL,"How DB++ assigns muscle roles")+'</small>'}
function covMap(items){var r={},pn={},sn={};items.forEach(function(it){var e=X(it.id);if(!e||e.cat=="stretching")return;e.i.forEach(function(k){if(!r[k])r[k]="s";sn[k]=1});e.d.forEach(function(k){r[k]="p";pn[k]=1});});Object.keys(pn).forEach(function(k){delete sn[k]});
 return mmapR(r,Object.keys(pn).map(mname).join(", ")||"none",Object.keys(sn).map(mname).join(", ")||"none","Whole list: primary","secondary")}
function covBody(items){return'<div class="row" style="margin:8px 0"><button class="'+(UI.cvm=="map"?"on":"")+'" onclick="setCv(\'map\')">Map</button><button class="'+(UI.cvm=="list"?"on":"")+'" onclick="setCv(\'list\')">List</button></div>'+(UI.cvm=="map"?covMap(items):covList(items))}
function setCv(m){UI.cvm=m;UI.cv=1;document.querySelectorAll(".cvb").forEach(function(el){el.innerHTML=covBody(UI.cvi)})}
function covHtml(items){UI.cvi=items;return'<details class="card" ontoggle="UI.cv=this.open?1:0"'+(UI.cv?" open":"")+'><summary><b>Muscle coverage</b> <small>· whole workout</small></summary><div class="cvb">'+covBody(items)+'</div></details>'}
function altList(idx){var it=PL.items[idx],e0=X(it.id),inPl={};PL.items.forEach(function(x){inPl[x.id]=1});
 return DBL.filter(function(e){return e.id!=e0.id&&!inPl[e.id]&&(e0.cat=="stretching")==(e.cat=="stretching")&&e.lv!="expert"&&(!swEq||S.eq.indexOf(e.eq)>=0)}).map(function(e){
  var same=e.pt[0]&&e.pt[0]==e0.pt[0],sp=same?4:(e.pt.some(function(p){return e0.pt.indexOf(p)>=0})?2:0),inter=e.d.filter(function(m){return e0.d.indexOf(m)>=0}).length,uni=new Set(e.d.concat(e0.d)).size||1;
  var sc=sp+3*inter/uni+(S.eq.indexOf(e.eq)>=0?1:-3)+(e.eq!=e0.eq?.3:0)+hash(e.id+SEED)%10/100;
  return{e:e,ok:sp>0||inter>0,sc:sc,why:(same?"Same movement ("+mname(e.pt[0])+")":"Similar muscles")+" · "+e.d.slice(0,2).map(mname).join(", ")+" · "+eqName(e.eq)+(e.eq!=e0.eq?" instead of "+eqName(e0.eq):"")}
 }).filter(function(x){return x.ok}).sort(function(a,b){return b.sc-a.sc}).slice(0,8)}
function sugList(){var items=PL.items,c=cov(items),inPl={};items.forEach(function(x){inPl[x.id]=1});
 var cm={};c.forEach(function(x){cm[x[0]]=x[1]});
 return DBL.filter(function(e){return okEx(e)&&!inPl[e.id]}).map(function(e){var gain=0,why=[];
  MG.forEach(function(g){var cr=0;g[1].forEach(function(k){cr=Math.max(cr,e.d.indexOf(k)>=0?1:(e.i.indexOf(k)>=0?.5:0))});var def=Math.max(0,6-cm[g[0]])/6;if(cr>0&&def>0){gain+=def*cr;if(def>=.5&&cr>=1)why.push(g[0]+" ("+(Math.round(cm[g[0]]*10)/10)+" sets so far)")}});
  gain+=(e.mc=="compound"?.3:0)+hash(e.id+":"+SEED)%100/1000;
  return{e:e,sc:gain,why:why.length?"Adds "+why.slice(0,3).join(", "):"Rounds out the session"}}).filter(function(x){return x.sc>.4}).sort(function(a,b){return b.sc-a.sc}).slice(0,6)}
/* ----- plan edits (work in planning and mid-workout) ----- */
function plChanged(){if(run&&cur&&cur.id=="str"){renderStr();mpUpd()}else if(cur&&cur.id=="str"&&!run){draw()}refreshSheet()}
function plAdd(id){var it=mkItem(id);if(run&&cur.id=="str")PL.items.splice(run.ci+1,0,it);else PL.items.push(it);addDone[id]=1;plChanged()}
function plRemove(i){PL.items.splice(i,1);if(run){if(i<run.ci)run.ci--;if(run.ci>=PL.items.length)run.ci=Math.max(0,PL.items.length-1)}plChanged()}
function plMove(i,d){var j=i+d;if(j<0||j>=PL.items.length)return;var t=PL.items[i];PL.items[i]=PL.items[j];PL.items[j]=t;if(run){if(run.ci==i)run.ci=j;else if(run.ci==j)run.ci=i}plChanged()}
function plSwap(i,id){var it=PL.items[i],n=mkItem(id),d=it.done?it.done.length:0;
 if(run&&d>0&&d<it.sets){n.sets=it.sets-d;n.reps=it.reps.slice();it.sets=d;PL.items.splice(i+1,0,n);if(run.ci==i)run.ci=i+1}else{n.sets=it.sets;n.reps=it.reps.slice();n.rest=it.rest;PL.items[i]=n}
 closeSheet();plChanged();if(run)exIntro(run.ci)}
function plRx(i,k,d){var it=PL.items[i];if(!it)return;
 if(k=="sets")it.sets=Math.max((it.done&&it.done.length)||1,Math.min(10,it.sets+d));
 else if(k=="reps"){var st=it.u=="s"?5:1;it.reps=[Math.max(1,it.reps[0]+d*st),Math.max(1,it.reps[1]+d*st)];delete it.rs}
 else if(k=="rest")it.rest=Math.max(0,Math.min(300,it.rest+d*15));
 plChanged()}
function loadProg(pi,si){var p=PROG[pi],s=p.sessions[si];PL.items=s.items.filter(function(x){return X(x.id)}).map(function(x){var e=X(x.id);return{id:x.id,sets:x.sets,reps:x.reps?x.reps.slice():[x.rs[0],x.rs[0]],rs:x.rs?x.rs.slice():undefined,note:x.note,rest:e.mc=="compound"?120:75,u:e.cat=="stretching"?"s":undefined,done:[]}});
 PL.src="Program: "+p.n+" · "+s.n;closeSheet();draw()}
/* ----- sheets ----- */
var SH=null;
function sheet(html,refresh){SH=refresh||null;var el=document.getElementById("sheet");el.innerHTML='<div class="shb" onclick="closeSheet()"></div><div class="shp" role="dialog" aria-modal="true" tabindex="-1">'+html+'</div>';el.style.display="block";try{el.querySelector(".shp").focus()}catch(e){}}
function closeSheet(){var el=document.getElementById("sheet");el.style.display="none";el.innerHTML="";SH=null}
function refreshSheet(){if(SH)SH()}
function shHead(t,back){return'<div class="bar" style="margin-bottom:8px">'+(back?'<button onclick="'+back+'">‹ Back</button>':'<b>'+esc(t)+'</b>')+(back?'<b>'+esc(t)+'</b>':'')+'<button onclick="closeSheet()" aria-label="Close">✕</button></div>'}
function stepper(lbl,val,fnm,i,k){return'<div class="bar" style="margin:6px 0"><span>'+lbl+'</span><span><button aria-label="Less '+lbl+'" onclick="'+fnm+'('+i+',\''+k+'\',-1)">−</button> <b style="display:inline-block;min-width:64px;text-align:center">'+val+'</b> <button aria-label="More '+lbl+'" onclick="'+fnm+'('+i+',\''+k+'\',1)">+</button></span></div>'}
function infoHtml(id){var e=X(id),p=e.pt[0],ev=EVD.patterns&&EVD.patterns[p];
 var chips=function(a,c,l){return a.length?'<div style="margin:6px 0"><small>'+l+'</small><div class="row">'+a.map(function(m){return'<span class="chip '+c+'">'+mname(m)+'</span>'}).join("")+'</div></div>':""};
 return anim(id)+mmap(id)+'<h1 style="font-size:22px">'+esc(e.n)+'</h1><small>'+eqName(e.eq)+' · '+(e.lv||"")+' · '+(e.mc||e.cat)+'</small>'+
 chips(e.d,"c1","Direct muscles · credit 1.0")+chips(e.i,"c2","Indirect · credit 0.5")+chips(e.s,"c3","Stabilizers · credit 0")+
 '<h2>How to</h2><ol style="padding-left:20px;margin:0">'+e.ins.map(function(t){return'<li style="margin:6px 0;line-height:1.45">'+esc(t)+'</li>'}).join("")+'</ol>'+
 '<h2>Evidence</h2>'+(ev?'<div class="card"><small>Movement pattern: '+mname(p)+' · '+esc(ev.st)+'</small><p style="margin:6px 0">'+esc(ev.sum)+'</p>'+ev.refs.map(function(r){return'<div style="margin:4px 0">'+lnk(r.u,r.t)+'</div>'}).join("")+'</div>':'<div class="card"><small>No pattern evidence recorded for this exercise.</small></div>')+
 '<small>Exercise text and photos: Free Exercise DB (public domain) as annotated in '+lnk("https://github.com/johnarleyburns/free-exercise-db-plusplus","Free Exercise DB++")+'. Muscle roles are an analytics model, not a medical diagnostic.</small>'}
function peek(id,back){sheet(shHead(X(id).n,back)+infoHtml(id),function(){})}
function exSheet(i){var it=PL.items[i];if(!it)return closeSheet();var inS=!!run;
 sheet(shHead("Exercise")+infoHtml(it.id)+'<h2>Prescription</h2><div class="card">'+stepper("Sets",it.sets,"plRx",i,"sets")+stepper(it.u=="s"?"Seconds":"Reps",repsTxt(it),"plRx",i,"reps")+stepper("Rest",it.rest+" s","plRx",i,"rest")+(it.note?'<small>'+esc(it.note)+'</small>':'')+'</div>'+
 '<div class="row"><button onclick="swapSheet('+i+')">⇄ Swap</button><button onclick="plMove('+i+',-1)" aria-label="Move earlier">↑</button><button onclick="plMove('+i+',1)" aria-label="Move later">↓</button><button onclick="plRemove('+i+');closeSheet()" aria-label="Remove">🗑</button></div>'+(inS?'<button class="pri" onclick="goIdx('+i+');closeSheet()">Go to this exercise</button>':''),function(){if(PL.items[i])exSheet(i)})}
function swapSheet(i){var it=PL.items[i],L=altList(i);
 sheet(shHead("Swap "+X(it.id).n,"exSheet("+i+")")+'<div class="row" style="margin:8px 0"><button class="'+(swEq?"on":"")+'" onclick="swEq=true;swapSheet('+i+')">Equipment I have</button><button class="'+(!swEq?"on":"")+'" onclick="swEq=false;swapSheet('+i+')">Any equipment</button></div>'+
 (it.done&&it.done.length&&run?'<small>'+it.done.length+' set(s) already logged stay under '+esc(X(it.id).n)+'; the swap covers the rest.</small>':'')+
 (L.length?L.map(function(x){return'<div class="fit" style="gap:10px;align-items:center"><div style="display:flex;gap:10px;align-items:center;flex:1;cursor:pointer" onclick="plSwap('+i+',\''+x.e.id+'\')">'+thumb(x.e.id)+'<span><b>'+esc(x.e.n)+'</b><br><small>'+esc(x.why)+'</small></span></div><button aria-label="Info" onclick="peek(\''+x.e.id+'\',\'swapSheet('+i+')\')">ⓘ</button></div>'}).join(""):'<p>No close matches for that equipment. Try “Any equipment”.</p>'),function(){if(PL.items[i])swapSheet(i)})}
function addSheet(){var q=addQ.toLowerCase(),L=DBL.filter(function(e){return(addCat=="stretching")==(e.cat=="stretching")&&(!q||(e.n+" "+e.d.join(" ")+" "+e.eq).toLowerCase().indexOf(q)>=0)&&(addCat=="stretching"||S.eq.indexOf(e.eq)>=0||q)}).slice(0,30);
 sheet(shHead("Add exercise")+'<input id="adq" type="search" placeholder="Search name, muscle or equipment" value="'+esc(addQ)+'" oninput="addQ=this.value;addList()" aria-label="Search exercises"><div class="row" style="margin:8px 0"><button class="'+(addCat=="strength"?"on":"")+'" onclick="addCat=\'strength\';addSheet()">Exercises</button><button class="'+(addCat=="stretching"?"on":"")+'" onclick="addCat=\'stretching\';addSheet()">Stretches</button></div><small>'+(run?"New exercises go right after the current one.":"New exercises go to the end of the list.")+' Showing equipment you have unless you search.</small><div id="adl"></div>',function(){addList()});addList()}
function addList(){var q=addQ.toLowerCase(),L=DBL.filter(function(e){return(addCat=="stretching")==(e.cat=="stretching")&&(!q||(e.n+" "+e.d.join(" ")+" "+e.eq).toLowerCase().indexOf(q)>=0)&&(addCat=="stretching"||S.eq.indexOf(e.eq)>=0||q)}).slice(0,30),el=document.getElementById("adl");if(!el)return;
 el.innerHTML=L.length?L.map(function(e){var inL=PL.items.some(function(x){return x.id==e.id});return'<div class="fit" style="gap:10px;align-items:center"><div style="display:flex;gap:10px;align-items:center;flex:1;cursor:pointer" onclick="plAdd(\''+e.id+'\')">'+thumb(e.id)+'<span><b>'+esc(e.n)+'</b>'+(inL?' ✓':'')+'<br><small>'+e.d.slice(0,2).map(mname).join(", ")+' · '+eqName(e.eq)+'</small></span></div><button aria-label="Info" onclick="peek(\''+e.id+'\',\'addSheet()\')">ⓘ</button></div>'}).join(""):'<p>No matches.</p>'}
function sugSheet(){var L=sugList();SEED+=0;
 sheet(shHead("Suggest")+covHtml(PL.items)+'<h2>Fills the gaps</h2>'+(L.length?L.map(function(x){return'<div class="fit" style="gap:10px;align-items:center"><div style="display:flex;gap:10px;align-items:center;flex:1;cursor:pointer" onclick="plAdd(\''+x.e.id+'\')">'+thumb(x.e.id)+'<span><b>'+esc(x.e.n)+'</b><br><small>'+esc(x.why)+' · '+eqName(x.e.eq)+'</small></span></div><button aria-label="Info" onclick="peek(\''+x.e.id+'\',\'sugSheet()\')">ⓘ</button></div>'}).join(""):'<p>Coverage looks balanced for this session.</p>')+'<button style="width:100%;margin-top:10px" onclick="SEED++;sugSheet()">Show different options</button>',function(){sugSheet()})}
function listSheet(){var h=PL.items.map(function(it,i){return'<div class="fit" style="gap:8px;align-items:center">'+thumb(it.id)+'<span style="flex:1;cursor:pointer" onclick="exSheet('+i+')"><b>'+esc(X(it.id).n)+'</b>'+(run&&i==run.ci?' ◀':'')+'<br><small>'+rxTxt(it)+(it.done&&it.done.length?' · '+it.done.length+' done':'')+'</small></span><button aria-label="Earlier" onclick="plMove('+i+',-1)">↑</button><button aria-label="Later" onclick="plMove('+i+',1)">↓</button><button aria-label="Remove" onclick="plRemove('+i+')">✕</button></div>'}).join("");
 sheet(shHead("Edit list")+(h||'<p>No exercises yet.</p>')+'<button style="width:100%;margin-top:10px" onclick="addSheet()">＋ Add exercise</button>',function(){listSheet()})}
function progSheet(){sheet(shHead("Popular programs")+'<small>Templates are stored as DB++ PLAN files. Each shows whether research backs it.</small>'+PROG.map(function(p,i){return'<div class="card" style="cursor:pointer" onclick="progPick('+i+')"><b>'+esc(p.n)+'</b> <small>· '+p.lv+' · '+p.dpw+' days/week · '+p.goal+'</small><p style="margin:6px 0">'+esc(p.d)+'</p><small>'+esc(p.note)+'</small></div>'}).join(""),function(){})}
function progPick(i){var p=PROG[i];if(p.sessions.length==1)return loadProg(i,0);
 sheet(shHead(p.n,"progSheet()")+'<small>Pick a session. '+esc(p.note)+'</small>'+p.sessions.map(function(s,j){return'<div class="card" style="cursor:pointer" onclick="loadProg('+i+','+j+')"><b>'+esc(s.n)+'</b><br><small>'+s.items.map(function(x){return esc(X(x.id).n)}).join(" · ")+'</small></div>'}).join(""),function(){})}
/* ----- strength setup panel ----- */
function strPanel(){var g=GOALS[PL.goal],E=EQL.filter(function(x){return DBL.some(function(e){return e.eq==x[0]})});
 if(DATA!="ok")return'<div class="card">Exercise data could not load, so strength planning is unavailable. Other activities still work.</div>';
 return'<h2>Workout</h2><div class="row"><button onclick="doSuggest()">✨ Suggest</button><button onclick="progSheet()">📋 Programs</button><button '+(S.lp?'':'disabled ')+'onclick="repeatLast()">↻ Last</button></div>'+
 '<div class="row" style="margin:8px 0">'+Object.keys(GOALS).map(function(k){return'<button class="'+(PL.goal==k?"on":"")+'" onclick="PL.goal=\''+k+'\';draw()">'+GOALS[k].n+'</button>'}).join("")+'</div>'+
 '<small>Rep ranges are broadly consistent with '+lnk(SCH_URL,"Schoenfeld et al. (2021)")+' (heavier for strength, lighter for endurance).</small>'+
 '<h2>Equipment</h2><div class="row" style="gap:6px">'+E.map(function(x){var on=S.eq.indexOf(x[0])>=0;return'<button class="'+(on?"on":"")+'" aria-pressed="'+on+'" onclick="togEq(\''+x[0]+'\')" style="flex:none;padding:8px 10px">'+x[1]+'</button>'}).join("")+'</div>'+
 '<h2>Your list'+(PL.src?' <small style="text-transform:none;letter-spacing:0">· '+esc(PL.src)+'</small>':'')+'</h2>'+
 (PL.items.length?PL.items.map(function(it,i){var e=X(it.id);return'<div class="card" style="display:flex;gap:10px;align-items:center;cursor:pointer" onclick="exSheet('+i+')">'+thumb(it.id)+'<span style="flex:1"><b>'+esc(e.n)+'</b><br><small>'+rxTxt(it)+' · '+e.d.slice(0,2).map(mname).join(", ")+'</small></span><span>›</span></div>'}).join("")+'<div class="row"><button onclick="addSheet()">＋ Add</button><button onclick="listSheet()">✎ Edit list</button><button onclick="sugSheet()">✨ Gaps</button></div><p><small>About '+estMin(PL.items)+' min · tap an exercise for photos, steps, muscles and evidence.</small></p>'+covHtml(PL.items):
  '<div class="card"><p style="margin:0">No exercises yet. Tap Suggest, pick a program, or add your own.</p></div><div class="row"><button onclick="addSheet()">＋ Add exercise</button></div>')+
 '<p class="note">Coaching evidence: '+lnk(CIT_URL,"73 cited papers")+' · '+lnk(REG_URL,"citation registry")+' · '+lnk(METH_URL,"DB++ methodology")+'</p>'}
function togEq(k){var i=S.eq.indexOf(k);if(i>=0)S.eq.splice(i,1);else S.eq.push(k);save();draw()}
function doSuggest(){SEED++;PL.items=suggestPlan(PL.goal,sel.min||30);PL.src="Suggested · "+GOALS[PL.goal].n+" · "+(sel.min||30)+" min";if(!PL.items.length)PL.src="";draw()}
function repeatLast(){if(!S.lp)return;PL.items=S.lp.map(function(x){var o=JSON.parse(JSON.stringify(x));o.done=[];return o}).filter(function(x){return X(x.id)});PL.src="Last workout";draw()}
/* ----- live strength session ----- */
var ZN=[["Z1","Very light",.5,.6],["Z2","Light",.6,.7],["Z3","Moderate",.7,.8],["Z4","Hard",.8,.9],["Z5","Maximum",.9,1.01]];
function zoneOf(b){var p=b/S.hr.max,z=-1;for(var i=0;i<5;i++)if(p>=ZN[i][2])z=i;return z}
function firstTip(e){var t=(e.ins[0]||"").split(/(?<=[.!?])\s/)[0];return t&&t.length<=150?t:""}
function exIntro(i){var it=PL.items[i];if(!it)return;var e=X(it.id),t=firstTip(e);speak(e.n+". "+rxTxt(it).replace("×","sets of")+(t?". "+t:""),"tip")}
function goIdx(i){if(!run||i<0||i>=PL.items.length)return;run.ci=i;run.rest=0;run.in=null;renderStr();exIntro(i)}
function logSet(){var it=PL.items[run.ci];if(!it)return;var g=function(i){var e=document.getElementById(i);return e?parseFloat(e.value)||0:0},st=isStretch(it.id);
 var w=st?0:g("lw"),r=st?it.reps[0]:g("lr"),p=st?0:g("lp");it.done.push([w,r,p]);
 run.sets.push({id:it.id,n:it.done.length,w:w,r:r,p:p,t:Math.round(run.el),u:it.u||"",hr:Math.round(run.hr)});run.act=40;S.ls[it.id]=[w,r,p];run.in=null;
 if(it.done.length>=it.sets){var nx=nextIdx(run.ci);if(nx<0){run.rest=0;speak("Workout complete. Finish when you are ready.","cue")}else{run.ci=nx;startRest(it.rest);speak("Rest "+dur(it.rest)+". Next: "+X(PL.items[nx].id).n+".","cue")}}
 else{startRest(it.rest);speak("Rest "+dur(it.rest)+".","cue")}
 renderStr()}
function nextIdx(from){for(var k=1;k<=PL.items.length;k++){var j=(from+k)%PL.items.length,it=PL.items[j];if(it.done.length<it.sets)return j}return -1}
function startRest(s){run.rest=s;run.rt=s}
function adj(id,d){var e=document.getElementById(id);if(!e)return;e.value=Math.max(0,(parseFloat(e.value)||0)+d);run.in=[+document.getElementById("lw").value,+document.getElementById("lr").value,+document.getElementById("lp").value]}
function renderStr(){var it=PL.items[run.ci],e=it&&X(it.id),dn=PL.items.filter(function(x){return x.done.length>=x.sets}).length;
 var st=it&&isStretch(it.id),l=it&&(S.ls[it.id]||[0,it.reps[0],7]),iv=run.in||l,u=S.unit;
 var live=!it?'<div class="card">No exercises left. Add one below or finish.</div>':
 '<div class="card" style="padding:10px">'+anim(it.id)+mmap(it.id,"live")+'<div class="bar" style="margin-top:8px"><b style="font-size:20px">'+esc(e.n)+'</b><button onclick="exSheet('+run.ci+')" aria-label="Details">ⓘ</button></div>'+
 '<small>Exercise '+(run.ci+1)+' of '+PL.items.length+' · set '+Math.min(it.done.length+1,it.sets)+' of '+it.sets+' · '+repsTxt(it)+(st?' s':' reps')+'</small>'+(it.note?'<br><small>'+esc(it.note)+'</small>':'')+
 (st?'<button class="pri" style="margin-top:10px" onclick="logSet()">Done</button>':
 '<div class="row" style="margin:10px 0;gap:6px;flex-wrap:nowrap"><label style="flex:1"><small>Weight ('+u+')</small><div class="row" style="gap:4px;flex-wrap:nowrap"><button aria-label="Less weight" onclick="adj(\'lw\',-'+(u=="lb"?5:2.5)+')" style="padding:8px">−</button><input id="lw" type="number" inputmode="decimal" value="'+iv[0]+'" oninput="run.in=[+lw.value,+lr.value,+lp.value]" style="padding:8px"><button aria-label="More weight" onclick="adj(\'lw\','+(u=="lb"?5:2.5)+')" style="padding:8px">+</button></div></label><label style="flex:1"><small>Reps</small><div class="row" style="gap:4px;flex-wrap:nowrap"><button aria-label="Fewer reps" onclick="adj(\'lr\',-1)" style="padding:8px">−</button><input id="lr" type="number" inputmode="numeric" value="'+iv[1]+'" oninput="run.in=[+lw.value,+lr.value,+lp.value]" style="padding:8px"><button aria-label="More reps" onclick="adj(\'lr\',1)" style="padding:8px">+</button></div></label><label style="width:64px"><small>RPE</small><input id="lp" type="number" inputmode="decimal" min="1" max="10" value="'+iv[2]+'" oninput="run.in=[+lw.value,+lr.value,+lp.value]" style="padding:8px"></label></div><button class="pri" onclick="logSet()">Log set</button>')+
 (S.ls[it.id]?'<small>Last time: '+S.ls[it.id][0]+' '+u+' × '+S.ls[it.id][1]+' @ RPE '+S.ls[it.id][2]+'</small>':'')+'</div>';
 var up=PL.items.map(function(x,i){return'<div class="fit" style="gap:10px;align-items:center;cursor:pointer;'+(i==run.ci?'background:color-mix(in srgb,var(--acc) 12%,transparent)':'')+'" onclick="goIdx('+i+')">'+thumb(x.id)+'<span style="flex:1"><b>'+esc(X(x.id).n)+'</b><br><small>'+rxTxt(x)+'</small></span><b>'+(x.done.length>=x.sets?'✓':x.done.length+'/'+x.sets)+'</b></div>'}).join("");
 $('<div class="bar"><b>🏋️ Strength</b><small id="au"></small></div><div class="bar"><div class="big sm" id="tm" style="margin:0"></div><small>'+dn+' of '+PL.items.length+' exercises done</small></div><div class="pb"><i id="pg"></i></div>'+hrLive()+live+
 '<div class="card" id="rest" style="display:none"><div class="bar"><span><b>Rest</b> <span id="rt" class="big sm" style="margin:0"></span></span><button onclick="run.rest=0;updStr()">Skip</button></div></div>'+
 '<div class="row" style="margin:10px 0"><button onclick="addSheet()">＋ Add</button><button onclick="swapSheet(run.ci)">⇄ Swap</button><button onclick="sugSheet()">✨ Suggest</button><button onclick="listSheet()">✎ List</button></div>'+
 '<div class="card" style="padding:4px 12px">'+(up||'<p>Nothing queued.</p>')+'</div>'+
 '<div class="row" style="margin-top:10px"><button onclick="pause()" id="pz">'+(run.paused?"Resume":"Pause")+'</button><button onclick="done()">Finish</button></div><div style="height:130px"></div>');updStr()}
function updStr(){var r=run,e=function(i){return document.getElementById(i)};if(!e("tm"))return;
 e("tm").textContent=fmt(r.el);var p=Math.min(100,r.el/Math.max(1,r.tot)*100);if(e("pg"))e("pg").style.width=p+"%";
 var rs=e("rest");if(rs){rs.style.display=r.rest>0?"block":"none";if(e("rt"))e("rt").textContent=fmt(r.rest)}
 if(e("au"))e("au").textContent=auLabel();updHr();mpUpd()}
function hrLive(){if(HRACT.indexOf(cur.id)<0)return"";return'<div class="card" id="hrc" style="padding:10px"><div class="bar"><span>❤ <b id="hrb" style="font-size:24px">--</b> <small>bpm</small></span><span id="hrz" class="chip">--</span></div><div class="pb" style="margin-top:8px"><i id="hrp"></i></div><small>Simulated demo heart rate. The app reads your Watch or a chest strap.</small></div>'}
function updHr(){var b=document.getElementById("hrb");if(!b)return;var z=zoneOf(run.hr);b.textContent=Math.round(run.hr);document.getElementById("hrz").textContent=z<0?"Below Z1":ZN[z][0]+" "+ZN[z][1];document.getElementById("hrp").style.width=Math.min(100,run.hr/S.hr.max*100)+"%"}
function hrTarget(){var m=S.hr.max,id=cur.id,k=run.cur&&run.cur.k;
 if(id=="str")return m*(run.act>0?.76:(run.rest>0?.62:.58));
 if(isIv())return m*(k=="work"?.92:k=="rest"?.64:k=="warm-up"?.6:k=="cool-down"?.55:.7);
 return m*({run:.8,cyc:.72,walk:.56,box:.75,row:.75,swim:.7,ell:.7,stairs:.78,dance:.7}[id]||.7)}
function hrStep(dt){run.hr+=(hrTarget()-run.hr)*Math.min(1,dt*.08)+Math.sin(run.el*.9)*.15;if(run.act>0)run.act-=dt;
 run.hacc+=dt;if(run.hacc>=5){run.hacc=0;run.hrs.push(Math.round(run.hr))}
 var z=zoneOf(run.hr);if(z>=0)run.zt[z]+=dt}
/* ----- muscle map: front left, back right; primary vs secondary tint (masks from the Cadence app artwork) ----- */
var MMF=["abdominals","abductors","adductors","biceps","calves","chest","forearms","hip_flexors","neck","quadriceps","shoulders","tibialis","traps","triceps"],
 MMB=["abdominals","abductors","adductors","calves","forearms","glutes","hamstrings","lats","lower_back","middle_back","neck","quadriceps","rotator_cuff","shoulders","traps","triceps"],
 MMH={neck:"traps",tibialis:"calves",rotator_cuff:"middle_back",hip_flexors:"adductors"},MMC={p:"#ff5a36",s:"#ffc247"};
function mmRole(e){var r={};e.s.forEach(function(k){});e.i.forEach(function(k){r[k]="s"});e.d.forEach(function(k){r[k]="p"});return r}
function mmPanel(side,list,r){var L=list.map(function(m){var h=m,n=0;while(h&&!r[h]&&n++<3)h=MMH[h];if(!h||!r[h])return"";var u="url(img/m/"+side+"-"+m+".png)";
  return'<i style="background:'+MMC[r[h]]+';-webkit-mask-image:'+u+';mask-image:'+u+'"></i>'}).join("");
 return'<div class="mmp"><img src="img/m/base-'+side+'.png" alt="" loading="lazy">'+L+'<small>'+(side=="front"?"Front":"Back")+'</small></div>'}
function mmapR(r,pn,sn,lp,ls,cls){return'<div class="mm '+(cls||"")+'" role="img" aria-label="Muscles worked. '+esc(lp||"Primary")+': '+esc(pn)+'. '+esc(ls||"Secondary")+': '+esc(sn)+'."><div class="mmw">'+mmPanel("front",MMF,r)+mmPanel("back",MMB,r)+'</div><div class="mml"><span><b class="sw" style="background:'+MMC.p+'"></b>'+esc(lp||"Primary")+': '+esc(pn)+'</span><span><b class="sw" style="background:'+MMC.s+'"></b>'+esc(ls||"Secondary")+': '+esc(sn)+'</span></div></div>'}
function mmap(id,cls){var e=X(id);if(!e)return"";var nm=function(k){return e[k].map(mname).join(", ")||"none"};return mmapR(mmRole(e),nm("d"),nm("i"),"Primary","Secondary",cls)}

/* ===== Ponumika V5 · ui: home, setup, session, mini player, music search, HR zones, FIT, progress ===== */
var $id=function(i){return document.getElementById(i)};
A[0].sub="Photos · planner · sets & rests";
function speak(t,k){if(!run||run.fin)return;if(k=="tip"&&S.pref.tf=="safety")return;say(t)}
/* ---- music catalog (sample data standing in for Platterhead libraries) ---- */
var ALB=[["Night Shift","Harbor Lane",[12,13,14,15]],["Long Miles","Field Notes",[17,18,19,16]],["Low Light","Quiet Hours Co.",[0,1,2,3,4,5]],["Slow Roads","Mile Marker",[6,7,8,9,10,11]]];
var PLS=[["Gym Floor",[14,15,16,13,12]],["Easy Morning",[0,3,4,6,7]],["Steady Run",[17,18,19,17]],["Deep Focus",[0,1,2,3,5]]];
var KL={track:"Track",album:"Album",playlist:"Playlist"},MR=[];
function musFind(){var q=(sel.mq||"").toLowerCase().trim(),t=sel.mt||"all",out=[],m=function(s){return!q||s.toLowerCase().indexOf(q)>=0};
 if(t=="all"||t=="album")ALB.forEach(function(a){if(m(a[0]+" "+a[1]))out.push({k:"album",n:a[0],sub:a[1]+" · "+a[2].length+" tracks",idx:a[2]})});
 if(t=="all"||t=="playlist")PLS.forEach(function(a){if(m(a[0]))out.push({k:"playlist",n:a[0],sub:a[1].length+" tracks · sample playlist",idx:a[1]})});
 if(t=="all"||t=="track")TR.forEach(function(x,i){if(m(x[0]+" "+x[1]))out.push({k:"track",n:x[0],sub:x[1]+" · "+x[2]+" BPM · "+x[3],idx:[i]})});
 return out.slice(0,q?12:9)}
function musList(){var el=$id("msr");if(!el)return;MR=musFind();el.innerHTML=MR.length?MR.map(function(r,i){return'<div class="fit" style="cursor:pointer;align-items:center" onclick="musPick('+i+')"><span><b>'+esc(r.n)+'</b> <small>'+KL[r.k]+'</small><br><small>'+esc(r.sub)+'</small></span><span aria-hidden="true">▶</span></div>'}).join(""):'<small>No matches in the sample catalog.</small>'}
function musPick(i){sel.pk=MR[i];draw()}
function musQ(v){sel.mq=v;musList()}
var _bmix=buildMix;
buildMix=function(){if(!sel.pk)return _bmix();var ix=sel.pk.idx,n=ix.length==1?1:Math.max(ix.length,Math.round(sel.min/4)),out=[];
 for(var i=0;i<n;i++){var t=TR[ix[i%ix.length]];out.push({n:t[0],src:t[1],bpm:t[2],key:t[3],en:t[4],why:"From your pick: "+sel.pk.n})}return out};
/* ---- state init per activity ---- */
function pick(k,v){sel[k]=v;draw()}
function initSel(id,l){l=l||{};return{open:!!l.open,amb:l.amb||"rain",sp:l.sp||1,bk:l.bk||0,pr:l.pr||0,ms:l.ms||"all",ex:l.ex||0,iv:!!l.iv,min:l.min||(cur.id=="med"?10:30),au:l.au||(cur.mode=="voice"?"book":["sleep"].indexOf(cur.id)>=0?"amb":cur.id=="swim"?"none":"music"),pk:l.pk||null,mq:"",mt:"all",kp:!!l.kp,sl:0}}
function setup(id){cur=A.find(function(a){return a.id==id});var l=S.last.id==id?S.last:{};sel=initSel(id,l);
 if(id=="str"&&DATA=="ok"&&!PL.items.length){PL.items=suggestPlan(PL.goal,sel.min);PL.src=PL.items.length?"Suggested · "+GOALS[PL.goal].n+" · "+sel.min+" min":""}
 draw()}
function quick(){cur=A.find(function(a){return a.id==S.last.id});sel=initSel(cur.id,S.last);go()}
/* ---- home ---- */
function home(){stop();run=null;mpUpd();var rec=S.hist.slice(-3).reverse(),L=S.last.id&&A.find(function(a){return a.id==S.last.id});
 $(tabs("t")+'<h1>What are you doing today?</h1><p>One tap to start. Guidance and audio run together.</p>'+
 (L?'<button class="pri" style="margin-top:6px" onclick="quick()">Resume: '+L.e+' '+L.n+(L.id=="str"?'':' · '+S.last.min+' min')+'</button>':'')+
 sugHtml()+'<h2>Activities</h2><div class="grid">'+A.map(function(a){return'<button class="tile" style="'+bg(a)+'" onclick="setup(\''+a.id+'\')"><span>'+a.e+'</span>'+a.n+'<small>'+a.sub+'</small></button>'}).join("")+'</div>'+
 (rec.length?'<h2>Recent</h2>'+rec.map(function(h){return'<div class="card">'+esc(h.n)+' · '+h.min+' min · '+(h.sets?h.sets+' sets':h.cues+' tips heard')+'</div>'}).join(""):"")+
 '<p class="note">Music is synthesized in your browser to demo tempo matching. Tips are general guidance, not medical advice.</p>')}
/* ---- setup ---- */
var AMBA=["study","sleep","yoga","med","read"],AMB={rain:["Rain","🌧","speakwithanimals"],ocean:["Ocean waves","🌊","Nox_Sound"],stream:["Flowing water","💧","eardeer"]};
function durHtml(){if(!isIv())return'<h2>How long?</h2><div class="row">'+[15,30,45,60].map(function(m){return'<button class="'+(!sel.open&&sel.min==m?"on":"")+'" onclick="sel.open=false;pick(\'min\','+m+')">'+m+'</button>'}).join("")+''+(cur.id=="str"?"":'<button class="'+(sel.open?"on":"")+'" onclick="sel.open=true;sel.min=30;draw()">∞ Until I end</button>')+'</div>'+(sel.open&&cur.id!="str"?'<small>Runs until you tap Finish. Tips repeat every 30 minutes.</small>':'');
 var p=PR[sel.pr];sel.open=false;sel.min=Math.max(1,Math.round(hiitP(sel.pr).tot/60));return'<h2>Protocol</h2><div class="row">'+PR.map(function(x,i){return'<button class="'+(sel.pr==i?"on":"")+'" onclick="pick(\'pr\','+i+')">'+x.n+'</button>'}).join("")+'</div><div class="card"><b>'+p.n+'</b> · about '+sel.min+' min<br><small>'+srcLine(p.s)+'</small><p class="note">All-out protocols are for experienced exercisers and are not medical advice. Structures and citations follow the Cladiron workout app’s protocol list.</p></div>'}
function hrMax(d){S.hr.max=Math.max(120,Math.min(220,S.hr.max+d));save();draw()}
var ZAIM={str:"mostly Z2–Z3 between sets, brief Z4 on hard sets",run:"Z2 for easy runs, Z4 for tempo work",cyc:"Z2–Z3 steady",box:"Z3–Z4 in rounds, Z2 in rest",hiit:"Z4–Z5 in work, Z1–Z2 in recovery",walk:"Z1–Z2"};
function zoneRows(m){return ZN.map(function(z){return'<div class="fit"><span><b>'+z[0]+'</b> '+z[1]+'<br><small>'+Math.round(z[2]*100)+'–'+Math.min(100,Math.round(z[3]*100))+'% of max</small></span><b>'+Math.round(m*z[2])+'–'+(z[3]>1?m:Math.round(m*z[3]))+'</b></div>'}).join("")}
function hrPanel(){if(HRACT.indexOf(cur.id)<0)return"";var m=S.hr.max;
 return'<details class="card" ontoggle="UI.hr=this.open?1:0"'+(UI.hr?" open":"")+'><summary><b>Heart-rate zones</b> <small>· max '+m+' bpm</small></summary><div class="bar" style="margin-top:8px"><span>Max HR</span><span><button aria-label="Lower max heart rate" onclick="hrMax(-5)">−</button> <b>'+m+'</b> bpm <button aria-label="Raise max heart rate" onclick="hrMax(5)">+</button></span></div>'+zoneRows(m)+'<small>Aim for '+ZAIM[cur.id]+'. Zones are % of max HR. Demo HR is simulated; the app reads Apple Watch or a chest strap. Not medical advice.</small></details>'}
function setUnit(u){S.unit=u;save();draw()}
function draw(){var au={music:"Music",book:"Audiobook",pod:"Podcast",none:"Cues only"},isS=cur.id=="str";if(AMBA.indexOf(cur.id)>=0)au={music:"Music",amb:"Ambient",book:"Audiobook",pod:"Podcast",none:"Cues only"};
 $('<div class="bar"><button onclick="home()">‹ Back</button><b>'+cur.e+' '+cur.n+'</b><span></span></div>'+heroEx()+
 (isS?durHtml().replace("How long?","Session length (used by Suggest)")+strPanel()+'<h2>Units</h2><div class="row"><button class="'+(S.unit=="lb"?"on":"")+'" onclick="setUnit(\'lb\')">lb</button><button class="'+(S.unit=="kg"?"on":"")+'" onclick="setUnit(\'kg\')">kg</button></div>':durHtml())+
 '<h2>Audio</h2><div class="row">'+Object.keys(au).map(function(k){return'<button class="'+(sel.au==k?"on":"")+'" onclick="pick(\'au\',\''+k+'\')">'+au[k]+'</button>'}).join("")+'</div>'+audioPanel()+hrPanel()+
 (isS?'<div class="card"><small>Each exercise is announced by voice with its first form cue. Edit the list any time, even mid-workout.</small></div>':
 '<div class="card"><small>'+cur.cues.length+' timed tips will play over your audio, which lowers while they speak.</small></div><details class="card"><summary>Tips &amp; sources</summary>'+cur.cues.map(function(c,i){var x=exo(i,c[2]);return'<p><b>'+c[1]+'</b> · '+x[0]+'<br><small>'+srcLine(x[1]?null:SRC[(CITE[cur.id]||[])[i]])+'</small></p>'}).join("")+'</details>')+
 '<button style="width:100%" onclick="testSound()">🔊 Test sound</button><p class="note">No sound? Switch off the silent switch (iPhone) and raise media volume.</p>'+
 prefHtml()+'<h2>Demo speed</h2><div class="row"><button class="'+(speed==1?"on":"")+'" onclick="speed=1;draw()">Real time</button><button class="'+(speed==30?"on":"")+'" onclick="speed=30;draw()">30× fast</button></div>'+
 '<button class="pri" onclick="go()">Start</button>');musList()}
function audioPanel(){var a=sel.au;
 if(a=="music"){var mx=buildMix(),types=[["all","All"],["track","Tracks"],["album","Albums"],["playlist","Playlists"]];
  return'<div class="card"><small>Music · Platterhead Sound Index (sample catalog; BPM, key and energy are illustrative)</small>'+
  '<input type="search" placeholder="Search tracks, albums, playlists" value="'+esc(sel.mq)+'" oninput="musQ(this.value)" aria-label="Search music" style="margin:8px 0">'+
  '<div class="row">'+types.map(function(t){return'<button class="'+((sel.mt||"all")==t[0]?"on":"")+'" onclick="sel.mt=\''+t[0]+'\';draw()">'+t[1]+'</button>'}).join("")+'</div><div id="msr"></div>'+
  (sel.pk?'<div class="card" style="margin-top:10px"><small>Your pick</small><div class="bar"><span><b>'+esc(sel.pk.n)+'</b> <small>'+KL[sel.pk.k]+'</small></span><button onclick="sel.pk=null;draw()">Clear</button></div></div>':
   '<h2>Or let it build a mix</h2>'+chips("ms",["all","Curated","Jamendo","Local"],function(v){return v=="all"?"All sources":v})+(cur.bpm?'<p>Target <b>'+cur.bpm+' BPM</b> · energy '+(CV[cur.id]==1?"warm up, peak, cool down":CV[cur.id]==2?"winding down":"steady")+'</p>':'<p>Soft pads only while driving.</p>'))+
  mx.slice(0,5).map(function(t,i){return'<div class="fit"><span>'+(i+1)+'. '+esc(t.n)+' <small>'+t.src+'</small><br><small>'+esc(t.why)+'</small></span><b>'+t.bpm+' · '+t.key+'</b></div>'}).join("")+(mx.length>5?'<small>+'+(mx.length-5)+' more tracks</small>':'')+
  '<div class="fit" style="cursor:pointer" onclick="sel.kp=!sel.kp;draw()"><span>'+(sel.kp?"☑":"☐")+' Keep Playing after the session ends</span></div></div>'}
 if(a=="amb"){return'<div class="card"><small>Ambient · Tonearm’s bundled CC0 loops, seamless and offline</small>'+Object.keys(AMB).map(function(k){return'<button style="width:100%;margin:6px 0;text-align:left" class="'+(sel.amb==k?"on":"")+'" onclick="pick(\'amb\',\''+k+'\')">'+AMB[k][1]+' '+AMB[k][0]+' <small>· '+AMB[k][2]+' (Freesound, CC0)</small></button>'}).join("")+'<small>Plays continuously and ducks under spoken tips. '+lnk("https://github.com/johnarleyburns/parso-tonearm/blob/main/Resources/Audio/ATTRIBUTION.md","Attribution")+'</small></div>'}
 if(a=="book"){var b=BK[sel.bk]||BK[0],pos=S.bk[b[0]]||0,e=chAt(b[3],pos+sel.min*sel.sp),p=chAt(b[3],pos);
  return'<div class="card"><small>Audiobooks · Voxglass features: exact resume, per-book speed, sleep timer, bookmarks (sample chapter lengths)</small>'+chips("bk",[0,1,2,3,4],function(i){return BK[i][0]})+'<small>'+b[1]+'</small>'+chips("sp",[1,1.25,1.5,2],function(v){return v+"×"})+'<p>'+(p?'Resumes at <b>Ch. '+p[0]+'</b> ('+p[1]+' min in)':'Finished; starts over')+' · ends near '+(e?'<b>Ch. '+e[0]+'</b>':'<b>the end of the book</b>')+'</p><small>A mini player with seek, speed, sleep timer and bookmarks stays on screen during the session.</small></div>'}
 if(a=="pod"){var left=sel.min;return'<div class="card"><small>Podcasts · Apple Podcasts directory and show feeds, our own player UI (sample shows)</small>'+chips("sp",[1,1.25,1.5,2],function(v){return v+"×"})+POD.map(function(x){var m=x[2]/sel.sp,ok=m<=left;if(ok)left-=m;return'<div class="fit"><span>'+(ok?"✓ ":"")+x[1]+'<br><small>'+x[0]+'</small></span><b>'+Math.round(m)+'m</b></div>'}).join("")+'</div>'}
 return""}
function auLabel(){return sel.au=="music"?"♪ "+(run.mix?run.mix[run.ti].bpm:(cur.bpm||60))+" BPM":sel.au=="none"?"cues only":sel.au=="amb"?AMB[sel.amb][1]+" "+AMB[sel.amb][0]:sel.au=="book"?"📖 "+(BK[sel.bk]||BK[0])[0]:"🎙 podcast"}
/* ---- session ---- */
function go(){
 if(cur.id=="str"){if(DATA!="ok"){draw();return}if(!PL.items.length)PL.items=suggestPlan(PL.goal,sel.min||30);if(!PL.items.length){draw();return}PL.items.forEach(function(it){it.done=[]});sel.min=estMin(PL.items)}
 if(isIv())sel.min=Math.max(1,Math.round(hiitP(sel.pr).tot/60));
 S.last={id:cur.id,min:sel.min,open:!!sel.open,amb:sel.amb,au:sel.au,ex:sel.ex||0,sp:sel.sp,bk:sel.bk,pr:sel.pr,iv:!!sel.iv,ms:sel.ms,pk:sel.pk,kp:sel.kp};save();stop();var tot=sel.min*60;
 var op=!!sel.open&&!isIv()&&cur.id!="str",base=op?1800:tot,reps=op?8:1;if(op)tot=base*reps;
 run={open:op||cur.id=="str",tot:tot,el:0,n:0,paused:false,cues:cur.id=="str"?[]:[].concat.apply([],Array.apply(null,Array(reps)).map(function(_,k){return cur.cues.map(function(c,i){var x=exo(i,c[2]);return{t:c[0]*base+k*base,k:c[1],x:x[0],s:x[1]?undefined:SRC[(CITE[cur.id]||[])[i]],skip:skp(c[1],i)}})})),cur:null,t0:Date.now(),
  hr:S.hr.max*.5,hrs:[],hacc:0,zt:[0,0,0,0,0],act:0,rest:0,ci:0,sets:[],in:null,bp:0,pp:0,boff:0,aud:true,laps:[],slAt:0,fin:false};
 run.sk=cur.id+(cur.ex?":"+(sel.ex||0):"");run.sd=[];run.lg=[];
 if(isIv()){var hp=hiitP(sel.pr);run.tot=hp.tot;run.cues=hp.cues}
 if(sel.au=="music"){run.mix=buildMix();run.ti=0}
 if(sel.au=="amb")ambStart(sel.amb);else if(sel.au=="music"&&(cur.bpm||sel.pk))music(run.mix[0].bpm);else if(cur.id=="drive")music(60);
 run.id=setInterval(tick,250);mpKey="";view()}
function ambStart(k){try{ac=new (window.AudioContext||window.webkitAudioContext)();ac.resume();var c=ac;mus=ac.createGain();mus.gain.value=.8;mus.connect(ac.destination);unlock();
 fetch("amb/"+k+".wav").then(function(r){return r.arrayBuffer()}).then(function(b){return new Promise(function(y,n){c.decodeAudioData(b,y,n)})}).then(function(buf){if(c!==ac||!run)return;var s=c.createBufferSource();s.buffer=buf;s.loop=true;s.connect(mus);s.start();run.amb=s}).catch(function(){if(run)run.ambErr=1})}catch(e){}}
function tick(){if(run.paused)return;var dt=.25*speed;run.el+=dt;
 if(run.aud){if(sel.au=="book")run.bp+=dt/60*sel.sp;if(sel.au=="pod")run.pp+=dt/60*sel.sp}
 if(run.slAt&&run.el>=run.slAt){run.slAt=0;run.slDone=true;setAud(false)}
 trk();
 if(HRACT.indexOf(cur.id)>=0)hrStep(dt);
 if(cur.id=="str"){if(run.rest>0)run.rest=Math.max(0,run.rest-dt);updStr();return}
 run.cues.forEach(function(q){if(!q.d&&run.el>=q.t){q.d=1;if(isIv())run.laps.push({name:q.x,k:q.k,t:q.t});if(!q.skip){run.n++;run.cur=q;say(q.x)}}});
 if(run.el>=run.tot)return done();upd()}
function view(){var m=cur.mode;if(cur.id=="str"){renderStr();exIntro(run.ci);return}
 var body='<div class="big" id="tm"></div><div class="pb"><i id="pg"></i></div><div class="tl">'+run.cues.map(function(){return"<i></i>"}).join("")+'</div>'+hrLive();
 if(m=="voice"){$('<div class="voice"><small>Eyes on the road</small><div class="big" id="tm"></div><p>Cues play by voice only.</p><button onclick="pause()" id="pz">Pause</button><button onclick="done()">End</button><div style="height:110px"></div></div>')}
 else $('<div class="bar"><b>'+cur.e+' '+cur.n+(cur.ex?' · '+cur.ex[sel.ex||0][0]:'')+'</b><small id="au"></small></div><div class="'+(m=="dim"?"dim":"")+'">'+body+'<div class="card cue" id="cue"></div>'+stepsHtml()+'<div class="card"><small>Up next</small><div id="nx"></div></div></div><div class="row"><button onclick="pause()" id="pz">Pause</button><button onclick="done()">Finish</button></div><div style="height:110px"></div>');upd()}
function upd(){var r=run,q=r.cur,nx=r.cues.find(function(c){return!c.d&&!c.skip}),e=$id;
 if(!e("tm"))return;e("tm").textContent=fmt(r.open?r.el:r.tot-r.el);if(e("pg"))e("pg").style.width=(r.open?(r.el%1800)/18:r.el/r.tot*100)+"%";
 if(e("au"))e("au").textContent=auLabel()+(r.open?" · until you end":"");
 if(e("cue"))e("cue").innerHTML=q?"<small>"+esc(q.k)+"</small>"+esc(q.x)+"<small style='text-transform:none;color:var(--mut);font-weight:400;margin-top:8px'>"+srcLine(q.s)+"</small>":"<small>Ready</small>Cues will appear here as they are spoken.";
 if(e("nx"))e("nx").textContent=nx?"In "+fmt(nx.t-r.el)+" · "+nx.k:"That was the last tip.";
 document.querySelectorAll(".tl i").forEach(function(d,i){d.className=r.cues[i]&&r.cues[i].d?"d":""});updHr();mpUpd()}
function pause(){run.paused=!run.paused;if(ac)run.paused?ac.suspend():ac.resume();var z=$id("pz");if(z)z.textContent=run.paused?"Resume":"Pause"}
function stop(keep){if(run){clearInterval(run.id);if(!keep){clearInterval(run.mt);clearTimeout(run.fb)}}try{speechSynthesis.cancel()}catch(e){}
 if(keep)return;if(sil)try{sil.pause()}catch(e){}if(ac){try{ac.close()}catch(e){}ac=null;mus=null}}
function duck(on){if(mus&&ac)mus.gain.setTargetAtTime(on?.25:(run&&run.aud===false?0:.9),ac.currentTime,.12)}
function trk(){if(!run.mix)return;var n=run.mix.length,i=run.open?Math.floor(run.el/240)%n:Math.min(n-1,Math.floor(run.el/run.tot*n));if(i!=run.ti){run.ti=i;if(ac&&(cur.bpm||sel.pk)){clearInterval(run.mt);music(run.mix[i].bpm);if(run.aud===false&&mus)mus.gain.value=0}}}
function setAud(v){run.aud=v;if(mus&&ac)mus.gain.setTargetAtTime(v?.9:0,ac.currentTime,.1);mpKey=""}
/* ---- mini player ---- */
var mpOpen=false,mpKey="";
function bkPos(){var b=BK[sel.bk]||BK[0];return Math.max(0,(S.bk[b[0]]||0)+run.bp+run.boff)}
function mpInfo(){var a=sel.au;
 if(a=="music"&&run.mix){var t=run.mix[run.ti],f=run.open?(run.el/240)%1:Math.max(0,Math.min(1,run.el/run.tot*run.mix.length-run.ti));return{i:"🎵",t:t.n,s:t.src+" · "+t.bpm+" BPM · "+t.key,p:f}}
 if(a=="book"){var b=BK[sel.bk]||BK[0],c=chAt(b[3],bkPos());return{i:"📖",t:b[0],s:c?"Chapter "+c[0]+" · "+c[1]+" min in · "+sel.sp+"×":"Finished",p:c?c[1]/b[3][c[0]-1]:1}}
 if(a=="amb"){var m=AMB[sel.amb];return{i:m[1],t:m[0],s:"Ambient · continuous"+(run.ambErr?" (sound failed to load)":""),p:0}}
 if(a=="pod"){var q=POD.find(function(x){return x[2]/sel.sp<=sel.min})||POD[0];return{i:"🎙",t:q[1],s:q[0]+" · "+sel.sp+"×",p:Math.min(1,run.pp/q[2])}}
 return null}
function mpUpd(){var el=$id("mp");if(!el)return;
 if(!run||run.fin||!sel.au||sel.au=="none"){el.style.display="none";if(el.innerHTML)el.innerHTML="";mpKey="";return}
 var info=mpInfo();if(!info){el.style.display="none";return}
 var key=[sel.au,run.ti||0,sel.bk,mpOpen,run.aud,sel.sp,!!run.slAt,run.slDone,run.paused].join("|");
 if(key!=mpKey){mpKey=key;el.style.display="block";el.innerHTML=mpShell(info)}
 var t=$id("mpt"),s=$id("mps"),b=$id("mpb");if(t)t.textContent=info.t;if(s)s.textContent=(run.aud===false?"Paused · ":"")+info.s;if(b)b.style.width=Math.round(info.p*100)+"%"}
function mpShell(i){var a=sel.au,bk=a=="book",ctl=a=="amb"?'<button aria-label="'+(run.aud===false?"Play":"Pause")+' audio" onclick="mpTog()">'+(run.aud===false?"▶":"⏸")+'</button>':a=="music"?'<button aria-label="Previous track" onclick="mpSeek(-1)">⏮</button><button aria-label="'+(run.aud===false?"Play":"Pause")+' audio" onclick="mpTog()">'+(run.aud===false?"▶":"⏸")+'</button><button aria-label="Next track" onclick="mpSeek(1)">⏭</button>':
  '<button aria-label="Back 15 seconds" onclick="mpSeek(-1)">↺15</button><button aria-label="'+(run.aud===false?"Play":"Pause")+' audio" onclick="mpTog()">'+(run.aud===false?"▶":"⏸")+'</button><button aria-label="Forward 15 seconds" onclick="mpSeek(1)">15↻</button>';
 var ex="";if(mpOpen){ex='<div class="row" style="margin-top:8px">'+(a=="book"||a=="pod"?[1,1.25,1.5,2].map(function(v){return'<button class="'+(sel.sp==v?"on":"")+'" onclick="mpSp('+v+')">'+v+'×</button>'}).join(""):"")+'</div><div class="row" style="margin-top:6px"><small style="align-self:center">Sleep</small>'+[0,15,30,45].map(function(m){return'<button class="'+((m==0&&!run.slAt)||(m&&sel.sl==m&&run.slAt)?"on":"")+'" onclick="mpSl('+m+')">'+(m?m+"m":"Off")+'</button>'}).join("")+'</div>'+(run.slDone?'<small>Sleep timer ended: audio stopped.</small>':'')+
  (bk?'<div class="row" style="margin-top:6px"><button onclick="mpBm(this)">🔖 Bookmark here</button></div>'+S.bm.filter(function(x){return x.t==(BK[sel.bk]||BK[0])[0]}).slice(-3).map(function(x){return'<div class="fit" style="cursor:pointer" onclick="mpGo('+x.m+')"><span>🔖 '+x.m+' min in</span><small>jump</small></div>'}).join(""):"")}
 return'<div class="mpc"><div class="mpi" aria-hidden="true">'+i.i+'</div><div style="flex:1;min-width:0;cursor:pointer" onclick="mpOpen=!mpOpen;mpUpd()" role="button" aria-expanded="'+mpOpen+'" aria-label="Player details" tabindex="0"><b id="mpt" class="ell"></b><br><small id="mps" class="ell"></small></div>'+ctl+'</div><div class="pb" style="margin-top:6px"><i id="mpb"></i></div>'+ex}
function mpTog(){setAud(run.aud===false);mpUpd()}
function mpSeek(d){var a=sel.au;
 if(a=="music"&&run.mix&&run.open){run.el=Math.max(0,(Math.floor(run.el/240)+d)*240+.5);trk()}
 else if(a=="music"&&run.mix){var n=run.mix.length,j=Math.max(0,Math.min(n-1,run.ti+(d>0?1:(run.el/run.tot*n-run.ti>.15?0:-1))));run.el=Math.min(run.tot-1,j/n*run.tot+.5);trk()}
 else if(a=="book")run.boff+=d*.25;else if(a=="pod")run.pp=Math.max(0,run.pp+d*.25);mpUpd()}
function mpSp(v){sel.sp=v;mpUpd()}
function mpSl(m){run.slAt=m?run.el+m*60:0;sel.sl=m;run.slDone=false;if(m&&run.aud===false)setAud(true);mpKey="";mpUpd()}
function mpBm(x){var b=BK[sel.bk]||BK[0];S.bm.push({t:b[0],m:Math.round(bkPos())});save();x.textContent="🔖 Saved";mpKey=""}
function mpGo(m){run.boff+=m-bkPos();mpUpd()}
function bookSave(){if(sel.au=="book"){var b=BK[sel.bk]||BK[0],T=b[3].reduce(function(x,y){return x+y},0),p=bkPos();S.bk[b[0]]=p>=T?0:Math.round(p*10)/10}save()}
/* ---- FIT export preview ---- */
var FM=[["sessionId","session.name","lossy"],["startTime","session.start_time","exact"],["endTime","session.timestamp / total_elapsed_time","compatible"],["exerciseId","developer_data.dbpp_exercise_id","extension required"],["exerciseName","lap.name","lossy"],["sets[].reps","lap.total_cycles","compatible"],["sets[].load","lap.total_weight (kg)","compatible"],["sets[].duration","lap.total_timer_time","compatible"],["sets[].rpe","lap.rating","compatible"],["sets[].completed","event.event_type","lossy"]];
function buildFit(){var st=run.t0,f={schemaVersion:"workout-actual/preview",sessionId:"clad-"+st.toString(36),startTime:new Date(st).toISOString(),endTime:new Date(st+run.el*1000).toISOString(),sport:cur.n,exercises:[]};
 if(cur.id=="str"){var by={},ord=[],k=S.unit=="kg"?1:.45359237;run.sets.forEach(function(s){if(!by[s.id]){by[s.id]={exerciseId:s.id,exerciseName:X(s.id).n,sets:[]};ord.push(s.id)}var o={setNumber:by[s.id].sets.length+1,completed:true};if(s.u=="s")o.duration={value:s.r,unit:"s"};else{o.reps=s.r;o.load={value:Math.round(s.w*k*100)/100,unit:"kg"};o.rpe=s.p}by[s.id].sets.push(o)});f.exercises=ord.map(function(i){return by[i]})}
 else if(run.laps.length){f.exercises=[{exerciseId:"clad:"+cur.id,exerciseName:cur.n+" intervals",sets:run.laps.map(function(l,i){var nx=run.laps[i+1];return{setNumber:i+1,completed:true,duration:{value:Math.round(Math.min(run.el,nx?nx.t:run.tot)-l.t),unit:"s"}}})}]}
 else f.exercises=[{exerciseId:"clad:"+cur.id,exerciseName:cur.n,sets:[{setNumber:1,completed:true,duration:{value:Math.round(run.el),unit:"s"}}]}];
 if(run.hrs.length){f.heartRate={avgBpm:Math.round(run.hrs.reduce(function(a,b){return a+b},0)/run.hrs.length),maxBpm:Math.max.apply(null,run.hrs),zoneSeconds:run.zt.map(Math.round),simulated:true}}
 return f}
function fitHtml(f){var rows=[];(f.exercises||[]).forEach(function(e){e.sets.forEach(function(s){rows.push('<div class="fit"><span><b>'+esc(e.exerciseName)+'</b><br><small>lap '+(rows.length+1)+' · '+(s.reps!=null?'total_cycles '+s.reps+' · total_weight '+s.load.value+' kg'+(s.rpe?' · rating '+s.rpe:''):'total_timer_time '+s.duration.value+' s')+'</small></span></div>')})});
 return'<h2>Garmin FIT export (preview)</h2><div class="card"><small>The session as a DB++ workout-actual sidecar, with each field mapped to a FIT Activity message. This prototype shows the mapping; it does not write a binary .fit file.</small>'+
 '<div class="bar" style="margin:8px 0"><small>session.name</small><b>'+esc(f.sessionId)+'</b></div>'+(rows.slice(0,40).join("")||'<small>No sets logged.</small>')+(f.heartRate?'<small>HR avg '+f.heartRate.avgBpm+', max '+f.heartRate.maxBpm+' bpm (simulated). Heart rate is not in the DB++ mapping.</small>':'')+
 '<details style="margin-top:8px"><summary>Field mapping and quality</summary>'+FM.map(function(m){return'<div class="fit"><span><small>'+m[0]+'</small><br>'+m[1]+'</span><small>'+m[2]+'</small></div>'}).join("")+'<small>Source: '+lnk("https://github.com/johnarleyburns/free-exercise-db-plusplus/blob/main/mappings/garmin-fit.json","mappings/garmin-fit.json")+' (draft-reviewed).</small></details>'+
 '<details style="margin-top:8px"><summary>Sidecar JSON</summary><pre id="fj">'+esc(JSON.stringify(f,null,1))+'</pre><button onclick="copyFit(this)">Copy JSON</button></details></div>'}
function copyFit(b){var t=JSON.stringify(S.fit,null,1),ok=function(){b.textContent="Copied"},no=function(){try{var r=document.createRange();r.selectNodeContents($id("fj"));var s=getSelection();s.removeAllRanges();s.addRange(r);b.textContent="Selected: copy it manually"}catch(e){}};
 try{navigator.clipboard.writeText(t).then(ok,no)}catch(e){no()}}
/* ---- finish ---- */
function zoneBars(zt){var tot=zt.reduce(function(a,b){return a+b},0);if(!tot)return'<small>No heart-rate data.</small>';
 return zt.map(function(s,i){return'<div style="margin:6px 0"><div class="bar"><span>'+ZN[i][0]+' '+ZN[i][1]+'</span><b>'+fmt(s)+'</b></div><div class="pb"><i style="width:'+Math.round(s/tot*100)+'%"></i></div></div>'}).join("")}
function done(){var n=run.n,mins=Math.max(1,Math.round(run.el/60)),isS=cur.id=="str",keep=sel.kp&&sel.au=="music"&&!!mus,f=buildFit(),vol=0;
 run.sets.forEach(function(s){vol+=s.w*s.r});stop(keep);run.fin=true;mpUpd();bookSave();
 var hrA=run.hrs.length?Math.round(run.hrs.reduce(function(a,b){return a+b},0)/run.hrs.length):0,hasHr=HRACT.indexOf(cur.id)>=0,h={n:cur.n,id:cur.id,min:mins,cues:n,d:Date.now()};
 h.au=sel.au;h.st=run.t0;if(isS){h.sets=run.sets.length;h.vol=Math.round(vol);var xb={},xo=[];run.sets.forEach(function(q){if(q.u=="s")return;if(!xb[q.id]){xb[q.id]=[];xo.push(q.id)}xb[q.id].push([q.w,q.r,q.p])});h.ex=xo.map(function(i){return{id:i,s:xb[i]}})}if(hasHr){h.zt=run.zt.map(Math.round);h.hr=hrA}
 var bb=badgeKeys();S.hist.push(h);LH=h;S.hist=S.hist.slice(-200);S.fit=f;
 if(isS&&run.sets.length)S.lp=PL.items.filter(function(it){return it.done.length}).map(function(it){return{id:it.id,sets:it.done.length,reps:it.reps,rs:it.rs,u:it.u,rest:it.rest}});save();
 var nb=badgeKeys().filter(function(k){return bb.indexOf(k)<0});
 doneRender({f:f,isS:isS,hasHr:hasHr,line:mins+' min · '+(isS?run.sets.length+' sets · volume '+Math.round(vol)+' '+S.unit+'-reps':n+' of '+cur.cues.length+' tips heard')+stp()+(hasHr&&hrA?' · avg '+hrA+' bpm (simulated)':''),
  awards:nb.length?'<div class="card"><b>🏅 New award'+(nb.length>1?'s':'')+'</b>'+nb.map(function(k){return'<div class="fit"><span>'+esc(badgeLabel(k))+'</span></div>'}).join("")+'</div>':'',
  keep:keep?'<div class="card"><small>Keep Playing</small><div class="bar"><span>♪ Music continues</span><button onclick="stop();this.closest(\'.card\').remove()">Stop</button></div></div>':''})}
var LH=null;
function saveNote(b){var t=$id("nt").value.trim();if(LH){if(t)LH.note=t;else delete LH.note;save();b.textContent="Saved"}}
/* ---- progress & registry ---- */
function regHtml(){var rs=PR.filter(function(p){return p.s}).map(function(p){var m=/doi (\S+)/.exec(p.s[1]);return'<div class="fit"><span>'+(m?lnk("https://doi.org/"+m[1],p.n+" · "+p.s[0]):esc(p.n+" · "+p.s[0]))+'<br><small>'+esc(p.s[1])+'</small></span></div>'}).join("");
 return'<h2>Registry &amp; citations</h2><div class="card"><div class="fit"><span>'+lnk(CIT_URL,"Cladiron CITATIONS.md")+'<br><small>73 cited papers behind the workout app’s coaching</small></span></div><div class="fit"><span>'+lnk(REG_URL,"Citation.swift registry")+'<br><small>Typed citation records used in the app</small></span></div><div class="fit"><span>'+lnk(METH_URL,"DB++ methodology")+'<br><small>How muscle roles and set credits are assigned</small></span></div><div class="fit"><span>'+lnk(SCH_URL,"Schoenfeld et al., 2021")+'<br><small>Rep ranges and hypertrophy</small></span></div></div><h2>HIIT protocol sources</h2><div class="card">'+rs+'</div>'}

/* ===== Ponumika V5 · progress: summary, per-activity pages, awards, notes ===== */
var PC=["#ff5a36","#35e4d4","#ffc247","#7a8cff","#e65fd0","#6fd86a","#ff8fa3","#4cc3ff","#b58cff","#c9a36b","#9be15d","#f07e3a","#58d5b0","#d4d4d4"],UNC="#6b7f88",DAY=864e5,PG={per:"week"};
var AUN={music:"Music",book:"Audiobook",pod:"Podcast",amb:"Ambient",none:"Cues only"},TB=["Morning","Afternoon","Evening","Night"],TBR=["5 am–noon","noon–5 pm","5–9 pm","9 pm–5 am"];
function hid(h){return h.id||(A.find(function(a){return a.n==h.n})||{}).id||"?"}
function hst(h){return h.st||(h.d-h.min*60000)}
function aOf(id){return A.find(function(a){return a.id==id})}
function dayStart(t){var d=new Date(t);d.setHours(0,0,0,0);return d.getTime()}
function inPer(h,per){var n=Date.now();if(per=="today")return h.d>=dayStart(n);if(per=="week")return h.d>=dayStart(n)-6*DAY;return true}
function dm(m){m=Math.round(m);return m>=60?(Math.round(m/6)/10)+" h":m+" min"}
function sum(L,f){return L.reduce(function(a,h){return a+(f(h)||0)},0)}
function tbOf(t){var h=new Date(t).getHours();return h>=5&&h<12?0:h>=12&&h<17?1:h>=17&&h<21?2:3}
function dstr(t){return new Date(t).toLocaleString(undefined,{weekday:"short",month:"short",day:"numeric",hour:"numeric",minute:"2-digit"})}
function aStats(id){var L=S.hist.filter(function(h){return hid(h)==id}),now=Date.now(),W=L.filter(function(h){return inPer(h,"week")}),m=sum(L,function(h){return h.min}),first=L.length?Math.min.apply(null,L.map(hst)):now,tb=[0,0,0,0];
 L.forEach(function(h){tb[tbOf(hst(h))]++});
 return{id:id,L:L,n:L.length,min:m,wn:W.length,wm:sum(W,function(h){return h.min}),avg:L.length?m/L.length:0,max:L.length?Math.max.apply(null,L.map(function(h){return h.min})):0,wk:m/60/Math.max(1,(now-first)/(7*DAY)),tb:tb,last:L.length?Math.max.apply(null,L.map(function(h){return h.d})):0}}
/* ---- awards ---- */
function ladder(id){var a=aOf(id),L=S.hist.filter(function(h){return hid(h)==id}),n=L.length,m=sum(L,function(h){return h.min}),o=[];
 [1,5,10,25,50].forEach(function(g){o.push({k:id+":s"+g,l:g==1?"First "+a.n+" session":g+" "+a.n+" sessions",c:n,g:g,u:"sessions"})});
 [1,5,10,25,50].forEach(function(g){o.push({k:id+":h"+g,l:g+(g==1?" hour":" hours")+" of "+a.n,c:m/60,g:g,u:"hours"})});
 o.forEach(function(b){b.e=b.c>=b.g});return o}
function globalBadges(){var days={},ids={};S.hist.forEach(function(h){days[dayStart(h.d)]=1;ids[hid(h)]=1});var ds=Object.keys(days).map(Number).sort(),best=0,run1=0,pv=null;
 ds.forEach(function(d){run1=pv!==null&&Math.round((d-pv)/DAY)==1?run1+1:1;best=Math.max(best,run1);pv=d});
 var o=[],tot=sum(S.hist,function(h){return h.min})/60,nv=Object.keys(ids).length;
 [3,7,14].forEach(function(g){o.push({k:"g:streak"+g,l:g+"-day streak",c:best,g:g,u:"days"})});
 [3,5,8].forEach(function(g){o.push({k:"g:var"+g,l:"Tried "+g+" different activities",c:nv,g:g,u:"activities"})});
 [10,25,100].forEach(function(g){o.push({k:"g:tot"+g,l:g+" hours active in total",c:tot,g:g,u:"hours"})});
 o.forEach(function(b){b.e=b.c>=b.g});return o}
function allBadges(){var o=[];A.forEach(function(a){o=o.concat(ladder(a.id))});return o.concat(globalBadges())}
function badgeKeys(){return allBadges().filter(function(b){return b.e}).map(function(b){return b.k})}
function badgeLabel(k){var b=allBadges().find(function(x){return x.k==k});return b?b.l:k}
function nextBadge(L){var c=L.filter(function(b){return!b.e}).sort(function(a,b){return b.c/b.g-a.c/a.g});return c[0]}
function badgeRow(b){var p=Math.min(100,b.c/b.g*100);return'<div style="margin:8px 0;opacity:'+(b.e?1:.8)+'"><div class="bar"><span>'+(b.e?"🏅":"🔒")+' '+esc(b.l)+'</span><small>'+(b.e?"earned":(Math.round(b.c*10)/10)+" / "+b.g+" "+b.u)+'</small></div>'+(b.e?'':'<div class="pb"><i style="width:'+p+'%"></i></div>')+'</div>'}
/* ---- pie ---- */
function pieHtml(per){var m={},first=Date.now();S.hist.forEach(function(h){if(!inPer(h,per))return;var id=hid(h);m[id]=(m[id]||0)+h.min;first=Math.min(first,hst(h))});
 var days=per=="today"?1:per=="week"?7:Math.max(1,Math.ceil((Date.now()-first)/DAY)),wake=(S.wake||16)*60*days,rows=Object.keys(m).map(function(id){var a=aOf(id),i=A.indexOf(a);return{l:a?a.e+" "+a.n:id,min:m[id],col:PC[(i<0?13:i)%PC.length]}}).sort(function(a,b){return b.min-a.min}),tr=sum(rows,function(r){return r.min}),unc=Math.max(0,wake-tr);
 rows.push({l:"Uncategorized",min:unc,col:UNC});var tot=tr+unc||1,acc=0,st=rows.map(function(r){var a=acc/tot*100;acc+=r.min;return r.col+" "+a.toFixed(2)+"% "+(acc/tot*100).toFixed(2)+"%"}).join(",");
 return'<div class="pie" role="img" aria-label="Time by activity: '+esc(rows.map(function(r){return r.l+" "+Math.round(r.min/tot*100)+"%"}).join(", "))+'" style="background:conic-gradient('+st+')"><span>'+dm(tr)+'<br><small>logged</small></span></div>'+
 rows.map(function(r){return'<div class="fit"><span><b class="sw" style="background:'+r.col+'"></b>'+esc(r.l)+'</span><span><b>'+dm(r.min)+'</b> <small>'+Math.round(r.min/tot*100)+'%</small></span></div>'}).join("")+
 '<div class="bar" style="margin-top:8px"><small>Waking hours per day (for Uncategorized)</small><span><button aria-label="Fewer waking hours" onclick="S.wake=Math.max(8,(S.wake||16)-1);save();prog()">−</button> <b>'+(S.wake||16)+'</b> <button aria-label="More waking hours" onclick="S.wake=Math.min(20,(S.wake||16)+1);save();prog()">+</button></span></div><small>Uncategorized is waking time you did not log with the app.</small>'}
/* ---- summary page ---- */
function prog(){stop();run=null;mpUpd();var H=S.hist,pers=[["today","Today"],["week","This week"],["all","All time"]],
 cards=A.map(function(a){return aStats(a.id)}).sort(function(a,b){return b.wm-a.wm||b.min-a.min}),G=globalBadges(),AB=allBadges(),earned=AB.filter(function(b){return b.e}).length,hasDemo=H.some(function(h){return h.demo}),real=H.some(function(h){return!h.demo});
 $(tabs("p")+'<h1>Your progress</h1>'+(H.length?'':'<div class="card"><p>No sessions yet. Finish one (try 30× fast) or preview this page with sample history.</p></div>')+
 '<div class="row">'+pers.map(function(p){return'<button class="'+(PG.per==p[0]?"on":"")+'" onclick="PG.per=\''+p[0]+'\';prog()">'+p[1]+'</button>'}).join("")+'</div>'+
 '<div class="card">'+pieHtml(PG.per)+'</div>'+
 '<div class="card"><div class="bar"><b>🏅 Awards</b><small>'+earned+' of '+AB.length+' earned</small></div>'+AB.filter(function(b){return b.e}).slice(-6).reverse().map(function(b){return'<span class="chip c2" style="margin:4px 4px 0 0;display:inline-block">'+esc(b.l)+'</span>'}).join("")+(earned?'':'<small>Finish a session to earn your first award.</small>')+'</div>'+
 '<h2>By activity</h2>'+cards.map(function(s){var a=aOf(s.id),nb=nextBadge(ladder(s.id)),ear=ladder(s.id).filter(function(b){return b.e}).length;
  return'<button class="card" style="width:100%;text-align:left;display:block" onclick="progAct(\''+s.id+'\')" aria-label="'+esc(a.n)+' details"><div class="bar"><b>'+a.e+' '+esc(a.n)+'</b><span aria-hidden="true">›</span></div>'+
  (s.n?'<small>This week: '+s.wn+' session'+(s.wn==1?'':'s')+' · '+dm(s.wm)+'<br>All time: '+s.n+' · '+dm(s.min)+'</small>':'<small>No sessions yet</small>')+
  (nb?'<div style="margin-top:8px"><div class="bar"><small>🏅 '+ear+' of 10 · next: '+esc(nb.l)+'</small></div><div class="pb" style="margin-top:4px"><i style="width:'+Math.min(100,nb.c/nb.g*100)+'%"></i></div></div>':'<small>🏅 All awards earned</small>')+'</button>'}).join("")+
 (S.fit?fitHtml(S.fit):'')+regHtml()+
 '<h2>Data</h2><div class="card">'+(real||!hasDemo?'':'')+(hasDemo?'<button style="width:100%;margin-bottom:8px" onclick="demoOff()">Remove sample history</button>':'<button style="width:100%;margin-bottom:8px" onclick="demoOn()">Load sample history (preview)</button>')+(H.length?'<button style="width:100%" onclick="if(this.dataset.s){S.hist=[];S.fit=null;save();prog()}else{this.dataset.s=1;this.textContent=\'Tap again to clear all history\'}">Clear all history</button>':'')+'<p class="note">Everything stays on this device. Demo-speed sessions log simulated minutes; heart rate is simulated. Popular programs are templates with no research claim.</p></div>')}
/* ---- per-activity detail ---- */
function bars(vals,labs,h){var mx=Math.max.apply(null,vals.concat([1]));return'<div style="display:flex;gap:6px;align-items:flex-end;height:'+(h||110)+'px">'+vals.map(function(v,i){return'<div style="flex:1;display:flex;flex-direction:column;justify-content:flex-end;align-items:center;height:100%"><small>'+(v?Math.round(v):"")+'</small><div style="width:100%;height:'+Math.max(3,v/mx*((h||110)-40))+'px;background:var(--acc);border-radius:4px"></div><small>'+labs[i]+'</small></div>'}).join("")+'</div>'}
function progAct(id){var a=aOf(id),s=aStats(id),now=Date.now(),L=s.L,days=[],dl=[],wk=[],wl=[],i;stop();run=null;mpUpd();
 for(i=6;i>=0;i--){var d0=dayStart(now)-i*DAY;days.push(sum(L.filter(function(h){return h.d>=d0&&h.d<d0+DAY}),function(h){return h.min}));dl.push(new Date(d0).toLocaleDateString(undefined,{weekday:"narrow"}))}
 for(i=7;i>=0;i--){var w1=dayStart(now)+DAY-i*7*DAY,w0=w1-7*DAY;wk.push(sum(L.filter(function(h){return h.d>=w0&&h.d<w1}),function(h){return h.min}));wl.push(i?"-"+i+"w":"now")}
 var tbm=Math.max.apply(null,s.tb),top=s.tb.indexOf(tbm),au={};L.forEach(function(h){var k=h.au||"none";au[k]=(au[k]||0)+h.min});
 var lad=ladder(id),notes=L.filter(function(h){return h.note}).slice().sort(function(x,y){return y.d-x.d});
 $('<div class="bar"><button onclick="prog()">‹ Progress</button><b>'+a.e+' '+esc(a.n)+'</b><span></span></div>'+
 '<div class="hero" style="'+bg(a)+'"><h1 style="margin:0;color:#fff">'+esc(a.n)+'</h1></div>'+
 (s.n?'':'<div class="card"><p>No sessions yet. Plan one to start your history.</p></div>')+
 '<div class="grid"><div class="card"><small>This week</small><div class="big" style="font-size:30px">'+s.wn+'</div><small>sessions · '+dm(s.wm)+'</small></div><div class="card"><small>All time</small><div class="big" style="font-size:30px">'+s.n+'</div><small>sessions · '+dm(s.min)+'</small></div></div>'+
 (s.n?'<div class="card"><div class="fit"><span>Average session</span><b>'+dm(s.avg)+'</b></div><div class="fit"><span>Longest session</span><b>'+dm(s.max)+'</b></div><div class="fit"><span>Average per week</span><b>'+(Math.round(s.wk*10)/10)+' h</b></div><div class="fit"><span>Most common start time</span><b>'+TB[top]+'</b></div><div class="fit"><span>Last session</span><b>'+dstr(s.last)+'</b></div></div>'+
  '<h2>When you start</h2><div class="card">'+s.tb.map(function(c,k){return'<div style="margin:6px 0"><div class="bar"><span>'+TB[k]+' <small>'+TBR[k]+'</small></span><b>'+c+'</b></div><div class="pb"><i style="width:'+Math.round(c/s.n*100)+'%"></i></div></div>'}).join("")+'</div>'+
  '<h2>Last 7 days (min)</h2><div class="card">'+bars(days,dl)+'</div><h2>Last 8 weeks (min)</h2><div class="card">'+bars(wk,wl)+'</div>':'')+
 detailFor(id,s)+
 (Object.keys(au).length&&s.n?'<h2>Audio</h2><div class="card">'+Object.keys(au).sort(function(x,y){return au[y]-au[x]}).map(function(k){return'<div class="fit"><span>'+(AUN[k]||k)+'</span><b>'+dm(au[k])+'</b></div>'}).join("")+'</div>':'')+
 '<h2>Awards</h2><div class="card">'+lad.map(badgeRow).join("")+'</div>'+
 (notes.length?'<h2>'+(id=="cook"?"Notes &amp; recipes":"Notes")+'</h2>'+notes.slice(0,12).map(function(h){return'<div class="card"><small>'+dstr(hst(h))+' · '+dm(h.min)+'</small><p style="margin:4px 0;color:var(--ink)">'+esc(h.note)+'</p></div>'}).join(""):(id=="cook"?'<h2>Notes &amp; recipes</h2><div class="card"><small>Add a note when a cooking session ends and it shows up here.</small></div>':''))+
 (L.length?'<h2>Recent sessions</h2>'+L.slice(-6).reverse().map(function(h){return'<div class="card"><b>'+dm(h.min)+'</b> <small>· '+dstr(hst(h))+(h.sets?' · '+h.sets+' sets':'')+(h.hr?' · avg '+h.hr+' bpm':'')+'</small></div>'}).join(""):'')+
 '<button class="pri" onclick="setup(\''+id+'\')">Plan a '+esc(a.n.toLowerCase())+' session</button><div style="height:24px"></div>')}
function detailFor(id,s){if(!s.n)return"";
 if(id=="str")return strDetail(s);
 if(HRACT.indexOf(id)>=0)return cardioDetail(id,s);
 if(id=="cook")return'<h2>Cooking time</h2><div class="card"><div class="fit"><span>Average time per cook</span><b>'+dm(s.avg)+'</b></div><div class="fit"><span>Sessions with notes</span><b>'+s.L.filter(function(h){return h.note}).length+' of '+s.n+'</b></div></div>';
 if(id=="study")return'<h2>Study habits</h2><div class="card"><div class="fit"><span>Average time per study</span><b>'+dm(s.avg)+'</b></div><div class="fit"><span>Average hours per week</span><b>'+(Math.round(s.wk*10)/10)+' h</b></div><div class="fit"><span>Most common start</span><b>'+TB[s.tb.indexOf(Math.max.apply(null,s.tb))]+'</b></div></div>';
 return""}
function cardioDetail(id,s){var zt=[0,0,0,0,0],hr=s.L.filter(function(h){return h.hr});s.L.forEach(function(h){if(h.zt)h.zt.forEach(function(v,k){zt[k]+=v})});
 return'<h2>Cardio</h2><div class="card"><div class="fit"><span>Average heart rate</span><b>'+(hr.length?Math.round(sum(hr,function(h){return h.hr})/hr.length)+" bpm":"no data")+'</b></div><div class="fit"><span>Sessions with HR</span><b>'+hr.length+'</b></div></div><h2>Time in zones</h2><div class="card">'+zoneBars(zt)+'<small>Heart rate is simulated in this demo. Distance and pace need GPS from the real app.</small></div>'}
function strDetail(s){var sets=sum(s.L,function(h){return h.sets}),vol=sum(s.L,function(h){return h.vol}),ex={},wc={},W=s.L.filter(function(h){return inPer(h,"week")});
 s.L.forEach(function(h){(h.ex||[]).forEach(function(x){var o=ex[x.id]=ex[x.id]||{n:0,best:null,e1:0};x.s.forEach(function(q){o.n++;var e1=q[0]*(1+q[1]/30);if(e1>=o.e1){o.e1=e1;o.best=q}})})});
 if(DATA=="ok")W.forEach(function(h){(h.ex||[]).forEach(function(x){var e=X(x.id);if(!e)return;e.d.forEach(function(k){wc[k]=(wc[k]||0)+x.s.length});e.i.forEach(function(k){wc[k]=(wc[k]||0)+x.s.length*.5})})});
 var top=Object.keys(ex).sort(function(a,b){return ex[b].n-ex[a].n}).slice(0,8),r={},pn=[],sn=[];Object.keys(wc).forEach(function(k){if(wc[k]>=6){r[k]="p";pn.push(mname(k))}else if(wc[k]>0){r[k]="s";sn.push(mname(k))}});
 var mgr=MG.map(function(g){return[g[0],Math.max.apply(null,g[1].map(function(k){return wc[k]||0}))]});
 return'<h2>Resistance training</h2><div class="card"><div class="fit"><span>Total sets</span><b>'+sets+'</b></div><div class="fit"><span>Total volume</span><b>'+Math.round(vol).toLocaleString()+' '+S.unit+'-reps</b></div><div class="fit"><span>Average volume per session</span><b>'+Math.round(vol/s.n).toLocaleString()+'</b></div><div class="fit"><span>Average sets per session</span><b>'+Math.round(sets/s.n*10)/10+'</b></div></div>'+
 (top.length?'<h2>Top exercises</h2><div class="card">'+top.map(function(id){var o=ex[id],e=X(id);return'<div class="fit"><span><b>'+esc(e?e.n:id.replace(/_/g," "))+'</b><br><small>'+o.n+' sets · best '+o.best[0]+' '+S.unit+' × '+o.best[1]+' (est. 1RM '+Math.round(o.e1)+')</small></span></div>'}).join("")+'<small>Estimated 1RM uses the Epley formula, a rough guide only.</small></div>':'')+
 '<h2>This week by muscle</h2><div class="card">'+mgr.map(function(x){return'<div style="margin:6px 0"><div class="bar"><span>'+x[0]+'</span><b>'+Math.round(x[1]*10)/10+'</b></div><div class="pb"><i style="width:'+Math.min(100,x[1]/10*100)+'%"></i></div></div>'}).join("")+'<small>Credited sets in the last 7 days (direct 1.0, indirect 0.5). A common target is about 10 per muscle per week; it is a guide, not a rule.</small>'+
 (DATA=="ok"?mmapR(r,pn.join(", ")||"none",sn.join(", ")||"none","6+ credited sets","Some work"):'')+'</div>'}
/* ---- sample history ---- */
function demoOn(){var r=1337,rnd=function(){r=(r*1664525+1013904223)%4294967296;return r/4294967296},pk=function(a){return a[Math.floor(rnd()*a.length)]},
 W=[["str",5],["run",3],["walk",4],["cyc",2],["row",1],["swim",1],["ell",1],["stairs",1],["read",3],["med",3],["yoga",2],["clean",2],["laundry",1],["yard",2],["study",6],["tasks",4],["cook",4],["drive",3],["sleep",3],["box",1]],tw=sum(W,function(x){return x[1]}),
 MR={str:[35,60],run:[20,45],walk:[20,50],cyc:[30,60],row:[20,40],swim:[20,45],ell:[20,40],stairs:[10,25],read:[20,60],med:[10,25],yoga:[20,40],clean:[25,60],laundry:[15,40],yard:[30,90],study:[25,90],tasks:[30,75],cook:[30,60],drive:[15,60],sleep:[20,40],box:[20,30]},
 AU={str:["music"],run:["music","pod"],walk:["pod","book","music"],cyc:["music","pod"],row:["music"],swim:["none"],ell:["music"],stairs:["music"],read:["amb","none"],med:["amb","none"],yoga:["amb","none"],clean:["music","pod","book"],laundry:["music","pod","book"],yard:["pod","music"],study:["amb","music","none","amb"],tasks:["music","none","amb"],cook:["pod","music"],drive:["book","pod"],sleep:["amb","book"],box:["music"]},
 NT=["Chili: smoked paprika worked, keep it","Sheet-pan salmon, 12 min at 425","Pasta e fagioli, great recipe, double the beans","Stir-fry with leftover rice, too salty","Banana bread, good with walnuts","Roast chicken thighs, 40 min at 425"],
 SX=[["Barbell_Squat",185],["Barbell_Bench_Press_-_Medium_Grip",135],["Bent_Over_Barbell_Row",115],["Barbell_Shoulder_Press",85],["Barbell_Deadlift",225],["Barbell_Curl",60]],out=[],now=Date.now();
 for(var d=44;d>=0;d--){var k=rnd()<.22?0:rnd()<.55?1:2;for(var q=0;q<k;q++){var x=rnd()*tw,id,c=0;for(var j=0;j<W.length;j++){c+=W[j][1];if(x<c){id=W[j][0];break}}
  var a=aOf(id),mr=MR[id],min=Math.round(mr[0]+rnd()*(mr[1]-mr[0])),hr=id=="study"?(rnd()<.6?18+rnd()*4:8+rnd()*3):id=="cook"?17+rnd()*2:id=="sleep"?21.5+rnd():id=="drive"?(rnd()<.5?7.5:17)+rnd()*1.2:(rnd()<.6?6+rnd()*3:17+rnd()*3),st=dayStart(now)-d*DAY+Math.round(hr*36e5);
  if(st+min*6e4>now)continue;var h={n:a.n,id:id,min:min,cues:Math.round(min/6),d:st+min*6e4,st:st,au:pk(AU[id]),demo:1};
  if(HRACT.indexOf(id)>=0){var base=({str:.6,run:.8,cyc:.72,walk:.56,box:.75,row:.75,swim:.7,ell:.7,stairs:.78})[id],hv=Math.round(S.hr.max*(base+rnd()*.05)),w=[.1,.3,.35,.2,.05];if(id=="walk")w=[.5,.4,.1,0,0];h.hr=hv;h.zt=w.map(function(f){return Math.round(f*min*60)})}
  if(id=="str"){var n=3+Math.floor(rnd()*3),ex=[];for(var e=0;e<n;e++){var sx=SX[(e+Math.floor(rnd()*2))%SX.length],ss=[],ns=3+Math.floor(rnd()*2),wt=Math.round(sx[1]*(1+(44-d)*.004)/5)*5;for(var t=0;t<ns;t++)ss.push([wt,5+Math.floor(rnd()*6),7+Math.floor(rnd()*3)]);ex.push({id:sx[0],s:ss})}h.ex=ex;h.sets=sum(ex,function(z){return z.s.length});h.vol=sum(ex,function(z){return sum(z.s,function(w){return w[0]*w[1]})})}
  if(id=="cook"&&rnd()<.6)h.note=pk(NT);if(id=="study"&&rnd()<.2)h.note=pk(["Chapter 4 review done","Flashcards, 30 new","Practice problems, weak on proofs"]);
  out.push(h)}}
 S.hist=out.concat(S.hist.filter(function(h){return!h.demo})).sort(function(a,b){return a.d-b.d}).slice(-200);save();prog()}
function demoOff(){S.hist=S.hist.filter(function(h){return!h.demo});save();prog()}

/* ===== Ponumika V5 · HIG pass: tab bar, grouped lists, sheets for secondary options, progressive disclosure ===== */
var PAGE="";
function svgI(p){return'<svg viewBox="0 0 24 24" width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">'+p+'</svg>'}
var TBI={today:svgI('<circle cx="12" cy="12" r="4"/><path d="M12 3v2M12 19v2M3 12h2M19 12h2M5.6 5.6 7 7M17 17l1.4 1.4M5.6 18.4 7 17M17 7l1.4-1.4"/>'),act:svgI('<rect x="4" y="4" width="7" height="7" rx="1.5"/><rect x="13" y="4" width="7" height="7" rx="1.5"/><rect x="4" y="13" width="7" height="7" rx="1.5"/><rect x="13" y="13" width="7" height="7" rx="1.5"/>'),prog:svgI('<path d="M5 20V10M12 20V4M19 20v-7"/>'),more:svgI('<circle cx="5" cy="12" r="1.3"/><circle cx="12" cy="12" r="1.3"/><circle cx="19" cy="12" r="1.3"/>')};
function tbar(a){var el=$id("tb");if(!el){el=document.createElement("nav");el.id="tb";el.setAttribute("aria-label","Sections");document.body.appendChild(el)}
 el.style.display="flex";el.innerHTML=[["today","Today","home()"],["prog","Progress","prog()"],["more","More","moreTab()"]].map(function(t){return'<button class="tbb'+(a==t[0]?" on":"")+'"'+(a==t[0]?' aria-current="page"':"")+' onclick="'+t[2]+'">'+TBI[t[0]]+'<span>'+t[1]+'</span></button>'}).join("");$id("app").classList.add("hastb")}
function noTb(){var el=$id("tb");if(el)el.style.display="none";$id("app").classList.remove("hastb")}
function tabs(){return""}
/* ---- building blocks ---- */
function nav(back,title,right){return'<div class="nav"><span class="nl">'+(back?'<button class="ib" aria-label="Back" onclick="'+back+'">‹</button>':'')+'</span><b class="nt2">'+(title?esc(title):'')+'</b><span class="nr">'+(right||"")+'</span></div>'}
function ib(label,sym,fn){return'<button class="ib" aria-label="'+label+'" onclick="'+fn+'">'+sym+'</button>'}
function li(ico,t,sub,val,fn,cls){return'<button class="li '+(cls||"")+'" onclick="'+fn+'">'+(ico?'<span class="lic" aria-hidden="true">'+ico+'</span>':'')+'<span class="ltx"><span class="lt">'+t+'</span>'+(sub?'<small>'+sub+'</small>':'')+'</span>'+(val?'<span class="lv">'+val+'</span>':'')+'<span class="chv" aria-hidden="true">›</span></button>'}
function opt(t,on,fn,sub){return'<button class="li" role="radio" aria-checked="'+(!!on)+'" onclick="'+fn+'"><span class="ltx"><span class="lt">'+t+'</span>'+(sub?'<small>'+sub+'</small>':'')+'</span>'+(on?'<span class="ck" aria-hidden="true">✓</span>':'')+'</button>'}
function grp(h,items,foot){return(h?'<h3 class="gh">'+h+'</h3>':'<div style="height:14px"></div>')+'<div class="list">'+items.join("")+'</div>'+(foot?'<small class="gf">'+foot+'</small>':'')}
function seg(opts,curv,fn){return'<div class="seg" role="group">'+opts.map(function(o){return'<button class="'+(o[0]==curv?"on":"")+'" aria-pressed="'+(o[0]==curv)+'" onclick="'+fn+'('+JSON.stringify(o[0]).replace(/"/g,"&quot;")+')">'+o[1]+'</button>'}).join("")+'</div>'}
function dis(t,val,body,open){return'<details class="dis"'+(open?" open":"")+'><summary><span>'+t+'</span><small>'+(val||"")+'</small></summary><div class="disb">'+body+'</div></details>'}
function shHead(t,back){return'<div class="grab"></div><div class="shh"><span>'+(back?'<button class="ib" aria-label="Back" onclick="'+back+'">‹</button>':'')+'</span><b>'+esc(t)+'</b><button class="tx" onclick="closeSheet()">Done</button></div>'}
function draw(){if(run&&!run.fin&&!run.parked){refreshSheet();return}setupPage();refreshSheet()}
/* ---- Today ---- */
function home(k){if(!(k===true||(run&&run.parked))){stop();run=null;PARK=null}mpUpd();PAGE="today";tbar("today");var L=S.last.id&&aOf(S.last.id),c={};S.hist.slice(-60).forEach(function(h){var k=hid(h);c[k]=(c[k]||0)+1});
 $('<h1 class="lt">Today</h1>'+(PARK&&run&&run.parked?'<button class="card resume" onclick="resumeRun()"><small>Paused · tap to resume</small><b>'+PARK.cur.e+' '+esc(PARK.cur.n)+' · '+fmt(run.el)+'</b></button>':'')+(L&&!(PARK&&run&&run.parked)?'<button class="card resume" onclick="quick()"><small>Resume</small><b>'+L.e+' '+esc(L.n)+(L.id=="str"||S.last.open?'':' · '+S.last.min+' min')+'</b></button>':'')+sugHtml()+actGroups())}
function actGroups(){return CATS.map(function(c){return'<h3 class="gh">'+c[0]+'</h3><div class="grid">'+c[1].map(function(id){var a=aOf(id);return'<button class="tile" style="'+bg(a)+'" onclick="setup(\''+id+'\')"><span>'+a.e+'</span>'+a.n+'</button>'}).join("")+'</div>'}).join("")+'<p class="note" style="text-align:center">Tips are general guidance, not medical advice.</p>'}
var CATS=[["Exercise",["str","run","walk","cyc","row","swim","ell","stairs","box","dance","yoga"]],["Home",["clean","laundry","yard","cook"]],["Focus",["study","read","tasks","med"]],["On the go and rest",["drive","sleep"]]];
function showActs(){home()}
/* ---- setup page ---- */
function lenVal(){return isIv()?PR[sel.pr].n:sel.open?"Until I end":sel.min+" min"}
function audVal(){var a=sel.au;return a=="music"?(sel.pk?esc(sel.pk.n):"Music, auto mix"):a=="amb"?AMB[sel.amb][0]:a=="book"?esc((BK[sel.bk]||BK[0])[0]):a=="pod"?"Podcast":"Cues only"}
var TFN={full:"All tips",light:"Light",safety:"Safety only"};
function setupPage(){PAGE="setup";noTb();var isS=cur.id=="str",isY=cur.id=="yoga",isB=cur.id=="box",e=!isY&&!isB&&cur.ex&&cur.ex[sel.ex||0],rows=[],more=[];
 if(IVA.indexOf(cur.id)>=0)rows.push(li("⚡","Format",null,sel.iv?"Intervals":"Steady","fmtSheet()"));
 if(!isS&&!isY&&!isB)rows.push(li("⏱",isIv()?"Protocol":"Length",null,esc(lenVal()),"lenSheet()"));
 rows.push(li("🎧","Audio",null,audVal(),"audSheet()"));
 if(cur.id=="med")rows.push(li("🔔","Guidance",null,medVal(),"medSheet()"));
 if(e)rows.push(li("📝",cur.wl?"Task type":"Routine",esc(e[4]||""),esc(e[0]),"routineSheet()"));
 more.push(li("🗣","Voice guidance",null,voiceOn()?"On":"Off","voiceToggle()"));more.push(li("🏃","Cartoon animation",null,animOn()?"On":"Off","animToggle()"));
 more.push(li("🗣","Coaching style",null,TFN[S.pref.tf],"coachSheet()"));
 if(HRACT.indexOf(cur.id)>=0)more.push(li("❤️","Heart-rate zones",null,"max "+S.hr.max,"hrSheet()"));
 if(!isS&&!isY&&cur.id!="med")more.push(li("💡","Tips and sources",null,cur.cues.length+" tips","tipsSheet()"));
 var body="";
 if(isS){body=strBody()}else if(isY){body=yogaBody()}else if(isB){body=boxBody()}
 $(nav("home()",cur.n,isS?ib("Suggest a workout","✨","doSuggest()")+ib("More options","⋯","moreSheet()"):"")+'<div class="hero sm" style="'+bg(cur)+'" role="img" aria-label="'+esc(cur.n)+'"></div>'+body+grp(isS?"Session":"",rows)+grp("",more)+grp("",[li("⚙️","Prototype settings",null,speed==30?"30× fast":"Real time","protoSetSheet()","quiet")])+'<div class="startbar"><button class="pri" onclick="go()">Start</button></div>')}
function strBody(){if(DATA!="ok")return'<div class="card">Exercise data could not load, so strength planning is unavailable.</div>';
 var h=seg(Object.keys(GOALS).map(function(k){return[k,GOALS[k].n]}),PL.goal,"setGoal"),n=PL.items.length;
 var list=PL.items.map(function(it,i){var e=X(it.id);return'<button class="li" onclick="exSheet('+i+')">'+thumb(it.id)+'<span class="ltx"><span class="lt">'+esc(e.n)+'</span><small>'+rxTxt(it)+' · '+e.d.slice(0,2).map(mname).join(", ")+'</small></span><span class="chv" aria-hidden="true">›</span></button>'}).join("");
 return'<div style="margin-top:12px">'+h+'</div><h3 class="gh">Exercises'+(PL.src?' <span style="text-transform:none;letter-spacing:0">· '+esc(PL.src)+'</span>':'')+'</h3><div class="list">'+list+'<button class="li acc" onclick="addSheet()"><span class="lic">＋</span><span class="ltx"><span class="lt">Add exercise</span></span></button></div>'+
 (n?'<small class="gf">About '+estMin(PL.items)+' min. Tap an exercise for photos, steps and muscles.</small>'+grp("",[li("🫀","Muscle coverage",null,"","covSheet()")]):'<small class="gf">Tap ✨ to suggest a workout, or open ⋯ for programs like 5×5.</small>')}
function setGoal(k){PL.goal=k;draw()}
function covSheet(){sheet(shHead("Muscle coverage")+'<div class="cvb">'+covBody(PL.items)+'</div>',function(){covSheet()});UI.cvi=PL.items}
/* ---- pickers (sheets) ---- */
function lenSheet(){if(cur.id=="med")return medLenSheet();if(isIv())return protoSheet();sheet(shHead("Length")+'<div class="list" role="radiogroup">'+[15,30,45,60].map(function(m){return opt(m+" min",!sel.open&&sel.min==m,"setLen("+m+")")}).join("")+(cur.id=="str"?"":opt("Until I end",sel.open,"setLen(0)","Tips repeat every 30 minutes"))+'</div>',lenSheet)}
function setLen(m){if(m){sel.open=false;sel.min=m}else{sel.open=true;sel.min=30}closeSheet();draw()}
function protoSheet(){var p=PR[sel.pr];sheet(shHead("Protocol")+'<div class="list" role="radiogroup">'+PR.map(function(x,i){return opt(esc(x.n),sel.pr==i,"setPr("+i+")","about "+Math.max(1,Math.round(hiitP(i).tot/60))+" min")}).join("")+'</div><div class="card"><b>'+esc(p.n)+'</b><br><small>'+srcLine(p.s)+'</small><p class="note">All-out protocols are for experienced exercisers and are not medical advice.</p></div>',protoSheet)}
function setPr(i){sel.pr=i;sel.open=false;sel.min=Math.max(1,Math.round(hiitP(i).tot/60));draw();protoSheet()}
function setAu(v){sel.au=v;draw()}
function audSheet(){var o=[["music","Music"]];if(AMBA.indexOf(cur.id)>=0)o.push(["amb","Ambient"]);o.push(["book","Book"],["pod","Podcast"],["none","Off"]);
 sheet(shHead("Audio")+seg(o,sel.au,"setAu")+audioPanel()+'<button style="width:100%;margin-top:12px" onclick="testSound()">🔊 Test sound</button><p class="note">No sound? Switch off the silent switch (iPhone) and raise media volume.</p>',audSheet);musList()}
function pick(k,v){sel[k]=v;draw()}
function routineSheet(){var e=cur.ex[sel.ex||0];sheet(shHead(cur.wl?"Task type":"Routine")+'<div class="list" role="radiogroup">'+cur.ex.map(function(x,i){return opt(esc(x[0]),(sel.ex||0)==i,"pick('ex',"+i+")",esc(x[4]||""))}).join("")+'</div><div class="card"><b>'+esc(e[0])+'</b><p><b>'+(cur.wl||"Works")+':</b> '+esc(e[1])+'<br><b>How:</b> '+esc(e[2])+'<br><b>Watch for:</b> '+esc(e[3])+'</p></div>',routineSheet)}
function coachSheet(){var p=S.pref,B=function(k,v,l){return[v,l]};sheet(shHead("Coaching style")+'<h3 class="gh">Tips</h3>'+seg([["full","All tips"],["light","Light"],["safety","Safety only"]],p.tf,"setTf")+'<h3 class="gh">Voice speed</h3>'+seg([[".85","Slow"],[".95","Normal"],["1.1","Fast"]],""+p.vr,"setVr")+'<small class="gf">“Safety only” plays just the cues that prevent injury or loss of focus.</small>',coachSheet)}
function setTf(v){S.pref.tf=v;save();draw()}function setVr(v){S.pref.vr=parseFloat(v);save();draw()}
function hrSheet(){var m=S.hr.max;sheet(shHead("Heart-rate zones")+'<div class="card"><div class="bar"><span>Max HR</span><span><button aria-label="Lower max heart rate" onclick="hrMax(-5)">−</button> <b>'+m+'</b> bpm <button aria-label="Raise max heart rate" onclick="hrMax(5)">+</button></span></div>'+zoneRows(m)+'<small>Aim for '+ZAIM[cur.id]+'. Zones are % of max HR. Demo HR is simulated; the app reads Apple Watch or a chest strap. Not medical advice.</small></div>',hrSheet)}
function tipsSheet(){sheet(shHead("Tips and sources")+'<small class="gf">'+cur.cues.length+' timed tips play over your audio, which lowers while they speak.</small>'+cur.cues.map(function(c,i){var x=exo(i,c[2]);return'<div class="card"><b>'+c[1]+'</b> · '+esc(x[0])+'<br><small>'+srcLine(x[1]?null:SRC[(CITE[cur.id]||[])[i]])+'</small></div>'}).join(""),tipsSheet)}
function protoSetSheet(){sheet(shHead("Prototype settings")+'<h3 class="gh">Demo speed</h3>'+seg([["1","Real time"],["30","30× fast"]],""+speed,"setSpeed")+'<small class="gf">30× fast lets you see a whole session in a minute or two. Logged minutes are then simulated.</small>',protoSetSheet)}
function setSpeed(v){speed=parseInt(v);draw()}
function eqSheet(){var E=EQL.filter(function(x){return DBL.some(function(e){return e.eq==x[0]})});sheet(shHead("Equipment and units")+'<h3 class="gh">Equipment you have</h3><div class="row" style="gap:6px">'+E.map(function(x){var on=S.eq.indexOf(x[0])>=0;return'<button class="'+(on?"on":"")+'" aria-pressed="'+on+'" onclick="togEq(\''+x[0]+'\')" style="flex:none;padding:8px 12px">'+x[1]+'</button>'}).join("")+'</div><small class="gf">Suggestions, swaps and the add list favor this gear.</small><h3 class="gh">Weight units</h3>'+seg([["lb","lb"],["kg","kg"]],S.unit,"setUnit"),eqSheet)}
function moreSheet(){sheet(shHead("Workout")+'<div class="list">'+li("✨","Suggest a workout",null,"","closeSheet();doSuggest()")+li("📋","Programs",'5×5, 5/3/1, push/pull/legs…',"","progSheet()")+li("↻","Repeat last workout",null,S.lp?"":"none yet",S.lp?"closeSheet();repeatLast()":"closeSheet()")+li("✎","Edit list",null,"","listSheet()")+li("⏱","Suggestion length",null,sel.min+" min","lenSheet()")+li("🛠","Equipment and units",null,S.unit,"eqSheet()")+'</div>',moreSheet)}
/* ---- live session: strength ---- */
function hrLive(){if(HRACT.indexOf(cur.id)<0)return"";return'<div class="hrl" id="hrc"><span>❤ <b id="hrb">--</b> <small>bpm</small></span><span id="hrz" class="chip">--</span><div class="pb"><i id="hrp"></i></div></div>'}
function muscLine(e){var f=function(a){return a.length?a.map(mname).join(", "):"none"};return'<small class="mlin"><b class="sw" style="background:'+MMC.p+'"></b>'+esc(f(e.d))+(e.i.length?' <b class="sw" style="background:'+MMC.s+'"></b>'+esc(f(e.i)):"")+'</small>'}
function runMoreSheet(){sheet(shHead("Workout")+'<div class="list">'+li("＋","Add exercise",null,"","addSheet()")+li("⇄","Swap this exercise",null,"","swapSheet(run.ci)")+li("✨","Suggest what to add",null,"","sugSheet()")+li("✎","Edit list",null,"","listSheet()")+li("🏁","Finish workout",null,"","closeSheet();done()","danger")+'</div>',runMoreSheet)}
function renderStr(){var it=PL.items[run.ci],e=it&&X(it.id),dn=PL.items.filter(function(x){return x.done.length>=x.sets}).length,st=it&&isStretch(it.id),l=it&&(S.ls[it.id]||[0,it.reps[0],7]),iv=run.in||l,u=S.unit;
 var live=!it?'<div class="card">No exercises left. Add one from ⋯ or finish.</div>':
 '<div class="card" style="padding:10px"><div class="xrow"><div class="xa">'+anim(it.id)+'</div><div class="xm">'+mmap(it.id,"mini")+'</div></div><div class="bar" style="margin-top:8px"><b style="font-size:20px">'+esc(e.n)+'</b>'+ib("Exercise details","ⓘ","exSheet("+run.ci+")")+'</div>'+muscLine(e)+
 '<div><small>Exercise '+(run.ci+1)+' of '+PL.items.length+' · set '+Math.min(it.done.length+1,it.sets)+' of '+it.sets+' · '+repsTxt(it)+(st?' s':' reps')+'</small></div>'+(it.note?'<small>'+esc(it.note)+'</small>':'')+
 (st?'<button class="pri" style="margin-top:10px" onclick="logSet()">Done</button>':
 '<div class="row" style="margin:10px 0;gap:6px;flex-wrap:nowrap"><label style="flex:1"><small>Weight ('+u+')</small><div class="row" style="gap:4px;flex-wrap:nowrap"><button aria-label="Less weight" onclick="adj(\'lw\',-'+(u=="lb"?5:2.5)+')" style="padding:8px">−</button><input id="lw" type="number" inputmode="decimal" value="'+iv[0]+'" oninput="run.in=[+lw.value,+lr.value,+lp.value]" style="padding:8px"><button aria-label="More weight" onclick="adj(\'lw\','+(u=="lb"?5:2.5)+')" style="padding:8px">+</button></div></label><label style="flex:1"><small>Reps</small><div class="row" style="gap:4px;flex-wrap:nowrap"><button aria-label="Fewer reps" onclick="adj(\'lr\',-1)" style="padding:8px">−</button><input id="lr" type="number" inputmode="numeric" value="'+iv[1]+'" oninput="run.in=[+lw.value,+lr.value,+lp.value]" style="padding:8px"><button aria-label="More reps" onclick="adj(\'lr\',1)" style="padding:8px">+</button></div></label><label style="width:64px"><small>RPE</small><input id="lp" type="number" inputmode="decimal" min="1" max="10" value="'+iv[2]+'" oninput="run.in=[+lw.value,+lr.value,+lp.value]" style="padding:8px"></label></div><button class="pri" style="margin-top:0" onclick="logSet()">Log set</button>')+
 (S.ls[it.id]?'<small>Last time: '+S.ls[it.id][0]+' '+u+' × '+S.ls[it.id][1]+' @ RPE '+S.ls[it.id][2]+'</small>':'')+'</div>';
 var nx=[];for(var k=1;k<PL.items.length&&nx.length<2;k++){var j=(run.ci+k)%PL.items.length,x=PL.items[j];if(x.done.length<x.sets)nx.push(j)}
 var up=nx.map(function(j){var x=PL.items[j];return'<button class="li" onclick="goIdx('+j+')">'+thumb(x.id)+'<span class="ltx"><span class="lt">'+esc(X(x.id).n)+'</span><small>'+rxTxt(x)+'</small></span><span class="chv">›</span></button>'}).join("");
 $('<div class="nav"><span class="nl"><button class="ib" aria-label="Back (pauses)" onclick="backRun()">‹</button></span><b class="nt2"><small id="au" style="display:none"></small>'+cur.e+' '+esc(cur.n)+' · '+dn+'/'+PL.items.length+'</b><span class="nr"><span class="big sm" id="tm" style="margin:0;font-size:18px"></span>'+ib("Workout options","⋯","runMoreSheet()")+'</span></div><div class="pb"><i id="pg"></i></div>'+hrLive()+live+
 '<div class="card" id="rest" style="display:none"><div class="bar"><span><b>Rest</b> <span id="rt" class="big sm" style="margin:0"></span></span><button onclick="run.rest=0;updStr()">Skip</button></div></div>'+
 '<h3 class="gh">Up next</h3><div class="list">'+(up||'<div class="li"><span class="ltx"><small>Nothing else queued</small></span></div>')+'<button class="li" onclick="listSheet()"><span class="ltx"><span class="lt">All exercises</span></span><span class="lv">'+PL.items.length+'</span><span class="chv">›</span></button></div>'+
 '<div class="row" style="margin-top:14px"><button onclick="pause()" id="pz">'+(run.paused?"Resume":"Pause")+'</button><button onclick="done()">Finish</button></div><div style="height:130px"></div>');updStr()}
function updStr(){var r=run,e=function(i){return document.getElementById(i)};if(!e("tm"))return;
 e("tm").textContent=fmt(r.el);var p=Math.min(100,r.el/Math.max(1,r.tot)*100);if(e("pg"))e("pg").style.width=p+"%";
 var rs=e("rest");if(rs){rs.style.display=r.rest>0?"block":"none";if(e("rt"))e("rt").textContent=fmt(r.rest)}
 updHr();mpUpd()}
/* ---- live session: other activities ---- */
function view(){var m=cur.mode;if(cur.id=="str"){PAGE="run";noTb();renderStr();exIntro(run.ci);return}PAGE="run";noTb();
 if(m=="voice"){$('<div class="voice"><div class="nav"><span class="nl"><button class="ib" aria-label="Back (pauses)" onclick="backRun()">‹</button></span><b class="nt2" style="color:#fff">'+cur.e+' '+esc(cur.n)+'</b><span class="nr"></span></div><small>Eyes on the road</small><div class="big" id="tm"></div><p>Cues play by voice only.</p><button onclick="pause()" id="pz">Pause</button><button onclick="done()">End</button><div style="height:110px"></div></div>');upd();return}
 var sh=stepsHtml();
 $('<div class="nav"><span class="nl"><button class="ib" aria-label="Back (pauses)" onclick="backRun()">‹</button></span><b class="nt2">'+cur.e+' '+esc(cur.n)+'</b><span class="nr"><small id="au" style="display:none"></small></span></div><div class="'+(m=="dim"?"dim":"")+'"><div class="big" id="tm"></div><div class="pb"><i id="pg"></i></div>'+hrLive()+'<div class="card cue" id="cue"></div><small id="nx" class="gf" style="display:block;margin-top:0"></small>'+(sh?dis("Steps","",sh):"")+'</div><div class="row" style="margin-top:14px"><button onclick="pause()" id="pz">Pause</button><button onclick="done()">Finish</button></div><div style="height:110px"></div>');upd()}
/* ---- summary after a session ---- */
function fitBody(f){return fitHtml(f).replace(/^<h2>[^<]*<\/h2><div class="card">/,"").replace(/<\/div>$/,"")}
function doneRender(o){PAGE="done";noTb();var itemsD=PL.items.map(function(it){return{id:it.id,sets:it.done.length}});
 $('<div class="nav"><span class="nl"><button class="ib" aria-label="Done" onclick="home()">‹</button></span><b class="nt2">'+cur.e+' '+esc(cur.n)+'</b><span class="nr"></span></div><h1 class="lt">Summary</h1><div class="card"><p style="margin:0;color:var(--ink)">'+o.line+'</p></div>'+o.awards+o.keep+
 '<h3 class="gh">Notes</h3><div class="card"><textarea id="nt" rows="2" placeholder="'+(cur.id=="cook"?"What did you make? Good recipe? Tweaks for next time":"Optional note about this session")+'" aria-label="Session note"></textarea><button style="width:100%;margin-top:8px" onclick="saveNote(this)">Save note</button></div>'+
 '<h3 class="gh">Details</h3>'+(o.hasHr?dis("Heart-rate zones","",zoneBars(run.zt)+'<small>Max HR '+S.hr.max+' bpm. Simulated in this demo.</small>'):"")+(o.isS?dis("Muscle coverage","",'<div class="cvb">'+(UI.cvi=itemsD,covBody(itemsD))+'</div>'):"")+dis("Garmin FIT export","preview",fitBody(o.f))+
 '<button class="pri" onclick="home()">Done</button><div style="height:20px"></div>')}
/* ---- Progress ---- */
function setPer(v){PG.per=v;prog()}
function prog(){stop();run=null;mpUpd();PAGE="prog";tbar("prog");var H=S.hist,cards=A.map(function(a){return aStats(a.id)}).sort(function(a,b){return b.wm-a.wm||b.min-a.min}),AB=allBadges(),earned=AB.filter(function(b){return b.e}).length;
 $('<h1 class="lt">Progress</h1>'+seg([["today","Today"],["week","Week"],["all","All time"]],PG.per,"setPer")+(H.length?'':'<p class="gf">No sessions yet. Finish one, or load sample history under Data.</p>')+'<div class="card">'+pieHtml(PG.per)+'</div>'+
 grp("",[li("🏅","Awards",null,earned+" of "+AB.length,"awardsSheet()")])+
 grp("Activities",cards.map(function(s){var a=aOf(s.id);return li(a.e,esc(a.n),s.n?(s.wn?s.wn+" this week · "+dm(s.wm):"None this week"):"No sessions yet",s.n?dm(s.min):"","progAct('"+s.id+"')")}))+
 grp("",[li("🗂","Data and sample history",null,H.length+" sessions","dataSheet()")]))}
function awardsSheet(){var AB=allBadges(),e=AB.filter(function(b){return b.e});sheet(shHead("Awards")+(e.length?'<div style="margin:6px 0">'+e.slice().reverse().map(function(b){return'<span class="chip c2" style="margin:4px 4px 0 0;display:inline-block">'+esc(b.l)+'</span>'}).join("")+'</div>':'<small class="gf">Finish a session to earn your first award.</small>')+A.map(function(a){var nb=nextBadge(ladder(a.id));return nb?'<div class="card"><div class="bar"><b>'+a.e+' '+esc(a.n)+'</b><small>next: '+esc(nb.l)+'</small></div><div class="pb" style="margin-top:6px"><i style="width:'+Math.min(100,nb.c/nb.g*100)+'%"></i></div></div>':''}).join(""),awardsSheet)}
function fitSheet(){sheet(shHead("Garmin FIT export")+'<div class="card">'+fitBody(S.fit)+'</div>',fitSheet)}
function regSheet(){sheet(shHead("Sources and citations")+regHtml().replace(/<h2>/g,'<h3 class="gh">').replace(/<\/h2>/g,'</h3>'),regSheet)}
function dataSheet(){var hasDemo=S.hist.some(function(h){return h.demo});sheet(shHead("Data")+'<div class="card">'+(hasDemo?'<button style="width:100%;margin-bottom:8px" onclick="demoOff();dataSheet()">Remove sample history</button>':'<button style="width:100%;margin-bottom:8px" onclick="demoOn();dataSheet()">Load sample history (preview)</button>')+(S.hist.length?'<button style="width:100%" onclick="if(this.dataset.s){S.hist=[];S.fit=null;save();prog();dataSheet()}else{this.dataset.s=1;this.textContent=\'Tap again to clear all history\'}">Clear all history</button>':'')+'<p class="note">Everything stays on this device. Demo-speed sessions log simulated minutes; heart rate is simulated.</p></div>',dataSheet)}
function progAct(id){var a=aOf(id),s=aStats(id),now=Date.now(),L=s.L,days=[],dl=[],wk=[],wl=[],i;stop();run=null;mpUpd();PAGE="pact";tbar("prog");
 for(i=6;i>=0;i--){var d0=dayStart(now)-i*DAY;days.push(sum(L.filter(function(h){return h.d>=d0&&h.d<d0+DAY}),function(h){return h.min}));dl.push(new Date(d0).toLocaleDateString(undefined,{weekday:"narrow"}))}
 for(i=7;i>=0;i--){var w1=dayStart(now)+DAY-i*7*DAY,w0=w1-7*DAY;wk.push(sum(L.filter(function(h){return h.d>=w0&&h.d<w1}),function(h){return h.min}));wl.push(i?"-"+i+"w":"now")}
 var tbm=Math.max.apply(null,s.tb),top=s.tb.indexOf(tbm),au={};L.forEach(function(h){var k=h.au||"none";au[k]=(au[k]||0)+h.min});
 var lad=ladder(id),ear=lad.filter(function(b){return b.e}).length,notes=L.filter(function(h){return h.note}).slice().sort(function(x,y){return y.d-x.d});
 $(nav("prog()",a.n,"")+'<h1 class="lt">'+a.e+' '+esc(a.n)+'</h1>'+
 '<div class="grid"><div class="card"><small>This week</small><div class="big" style="font-size:30px">'+s.wn+'</div><small>sessions · '+dm(s.wm)+'</small></div><div class="card"><small>All time</small><div class="big" style="font-size:30px">'+s.n+'</div><small>sessions · '+dm(s.min)+'</small></div></div>'+
 (s.n?'<div class="card"><div class="fit"><span>Average session</span><b>'+dm(s.avg)+'</b></div><div class="fit"><span>Longest</span><b>'+dm(s.max)+'</b></div><div class="fit"><span>Average per week</span><b>'+(Math.round(s.wk*10)/10)+' h</b></div><div class="fit"><span>Usually start</span><b>'+TB[top].toLowerCase()+'</b></div></div><h3 class="gh">Last 7 days (min)</h3><div class="card">'+bars(days,dl)+'</div>':'<div class="card"><p>No sessions yet.</p></div>')+
 detailFor(id,s).replace(/<h2>/g,'<h3 class="gh">').replace(/<\/h2>/g,'</h3>')+
 '<h3 class="gh">More</h3>'+(s.n?dis("When you start",TB[top],s.tb.map(function(c,k){return'<div style="margin:6px 0"><div class="bar"><span>'+TB[k]+' <small>'+TBR[k]+'</small></span><b>'+c+'</b></div><div class="pb"><i style="width:'+Math.round(c/s.n*100)+'%"></i></div></div>'}).join(""))+dis("Last 8 weeks (min)","",bars(wk,wl))+(Object.keys(au).length?dis("Audio","",Object.keys(au).sort(function(x,y){return au[y]-au[x]}).map(function(k){return'<div class="fit"><span>'+(AUN[k]||k)+'</span><b>'+dm(au[k])+'</b></div>'}).join("")):""):"")+
 dis("Awards",ear+" of "+lad.length,lad.map(badgeRow).join(""))+dis(id=="cook"?"Notes and recipes":"Notes",notes.length||"",notes.length?notes.slice(0,12).map(function(h){return'<div class="fit" style="display:block"><small>'+dstr(hst(h))+' · '+dm(h.min)+'</small><p style="margin:2px 0;color:var(--ink)">'+esc(h.note)+'</p></div>'}).join(""):'<small>Add a note when a session ends and it shows up here.</small>',id=="cook"&&notes.length>0)+
 (L.length?dis("Recent sessions","",L.slice(-6).reverse().map(function(h){return'<div class="fit"><span><b>'+dm(h.min)+'</b> <small>'+dstr(hst(h))+'</small></span><small>'+(h.sets?h.sets+' sets':h.hr?'avg '+h.hr+' bpm':'')+'</small></div>'}).join("")):"")+
 '<button class="pri" onclick="setup(\''+id+'\')">Plan a session</button><div style="height:20px"></div>')}

/* ===== Ponumika V5 · v6: cardio formats, yoga routines, meditation, More tab ===== */
var IVA=["run","cyc","row","ell","stairs","swim"];
S.med=S.med||{g:1,i:0};
ZAIM.row="Z3–Z4 in work, Z2 in recovery";ZAIM.swim="Z2–Z3 steady";ZAIM.ell="Z2–Z3 steady";ZAIM.stairs="Z3–Z4";
CV.row=1;CV.ell=1;CV.stairs=1;CV.swim=1;CV.med=2;CV.read=2;
function hid(h){var i=h.id||(A.find(function(a){return a.n==h.n})||{}).id||"?";return i=="hiit"?"run":i}
/* ---- cardio format ---- */
function fmtSheet(){sheet(shHead("Format")+'<div class="list" role="radiogroup">'+opt("Steady",!sel.iv,"setFmt(0)","One continuous effort")+opt("Intervals",!!sel.iv,"setFmt(1)","Work and recovery blocks (Tabata, 4×4, 30/30 and more)")+'</div>'+(sel.iv?'<small class="gf">Choose the protocol under Protocol. All-out intervals are for experienced exercisers.</small>':''),fmtSheet)}
function setFmt(v){sel.iv=!!v;sel.open=false;sel.min=v?Math.max(1,Math.round(hiitP(sel.pr).tot/60)):30;draw()}
/* ---- bell ---- */
function bell(){try{if(!ac){ac=new (window.AudioContext||window.webkitAudioContext)();ac.resume();unlock()}var c=ac,t=c.currentTime,g=c.createGain();g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(.45,t+.01);g.gain.exponentialRampToValueAtTime(.001,t+6);g.connect(c.destination);
 [[528,1],[528*2.76,.45],[528*5.4,.2],[528*8.93,.08]].forEach(function(p){var o=c.createOscillator(),pg=c.createGain();o.type="sine";o.frequency.value=p[0];pg.gain.value=p[1];o.connect(pg);pg.connect(g);o.start(t);o.stop(t+6.2)})}catch(e){}}
var _say=say;say=function(t){if(String(t).indexOf("🔔")==0)bell();else _say(t)};
/* ---- meditation ---- */
function medVal(){return(S.med.g?"Guided":"Silent")+(S.med.i?" · "+S.med.i+" min bell":"")}
function medSheet(){sheet(shHead("Guidance")+'<div class="list" role="radiogroup">'+opt("Guided",!!S.med.g,"setMed('g',1)","Short spoken prompts with a bell at the start and end")+opt("Silent",!S.med.g,"setMed('g',0)","Bells only")+'</div><h3 class="gh">Interval bell</h3><div class="list" role="radiogroup">'+[[0,"None"],[2,"Every 2 min"],[5,"Every 5 min"],[10,"Every 10 min"]].map(function(x){return opt(x[1],S.med.i==x[0],"setMed('i',"+x[0]+")")}).join("")+'</div><button style="width:100%;margin-top:12px" onclick="bell()">🔔 Test bell</button><small class="gf">Spoken prompts follow common mindfulness practice: attention on the breath, returning when the mind wanders, a body scan. '+srcLine(SRC.m)+'</small>',medSheet)}
function setMed(k,v){S.med[k]=v;save();draw()}
function medLenSheet(){var P=[5,10,15,20,30,45,60];sheet(shHead("Length")+'<div class="list" role="radiogroup">'+P.map(function(m){return opt(m+" min",!sel.open&&sel.min==m,"setLen("+m+")")}).join("")+opt("Until I end",sel.open,"setLen(0)","Bells keep time; tap Finish when you are done")+'</div><div class="card"><div class="bar"><span>Custom</span><span><button aria-label="One minute less" onclick="medAdj(-1)">−</button> <b>'+(sel.open?"—":sel.min+" min")+'</b> <button aria-label="One minute more" onclick="medAdj(1)">+</button></span></div></div>',medLenSheet)}
function medAdj(d){sel.open=false;sel.min=Math.max(1,Math.min(180,(sel.min||10)+d));draw()}
var GS=[[.03,"settle","Settle in. Sit or lie comfortably, let your eyes close, and take three slow breaths."],[.14,"breath","Bring your attention to the breath, wherever you feel it most: nostrils, chest or belly. There is nothing to change."],[.32,"return","When your mind wanders, which is normal, notice it and gently return to the breath."],[.5,"body","Widen your attention to the whole body. Soften your forehead, jaw, shoulders and hands."],[.68,"rest","Rest in the breath. Let thoughts come and go like clouds."],[.86,"close","Begin to deepen your breath. Wiggle your fingers and toes."]];
function medCues(){var tot=run.tot,c=[],i=S.med.i*60,add=function(t,k,x,s){c.push({t:Math.max(0,Math.round(t)),k:k,x:x,s:s||null,skip:false})};
 add(0,"bell","🔔 Bell");
 if(S.med.g){if(run.open){[0,1,2].forEach(function(n){add([10,60,150][n],GS[n][1],GS[n][2],n==1?SRC.m:null)})}else{GS.forEach(function(g,n){add(g[0]*tot,g[1],g[2],n==1?SRC.m:null)});if(tot>=180)add(tot-18,"close","When you are ready, slowly open your eyes.")}}
 if(i){var lim=run.open?7200:tot-30;for(var t=i;t<lim;t+=i)add(t,"bell","🔔 Bell")}
 if(!run.open)add(tot-4,"bell","🔔 Bell");
 return c.sort(function(a,b){return a.t-b.t})}
/* ---- yoga: routines and asanas from Free Yoga DB++ ---- */
var YP={rid:null,items:[]},CATN={standing:"Standing",balance:"Balance",floor:"Floor","arm-balance":"Arm balances",inversion:"Inversions",chair:"Chair",breath:"Breathing",transition:"Transitions"};
function YR(id){return YRT.find(function(r){return r.id==id})}
function yLoad(id){var r=YR(id);if(!r)return;YP.rid=id;YP.items=r.steps.map(function(x){return{p:x.p,f:x.f,h:x.h,sd:x.sd,r:x.r||1,c:x.c,s:x.s}})}
function yName(it){return it.f?(YFL[it.f]?YFL[it.f].n:it.f):(YA[it.p]?YA[it.p].n:it.p)}
function ySteps(){var out=[],t=0,push=function(o){o.lead=o.fl?0:Math.min(4,Math.round(o.hold/5));o.t0=t;o.dur=o.hold;t+=o.dur;var a=YA[o.id];o.n=a?a.n:o.id;o.sa=a?a.sa:"";out.push(o)};
 YP.items.forEach(function(it,ii){if(it.f){var fl=YFL[it.f];if(!fl)return;var sum=fl.steps.reduce(function(q,x){return q+x.h},0)||1,k=it.h/sum;
   for(var rd=1;rd<=it.r;rd++)fl.steps.forEach(function(x,j){push({id:x.p,side:x.sd=="none"?"":x.sd,hold:Math.max(2,Math.round(x.h*k)),sec:it.s,cue:x.c,rd:rd,rds:it.r,fl:fl.n,ii:ii,first:rd==1&&j==0})})}
  else if(YA[it.p])push({id:it.p,side:it.sd=="none"?"":it.sd,hold:it.h,sec:it.s,cue:it.c,rd:1,rds:1,ii:ii,first:true})});return out}
function yTot(){var s=ySteps();return s.length?s[s.length-1].t0+s[s.length-1].dur:0}
function yMin(){return Math.max(1,Math.round(yTot()/60))}
function yImg(id,c){var a=YA[id];return a&&a.img?'<img class="yimg '+(c||"")+'" src="img/y/'+esc(id)+'.jpg" alt="'+esc(a.n)+'" loading="lazy">':'<div class="yph '+(c||"")+'" role="img" aria-label="'+esc(a?a.n:"")+'">🧘</div>'}
function yTh(id){return'<div class="ythumb">'+yImg(id,"t")+'</div>'}
function dur(sec){return sec>=120?Math.round(sec/60)+" min":sec+" s"}
function yItemSub(it){return it.f?it.r+" rounds · "+dur(it.h)+" each":dur(it.h)+(it.sd!="none"?" · "+it.sd+" side":"")}
function yogaBody(){if(!YRT.length)return'<div class="card">Yoga data could not load.</div>';if(!YP.items.length)yLoad(YP.rid||"sunrise-salute");var r=YR(YP.rid),sec=null,html="",rows=[];
 var flush=function(){if(rows.length)html+=grp(sec,rows);rows=[]};
 YP.items.forEach(function(it,i){if(it.s!=sec){flush();sec=it.s}rows.push('<button class="li" onclick="yaSheet('+i+')">'+(it.f?'<div class="ythumb"><div class="yph t">🔁</div></div>':yTh(it.p))+'<span class="ltx"><span class="lt">'+esc(yName(it))+'</span><small>'+esc(yItemSub(it))+'</small></span><span class="chv" aria-hidden="true">›</span></button>')});flush();
 return grp("Routine",[li("🧘",esc(r?r.n:"Custom"),(r?r.min+" min · "+esc(r.lvl):"")+" · about "+yMin()+" min as set","","yRoutines()")])+'<h3 class="gh">Sequence · '+YP.items.length+(YP.items.length==1?' step':' steps')+'</h3>'+html+grp("",[li("＋","Add asana",null,"","yAdd()")])+'<small class="gf">Tap a step for its photo, cues, modifications and muscles. Pose text from Free Yoga DB++.</small>'}
function yRefs(ids){return ids.filter(function(k){return YREF[k]}).map(function(k){var q=YREF[k];return'<li>'+lnk(q.u,esc(q.t))+' ('+q.y+')</li>'}).join("")}
function yRoutines(){var r=YR(YP.rid);sheet(shHead("Routines")+'<div class="list" role="radiogroup">'+YRT.map(function(x){return opt(esc(x.n),YP.rid==x.id,"yPick('"+x.id+"')",x.min+" min · "+esc(x.lvl))}).join("")+'</div>'+(r?'<h3 class="gh">About this routine</h3><div class="card"><small>'+esc(r.note)+'</small><p style="margin:8px 0 0"><small><b>Science</b></small></p><ul style="margin:4px 0;padding-left:18px;font-size:13px">'+yRefs(r.ev)+'</ul><p style="margin:8px 0 0"><small><b>Safety</b></small></p><ul style="margin:4px 0;padding-left:18px;font-size:13px">'+yRefs(r.saf)+'</ul>'+(/hot/.test(r.id)?'<small>Heat is optional here; this app cannot heat a room. Hydrate, rest when dizzy and skip any pose that hurts.</small>':'')+'</div>':''),yRoutines)}
function yPick(id){yLoad(id);draw();yRoutines()}
function yList(L){return L&&L.length?'<ul style="margin:4px 0 0;padding-left:18px">'+L.map(function(x){return'<li>'+esc(x)+'</li>'}).join("")+'</ul>':""}
function yaBody(id){var a=YA[id],r={};a.i.forEach(function(k){r[k]="s"});a.d.forEach(function(k){r[k]="p"});var nm=function(L){return L.length?L.map(mname).join(", "):"none"};
 return'<div class="card" style="padding:10px;text-align:center">'+yImg(id)+'<b style="font-size:20px;display:block;margin-top:8px">'+esc(a.n)+'</b><small>'+esc(a.sa)+'</small></div>'+
 '<div class="card"><small>'+esc(a.desc)+'</small>'+(a.breath?'<p style="margin:8px 0 0"><b>Breath:</b> '+esc(a.breath)+'</p>':'')+'</div>'+
 (a.steps.length?'<h3 class="gh">Alignment cues</h3><div class="card">'+yList(a.steps)+'</div>':'')+
 (a.avoid.length?'<h3 class="gh">Avoid or take care if</h3><div class="card">'+yList(a.avoid)+'</div>':'')+
 (a.mods.length||a.deepen.length?'<h3 class="gh">Make it easier or deeper</h3><div class="card">'+(a.mods.length?'<b>Easier</b>'+yList(a.mods):'')+(a.deepen.length?'<p style="margin:8px 0 0"><b>Deeper</b></p>'+yList(a.deepen):'')+'</div>':'')+
 (a.mist.length?'<h3 class="gh">Common mistakes</h3><div class="card">'+yList(a.mist)+'</div>':'')+
 (a.d.length||a.i.length?mmapR(r,nm(a.d),nm(a.i)):"")+(a.props.length?'<small class="gf">Props: '+esc(a.props.join(", "))+'</small>':'')+
 (a.img&&a.cr?'<small class="gf">Photo: '+esc(a.cr.a)+', '+esc(a.cr.l)+'. '+lnk(a.cr.u,"Wikimedia Commons")+'. It may show a variation of this pose.</small>':'<small class="gf">No photo for this pose yet.</small>')+'<small class="gf">'+esc(YATTR)+'</small>'}
function yaInfo(id){sheet(shHead("Asana")+yaBody(id),function(){yaInfo(id)})}
function yaSheet(i){var it=YP.items[i];if(!it)return closeSheet();var ctl='<h3 class="gh">This step</h3><div class="card"><div class="bar"><span>'+(it.f?"Seconds per round":"Hold seconds")+'</span><span><button aria-label="Shorter" onclick="yHold('+i+',-5)">−</button> <b>'+it.h+'</b> <button aria-label="Longer" onclick="yHold('+i+',5)">+</button></span></div>'+
  (it.f?'<div class="bar" style="margin-top:8px"><span>Rounds</span><span><button aria-label="Fewer rounds" onclick="yRounds('+i+',-1)">−</button> <b>'+it.r+'</b> <button aria-label="More rounds" onclick="yRounds('+i+',1)">+</button></span></div>':'<div style="margin-top:10px">'+seg([["none","Both"],["right","Right"],["left","Left"]],it.sd,"ySide"+i)+'</div>')+'</div><div class="row" style="margin-top:12px"><button onclick="yMove('+i+',-1)" aria-label="Move earlier">↑</button><button onclick="yMove('+i+',1)" aria-label="Move later">↓</button><button onclick="YP.items.splice('+i+',1);YP.rid=null;draw();closeSheet()" aria-label="Remove">🗑</button></div>';
 window["ySide"+i]=function(v){it.sd=v;draw();yaSheet(i)};
 var body=it.f?'<div class="card"><b>'+esc(yName(it))+'</b><br><small>'+esc(it.c||"")+'</small></div><h3 class="gh">Poses in this flow</h3><div class="list">'+YFL[it.f].steps.map(function(x){return'<button class="li" onclick="yaInfo(\''+x.p+'\')">'+yTh(x.p)+'<span class="ltx"><span class="lt">'+esc(YA[x.p]?YA[x.p].n:x.p)+'</span><small>'+esc(x.c||"")+'</small></span></button>'}).join("")+'</div>':yaBody(it.p)+(it.c?'<small class="gf">Cue: '+esc(it.c)+'</small>':'');
 sheet(shHead(it.f?"Flow":"Asana")+body+ctl,function(){yaSheet(i)})}
function yHold(i,d){var it=YP.items[i];it.h=Math.max(3,Math.min(600,it.h+d));YP.rid=YP.rid;draw();yaSheet(i)}
function yRounds(i,d){var it=YP.items[i];it.r=Math.max(1,Math.min(12,it.r+d));draw();yaSheet(i)}
function yMove(i,d){var j=i+d;if(j<0||j>=YP.items.length)return;var t=YP.items[i];YP.items[i]=YP.items[j];YP.items[j]=t;draw();yaSheet(j)}
function yAdd(){var by={};Object.keys(YA).forEach(function(k){(by[YA[k].cat]=by[YA[k].cat]||[]).push(k)});sheet(shHead("Add asana")+Object.keys(CATN).filter(function(c){return by[c]}).map(function(c){return grp(CATN[c],by[c].sort(function(a,b){return YA[a].n<YA[b].n?-1:1}).map(function(id){var a=YA[id];return'<button class="li" onclick="yAddDo(\''+id+'\')">'+yTh(id)+'<span class="ltx"><span class="lt">'+esc(a.n)+'</span><small>'+esc(a.sa.split(",")[0])+'</small></span></button>'}))}).join(""),yAdd)}
function yAddDo(id){var a=YA[id];YP.items.push({p:id,f:null,h:a.hold,sd:"none",r:1,c:"",s:"Added"});YP.rid=null;draw();closeSheet()}
/* ---- yoga session ---- */
function yCues(st){var c=[];st.forEach(function(s){var x=s.n+(s.side?", "+s.side+" side":"");if(s.rd>1&&s.fl){if(s.hold>=4)c.push({t:s.t0,k:"pose",x:x,s:null,skip:false});return}
 if(s.cue&&s.hold>=6)x+=". "+s.cue;c.push({t:s.t0,k:"pose",x:x,s:null,skip:false});
 var a=YA[s.id];if(s.hold>=40&&a.steps[0])c.push({t:s.t0+s.lead+Math.round(s.hold/2),k:"pose",x:a.steps[0],s:null,skip:false})});return c}
function yogaGo(g0){var st=ySteps();if(!st.length){draw();return}sel.open=false;sel.min=yMin();g0();if(!run)return;run.tot=yTot();run.ys=st;run.cues=yCues(st);run.yi=-1;view()}
function yView(){PAGE="run";noTb();$('<div class="nav"><span class="nl"><button class="ib" aria-label="Back (pauses)" onclick="backRun()">‹</button></span><b class="nt2" id="ynt"></b><span class="nr"><span class="big sm" id="tm" style="margin:0;font-size:18px"></span>'+ib("Pose options","⋯","yRunSheet()")+'</span></div><div class="pb"><i id="pg"></i></div><div class="card" style="padding:10px;text-align:center"><small id="ysec"></small><div id="yimg"></div><b style="font-size:22px;display:block;margin-top:6px" id="ynm"></b><small id="ysa"></small><div class="big" id="yhd"></div><small id="yst"></small></div><div class="card" id="cue" style="font-size:15px;line-height:1.45"></div><h3 class="gh">Up next</h3><div class="list" id="ynx"></div><div class="row" style="margin-top:14px"><button onclick="ySkip(-1)">‹ Back</button><button onclick="pause()" id="pz">'+(run.paused?"Resume":"Pause")+'</button><button onclick="ySkip(1)">Next ›</button></div><div class="row"><button onclick="done()">Finish</button></div><div style="height:130px"></div>');run.yi=-1;yUpd()}
function yUpd(){var r=run,st=r.ys,e=$id;if(!st||!e("ynm"))return;var i=0;while(i<st.length-1&&r.el>=st[i+1].t0)i++;var s=st[i],a=YA[s.id];
 if(i!=r.yi){r.yi=i;e("yimg").innerHTML=(YA[s.id]&&YA[s.id].img)?yImg(s.id):"";e("ynm").textContent=s.n+(s.side?" · "+s.side+" side":"");e("ysec").textContent=(s.sec||"")+(s.fl?" · "+s.fl+" · round "+s.rd+" of "+s.rds:"");e("ysa").textContent=a.sa;
  e("cue").innerHTML=(s.cue?"<b>"+esc(s.cue)+"</b>":"")+(a.steps.length?"<ul style='margin:6px 0 0;padding-left:18px'>"+a.steps.slice(0,4).map(function(x){return"<li>"+esc(x)+"</li>"}).join("")+"</ul>":"")+(a.avoid.length?"<small style='text-transform:none;color:var(--mut);font-weight:400;margin-top:8px'>Take care if: "+esc(a.avoid.slice(0,2).join("; "))+"</small>":"");
  e("ynx").innerHTML=st.slice(i+1,i+3).map(function(n){return'<div class="li">'+yTh(n.id)+'<span class="ltx"><span class="lt">'+esc(n.n)+(n.side?" · "+n.side:"")+'</span><small>'+n.hold+' s</small></span></div>'}).join("")||'<div class="li"><span class="ltx"><small>Last pose</small></span></div>'}
 var inP=r.el-s.t0,lead=inP<s.lead,left=Math.max(0,s.hold-inP);e("yhd").textContent=fmt(left);e("yst").textContent=(lead?"Get into position":"Hold")+" · step "+(i+1)+" of "+st.length;
 e("tm").textContent=fmt(r.tot-r.el);e("ynt").textContent="🧘 Yoga";e("pg").style.width=Math.min(100,r.el/r.tot*100)+"%";mpUpd()}
function ySkip(d){var st=run.ys,i=Math.max(0,run.yi+d);if(i>=st.length)return done();if(d<0&&run.el-st[run.yi].t0>st[run.yi].lead+2)i=run.yi;run.el=st[i].t0;run.cues.forEach(function(q){q.d=q.t<run.el?1:0});yUpd()}
function yRunSheet(){var s=run.ys[Math.max(0,run.yi)];sheet(shHead("Pose options")+'<div class="list">'+li("ⓘ","Pose details",esc(s.n),"","yaInfo('"+s.id+"')")+li("🏁","Finish routine",null,"","closeSheet();done()","danger")+'</div>',yRunSheet)}
/* ---- hook into engine ---- */
var _go=go;go=function(){if(cur.id=="yoga")return yogaGo(_go);_go();if(cur.id=="med"&&run){run.cues=medCues();view()}};
var _view=view;view=function(){if(cur.id=="yoga"&&run&&run.ys){yView();return}_view()};
var _upd=upd;upd=function(){if(cur.id=="yoga"&&run&&run.ys){yUpd();return}_upd()};
var _draw=draw;draw=function(){if(PAGE=="settings"){settingsPage();refreshSheet();return}_draw()};
/* ---- More tab, Settings, About ---- */
function moreTab(){stop();run=null;mpUpd();PAGE="more";tbar("more");$('<h1 class="lt">More</h1>'+grp("",[li("⚙️","Settings",null,"","settingsPage()"),li("ⓘ","About Ponumika",null,"","aboutPage()")])+grp("Your data",[li("🗂","Data and sample history",null,S.hist.length+" sessions","dataSheet()"),li("📚","Sources and citations",null,"","regSheet()"),li("⌚","Garmin FIT export",S.fit?null:"Appears after your first workout",S.fit?"preview":"","fitSheet()")]))}
function settingsPage(){PAGE="settings";tbar("more");var p=S.pref;
 $(nav("moreTab()","Settings","")+'<h1 class="lt">Settings</h1>'+
 grp("Units",[ '<div class="li" style="cursor:default"><span class="ltx"><span class="lt">Weight</span></span>'+seg([["lb","lb"],["kg","kg"]],S.unit,"setUnit")+'</div>' ])+
 grp("Coaching",['<div class="li" style="display:block;cursor:default"><span class="lt">Tips</span><div style="margin-top:8px">'+seg([["full","All tips"],["light","Light"],["safety","Safety only"]],p.tf,"setTf")+'</div></div>','<div class="li" style="display:block;cursor:default"><span class="lt">Voice speed</span><div style="margin-top:8px">'+seg([[".85","Slow"],[".95","Normal"],["1.1","Fast"]],""+p.vr,"setVr")+'</div></div>'],"“Safety only” plays just the cues that prevent injury or loss of focus.")+
 grp("Training",[li("❤️","Max heart rate",null,S.hr.max+" bpm","hrSheet2()"),li("🏋️","Equipment",null,S.eq.length+" selected","eqSheet()")])+
 grp("Meditation",[li("🔔","Guidance and bells",null,medVal(),"medSheet()")])+
 grp("Progress",['<div class="li" style="cursor:default"><span class="ltx"><span class="lt">Waking hours per day</span><small>Used for the Uncategorized slice</small></span><span><button aria-label="Fewer" onclick="S.wake=Math.max(8,(S.wake||16)-1);save();settingsPage()">−</button> <b>'+(S.wake||16)+'</b> <button aria-label="More" onclick="S.wake=Math.min(20,(S.wake||16)+1);save();settingsPage()">+</button></span></div>'])+
 grp("Sound",[li("🔊","Test sound",null,"","testSound()")],"No sound? Turn off the silent switch (iPhone) and raise media volume.")+
 grp("Prototype",['<div class="li" style="display:block;cursor:default"><span class="lt">Demo speed</span><div style="margin-top:8px">'+seg([["1","Real time"],["30","30× fast"]],""+speed,"setSpeed")+'</div></div>'],"30× fast lets you watch a whole session in a minute or two. Logged minutes are then simulated.")+'<div style="height:30px"></div>')}
function hrSheet2(){var m=S.hr.max;sheet(shHead("Max heart rate")+'<div class="card"><div class="bar"><span>Max HR</span><span><button aria-label="Lower" onclick="hrMax(-5)">−</button> <b>'+m+'</b> bpm <button aria-label="Raise" onclick="hrMax(5)">+</button></span></div><small>Zones are percentages of this number. 220 minus your age is only a rough estimate; the app can read a measured value from Apple Watch.</small></div>',hrSheet2)}
function aboutPage(){PAGE="about";tbar("more");var L=function(u,t){return lnk(u,t)};
 $(nav("moreTab()","About","")+'<h1 class="lt">About</h1><div class="card"><b>Ponumika</b><p style="margin:6px 0 0">A life-activity companion that keeps you company while you work out, do yoga, walk, meditate, read, study, drive, cook or do chores, with timed guidance, music and tips. This is an interactive prototype of the future iPhone app.</p></div>'+
 '<h3 class="gh">Principles</h3><div class="list"><div class="li" style="cursor:default"><span class="lic">🔒</span><span class="ltx"><span class="lt">No account, no tracking</span><small>Your history stays on this device</small></span></div><div class="li" style="cursor:default"><span class="lic">📴</span><span class="ltx"><span class="lt">Local first</span><small>Works offline once loaded</small></span></div><div class="li" style="cursor:default"><span class="lic">🧾</span><span class="ltx"><span class="lt">Cited guidance</span><small>Tips link to sources; uncited tips are marked</small></span></div></div>'+
 '<h3 class="gh">Credits</h3><div class="card"><small>Exercise data and photos: '+L("https://github.com/johnarleyburns/free-exercise-db-plusplus","Free Exercise DB++")+' (Unlicense / public domain). Muscle map art adapted from the Cadence app’s masks. Ambient loops: '+L("https://github.com/johnarleyburns/parso-tonearm/blob/main/Resources/Audio/ATTRIBUTION.md","Tonearm, CC0 from Freesound")+'. Yoga photos: Wikimedia Commons contributors, credited on each asana. Features modeled on Voxglass (audiobooks), Tonearm (music) and the Parso workout app.</small></div>'+
 '<h3 class="gh">Please note</h3><div class="card"><small>Guidance is general information, not medical advice. Check with a clinician before starting a new exercise program, especially intense intervals, inversions, backbends or hot yoga. Stop if something hurts. Heart rate and sample history in this prototype are simulated.</small></div><p class="note" style="text-align:center">Prototype · V5 · by Parso</p><div style="height:30px"></div>')}

/* ===== Ponumika V5 · real audio: bundled music and audiobook excerpts, podcast finder ===== */
var RA=null,RQ=null,ENG={str:3,run:3,cyc:3,row:3,ell:3,stairs:3,box:3,dance:3,swim:3,walk:2,clean:2,laundry:2,yard:2,cook:2,drive:2,tasks:2,study:1,read:1,yoga:1,med:1,sleep:1};
function mTr(id){return AUD.music.find(function(t){return t.id==id})}
function bkOf(id){return AUD.books.find(function(b){return b.id==id})||AUD.books[0]}
function mmss(s){s=Math.max(0,Math.round(s));return Math.floor(s/60)+":"+("0"+s%60).slice(-2)}
function raEl(){if(!RA){RA=new Audio();RA.preload="auto";RA.addEventListener("ended",raEnded);RA.addEventListener("timeupdate",raTime);RA.addEventListener("error",function(){if(RQ){RQ.err=1;mpKey=""}})}return RA}
function raLoad(i,at){var a=raEl(),it=RQ.list[i];RQ.i=i;RQ.err=0;if(run)run.ti=i;a.src=it.f;a.playbackRate=RQ.kind=="book"?(sel.sp||1):1;a.volume=1;
 if(at>1)a.addEventListener("loadedmetadata",function f(){a.removeEventListener("loadedmetadata",f);try{a.currentTime=Math.min(at,(a.duration||at)-1)}catch(e){}});
 var p=a.play();if(p&&p.catch)p.catch(function(){RQ&&(RQ.blocked=1);mpKey=""});mpKey=""}
function raPlay(list,i,kind,label,at,preview){if(!list||!list.length)return;RQ={kind:kind,list:list,i:i||0,label:label||"",preview:!!preview};raLoad(RQ.i,at||0)}
function raEnded(){if(!RQ)return;if(RQ.kind=="book"){RQ.done=1;mpKey="";return}if(RQ.i<RQ.list.length-1)raLoad(RQ.i+1);else if(!RQ.preview)raLoad(0);else{RQ=null;if($id("app")&&PAGE=="setup")draw()}}
function raSave(){if(RQ&&RQ.kind=="book"&&RA&&RA.currentTime>1){S.bk[RQ.list[RQ.i].id]=Math.round(RA.currentTime);save()}}
var raLast=0;function raTime(){var n=Date.now();if(RQ&&RQ.kind=="book"&&n-raLast>5000){raLast=n;raSave()}}
function raStop(){raSave();if(RA){try{RA.pause();RA.removeAttribute("src");RA.load()}catch(e){}}RQ=null}
function raNext(d){if(!RQ||RQ.kind!="music")return;if(d<0&&RA.currentTime>4){RA.currentTime=0;return}var n=RQ.list.length;raLoad((RQ.i+d+n)%n)}
/* hooks into the engine */
music=function(){};trk=function(){};
var _stop=stop;stop=function(k){_stop(k);if(!k)raStop()};
var _pause=pause;pause=function(){_pause();if(RA&&RQ){if(run.paused)RA.pause();else if(run.aud!==false)RA.play().catch(function(){})}};
var _setAud=setAud;setAud=function(v){_setAud(v);if(RA&&RQ){if(v)RA.play().catch(function(){});else RA.pause()}};
var _duck=duck;duck=function(on){_duck(on);if(RA)try{RA.volume=on?.3:1}catch(e){}};
var _buildMix=buildMix;
buildMix=function(){var all=AUD.music;if(sel.pk&&sel.pk.ids)return sel.pk.ids.map(mTr).filter(Boolean);var e=ENG[cur.id]||2,L=all.filter(function(t){return t.en==e});if(L.length<3)L=L.concat(all.filter(function(t){return Math.abs(t.en-e)==1}));
 var h=0;for(var i=0;i<cur.id.length;i++)h+=cur.id.charCodeAt(i);return L.map(function(t,i){return L[(i+h)%L.length]}).filter(function(t,i,a){return a.indexOf(t)==i})};
var _go2=go;go=function(){_go2();if(!run)return;if(sel.au=="music"&&run.mix&&run.mix.length)raPlay(run.mix,0,"music",sel.pk?sel.pk.n:"Auto mix");
 else if(sel.au=="book"){var b=bkOf(sel.bid);raPlay([b],0,"book",b.t,S.bk[b.id]||0)}mpKey="";mpUpd()};
/* mini player */
var _mpInfo=mpInfo;
mpInfo=function(){var a=sel.au;
 if(a=="music"&&RQ&&RQ.kind=="music"){var t=RQ.list[RQ.i],d=RA&&RA.duration||t.d;return{i:"🎵",t:t.t,s:t.a+" · "+t.lic+(RQ.err?" · failed to load":"")+(RQ.blocked?" · tap play":""),p:d?Math.min(1,(RA.currentTime||0)/d):0}}
 if(a=="book"&&RQ&&RQ.kind=="book"){var b=RQ.list[0],d2=RA&&RA.duration||b.d;return{i:"📖",t:b.t,s:b.a+" · "+mmss(RA?RA.currentTime:0)+" / "+mmss(d2)+" · "+sel.sp+"×"+(RQ.done?" · excerpt ended":"")+(RQ.err?" · failed to load":""),p:d2?Math.min(1,(RA.currentTime||0)/d2):0}}
 if(a=="pod"){var p=AUD.pods.find(function(x){return x.id==sel.pod});return p?{i:"🎙",t:p.t,s:p.a+" · opens in Apple Podcasts",p:0}:{i:"🎙",t:"Podcast",s:"Pick a show in Audio",p:0}}
 return _mpInfo()};
mpShell=function(i){var a=sel.au,bk=a=="book",pa=run.aud===false||run.paused,tg='<button aria-label="'+(run.aud===false?"Play":"Pause")+' audio" onclick="mpTog()">'+(run.aud===false?"▶":"⏸")+'</button>',
 ctl=a=="amb"?tg:a=="music"?'<button aria-label="Previous track" onclick="mpSeek(-1)">⏮</button>'+tg+'<button aria-label="Next track" onclick="mpSeek(1)">⏭</button>':a=="book"?'<button aria-label="Back 15 seconds" onclick="mpSeek(-1)">↺15</button>'+tg+'<button aria-label="Forward 15 seconds" onclick="mpSeek(1)">15↻</button>':'';
 var p=a=="pod"?AUD.pods.find(function(x){return x.id==sel.pod}):null;if(p)ctl='<a class="btn" href="'+esc(p.u)+'" target="_blank" rel="noopener">Open ↗</a>';
 var ex="";if(mpOpen){ex=(bk?'<div class="row" style="margin-top:8px">'+[1,1.25,1.5,2].map(function(v){return'<button class="'+(sel.sp==v?"on":"")+'" onclick="mpSp('+v+')">'+v+'×</button>'}).join("")+'</div>':"")+'<div class="row" style="margin-top:6px"><small style="align-self:center">Sleep</small>'+[0,15,30,45].map(function(m){return'<button class="'+((m==0&&!run.slAt)||(m&&sel.sl==m&&run.slAt)?"on":"")+'" onclick="mpSl('+m+')">'+(m?m+"m":"Off")+'</button>'}).join("")+'</div>'+(run.slDone?'<small>Sleep timer ended: audio stopped.</small>':'')+
  (bk?'<div class="row" style="margin-top:6px"><button onclick="mpBm(this)">🔖 Bookmark here</button></div>'+S.bm.filter(function(x){return x.t==(RQ&&RQ.list[0].id)}).slice(-3).map(function(x){return'<div class="fit" style="cursor:pointer" onclick="mpGo('+x.m+')"><span>🔖 '+mmss(x.m)+'</span><small>jump</small></div>'}).join(""):"")}
 return'<div class="mpc"><div class="mpi" aria-hidden="true">'+i.i+'</div><div style="flex:1;min-width:0;cursor:pointer" onclick="mpOpen=!mpOpen;mpUpd()" role="button" aria-expanded="'+mpOpen+'" aria-label="Player details" tabindex="0"><b id="mpt" class="ell"></b><br><small id="mps" class="ell"></small></div>'+ctl+'</div><div class="pb" style="margin-top:6px"><i id="mpb"></i></div>'+ex};
mpSeek=function(d){var a=sel.au;if(a=="music")raNext(d);else if(a=="book"&&RA){RA.currentTime=Math.max(0,Math.min((RA.duration||1e9)-1,RA.currentTime+d*15))}mpUpd()};
mpSp=function(v){sel.sp=v;if(RA&&RQ&&RQ.kind=="book")RA.playbackRate=v;mpKey="";mpUpd()};
mpBm=function(x){if(!RQ||RQ.kind!="book")return;S.bm.push({t:RQ.list[0].id,m:Math.round(RA.currentTime)});save();x.textContent="🔖 Saved";mpKey=""};
mpGo=function(m){if(RA){RA.currentTime=m}mpUpd()};
/* audio sheet panels */
var _audioPanel=audioPanel,PLR=[["Gym Floor",["action","chase","faster","heroic"]],["Steady Run",["chase","osaka","faster","action"]],["Deep Focus",["bach1","bach3","bach5","gym1"]],["Easy Evening",["gym1","canon","mazurka","osaka"]]];
audioPanel=function(){var a=sel.au;return a=="music"?musPanel():a=="book"?bookPanel():a=="pod"?podPanel():_audioPanel()};
audVal=function(){var a=sel.au;return a=="music"?(sel.pk?esc(sel.pk.n):"Auto mix"):a=="amb"?AMB[sel.amb][0]:a=="book"?esc(bkOf(sel.bid).t):a=="pod"?(function(){var p=AUD.pods.find(function(x){return x.id==sel.pod});return p?esc(p.t):"Podcast"})():"Cues only"};
function prevBar(){return RQ&&RQ.preview?'<div class="card" style="margin:10px 0"><div class="bar"><span>▶ <b>'+esc(RQ.list[RQ.i].t)+'</b><br><small>Previewing'+(RQ.kind=="book"?" excerpt":"")+'</small></span><button onclick="raStop();draw()">⏹ Stop</button></div></div>':""}
function musFind(){var q=(sel.mq||"").toLowerCase().trim(),t=sel.mt||"all",out=[],m=function(s){return!q||s.toLowerCase().indexOf(q)>=0},T=AUD.music;
 if(t=="all"||t=="playlist")PLR.forEach(function(p){if(m(p[0]))out.push({k:"playlist",n:p[0],sub:p[1].length+" tracks",ids:p[1]})});
 if(t=="all"||t=="album"){var al={};T.forEach(function(x){(al[x.al]=al[x.al]||[]).push(x)});Object.keys(al).forEach(function(k){if(m(k+" "+al[k][0].a))out.push({k:"album",n:k,sub:al[k].length+" tracks · "+al[k][0].a.split(" · ").pop(),ids:al[k].map(function(x){return x.id})})})}
 if(t=="all"||t=="track")T.forEach(function(x){if(m(x.t+" "+x.a+" "+x.al))out.push({k:"track",n:x.t,sub:x.a+" · "+mmss(x.d),ids:[x.id]})});return out}
function musList(){var el=$id("msr");if(!el)return;MR=musFind();el.innerHTML=MR.length?'<div class="list">'+MR.map(function(r,i){var on=RQ&&RQ.preview&&RQ.label=="m"+r.k+r.n;return'<div class="li" style="cursor:default"><button style="flex:1;text-align:left;background:none;border:0;padding:0;color:inherit;font:inherit" onclick="musPick('+i+')"><span class="lt">'+esc(r.n)+' <small>'+KL[r.k]+'</small></span><br><small>'+esc(r.sub)+'</small></button><button aria-label="'+(on?"Stop":"Preview")+' '+esc(r.n)+'" onclick="musPrev('+i+')">'+(on?"⏹":"▶")+'</button></div>'}).join("")+'</div>':'<small>No matches in the sample catalog.</small>'}
function musPrev(i){var r=MR[i],on=RQ&&RQ.preview&&RQ.label=="m"+r.k+r.n;if(on){raStop()}else{raPlay(r.ids.map(mTr),0,"music","m"+r.k+r.n,0,true)}draw()}
function musPick(i){sel.pk=MR[i];draw()}
function musPanel(){var types=[["all","All"],["track","Tracks"],["album","Albums"],["playlist","Playlists"]];
 return'<div class="card"><small>Music · bundled public-domain and Creative Commons tracks (Musopen, Kevin MacLeod, Kimiko Ishizaka via archive.org)</small><input type="search" placeholder="Search tracks, albums, playlists" value="'+esc(sel.mq)+'" oninput="musQ(this.value)" aria-label="Search music" style="margin:8px 0"><div class="row">'+types.map(function(t){return'<button class="'+((sel.mt||"all")==t[0]?"on":"")+'" onclick="sel.mt=\''+t[0]+'\';draw()">'+t[1]+'</button>'}).join("")+'</div></div>'+prevBar()+'<div id="msr" style="margin-top:10px"></div>'+
 (sel.pk?'<div class="card" style="margin-top:10px"><small>Your pick</small><div class="bar"><span><b>'+esc(sel.pk.n)+'</b> <small>'+KL[sel.pk.k]+'</small></span><button onclick="sel.pk=null;draw()">Clear</button></div></div>':'<small class="gf">No pick: Ponumika plays an auto mix matched to the activity’s energy.</small>')}
/* audiobooks */
function bkFind(){var q=(sel.bq||"").toLowerCase().trim();return AUD.books.filter(function(b){return!q||(b.t+" "+b.a).toLowerCase().indexOf(q)>=0})}
function bkPrev(id){var on=RQ&&RQ.preview&&RQ.list[0].id==id;if(on)raStop();else raPlay([bkOf(id)],0,"book","b"+id,S.bk[id]||0,true);draw()}
function bkPick(id){sel.bid=id;draw()}
function bkQ(v){sel.bq=v;var el=$id("bsr");if(el)el.innerHTML=bkRows()}
function bkRows(){var L=bkFind(),q=(sel.bq||"").trim();return(L.length?'<div class="list">'+L.map(function(b){var on=RQ&&RQ.preview&&RQ.list[0].id==b.id,sl=sel.bid==b.id||(!sel.bid&&b.id==AUD.books[0].id);return'<div class="li" style="cursor:default"><button style="flex:1;text-align:left;background:none;border:0;padding:0;color:inherit;font:inherit" onclick="bkPick(\''+b.id+'\')"><span class="lt">'+esc(b.t)+(sl?' ✓':'')+'</span><br><small>'+esc(b.a)+' · excerpt '+mmss(b.d)+(S.bk[b.id]?' · resume '+mmss(S.bk[b.id]):'')+'</small></button><button aria-label="'+(on?"Stop":"Preview")+' '+esc(b.t)+'" onclick="bkPrev(\''+b.id+'\')">'+(on?"⏹":"▶")+'</button></div>'}).join("")+'</div>':'<small>No matches on the bundled shelf.</small>')+
 (q?'<div class="list" style="margin-top:10px"><a class="li" href="https://librivox.org/search?q='+encodeURIComponent(q)+'&search_form=advanced" target="_blank" rel="noopener"><span class="lic">🔎</span><span class="ltx"><span class="lt">Search LibriVox for “'+esc(q)+'”</span></span><span class="lv">↗</span></a><a class="li" href="https://archive.org/search?query='+encodeURIComponent(q)+'&and[]=mediatype%3A%22audio%22" target="_blank" rel="noopener"><span class="lic">🏛</span><span class="ltx"><span class="lt">Search the Internet Archive</span></span><span class="lv">↗</span></a></div>':"")}
function bookPanel(){return'<div class="card"><small>Audiobooks · sample shelf of LibriVox public-domain recordings (first minutes of each book). The iPhone app searches the full Voxglass catalog.</small><input type="search" placeholder="Find a title or author" value="'+esc(sel.bq)+'" oninput="bkQ(this.value)" aria-label="Search audiobooks" style="margin-top:8px"></div>'+prevBar()+'<div id="bsr" style="margin-top:10px">'+bkRows()+'</div>'+'<small class="gf">Speed, 15 second skips, bookmarks and a sleep timer are in the player once you start. Resume position is remembered per book.</small>'}
/* podcasts */
function podQ(v){sel.pq=v;var el=$id("psr");if(el)el.innerHTML=podRows()}
function podPick(id){sel.pod=id;draw()}
function podRows(){var q=(sel.pq||"").toLowerCase().trim(),L=AUD.pods.filter(function(p){return!q||(p.t+" "+p.a+" "+p.g).toLowerCase().indexOf(q)>=0});
 return L.length?'<div class="list">'+L.map(function(p){return'<div class="li" style="cursor:default"><button style="flex:1;text-align:left;background:none;border:0;padding:0;color:inherit;font:inherit" onclick="podPick('+p.id+')"><span class="lt">'+esc(p.t)+(sel.pod==p.id?' ✓':'')+'</span><br><small>'+esc(p.a)+' · '+esc(p.g)+'</small></button><a class="btn" href="'+esc(p.u)+'" target="_blank" rel="noopener" aria-label="Open '+esc(p.t)+' in Apple Podcasts">↗</a></div>'}).join("")+'</div>':'<small>No matches. The iPhone app searches all of Apple Podcasts.</small>'}
function podPanel(){return'<div class="card"><small>Podcasts · a starter list from Apple Podcasts. The iPhone app searches the full directory and plays episodes with Ponumika’s own controls; here, ↗ opens the show in Apple Podcasts.</small><input type="search" placeholder="Search shows, hosts or topics" value="'+esc(sel.pq)+'" oninput="podQ(this.value)" aria-label="Search podcasts" style="margin-top:8px"></div><div id="psr" style="margin-top:10px">'+podRows()+'</div>'}
var _auLabel=auLabel;auLabel=function(){var a=sel.au;if(a=="music")return"♪ "+(RQ&&RQ.kind=="music"?RQ.list[RQ.i].t:"Music");if(a=="book")return"📖 "+bkOf(sel.bid).t;if(a=="pod"){var p=AUD.pods.find(function(x){return x.id==sel.pod});return"🎙 "+(p?p.t:"podcast")}return _auLabel()};

/* ===== Ponumika V5 · v7: per-activity playlists and resume, boxing rounds, activity sounds ===== */
S.ap=S.ap||{};S.pa=S.pa||{};S.bx=S.bx||{r:"pro",rt:180,rs:60};
if(S.last&&S.last.id=="house")S.last={};
var _hid7=hid;hid=function(h){var i=_hid7(h);return i=="house"?"clean":i};

/* ---- default playlist for every activity ---- */
var DPL={};function dplReady(){if(!dplReady.d&&AUD.dpl&&AUD.music.length){dplReady.d=1;if(AUD.dpl&&AUD.dpl.stairs&&!AUD.dpl.dance)AUD.dpl.dance=AUD.dpl.stairs;DPL=AUD.dpl;PLR.splice(0,2);Object.keys(DPN).forEach(function(k){if(k!="study"&&DPL[k])PLR.push([DPN[k],DPL[k]])})}}
var DPN={str:"Strength · Electronic",run:"Running · High tempo",walk:"Walking · Easy stride",cyc:"Cycling · Drive",row:"Rowing · Primal drive",ell:"Elliptical · Light electronic",stairs:"Stairs · Disco energy",dance:"Dance · Disco energy",box:"Boxing · Rock",
 yoga:"Yoga · Handpan and Indian-flavoured",clean:"Cleaning · Funk",laundry:"Laundry · Reggae and ska",yard:"Yard work · Happy rock",cook:"Cooking · Jazz and Osaka",study:"Deep Focus",
 read:"Reading · Calm",tasks:"Tasks · Light focus",med:"Meditation · Gentle",sleep:"Sleep · Soft",drive:"Driving · Easy"};
var _bm7=buildMix;buildMix=function(){dplReady();if(!(sel.pk&&sel.pk.ids)&&DPL[cur.id]){var L=DPL[cur.id].map(mTr).filter(Boolean);if(L.length)return L}return _bm7()};
var _av7=audVal;audVal=function(){dplReady();if(sel.au=="music"&&!sel.pk&&DPN[cur.id])return esc(DPN[cur.id]);return _av7()};
var WHY={exercise:["Music matched to the effort can improve exercise performance and mood (meta-analysis).","xt"],calm:["Calm music has been linked to lower stress in a meta-analysis of music interventions.","xz"],sleep:["Listening to music before sleep helped some adults with insomnia in a Cochrane review.","xp"],
 focus:["A meta-analysis found only small effects of background music on adults, with some negative effects on reading. If it distracts you, turn it off.","xk"],mood:["No study sits behind these picks. They were chosen for mood and tempo.",null]};
var WHYA={str:"exercise",run:"exercise",walk:"exercise",cyc:"exercise",row:"exercise",ell:"exercise",stairs:"exercise",box:"exercise",dance:"exercise",yard:"exercise",yoga:"calm",med:"calm",sleep:"sleep",study:"focus",read:"focus",tasks:"focus",cook:"mood",clean:"mood",laundry:"mood",drive:"mood"};
function whyNote(){var w=WHY[WHYA[cur.id]];if(!w)return"";return'<small class="gf" style="display:block;margin-top:10px">'+esc(w[0])+'<br>'+srcLine(w[1]?SRC[w[1]]:null)+'</small>'}
var _mp7=musPanel;musPanel=function(){dplReady();return whyNote()+_mp7()};

/* ---- remember the position per activity ---- */
var _raSave7=raSave;raSave=function(){_raSave7();if(!RQ||RQ.preview||!RA||!cur||RA.currentTime<1)return;
 if(RQ.kind=="music")S.ap[cur.id+"m"]={tid:RQ.list[RQ.i].id,t:Math.round(RA.currentTime)};
 else if(RQ.kind=="book")S.ap[cur.id+"b"]={bid:RQ.list[0].id,t:Math.round(RA.currentTime)};save()};
function raTime(){var n=Date.now();if(RQ&&!RQ.preview&&n-raLast>5000){raLast=n;raSave()}}
var _pz7=pause;pause=function(){_pz7();raSave()};
var _is7=initSel;initSel=function(id,l){var o=_is7(id,l),p=S.pa[id];l=l||{};if(p)["au","bid","pk","amb","sp"].forEach(function(k){if(l[k]==null&&p[k]!=null)o[k]=p[k]});return o};
function afterGo(){if(!run)return;S.pa[cur.id]={au:sel.au,bid:sel.bid,pk:sel.pk||null,amb:sel.amb,sp:sel.sp};save();
 if(RQ&&!RQ.preview&&RQ.kind=="music"){if(!sel.pk)RQ.label=DPN[cur.id]||RQ.label;var s=S.ap[cur.id+"m"];if(s){var i=RQ.list.findIndex(function(t){return t.id==s.tid});if(i>=0&&(i>0||s.t>1))raLoad(i,s.t)}}
 if(RQ&&!RQ.preview&&RQ.kind=="book"){var b=S.ap[cur.id+"b"];if(b&&b.bid==RQ.list[0].id&&b.t>1)raLoad(0,b.t)}
 sfxCtx();var m=SFXMAP[cur.id];if(cur.id!="box")sfx(m)}

/* ---- sounds suited to each activity ---- */
var SFXC=null,SFXB={},SFXMAP={str:"beep",run:"tick",walk:"tick",cyc:"tick",row:"tick",swim:"tick",ell:"tick",stairs:"tick",dance:"tick",box:null,yoga:"gong",clean:"ding",laundry:"buzz",yard:"ding",drive:null,study:"chime",read:"chime",tasks:"chime",med:null,cook:"ding",sleep:null};
function sfxCtx(){try{if(!SFXC||SFXC.state=="closed")SFXC=new (window.AudioContext||window.webkitAudioContext)();if(SFXC.state=="suspended")SFXC.resume();return SFXC}catch(e){return null}}
function sfxLoad(n){var c=sfxCtx();if(!c||SFXB[n]!==undefined)return;SFXB[n]=0;fetch("aud/"+n+".mp3").then(function(r){return r.arrayBuffer()}).then(function(b){return new Promise(function(y,z){c.decodeAudioData(b,y,z)})}).then(function(buf){SFXB[n]=buf}).catch(function(){SFXB[n]=0})}
function sfxT(f,t0,d,type,v){var c=SFXC,o=c.createOscillator(),g=c.createGain();o.type=type||"sine";o.frequency.value=f;g.gain.setValueAtTime(0,t0);g.gain.linearRampToValueAtTime(v,t0+.008);g.gain.exponentialRampToValueAtTime(.0005,t0+d);o.connect(g);g.connect(c.destination);o.start(t0);o.stop(t0+d+.05)}
function sfxBuf(n){var b=SFXB[n];if(!b||typeof b!="object")return false;var c=SFXC,s=c.createBufferSource();s.buffer=b;s.connect(c.destination);s.start();return true}
function sfx(n){if(S.sfx===false||!n)return;var c=sfxCtx();if(!c)return;var t=c.currentTime+.02;
 if(n=="bell3"||n=="bell1"){if(sfxBuf(n=="bell3"?"bell":"bell1"))return;[880,1760,2640].forEach(function(h,i){sfxT(h,t,1.6,"sine",.3/(i+1))});if(n=="bell3"){sfxT(880,t+.5,1.2,"sine",.25);sfxT(880,t+1,1.2,"sine",.25)}return}
 if(n=="clack"){[0,.16].forEach(function(d){var len=Math.floor(c.sampleRate*.05),buf=c.createBuffer(1,len,c.sampleRate),a=buf.getChannelData(0);for(var i=0;i<len;i++)a[i]=(Math.random()*2-1)*Math.pow(1-i/len,3);var s=c.createBufferSource(),f=c.createBiquadFilter(),g=c.createGain();f.type="bandpass";f.frequency.value=1800;g.gain.value=1.4;s.buffer=buf;s.connect(f);f.connect(g);g.connect(c.destination);s.start(t+d)});return}
 if(n=="gong"){[[98,.5,5],[147,.3,4],[196.5,.2,3.5],[262,.12,3]].forEach(function(p){sfxT(p[0],t,p[2],"sine",p[1])});return}
 if(n=="beep"){sfxT(1000,t,.16,"square",.18);return}
 if(n=="tick"){sfxT(1300,t,.07,"sine",.4);sfxT(1300,t+.14,.07,"sine",.4);return}
 if(n=="ding"){sfxT(1568,t,.9,"triangle",.4);sfxT(3136,t,.5,"sine",.1);return}
 if(n=="buzz"){[0,.3,.6].forEach(function(d){sfxT(440,t+d,.2,"square",.16)});return}
 if(n=="chime"){[660,880,1100].forEach(function(f,i){sfxT(f,t+i*.18,.9,"sine",.3)});return}}
var SFXN=[["bell3","🥊","Boxing bell (recording)"],["clack","🥊","Boxing 10-second clapper"],["gong","🧘","Yoga gong"],["beep","🏋️","Strength beep"],["tick","🏃","Cardio tick"],["ding","🍳","Cooking, cleaning and yard ding"],["buzz","🧺","Laundry buzzer"],["chime","📚","Study and reading chime"]];
function sfxTest(n){sfxLoad("bell");sfxLoad("bell1");setTimeout(function(){sfx(n)},n=="bell3"?400:0)}
function sfxToggle(){S.sfx=S.sfx===false;save();draw()}
var _say7=say;say=function(t){if(cur&&cur.id=="box"){setTimeout(function(){if(run&&voiceOn())_say7(t)},1700);return}
 var m=cur&&SFXMAP[cur.id];if(m&&cur.id!="yoga"&&String(t).indexOf("🔔")!=0)sfx(m);if(voiceOn()||String(t).indexOf("🔔")==0)_say7(t)};
var _done7=done;done=function(){var id=cur&&cur.id,m=id&&SFXMAP[id];_done7();if(id=="box")sfx("bell3");else if(m)sfx(m)};
var _sp7=settingsPage;settingsPage=function(){_sp7();var a=$id("app");if(!a)return;a.insertAdjacentHTML("beforeend",grp("Activity sounds",[li("🔊","Cue sounds",null,S.sfx===false?"Off":"On","sfxToggle()")].concat(SFXN.map(function(s){return li(s[1],s[2],null,"Play","sfxTest('"+s[0]+"')")})),"Each activity has its own sound: a boxing bell, a gong for yoga, a beep for strength, a tick for cardio, a ding for cooking and chores, a buzzer for laundry and a chime for focus work.")+'<div style="height:90px"></div>')};
var _ab7=aboutPage;aboutPage=function(){_ab7();var a=$id("app");if(!a)return;var seen={},ev=Object.keys(SRC).map(function(k){return SRC[k]}).filter(function(s){if(!s[2]||seen[s[2]])return false;seen[s[2]]=1;return true});
 a.insertAdjacentHTML("beforeend",grp("Evidence behind the tips",ev.map(function(s){return'<a class="li" href="'+esc(s[2])+'" target="_blank" rel="noopener"><span class="ltx"><span class="lt">'+esc(s[0])+'</span><small>'+esc(s[1]==="web"?"official page":s[1])+'</small></span><span class="chv" aria-hidden="true">↗</span></a>'}),"Tips marked “No source yet” are general guidance. Ponumika does not claim a study for them.")+
 grp("Music and sound credits",[
  '<div class="li" style="cursor:default"><span class="ltx"><span class="lt">Jamendo artists</span><small>Most activity playlists are Creative Commons tracks from Jamendo. Each track lists its artist and licence in the Music list.</small></span></div>',
  '<div class="li" style="cursor:default"><span class="ltx"><span class="lt">78 rpm and Musopen recordings</span><small>Pre-1926 78 rpm records and Musopen recordings, public domain, via the Internet Archive.</small></span></div>',
  '<div class="li" style="cursor:default"><span class="ltx"><span class="lt">Kevin MacLeod (incompetech.com)</span><small>CC BY 4.0: Off to Osaka, Gymnopédie No. 1, Canon in D.</small></span></div>',
  '<div class="li" style="cursor:default"><span class="ltx"><span class="lt">Boxing bell recording</span><small>Wikimedia Commons “Dingdingding.wav”, CC0.</small></span></div>',
  '<div class="li" style="cursor:default"><span class="ltx"><span class="lt">Classical recordings and audiobooks</span><small>Public-domain recordings (Musopen, Internet Archive) and LibriVox volunteers.</small></span></div>'])+'<div style="height:90px"></div>')};

/* ---- boxing ---- */
var BXS=[{k:"rope",n:"Jump rope",e:"➰",f:["Easy bounce: light hops on the balls of your feet, wrists turning the rope.","Speed up: quick small hops, relaxed shoulders.","Switch steps: alternate feet like jogging in place.","Boxer skip: stay light and keep the rope close to the floor."]},
 {k:"shadow",n:"Shadow boxing",e:"👤",f:["Jab only. Snap it out and back to your chin.","Jab, cross. Turn your hips with the cross.","Jab, cross, hook. Keep your back hand guarding your chin.","Add head movement: slip left and right between combinations.","Free round: move, mix punches and stay balanced."]},
 {k:"heavy",n:"Heavy bag",e:"🥊",f:["Jab and cross with full hip rotation.","Jab, cross, lead hook.","Body shots: bend your knees and hook to the body.","Move around the bag, then punch. Never plant flat-footed.","Power round: fewer, harder punches, back to guard every time.","Speed round: quick light combinations.","Jab, cross, hook, cross.","Finish strong: steady pace, hands up."]},
 {k:"speed",n:"Speed bag",e:"🎯",f:["Find the rhythm: front, back, back. Keep your elbows up.","Smooth circles with loose shoulders."]},
 {k:"abs",n:"Ab work",e:"💪",f:["Crunches or sit-ups at a steady pace. Breathe out as you rise.","Plank hold, then leg raises with your lower back pressed down."]}];
var BXR=[{id:"pro",n:"Pro Workout",s:[4,4,8,2,2]},{id:"semi",n:"Semi-Pro Workout",s:[2,2,4,1,1]}];
function bxR(){return BXR.find(function(r){return r.id==S.bx.r})||BXR[0]}
function bxRounds(r){return r.s.reduce(function(a,b){return a+b},0)}
function bxMinOf(r){var n=bxRounds(r);return Math.round((n*S.bx.rt+(n-1)*S.bx.rs)/60)}
function bxSteps(){var r=bxR(),N=bxRounds(r),out=[],t=0,g=0;
 r.s.forEach(function(cnt,si){for(var k=0;k<cnt;k++){g++;var S0=BXS[si];out.push({type:"work",t0:t,dur:S.bx.rt,si:si,n:S0.n,rd:k+1,rds:cnt,g:g,G:N,f:S0.f[k%S0.f.length]});t+=S.bx.rt;
  if(g<N){var nx=k+1<cnt?{n:S0.n,rd:k+2,rds:cnt}:{n:BXS[si+1].n,rd:1,rds:r.s[si+1]};out.push({type:"rest",t0:t,dur:S.bx.rs,si:si,n:"Rest",nx:nx,g:g,G:N});t+=S.bx.rs}}});
 return out}
function bxCues(st){return st.map(function(s){return{t:s.t0,k:"round",x:s.type=="work"?s.n+", round "+s.g+" of "+s.G+". "+s.f:"Rest. Next up: "+s.nx.n+", round "+s.nx.rd+" of "+s.nx.rds+".",s:null,skip:false,d:0}})}
function boxGo(g0){var st=bxSteps();sel.open=false;sel.min=Math.max(1,bxMinOf(bxR()));sfxCtx();sfxLoad("bell");sfxLoad("bell1");g0();if(!run)return;var l=st[st.length-1];run.tot=l.t0+l.dur;run.bs=st;run.cues=bxCues(st);run.bi=-1;run.b10={};afterGo();view()}
var _go7=go;go=function(){if(cur.id=="box")return boxGo(_go7);_go7();afterGo()};
function bView(){PAGE="run";noTb();$('<div class="nav"><span class="nl"><button class="ib" aria-label="Back (pauses)" onclick="backRun()">‹</button></span><b class="nt2">'+cur.e+' '+esc(cur.n)+'</b><span class="nr"><span class="big sm" id="tm" style="margin:0;font-size:18px"></span></span></div><div class="pb"><i id="pg"></i></div><div class="card" style="padding:14px;text-align:center"><small id="bsec"></small><div style="font-size:20px;margin-top:4px" id="bst"></div><div class="big" id="bhd" style="font-size:72px;line-height:1.1"></div><small id="bov"></small></div><div class="card" id="cue" style="font-size:15px;line-height:1.45"></div><h3 class="gh">Up next</h3><div class="list" id="bnx"></div><div class="row" style="margin-top:14px"><button onclick="bSkip(-1)">‹ Back</button><button onclick="pause()" id="pz">'+(run.paused?"Resume":"Pause")+'</button><button onclick="bSkip(1)">Next ›</button></div><div class="row"><button onclick="done()">Finish</button></div><div style="height:130px"></div>');run.bi=-1;bUpd()}
function bUpd(){var r=run,st=r.bs,e=$id;if(!st||!e("bhd"))return;var i=0;while(i<st.length-1&&r.el>=st[i+1].t0)i++;var s=st[i];
 if(i!=r.bi){r.bi=i;var w=s.type=="work";e("bsec").textContent=w?s.n.toUpperCase()+" · ROUND "+s.rd+" OF "+s.rds:"REST";e("bst").innerHTML=w?'<b style="color:var(--warm)">Work</b>':'<b style="color:var(--mut)">Rest · next: '+esc(s.nx.n)+'</b>';
  e("cue").textContent=w?s.f:"Breathe, shake out your hands and sip some water. Next: "+s.nx.n+", round "+s.nx.rd+" of "+s.nx.rds+".";
  e("bnx").innerHTML=st.slice(i+1,i+3).map(function(n){return'<div class="li"><span class="ltx"><span class="lt">'+esc(n.type=="work"?n.n+" · round "+n.rd+" of "+n.rds:"Rest")+'</span><small>'+fmt(n.dur)+'</small></span></div>'}).join("")||'<div class="li"><span class="ltx"><small>Last round</small></span></div>';
  sfx(w?"bell3":"bell1")}
 var left=Math.max(0,s.t0+s.dur-r.el);e("bhd").textContent=fmt(left);e("bov").textContent="Round "+s.g+" of "+s.G+" overall";e("tm").textContent=fmt(r.tot-r.el);e("pg").style.width=Math.min(100,r.el/r.tot*100)+"%";
 if(s.type=="work"&&left<=10&&left>0&&s.dur>=30&&!r.b10[i]){r.b10[i]=1;sfx("clack")}mpUpd()}
function bSkip(d){var st=run.bs,i=Math.max(0,run.bi+d);if(i>=st.length)return done();if(d<0&&run.el-st[run.bi].t0>3)i=run.bi;run.el=st[i].t0;run.cues.forEach(function(q){q.d=q.t<run.el?1:0});bUpd()}
var _view7=view;view=function(){if(cur.id=="box"&&run&&run.bs){bView();return}_view7()};
var _upd7=upd;upd=function(){if(cur.id=="box"&&run&&run.bs){bUpd();return}_upd7()};
function bxInfo(id){var r=BXR.find(function(x){return x.id==id}),n=bxRounds(r);return n+" rounds · "+Math.round((n*S.bx.rt+(n-1)*S.bx.rs)/60)+" min · "+r.s.join("/")}
function mmLabel(s){return s>=60?s/60+" min":s+" sec"}
function boxBody(){var r=bxR();
 return grp("Workout",[li("🥊","Routine",esc(bxInfo(r.id)),esc(r.n),"bxSheet('r')"),li("⏱","Round time",null,mmLabel(S.bx.rt),"bxSheet('t')"),li("⏸","Rest between rounds",null,mmLabel(S.bx.rs),"bxSheet('s')")],"The round counts of Pro Workout and Semi-Pro Workout are the structure you set. The drills inside each round are standard gym practice, not from a trial.")+
 grp("Sections",BXS.map(function(s,i){return'<div class="li" style="cursor:default"><span class="lic" aria-hidden="true">'+s.e+'</span><span class="ltx"><span class="lt">'+esc(s.n)+'</span><small>'+r.s[i]+(r.s[i]==1?" round":" rounds")+'</small></span></div>'}))}
function bxSheet(k){var h,o;
 if(k=="r"){h="Routine";o=BXR.map(function(r){return opt(esc(r.n),S.bx.r==r.id,"bxSet('r','"+r.id+"')",esc(bxInfo(r.id)))})}
 else if(k=="t"){h="Round time";o=[120,180].map(function(v){return opt(v/60+" minutes",S.bx.rt==v,"bxSet('t',"+v+")",v==180?"Standard pro round (default)":"Shorter rounds")})}
 else{h="Rest between rounds";o=[30,60].map(function(v){return opt(v==60?"1 minute":"30 seconds",S.bx.rs==v,"bxSet('s',"+v+")",v==60?"Default":"Shorter rest, harder conditioning")})}
 sheet(shHead(h)+'<div class="list" role="radiogroup">'+o.join("")+'</div>',function(){bxSheet(k)})}
function bxSet(k,v){if(k=="r")S.bx.r=v;if(k=="t")S.bx.rt=v;if(k=="s")S.bx.rs=v;save();closeSheet();draw()}

/* ===== Ponumika V5 · buddy: xkcd-style stick figures, pose-keyframed per activity ===== */
var BDK={},BDI="#2b3a42";
function bdn(v){return String(v).replace(/[^\w]/g,function(c){return c=="-"?"m":c=="."?"p":"_"})}
function bdh(s){var h=5381,i;for(i=0;i<s.length;i++)h=((h<<5)+h+s.charCodeAt(i))|0;return(h>>>0).toString(36)}
var BDT={rs:function(v){return"transform:"+v},r:function(v){return"transform:rotate("+v+"deg)"},y:function(v){return"transform:translateY("+v+"px)"},x:function(v){return"transform:translateX("+v+"px)"},s:function(v){return"transform:scale("+v+")"},sx:function(v){return"transform:scaleX("+v+")"},t:function(v){return typeof v=="string"?"transform:translate("+v+")":"transform:translate("+v[0]+"px,"+v[1]+"px)"},o:function(v){return"opacity:"+v}};
/* two-value alternating animation (props, sparkles) */
function bdk(kind,a,b){var n="k"+kind+bdn(a)+"_"+bdn(b);if(!BDK[n])BDK[n]="@keyframes "+n+"{from{"+BDT[kind](a)+"}to{"+BDT[kind](b)+"}}";return n}
function AN(kind,a,b,dur,delay,org,lin){return"transform-origin:"+(org||"0px 0px")+";animation:"+bdk(kind,a,b)+" "+dur+"s "+(lin?"linear infinite":"ease-in-out infinite alternate")+";animation-delay:-"+(delay||0)+"s;"}
/* multi-stop looping animation: vals[0] is the first and last pose */
function ANK(kind,vals,dur,org,lin,pc){var n="q"+bdh(kind+JSON.stringify(vals)+(pc?JSON.stringify(pc):"")),N=vals.length-1;
 if(!BDK[n])BDK[n]="@keyframes "+n+"{"+vals.map(function(v,i){return(pc?pc[i]:Math.round(i/N*1000)/10)+"%{"+BDT[kind](v)+"}"}).join("")+"}";
 return"transform-origin:"+(org||"0px 0px")+";animation:"+n+" "+dur+"s "+(lin?"linear":"ease-in-out")+" infinite;"}
function ANP(kind,pairs,dur,org,lin){var tf=lin===true?"linear":(typeof lin=="string"?lin:"ease-in-out");var n="p"+bdh(kind+JSON.stringify(pairs));if(!BDK[n])BDK[n]="@keyframes "+n+"{"+pairs.map(function(q){return q[0]+"%{"+BDT[kind](q[1])+(q[2]?";animation-timing-function:"+q[2]:"")+"}"}).join("")+"}";return"transform-origin:"+(org||"0px 0px")+";animation:"+n+" "+dur+"s "+tf+" infinite;"}
function bdWrap(v){return v.concat([v[0]])}
/* a value for a joint: number, old [base,[from,to,dur,delay]] form, or {v,d,lin} */
function bdJ(v,org){if(v==null)return"";if(typeof v=="number")return v?"transform-origin:"+org+";transform:rotate("+v+"deg);":"";
 if(v.v)return ANK("r",v.v,v.d,org,v.lin,v.p);
 var a=v[1];return(v[0]?"transform:rotate("+v[0]+"deg);":"")+(a?AN("r",a[0],a[1],a[2],a[3],org):"")}
function bdSegm(cx,cy,len,v,child){return'<g style="'+bdJ(v,cx+"px "+cy+"px")+'"><line x1="'+cx+'" y1="'+cy+'" x2="'+cx+'" y2="'+(cy+len)+'"/>'+(child||"")+'</g>'}
function bdLimb(s,k,sx,sy,l1,l2,hp){return bdSegm(sx,sy,l1,s[k[0]],bdSegm(sx,sy+l1,l2,s[k[1]],hp))}
/* two-bone inverse kinematics. Angles follow the figure's convention: rotate(theta) applied to a limb hanging straight down. */
function bdAng(vx,vy){return Math.atan2(-vx,vy)*180/Math.PI}
function bdWr(x){return((x+540)%360)-180}
function ik2(hx,hy,fx,fy,l1,l2,px,py){var dx=fx-hx,dy=fy-hy,d=Math.max(.5,Math.min(Math.sqrt(dx*dx+dy*dy),l1+l2-.01)),b=Math.atan2(dy,dx),a=Math.acos(Math.max(-1,Math.min(1,(l1*l1+d*d-l2*l2)/(2*l1*d)))),o1=b+a,o2=b-a,
 s1=Math.cos(o1)*px+Math.sin(o1)*py,s2=Math.cos(o2)*px+Math.sin(o2)*py,th=s1>=s2?o1:o2,kx=hx+l1*Math.cos(th),ky=hy+l1*Math.sin(th),t2=Math.atan2(fy-ky,fx-kx);
 var A=bdAng(Math.cos(th),Math.sin(th)),B=bdAng(Math.cos(t2),Math.sin(t2));return[A,bdWr(B-A)]}
/* leg: hip is (80,80) in body space; foot target in body space; knee leans toward (px,py) */
function leg(fx,fy,px,py){return ik2(80,80,fx,fy,20,20,px==null?1:px,py==null?-.3:py)}
/* arm: torso leaned by ub (degrees), hand target in body space; elbow leans toward (px,py) */
function arm(ub,hx,hy,px,py){var u=ub*Math.PI/180,sx=80+30*Math.sin(u),sy=80-30*Math.cos(u),r=ik2(sx,sy,hx,hy,16,15,px==null?0:px,py==null?1:py);return[bdWr(r[0]-ub),r[1]]}
var PD={aL:10,aR:-10,fL:0,fR:0,lL:6,lR:-6,sL:0,sR:0,ub:0,hd:0,bx:0,by:0};
function mir(p){var q={},k;for(k in p)q[k]=p[k];[["aL","aR"],["fL","fR"],["lL","lR"],["sL","sR"]].forEach(function(x){q[x[0]]=p[x[1]];q[x[1]]=p[x[0]]});return q}
/* poses (equal time steps, looping) -> spec fields with keyframed joints */
function PK(poses,dur,lin,pc){var s={},keys=Object.keys(PD),any=false;
 keys.forEach(function(k){var v=poses.map(function(p){return p[k]==null?PD[k]:p[k]}),same=v.every(function(x){return x==v[0]});s[k]=same?v[0]:{v:bdWrap(v),d:dur,lin:lin,p:pc}});
 var bx=s.bx,by=s.by;if(typeof bx=="number"&&typeof by=="number"){s.dy=by;s.dx=bx;s.bt=null}else{s.bt={v:bdWrap(poses.map(function(p){return[p.bx||0,p.by||0]})),d:dur,lin:lin,p:pc}}
 return s}
function sx(vals){return bdWrap(vals)}
function bdLift(h){return h}
function bdTint(h){var m=/^#?([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$/i.exec(h);if(!m)return"#9ab";var f=function(v){return Math.round(parseInt(v,16)*.55+255*.45)};return"#"+[m[1],m[2],m[3]].map(function(v){return("0"+f(v).toString(16)).slice(-2)}).join("")}
function bdFig(s,col){
 var T=BDI,face=s.face||"",fw=face=="fwd",ey=fw?'<circle cx="84" cy="26" r="1.8" stroke="none" fill="'+T+'"/><circle cx="91" cy="26" r="1.8" stroke="none" fill="'+T+'"/>':face=="sleep"||face=="calm"?'<path d="M72 27q3 2.6 6 0M82 27q3 2.6 6 0" fill="none" stroke="'+T+'" stroke-width="1.6" stroke-linecap="round"/>':'<circle cx="75" cy="26" r="1.7" stroke="none" fill="'+T+'" style="transform-origin:75px 26px;animation:bdblink 4s infinite"/><circle cx="85" cy="26" r="1.7" stroke="none" fill="'+T+'" style="transform-origin:85px 26px;animation:bdblink 4s infinite"/>',
 mo=fw?'<path d="M82 32q5 4.5 10 0" fill="none" stroke-width="1.7" stroke-linecap="round"/>':face=="sleep"?'<path d="M77 33h6" stroke-width="1.6"/>':face=="focus"?'<path d="M76.5 32.5q3.5 2.6 7 0" fill="none" stroke-width="1.6" stroke-linecap="round"/><path d="M71.5 21.2h6M82.5 21.2h6" stroke-width="1.5" stroke-linecap="round"/>':'<path d="M74.5 31.5q5.5 5.5 11 0" fill="none" stroke-width="1.7" stroke-linecap="round"/>',
 hs=s.hd!=null?bdJ(s.hd,"80px 40px"):(s.head?AN("r",s.head[0],s.head[1],s.head[2],s.head[3],"80px 40px"):""),
 head='<g style="'+hs+'"><circle cx="80" cy="28" r="12.5" fill="#fff" stroke="'+T+'" stroke-width="2.6"/>'+'<g style="'+(s.fv||"")+'">'+(BDNF?"":ey+mo)+'</g>'+(s.hat||"")+'</g>',
 ub0=s.ub!=null?bdJ(s.ub,"80px 80px"):"",
 up='<g style="'+ub0+'"><g style="'+(s.br?AN("s",s.br[0],s.br[1],s.br[2],0,"80px 80px"):"")+'"><line x1="80" y1="40.5" x2="80" y2="80"/>'+bdLimb(s,["aL","fL"],80,50,16,15,s.hL)+bdLimb(s,["aR","fR"],80,50,16,15,s.hR)+head+'</g></g>',
 lg=s.nolegs?"":bdLimb(s,["lL","sL"],80,80,20,20)+bdLimb(s,["lR","sR"],80,80,20,20),
 bob=s.bt?ANK("t",s.bt.v,s.bt.d,"0px 0px",s.bt.lin,s.bt.p):(s.bob?AN("y",0,s.bob[0],s.bob[1],0):""),
 body='<g transform="translate('+(s.dx||0)+' '+(s.dy||0)+')'+(s.sc?' translate(80 80) scale('+s.sc+') translate(-80 -80)':'')+'"><g style="'+bob+'">'+(s.fl?'<g transform="rotate('+s.fl+' 80 80)">':'<g>')+lg+up+'</g></g></g>';
 return'<defs><filter id="bdwob" x="-5%" y="-5%" width="110%" height="110%"><feTurbulence type="fractalNoise" baseFrequency=".035" numOctaves="2" seed="7" result="n"/><feDisplacementMap in="SourceGraphic" in2="n" scale="2.4"/></filter></defs><g filter="url(#bdwob)" fill="none" stroke="'+T+'" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round">'+(s.bg||"")+body+(s.fg||"")+'</g>'}
function bdGlove(c){return'<circle cx="80" cy="82" r="6" fill="'+c+'" stroke="'+BDI+'" stroke-width="1.8"/>'}
function bdDb(c){return'<g stroke-width="2.1"><line x1="73" y1="82" x2="87" y2="82"/><rect x="70" y="77" width="5" height="10" rx="1.5" fill="'+c+'" stroke-width="1.5"/><rect x="85" y="77" width="5" height="10" rx="1.5" fill="'+c+'" stroke-width="1.5"/></g>'}
function bdGround(dur,col){return'<g style="'+AN("x",0,-24,dur,0,"0px 0px",1)+'" stroke="'+col+'" stroke-width="2.1" opacity=".55"><path d="M0 123h14M28 123h14M56 123h14M84 123h14M112 123h14M140 123h14M168 123h14"/></g>'}
function bdSpark(x,y,d,c){return'<path d="M'+x+' '+(y-5)+'v10M'+(x-5)+' '+y+'h10" stroke="'+c+'" stroke-width="1.6" style="'+AN("o",0,1,1.2,d,x+"px "+y+"px")+'"/>'}
function bdFloor(y){return'<path d="M10 '+y+'h140" stroke-width="1.6" opacity=".5"/>'}
/* a held tool that slides with the hands: sweep poses for clean and yard */
function bdSweep(m,ub,hy,dur,legs){var P=[],i,x=[-m,m];for(i=0;i<2;i++){var a=arm(ub,100+x[i],hy,0,1),l=legs?legs[i]:{};P.push({ub:ub,aL:a[0],fL:a[1],aR:a[0],fR:a[1],lL:l.l||6,lR:l.r||-6,sL:l.sl||0,sR:l.sr||0})}return PK(P,dur)}
/* two hands stay on a slanted handle (95,62)->(108,116) that slides sideways by +/-m; sg gives the direction of the first stroke */
function bdTool(m,ub,yU,yL,dur,legs,sg){var P=[],i;for(i=0;i<2;i++){var dx=(i?m:-m)*sg,hx=function(y){return 105+(y-62)*13/54+dx},a=arm(ub,hx(yU),yU,0,1),b=arm(ub,hx(yL),yL,0,1),l=legs?legs[i]:{};P.push({ub:ub,aL:a[0],fL:a[1],aR:b[0],fR:b[1],lL:l.l||6,lR:l.r||-6,sL:l.sl||0,sR:l.sr||0})}return PK(P,dur)}
var BUD={
str:function(c){var P=[{aL:6,fL:-4,aR:-6,fR:-4},{aL:6,fL:-75,aR:-6,fR:-75},{aL:6,fL:-148,aR:-6,fR:-148},{aL:6,fL:-75,aR:-6,fR:-75}];
 var s=PK(P,2.4);s.hL=bdDb(c);s.hR=bdDb(c);s.face="open";s.bg='<rect x="24" y="119" width="112" height="4" rx="2" fill="'+c+'" stroke-width="1.5"/>';
 var dr=function(x,y,d){return'<g transform="translate('+x+' '+y+')"><path d="M0 -4Q3.2 1 0 3.4Q-3.2 1 0 -4z" fill="#8fd6ff" stroke="#3b9ad6" stroke-width="1" style="'+ANP("rs",[[0,"translate(0px,0px) scale(.6);opacity:0"],[15,"translate(0px,3px) scale(1);opacity:1"],[80,"translate(1px,17px) scale(1);opacity:.9"],[100,"translate(1px,22px) scale(.8);opacity:0"]],1.8,"0px 0px",true)+'animation-delay:-'+d+'s"/></g>'};
 s.fg=dr(64,22,0)+dr(97,18,.6)+dr(99,30,1.2);return s},
run:function(c){var A={aL:34,fL:-95,aR:-60,fR:-85,lL:-42,sL:12,lR:28,sR:75,ub:11,by:0},B={aL:-6,fL:-95,aR:-12,fR:-95,lL:-6,sL:8,lR:-58,sR:105,ub:11,by:-5};
 var s=PK([A,B,mir(A),mir(B)],.72,1);s.face="open";s.bg=bdGround(.5,c)+'<g stroke="'+c+'" stroke-width="2" style="'+AN("x",0,-10,.35,0,"0px 0px",1)+'" opacity=".6"><path d="M16 50h18M10 66h22M20 82h16"/></g>';return s},
walk:function(c){var A={aL:22,fL:-8,aR:-26,fR:-20,lL:-24,sL:3,lR:20,sR:22,ub:2,by:0},B={aL:0,fL:-8,aR:0,fR:-10,lL:-3,sL:2,lR:-16,sR:40,ub:2,by:-2};
 var s=PK([A,B,mir(A),mir(B)],1.5,1);s.bg=bdGround(1.6,c)+'<circle cx="132" cy="22" r="9" fill="#ffd27a" stroke="none" style="'+AN("s",.92,1.08,2,0,"132px 22px")+'"/>';return s},
cyc:function(c){var P=[],i,ub=30,bb=[82,100],hb=[110,72],ar=arm(ub,hb[0],hb[1]-6,0,1);
 for(i=0;i<8;i++){var p=(i*45-90)*Math.PI/180,r=leg(bb[0]+10*Math.cos(p),bb[1]+10*Math.sin(p),1,-.4),l=leg(bb[0]+10*Math.cos(p+Math.PI),bb[1]+10*Math.sin(p+Math.PI),1,-.4);P.push({lR:r[0],sR:r[1],lL:l[0],sL:l[1],ub:ub,aL:ar[0],fL:ar[1],aR:ar[0],fR:ar[1],by:(i%2?-.6:0)})}
 var s=PK(P,1.2,1),w=function(x){return'<g style="'+AN("r",0,360,.7,0,x+"px 106px",1)+'"><circle cx="'+x+'" cy="106" r="20" stroke="'+c+'" stroke-width="2.4"/><path d="M'+x+' 86v40M'+(x-20)+' 106h40M'+(x-14)+' 92l28 28M'+(x+14)+' 92l-28 28" stroke-width="1"/><circle cx="'+x+'" cy="106" r="2.4" fill="#fff" stroke-width="1.5"/></g>'};
 s.dy=6;s.bg=w(52)+w(118)+'<g stroke-width="2.4"><path d="M52 106H82M52 106L74 86M82 106L74 86M74 86L112 82M82 106L112 82M112 82L118 106M112 82L114 72M109 72h9M64 83h17" /></g><circle cx="82" cy="106" r="5" stroke-width="1.6"/><g style="'+AN("r",0,360,1.2,0,"82px 106px",1)+'"><path d="M82 96v20" stroke-width="2.2"/><rect x="78" y="94" width="8" height="3" fill="#fff" stroke-width="1.4"/><rect x="78" y="115" width="8" height="3" fill="#fff" stroke-width="1.4"/></g>'+bdGround(.5,c);return s},
row:function(c){var dy=26,pl=[112,102],ik=function(bx,ub,hx,hy){var l=leg(pl[0]-bx,pl[1]-dy,0,-1),a=arm(ub,hx-bx,hy-dy,0,1);return{bx:bx,ub:ub,lL:l[0],sL:l[1],lR:l[0],sR:l[1],aL:a[0],fL:a[1],aR:a[0],fR:a[1]}},
 /* 20 strokes/min = 3.0 s per stroke; drive about 1.0 s (33%), recovery about 2.0 s (67%): the 1:2 drive:recovery ratio coaches teach. Drive = legs, body, arms; recovery = arms, body, legs */
 /* bx limits the hip so the thigh never swings past the torso: thigh angle stays at or ahead of the trunk lean */
 K=[[0,8,26,134,88],[11,0,24,122,88],[22,-8,-2,100,88],[33,-8,-18,86,88],[41,-7,-12,98,88],[58,3,20,120,88],[82,7,26,131,88],[94,8,26,134,88]],
 P=K.map(function(k){return ik(k[1],k[2],k[3],k[4])}),pc=K.map(function(k){return k[0]}).concat([100]),hxs=K.map(function(k){return k[3]}),
 s=PK(P,3,1,pc),lab=function(t1,t2,a,b){return'<g style="'+ANP("o",[[0,0],[a-.01,0],[a,1],[b,1],[b+.01,0],[100,0]],3,"0px 0px",true)+'"><text x="6" y="13" font-size="11" font-weight="700" fill="'+BDI+'" stroke="none">'+t1+'</text><text x="6" y="24" font-size="8" fill="'+BDI+'" stroke="none" opacity=".8">'+t2+'</text></g>'};
 s.dy=dy;s.face="fwd";s.bg='<path d="M24 114h116" stroke-width="2"/><path d="M110 98v16" stroke-width="2.4"/><circle cx="146" cy="98" r="12" stroke="'+c+'" stroke-width="2.2" fill="'+c+'" fill-opacity=".35" style="'+ANK("r",[0,420,720],3,"146px 98px",1,[0,33,100])+'"/><line x1="146" y1="88" x2="86" y2="88" stroke-width="1.4" style="'+ANK("sx",bdWrap(hxs.map(function(x){return(146-x)/60})),3,"146px 88px",1,pc)+'"/>';
 s.fg='<rect x="62" y="108" width="30" height="4" rx="2" fill="'+c+'" stroke-width="1.5" style="'+ANK("x",bdWrap(K.map(function(k){return k[1]})),3,"0px 0px",1,pc)+'"/>'+
  '<g font-family="Comic Sans MS,Chalkboard SE,Segoe Print,cursive">'+lab("Catch","legs ready, arms straight",0,3)+lab("Drive","legs → body → arms",3,31)+lab("Finish","hands to ribs, legs flat",31,42)+lab("Recovery","arms → body → legs",42,93)+lab("Catch","legs ready, arms straight",93,99.9)+'<text x="6" y="36" font-size="7" fill="'+BDI+'" stroke="none" opacity=".65">20 strokes/min · drive : recovery ≈ 1 : 2</text></g>';return s},
swim:function(c){var T=[[0,10,-5],[12,38,47],[28,80,70],[44,130,45],[54,165,8],[62,205,10],[70,255,10],[78,285,65],[86,325,60],[94,352,15],[100,370,-5]],
 /* front crawl: bent-elbow pull, high-elbow recovery, breathing every 3rd stroke, alternating sides. 2.4 s per arm stroke, 7.2 s loop = 6 arm strokes */
 f=function(t){var k=Math.floor(t/2.4),p=(t/2.4-k)*100,i=0;while(i<T.length-2&&p>T[i+1][0])i++;var a=T[i],b=T[i+1],u=(p-a[0])/(b[0]-a[0]);return[a[1]+(b[1]-a[1])*u+360*k,a[2]+(b[2]-a[2])*u]},
 tr=function(t,a,b){return t<a-.25||t>b+.25?0:t<a?(t-(a-.25))/.25:t>b?1-(t-b)/.25:1},
 AL=[],FL=[],AR=[],FR=[],HD=[],FV=[],i,t,l,r;
 for(i=0;i<=72;i++){t=i/10;l=f(t);r=f(t-1.2);AL.push(Math.round((l[0]+180)*10)/10);FL.push(Math.round(l[1]*10)/10);AR.push(Math.round((r[0]+180)*10)/10);FR.push(Math.round(r[1]*10)/10);
  HD.push(Math.round(-36*Math.max(tr(t,1.4,2.15),tr(t,5.0,5.75))*10)/10);FV.push(Math.round((1-tr(t,5.0,5.75))*100)/100)}
 var s={fl:90,dy:10,dx:-12,sc:1.35,face:"open",aL:{v:AL,d:7.2,lin:1},fL:{v:FL,d:7.2,lin:1},aR:{v:AR,d:7.2,lin:1},fR:{v:FR,d:7.2,lin:1},lL:{v:[-12,12,-12],d:.4,lin:1},lR:{v:[12,-12,12],d:.4,lin:1},hd:{v:HD,d:7.2,lin:1},ub:0};
 s.fv=ANK("o",FV,7.2,"80px 28px",1);
 s.hat='<path d="M67.5 26a12.5 12.5 0 0 1 25 0z" fill="'+c+'" stroke-width="1.8"/>';
 s.fg='<g stroke="none"><rect x="0" y="80" width="160" height="48" fill="'+c+'" opacity=".4"/></g><g style="'+AN("x",0,-20,1.6,0,"0px 0px",1)+'" fill="none" stroke="'+BDI+'" stroke-width="1.8" opacity=".6"><path d="M-20 80q10-6 20 0t20 0 20 0 20 0 20 0 20 0 20 0 20 0 20 0"/></g><g font-family="Comic Sans MS,Chalkboard SE,Segoe Print,cursive" font-size="8" fill="'+BDI+'" stroke="none" opacity=".75"><text x="6" y="14">front crawl</text><text x="6" y="24">breathe every 3rd stroke, alternating sides</text></g>';return s},
ell:function(c){var P=[],i,F=[],piv=[104,44],L=28,BP=[126,119],ba=[],bs=[],hnd=[],hl=[];
 for(i=0;i<8;i++){var p=i*45*Math.PI/180,fx=80+15*Math.cos(p),fy=117+4*Math.sin(p),gx=80+15*Math.cos(p+Math.PI),gy=117+4*Math.sin(p+Math.PI),r=leg(fx,fy,1,-.2),l=leg(gx,gy,1,-.2),tr=12*Math.cos(p),tl=-tr,ub=10,
  hR=[piv[0]-L*Math.sin(tr*Math.PI/180),piv[1]+L*Math.cos(tr*Math.PI/180)],hL=[piv[0]-L*Math.sin(tl*Math.PI/180),piv[1]+L*Math.cos(tl*Math.PI/180)],aR=arm(ub,hR[0],hR[1],.3,1),aL=arm(ub,hL[0],hL[1],.3,1);
  P.push({lR:r[0],sR:r[1],lL:l[0],sL:l[1],ub:ub,aR:aR[0],fR:aR[1],aL:aL[0],fL:aL[1],by:Math.abs(Math.sin(p))*-1.2});
  var b=function(x,y){var vx=x-BP[0],vy=y+3-BP[1];return[Math.round((Math.atan2(-vy,-vx)*180/Math.PI)*10)/10,Math.round(Math.sqrt(vx*vx+vy*vy)/50*100)/100]};
  ba.push(["rotate("+b(fx,fy)[0]+"deg) scaleX("+b(fx,fy)[1]+")","rotate("+b(gx,gy)[0]+"deg) scaleX("+b(gx,gy)[1]+")"]);hnd.push([tr,tl]);F.push([[fx-80,fy-117],[gx-80,gy-117]])}
 var s=PK(P,1.4,1),beam=function(k){return'<g transform="translate('+BP[0]+' '+BP[1]+')"><g style="'+ANK("rs",bdWrap(ba.map(function(x){return x[k]})),1.4,"0px 0px",1)+'"><line x1="0" y1="0" x2="-50" y2="0" stroke-width="3"/></g></g>'},pad=function(k){return'<g style="'+ANK("t",bdWrap(F.map(function(x){return x[k]})),1.4,"0px 0px",1)+'"><path d="M68 120h24" stroke="'+BDI+'" stroke-width="4"/></g>'},lev=function(k){return'<g style="'+ANK("r",bdWrap(hnd.map(function(x){return x[k]})),1.4,piv[0]+"px "+piv[1]+"px",1)+'"><line x1="'+piv[0]+'" y1="'+piv[1]+'" x2="'+piv[0]+'" y2="'+(piv[1]+L+3)+'" stroke-width="3"/></g>'};
 s.bg='<g stroke-width="2.2"><path d="M30 124H140" /><path d="M130 114L128 46M104 44L128 49"/><rect x="117" y="34" width="24" height="11" rx="2" fill="#fff"/></g><circle cx="128" cy="112" r="11" fill="'+c+'" fill-opacity=".45" stroke-width="2" style="'+AN("r",0,360,.6,0,"128px 112px",1)+'"/><path d="M128 101v22M117 112h22" stroke-width="1" style="'+AN("r",0,360,.6,0,"128px 112px",1)+'"/>'+beam(1)+beam(0)+pad(1)+pad(0)+lev(1)+lev(0);return s},
stairs:function(c){var A={aL:24,fL:-8,aR:-38,fR:-50,lL:-80,sL:88,lR:3,sR:0,ub:8,by:0},B={aL:6,fL:-10,aR:-14,fR:-30,lL:-34,sL:30,lR:14,sR:8,ub:8,by:-3};
 var s=PK([A,B,mir(A),mir(B)],1.3);s.face="open";s.bg='<g style="'+AN("t","0px,0px","-24px,24px",1.3,0,"0px 0px",1)+'" fill="#fff" stroke-width="2"><path d="M104 88h24v8h-24zM128 64h24v8h-24zM152 40h24v8h-24zM80 112h24v8H80zM56 136h24v8H56z"/></g>';return s},
box:function(c){var fa=[100,66],R=Math.PI/180,sh=function(bx,by,ub){return[80+bx+30*Math.sin(ub*R),by+80-30*Math.cos(ub*R)]},
 pose=function(q){var bx=q.bx,by=q.by,ub=q.ub,l=leg(fa[0]-bx,120-by,1,-.3),r=leg(fa[1]-bx,120-by-(q.ry||0),1,-.3),a=arm(ub,q.lh[0]-bx,q.lh[1]-by,.2,1),b=arm(ub,q.rh[0]-bx,q.rh[1]-by,0,1);return{bx:bx,by:by,ub:ub,lL:l[0],sL:l[1],lR:r[0],sR:r[1],aL:a[0],fL:a[1],aR:b[0],fR:b[1]}},
 mix=function(a,b,u){var m=function(x,y){return x+(y-x)*u};return{bx:m(a.bx,b.bx),by:m(a.by,b.by),ub:m(a.ub,b.ub),lh:[m(a.lh[0],b.lh[0]),m(a.lh[1],b.lh[1])],rh:[m(a.rh[0],b.rh[0]),m(a.rh[1],b.rh[1])],ry:m(a.ry||0,b.ry||0)}},
 /* straight punches: the fist travels in a straight line from the chin to full arm extension at shoulder height; the shoulder pushes forward (jab: lead-side step and lean; cross: rear hip and trunk rotate, rear heel lifts). The arm is straight at impact. */
 gl=[101,50],gr=[91,51],G0={bx:2,by:7,ub:5,lh:gl,rh:gr},G1={bx:2,by:9,ub:5,lh:gl,rh:gr},
 JL={bx:1,by:8,ub:3,lh:[99,51],rh:gr},JS=sh(5,7,8),J={bx:5,by:7,ub:8,lh:[JS[0]+30.4,JS[1]-5],rh:gr},
 CL={bx:0,by:8,ub:-4,lh:[100,51],rh:[87,52]},CS=sh(0,7,18),C={bx:0,by:7,ub:18,lh:[98,50],rh:[CS[0]+30.4,CS[1]-5],ry:3},
 Q=[[0,G0],[12.5,G1],[24.2,JL],[25.9,mix(JL,J,.33)],[27.5,mix(JL,J,.7)],[29.2,J],[30.8,J],[32.5,mix(J,G0,.45)],[34.8,mix(J,G0,.8)],[37.5,G0],[50,G1],[60.8,CL],[62.7,mix(CL,C,.33)],[64.7,mix(CL,C,.7)],[66.7,C],[68.3,C],[71,mix(C,G0,.4)],[74,mix(C,G0,.8)],[76.7,G0],[87.5,G1]],
 P=Q.map(function(q){return pose(q[1])}),pc=Q.map(function(q){return q[0]}).concat([100]),
 s=PK(P,2.4,1,pc),c1=29.2,c2=66.7,bagx=Math.round((JS[0]+30.4+8.5)*10)/10,bw=22,bc=bagx+bw/2,sw=function(c0,m){return[[c0,0,"linear"],[c0+3.5,-m*.33,"cubic-bezier(.2,.8,.4,1)"],[c0+9,-m],[c0+27,0]]};
 s.dy=0;s.hL=bdGlove(c);s.hR=bdGlove(c);s.face="fwd";
 s.bg='<g style="'+ANP("r",[[0,0]].concat(sw(c1,12),sw(c2,13),[[100,0]]),2.4,bc+"px 4px")+'"><line x1="'+bc+'" y1="4" x2="'+bc+'" y2="30"/><rect x="'+bagx+'" y="30" width="'+bw+'" height="56" rx="10" fill="'+c+'" fill-opacity=".6" stroke-width="2.2"/></g><path d="M0 -8l4 8 -8 -2 5 6 -5 6 8 -2 -4 8 -3 -7 -8 2 5 -6 -5 -6 8 2z" transform="translate('+(bagx+2)+' '+Math.round(JS[1]-5)+')" fill="#ffd27a" stroke="none" style="'+ANP("o",[[0,0],[c1-.5,0],[c1+.5,1],[c1+7,0],[c2-.5,0],[c2+.5,1],[c2+7,0],[100,0]],2.4,"0px 0px")+'"/>'+bdFloor(122)+'<text x="6" y="14" font-size="8" fill="'+BDI+'" stroke="none" opacity=".7" font-family="Comic Sans MS,Chalkboard SE,Segoe Print,cursive">orthodox stance · jab, then cross</text>';return s},
yoga:function(c){var PR=[arm(0,79,63,-1,.3),arm(0,81,63,1,.3)],M={aL:12,aR:-12},U={aL:140,aR:-140},F={ub:118,aL:242,aR:-118},T={aL:PR[0][0],fL:PR[0][1],aR:PR[1][0],fR:PR[1][1],lR:-76,sR:140,lL:2,hd:0},
 s=PK([M,U,F,U,T,T],11);s.face="calm";s.bg='<ellipse cx="80" cy="122" rx="52" ry="4.5" fill="'+c+'" fill-opacity=".5" stroke-width="1.5"/>'+bdSpark(30,50,0,c)+bdSpark(130,40,.6,c);return s},
clean:function(c){var s=bdTool(7,26,70,90,1.4,[{l:-8,r:10,sl:6,sr:0},{l:4,r:-10,sl:0,sr:8}],1);s.face="open";
 s.fg='<g style="'+ANK("x",sx([-7,7]),1.4,"0px 0px")+'"><line x1="95" y1="62" x2="108" y2="116" stroke="#9b7653" stroke-width="2.6"/><path d="M99 116h18l3 7h-24z" fill="'+c+'" stroke-width="1.8"/></g>';
 s.fg='<g transform="translate(10 0)">'+s.fg+'</g>';s.bg=bdFloor(123)+bdSpark(30,40,0,c)+bdSpark(128,56,.5,c)+bdSpark(40,92,.9,c);return s},
laundry:function(c){var ub=34,L=12,H=function(x,l){return arm(ub,x,78-l,0,1)},p=function(l){var a=H(104,l),b=H(116,l);return{ub:ub,aL:a[0],fL:a[1],aR:b[0],fR:b[1],lL:-4,lR:8}},
 /* both hands hold the shirt: it lifts off the table with the arms, pauses, and is set back down */
 pc=[0,30,45,75,100],P=[p(0),p(L),p(L),p(0)],s=PK(P,3.6,1,pc);s.face="open";
 s.bg='<g stroke-width="2.2"><path d="M86 84h66M92 84v36M146 84v36"/></g><g style="'+ANP("t",[[0,[0,0]],[30,[0,-L]],[45,[0,-L]],[75,[0,0]],[100,[0,0]]],3.6,"0px 0px",true)+'"><path d="M96 82l4-3h22l4 3-3 2H99z" fill="'+c+'" fill-opacity=".75" stroke-width="1.8"/></g>';return s},
yard:function(c){var s=bdTool(7,26,70,90,1.5,[{l:-8,r:10,sl:6,sr:0},{l:4,r:-10,sl:0,sr:8}],-1);s.face="open";
 s.fg='<g style="'+ANK("x",sx([7,-7]),1.5,"0px 0px")+'"><line x1="95" y1="62" x2="108" y2="116" stroke="#9b7653" stroke-width="2.6"/><path d="M100 116h20M102 116v7M108 116v7M114 116v7M120 116v7" stroke="'+BDI+'" stroke-width="1.8"/></g>';
 s.fg='<g transform="translate(10 0)">'+s.fg+'</g>';s.bg=bdFloor(123)+'<circle cx="30" cy="22" r="9" fill="#ffd27a" stroke="none" style="'+AN("s",.9,1.1,2,0,"30px 22px")+'"/><g fill="'+c+'" stroke="none"><path d="M120 30q5-8 10 0q-5 6-10 0" style="'+AN("t","0px,0px","-12px,70px",3,0,"0px 0px",1)+'"/><path d="M140 20q5-8 10 0q-5 6-10 0" style="'+AN("t","0px,0px","-16px,90px",3.8,1.4,"0px 0px",1)+'"/></g><ellipse cx="40" cy="120" rx="10" ry="3" fill="'+c+'" fill-opacity=".6" stroke="none"/>';return s},
drive:function(c){var C=[97,80],rx=4.5,ry=12,T=-14*Math.PI/180,pt=function(a){var x=rx*Math.cos(a),y=ry*Math.sin(a);return[C[0]+x*Math.cos(T)-y*Math.sin(T),C[1]+x*Math.sin(T)+y*Math.cos(T)]},
 D=[0,28,0,-28],P=D.map(function(d){var r=d*Math.PI/180,h1=pt(r),h2=pt(Math.PI+r),a1=arm(0,h1[0],h1[1]-30,0,1),a2=arm(0,h2[0],h2[1]-30,0,1);return{aL:a2[0],fL:a2[1],aR:a1[0],fR:a1[1],hd:d/9}}),s=PK(P,4.4),
 dots=bdWrap(D.map(function(d){var q=pt(-Math.PI/2+d*Math.PI/180);return[Math.round((q[0]-C[0])*10)/10,Math.round((q[1]-C[1])*10)/10]}));
 s.nolegs=1;s.dy=30;s.face="fwd";
 s.bg='<path d="M26 88L36 40H94L108 88z" fill="#eaf5fb" stroke-width="2.2"/><path d="M62 92V64q0-5 5-5" stroke-width="2.4"/><path d="M97 80L110 98" stroke-width="2.4"/><ellipse cx="97" cy="80" rx="4.5" ry="12" transform="rotate(-14 97 80)" fill="#fff" fill-opacity=".6" stroke-width="2.6"/><circle cx="97" cy="80" r="2" fill="'+BDI+'" stroke="none"/><circle cx="97" cy="80" r="1.8" fill="'+c+'" stroke-width="1" style="'+ANK("t",dots,4.4,"0px 0px")+'"/>'+bdGround(.4,c);
 var w=function(x){return'<circle cx="'+x+'" cy="109" r="15" fill="#fff" stroke-width="2.4"/><g style="'+AN("r",0,360,.45,0,x+"px 109px",1)+'"><path d="M'+x+' 98v22M'+(x-11)+' 109h22M'+(x-8)+' 101l16 16M'+(x+8)+' 101l-16 16" stroke-width="1.4"/></g><circle cx="'+x+'" cy="109" r="2.6" fill="'+c+'" stroke-width="1.4"/>'};
 s.fg='<path d="M14 118V96q0-8 10-8H108L146 92q8 2 8 10V118z" fill="'+c+'" stroke-width="2.4"/><path d="M104 90h8" stroke-width="2.4"/>'+w(40)+w(122);return s},
study:function(c){var ub=12,H=function(x,y){return arm(ub,x,y-20,0,1)},hl=H(86,86),R=[[95,86,12],[98,86,13],[95,86.4,12],[99,86,12],[96,86,3],[96,86,-3],[96,86,-3],[96,86,8],[94,86,12],[98,86,13],[95,86,12],[97,86,11]],
 P=R.map(function(r){var w=H(r[0],r[1]);return{ub:ub,aL:hl[0],fL:hl[1],aR:w[0],fR:w[1],hd:r[2],lL:-86,sL:88,lR:-90,sR:90}}),s=PK(P,15);
 s.dy=20;s.face="focus";s.hR='<line x1="80" y1="81" x2="76" y2="86" stroke="#e8a73c" stroke-width="2.2"/>';
 s.bg='<path d="M62 62q0-6 6-6M62 62V108M56 104H92M60 104V122M88 104V122" stroke-width="2.4"/><path d="M70 90H152M112 94V122M148 94V122" stroke-width="2.4"/><rect x="86" y="86" width="34" height="4" fill="#fff" stroke-width="1.4"/><path d="M92 87.5h22" stroke-width="1" opacity=".7" style="'+ANK("sx",[.05,1],15,"92px 87px",1)+'"/><rect x="124" y="80" width="22" height="10" rx="1.5" fill="'+c+'" fill-opacity=".5" stroke-width="1.5"/><circle cx="136" cy="48" r="16" fill="#ffd27a" fill-opacity=".45" stroke="none" style="'+AN("s",.85,1.1,3,0,"136px 48px")+'"/><path d="M134 80V62M134 62l-10-10" stroke-width="2"/>';
 s.nolegs=0;return s},
read:function(c){var ub=0,hl=arm(ub,67,70-20,-.6,1),H=[[92,71],[92,71],[94,70.5],[88,66],[80,63.5],[73,66],[66,70.5],[66,72],[80,73],[92,71]],HDs=[0,0,1,2,3,2,1,1,0,0],pc=[0,56,60,64,67,70,73,76,84,90,100],
 P=H.map(function(h,i){var a=arm(ub,h[0],h[1]-20,.6,1);return{aL:hl[0],fL:hl[1],aR:a[0],fR:a[1],hd:HDs[i]}}),s=PK(P,10,1,pc),pg=function(ty,sc,o){return"translateY("+ty+"px) scaleX("+sc+");opacity:"+o};
 s.nolegs=1;s.dy=20;s.face="calm";
 s.bg='<path d="M44 116V58q0-16 16-16h40q16 0 16 16v58z" fill="'+c+'" fill-opacity=".5" stroke-width="2.4"/><path d="M52 60q0-6 8-6h40q8 0 8 6" stroke-width="1.4" opacity=".6"/><path d="M48 102h64q6 0 6 6v8H42v-8q0-6 6-6z" fill="'+c+'" fill-opacity=".75" stroke-width="2.2"/><ellipse cx="136" cy="116" rx="12" ry="3" fill="'+c+'" fill-opacity=".4" stroke="none"/><path d="M130 116V76M130 76q-8 0-8 8" stroke-width="2"/><circle cx="130" cy="72" r="10" fill="#ffd27a" fill-opacity=".5" stroke="none" style="'+AN("s",.85,1.1,3,0,"130px 72px")+'"/>';
 s.fg='<path d="M66 70l14 4v14l-14-4z" fill="#fff" stroke-width="1.8"/><path d="M80 74l14-4v14l-14 4z" fill="#fff" stroke-width="1.8"/><g style="'+ANP("rs",[[0,pg(0,1,0)],[6,pg(0,1,1)],[60,pg(0,1,1)],[64,pg(-5,.5,1)],[67,pg(-7,0,1)],[70,pg(-5,-.5,1)],[73,pg(0,-1,1)],[92,pg(0,-1,1)],[100,pg(0,-1,0)]],10,"80px 80px",true)+'"><path d="M80 74l14-4v14l-14 4z" fill="#fff" stroke-width="1.8"/><path d="M84 77l7-2M84 81l7-2" stroke-width="1" opacity=".6"/></g><path d="M80 74v14" stroke-width="1.8"/><path d="M40 92q0-8 8-8h6v28h-14z M120 92q0-8-8-8h-6v28h14z" fill="'+c+'" fill-opacity=".85" stroke-width="2.2"/><path d="M75 101L65 112L67 124M67 124h-9M85 101L95 112L93 124M93 124h9" stroke-width="2.4"/><circle cx="92" cy="71" r="3.6" fill="#fff" stroke-width="1.8" style="'+ANP("t",[[0,[0,0]],[56,[0,0]],[60,[2,-.5]],[64,[-4,-5]],[67,[-12,-7.5]],[70,[-19,-5]],[73,[-26,-.5]],[76,[-26,1]],[84,[-12,2]],[90,[0,0]],[100,[0,0]]],10,"0px 0px",true)+'"/>';return s},
tasks:function(c){var ub=8,H=function(y){return arm(ub,108,y,0,1)},rest=arm(ub,100,86,.5,1),h=[H(54),H(54),H(64),H(64),H(74),H(74),rest],P=h.map(function(a,i){return{ub:ub,aR:a[0],fR:a[1],aL:12,fL:-10,hd:i%2?-3:2}}),
 ck=function(y,on){return'<path d="M104 '+y+'l4 4 8-9" stroke="#3fb67a" stroke-width="2.4" style="'+ANK("o",on,4.2,"0px 0px")+'"/>'},s=PK(P,4.2);
 s.face="";s.hR='<line x1="80" y1="81" x2="86" y2="76" stroke="#e8a73c" stroke-width="2.2"/>';
 s.bg='<rect x="96" y="38" width="46" height="52" rx="5" fill="#fff" stroke-width="2.2"/><rect x="111" y="33" width="16" height="9" rx="3" fill="'+c+'" fill-opacity=".6" stroke-width="1.8"/><path d="M120 56h16M120 66h16M120 76h16" stroke-width="1.4" opacity=".6"/><rect x="101" y="49" width="6" height="6" stroke-width="1.4"/><rect x="101" y="59" width="6" height="6" stroke-width="1.4"/><rect x="101" y="69" width="6" height="6" stroke-width="1.4"/>'+ck(53,sx([0,0,1,1,1,1,1]))+ck(63,sx([0,0,0,0,1,1,1]))+ck(73,sx([0,0,0,0,0,0,1]));return s},
med:function(c){var dy=28,a=arm(0,67,107-dy,-1,.3),b=arm(0,93,107-dy,1,.3),s={dy:dy,nolegs:1,br:[1,1.03,4],aL:a[0],fL:a[1],aR:b[0],fR:b[1],face:"calm",hd:{v:[0,2,0,-2,0],d:8}};
 /* easy pose (sukhasana), front view: thighs turn out to the sides, knees settle low; the shins cross in front of the pelvis at the midline and each foot tucks under the opposite knee */
 s.bg='<circle cx="80" cy="76" r="44" fill="none" stroke="'+c+'" stroke-width="2" style="'+AN("s",.7,1.25,4,0,"80px 76px")+'" opacity=".6"/><circle cx="80" cy="76" r="44" fill="none" stroke="'+c+'" stroke-width="2" style="'+AN("s",.7,1.25,4,2,"80px 76px")+'" opacity=".6"/><ellipse cx="80" cy="125" rx="40" ry="4" fill="'+c+'" fill-opacity=".45" stroke="none"/>'+
 '<path d="M77 108L58 114M83 108L102 114" stroke-width="2.8"/>'+
 '<path d="M102 114L74 124M74 124L68 122.5" stroke-width="2.8"/>'+
 '<path d="M58 114L86 124M86 124L92 122.5" stroke-width="2.8"/>';return s},
cook:function(c){var P=[],i,ub=6;for(i=0;i<8;i++){var p=i*45*Math.PI/180,a=arm(ub,104+3*Math.cos(p),66+2*Math.sin(p),0,1);P.push({ub:ub,aR:a[0],fR:a[1],aL:30,fL:-75,hd:Math.cos(p)*2})}
 /* stirring arm: the hand stays at least 22 units from the shoulder so the elbow never flexes past 90 degrees */
 var s=PK(P,1.6,1);s.face="open";s.hat='<path d="M68 18q-4-14 8-12q4-6 10 0q12-2 8 12z" fill="#fff" stroke-width="1.8"/><rect x="68" y="16" width="24" height="5" fill="#fff" stroke-width="1.8"/>';
 s.hR='<g transform="rotate(90 80 81)"><line x1="80" y1="81" x2="80" y2="111" stroke="#9b7653" stroke-width="2.6"/><ellipse cx="80" cy="113" rx="4" ry="3" fill="#9b7653" stroke="none"/></g>';
 s.fg='<rect x="0" y="100" width="160" height="28" fill="#fff" stroke-width="2.2"/><path d="M58 100v-16h56v16z" fill="'+c+'" fill-opacity=".6" stroke-width="2.2"/><path d="M54 88h-8M118 88h8" stroke-width="2.2"/><g fill="#fff" stroke="'+BDI+'" stroke-width="1.3" opacity=".9"><circle cx="72" cy="78" r="4" style="'+AN("t","0px,0px","0px,-22px",1.8,0)+'"/><circle cx="88" cy="80" r="3.4" style="'+AN("t","0px,0px","0px,-26px",2.2,.7)+'"/><circle cx="100" cy="78" r="4" style="'+AN("t","0px,0px","0px,-20px",1.6,1.1)+'"/></g>';return s},
sleep:function(c){return{fl:-90,dy:10,br:[1,1.03,3.2],aL:[10],aR:[-10],lL:[2],lR:[-2],face:"sleep",
 bg:'<rect x="6" y="100" width="148" height="8" rx="4" fill="#fff" stroke-width="2.4"/><path d="M10 100v22M150 100v22" stroke-width="2.4"/><ellipse cx="34" cy="96" rx="16" ry="6" fill="'+c+'" fill-opacity=".7" stroke-width="2"/><circle cx="130" cy="26" r="11" fill="#ffd27a" stroke="none"/><circle cx="135" cy="23" r="9" fill="#fffef9" stroke="none"/>',
 fg:'<g style="'+AN("s",1,1.04,3.2,0,"90px 100px")+'"><path d="M50 82q40-10 100 6v14h-100z" fill="'+c+'" fill-opacity=".7" stroke-width="2.4"/></g><g fill="'+BDI+'" stroke="none" font-family="Comic Sans MS,Chalkboard SE,Segoe Print,cursive"><text x="56" y="62" font-size="14" style="'+AN("t","0px,0px","10px,-20px",3,0)+'">z</text><text x="70" y="52" font-size="11" style="'+AN("t","0px,0px","10px,-18px",3,1.1)+'">z</text><text x="82" y="44" font-size="9" style="'+AN("t","0px,0px","8px,-14px",3,2)+'">z</text></g>'}}
};
function bdStyle(){var el=document.getElementById("bdstyle");if(!el){el=document.createElement("style");el.id="bdstyle";document.head.appendChild(el)}
 el.textContent="@keyframes bdblink{0%,92%,100%{transform:scaleY(1)}95%{transform:scaleY(.1)}}.buddy.paused *{animation-play-state:paused!important}.buddy.still *{animation-play-state:paused!important;animation-delay:0s!important}"+Object.keys(BDK).map(function(k){return BDK[k]}).join("")}
function animOn(){return S.an!==false}
function animToggle(){S.an=!animOn();save();var b=document.getElementById("buddy");if(b)b.classList.toggle("still",!animOn());var v=document.getElementById("bdan");if(v)v.textContent=animOn()?"🏃":"🧍";if(PAGE=="setup"||PAGE=="settings")draw()}
var BDFWD=["str","run","walk","cyc","row","ell","stairs","box","clean","yard","laundry"];
function buddyHtml(id){var f=BUD[id];if(!f)return"";var a=ART[id]||["#7ec8c8","#2a6f6f"],c=bdTint(a[0]);var sp=f(c);if(BDFWD.indexOf(id)>=0)sp.face="fwd";var svg='<svg viewBox="0 0 160 128" width="100%" height="140" role="img" aria-label="Animated cartoon doing '+esc(aOf(id)?aOf(id).n:id)+'" preserveAspectRatio="xMidYMid meet">'+bdFig(sp,c)+'</svg>';bdStyle();
 var bs="position:absolute;top:6px;width:auto;margin:0;padding:6px 10px;font-size:16px;background:#fff;color:#222;border:1px solid #ccc";
 return'<div id="buddy" class="card buddy'+(animOn()?"":" still")+'" style="padding:4px 0 0;overflow:hidden;position:relative;background:#fffef9;border:1px solid #e4e0d2">'+svg+'<button class="ib" aria-label="Voice guidance" id="bdvo" onclick="voiceToggle()" style="'+bs+';right:8px">'+(voiceOn()?"🗣":"🔇")+'</button><button class="ib" aria-label="Cartoon animation" id="bdan" onclick="animToggle()" style="'+bs+';right:52px">'+(animOn()?"🏃":"🧍")+'</button></div>'}
function setBuddyPause(){var b=document.getElementById("buddy");if(b)b.classList.toggle("paused",!!(run&&run.paused));var v=document.getElementById("bdvo");if(v)v.textContent=voiceOn()?"🗣":"🔇"}
function buddyInject(){if(typeof run=="undefined"||!run||run.fin||PAGE!="run"||!cur||!BUD[cur.id]||document.getElementById("buddy"))return;var a=document.getElementById("app");if(!a)return;var pb=a.querySelector(".pb")||a.querySelector(".nav");if(pb){pb.insertAdjacentHTML("afterend",buddyHtml(cur.id));setBuddyPause()}else if(a.querySelector(".voice")){var vn=a.querySelector(".voice .nav");(vn?vn:a.querySelector(".voice")).insertAdjacentHTML(vn?"afterend":"afterbegin",buddyHtml(cur.id));setBuddyPause()}}
try{new MutationObserver(buddyInject).observe(document.getElementById("app")||document.body,{childList:true,subtree:true})}catch(e){}

/* ===== Ponumika V5 · v8: voice switch, voice and audiobook coordination, pause sync ===== */
function voiceOn(){return S.vo!==false}
function voiceToggle(){S.vo=!voiceOn();save();if(!voiceOn()){try{speechSynthesis.cancel()}catch(e){}if(run)duck(0)}mpKey="";if(run)mpUpd();setBuddyPause();if(PAGE=="setup"||PAGE=="settings")draw()}
/* a one-time reset so Meditation starts on handpan music instead of the old rain default */
if(!S.v8){S.v8=1;if(S.pa&&S.pa.med)delete S.pa.med;if(S.last&&S.last.id=="med"&&S.last.au=="amb")S.last.au="music";save()}
/* the voice speaks over a silent audiobook, then the book carries on */
var _duck8=duck;duck=function(on){_duck8(on);if(RA&&RQ&&RQ.kind=="book"){if(on)RA.pause();else if(run&&!run.paused&&run.aud!==false)RA.play().catch(function(){})}};
/* pausing pauses the voice too, and resuming resumes it */
var _pz8=pause;pause=function(){_pz8();try{if(run.paused)speechSynthesis.pause();else{speechSynthesis.resume();if(speechSynthesis.speaking){duck(1)}}}catch(e){}setBuddyPause()};
/* the voice switch sits in the mini player on every activity */
var _mps8=mpShell;mpShell=function(i){var h=_mps8(i);return h.replace('</div><div class="pb"','<button aria-label="Voice guidance '+(voiceOn()?"on":"off")+'" aria-pressed="'+voiceOn()+'" onclick="voiceToggle()">'+(voiceOn()?"🗣":"🔇")+'</button></div><div class="pb"')};

/* leaving a live activity with the back arrow pauses it; Today offers to resume */
var PARK=null;
function backRun(){if(!run||run.fin){home();return}if(!run.paused)pause();run.parked=true;PARK={cur:cur,sel:sel};home(true)}
function resumeRun(){if(!run||!PARK||!run.parked)return;cur=PARK.cur;sel=PARK.sel;run.parked=false;PARK=null;mpKey="";view();if(run.paused)pause();mpUpd();setBuddyPause()}
var _mpu8=mpUpd;mpUpd=function(){if(run&&run.parked){var el=$id("mp");if(el){el.style.display="none";el.innerHTML=""}mpKey="";return}_mpu8()};

/* Today tile illustrations: accurate per activity (tiles show the centre of a 400x200 canvas) */
(function(){
var G='<rect y="168" width="400" height="32" fill="#000" opacity=".25"/>';
ART.walk=["#7fd3a0","#2b6d68",F("M200 72L200 118M200 84L220 106L230 98M200 84L184 104L174 112M200 118L226 142L228 166M200 118L176 140L160 160",[200,58])+'<g stroke="#fff" stroke-width="4" stroke-linecap="round" opacity=".5"><path d="M118 90h26M126 110h22M122 130h26"/></g><rect y="168" width="400" height="32" fill="#1d5a50" opacity=".7"/>'];
ART.box=["#5a1520","#1a0b10",'<line x1="262" y1="0" x2="262" y2="30" stroke="#fff" stroke-width="5"/><rect x="246" y="30" width="32" height="104" rx="15" fill="#c98f8f" stroke="#fff" stroke-width="4"/>'+F("M168 76L164 124M168 90L226 92M168 90L184 106L180 84M164 124L190 166M164 124L146 166",[168,62])+'<circle cx="238" cy="92" r="13" fill="#e53b3b" stroke="#fff" stroke-width="4"/><circle cx="180" cy="80" r="11" fill="#ff5a4a" stroke="#fff" stroke-width="4"/><path d="M258 70l8-14 5 12 14-4-9 11 9 11-14-4-5 12-8-14" fill="#ffd27a" opacity=".9" transform="translate(-10 14) scale(.8)"/><rect y="168" width="400" height="32" fill="#000" opacity=".3"/>'];
ART.yoga=["#f6a96b","#7b4fa0",'<circle cx="200" cy="100" r="74" fill="#ffd9a8" opacity=".4"/>'+F("M200 62L200 118M200 74L168 48L200 8M200 74L232 48L200 8M200 118L200 166M200 118L234 128L206 146",[200,46])+'<ellipse cx="200" cy="172" rx="70" ry="9" fill="#fff" opacity=".45"/>'];
ART.med=["#3b2d6e","#0a0a1f",'<circle cx="200" cy="100" r="78" fill="#7a63d8" opacity=".25"/><circle cx="200" cy="100" r="52" fill="#9a86f0" opacity=".25"/>'+F("M200 82L200 126M200 94L174 128M200 94L226 128",[200,66])+'<path d="M200 122L144 154Q142 162 154 162H246Q258 162 256 154Z" fill="#fff"/><path d="M150 156Q182 170 216 156M250 156Q218 170 184 156" stroke="#3b2d6e" stroke-width="4" fill="none" stroke-linecap="round"/><ellipse cx="200" cy="174" rx="70" ry="7" fill="#7a63d8" opacity=".5"/>'];
ART.ell=["#7a5cff","#2a1a6a",'<g stroke="#fff" stroke-width="6" stroke-linecap="round" fill="none"><path d="M120 172H268"/><path d="M262 150L248 52M232 60L262 60"/><path d="M236 62L208 112"/><circle cx="262" cy="148" r="20"/><path d="M262 130v36M244 148h36" stroke-width="3"/></g><rect x="236" y="34" width="44" height="18" rx="5" fill="#fff"/>'+F("M176 64L176 110M176 78L208 106M176 110L166 136L170 160M176 110L192 134L196 160",[176,50])+'<g stroke="#fff" stroke-width="7" stroke-linecap="round"><path d="M154 164h34M182 168h34"/></g>'];
ART.clean=["#6fb5e6","#3a6fa8",'<g fill="none" stroke="#fff" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"><path d="M112 112L172 62L232 112V164H112Z"/><rect x="158" y="128" width="28" height="36"/><path d="M262 56L244 152"/></g><path d="M230 152H262L268 168H226Z" fill="#fff"/><g fill="#fff"><circle cx="276" cy="100" r="5"/><circle cx="288" cy="126" r="3"/><circle cx="120" cy="60" r="4"/></g>'];
})();

/* ---- Today tiles: faceless animated stick figures; one activity at a time ---- */
var BDNF=false;
function tileFig(id){var f=BUD[id];if(!f)return"";var a=ART[id]||["#7ec8c8","#2a6f6f"],c=bdTint(a[0]),old=BDI,h="";BDI="#f4f9fa";BDNF=true;
 try{h=bdFig(f(c),c)}catch(e){h=""}BDI=old;BDNF=false;
 h=h.replace(/<text[\s\S]*?<\/text>/g,"");h=h.replace(/r="12.5" fill="#fff"/g,'r="12.5" fill="@@H"').replace(/fill="#fff"/g,'fill="rgba(255,255,255,.4)"').replace(/@@H/g,"rgba(12,28,38,.5)").replace(/fill="#eaf5fb"/g,'fill="rgba(255,255,255,.07)"');
 return'<span class="tfg buddy still" aria-hidden="true"><svg viewBox="0 0 160 128" preserveAspectRatio="xMidYMid meet">'+h+'</svg></span>'}
function actGroups(){var out=CATS.map(function(c){return'<h3 class="gh">'+c[0]+'</h3><div class="grid">'+c[1].map(function(id){var a=aOf(id),g=ART[id]||["#2a6f6f","#10303a"],live=busy()&&PARK.cur.id==id;
  return'<button class="tile tf" style="background:linear-gradient(180deg,'+g[0]+','+g[1]+')" onclick="setup(\''+id+'\')" aria-label="'+esc(a.n)+(live?', paused, tap to resume':'')+'">'+tileFig(id)+(live?'<i class="tpill">Paused</i>':'')+'<b>'+esc(a.n)+'</b></button>'}).join("")+'</div>'}).join("")+'<p class="note" style="text-align:center">Tips are general guidance, not medical advice.</p>';bdStyle();return out}
function busy(){return !!(run&&!run.fin&&run.parked&&PARK&&PARK.cur)}
var SWN=null;
function askSwitch(next,id){SWN=next;var o=PARK.cur,n=aOf(id)||{n:"this activity",e:""};
 sheet('<div class="grab"></div><div class="shh"><span></span><b>Activity in progress</b><button class="tx" onclick="closeSheet()">Cancel</button></div><p style="margin:6px 4px 14px">You have <b>'+esc(o.n)+'</b> paused at '+fmt(run.el)+'. Only one activity can run at a time. Do you want to stop it and start <b>'+esc(n.n)+'</b>? The time so far will not be saved.</p><button class="pri" onclick="closeSheet();resumeRun()">Resume '+esc(o.n)+'</button><button class="card" style="width:100%;margin-top:10px;padding:16px;font-weight:700;color:var(--bad)" onclick="swGo()">Stop '+esc(o.n)+' and start '+esc(n.n)+'</button>')}
function swGo(){var f=SWN;SWN=null;closeSheet();stop();run=null;PARK=null;mpUpd();if(f)f()}
var _setup9=setup;setup=function(id){if(busy()){if(PARK.cur.id==id){resumeRun();return}askSwitch(function(){_setup9(id)},id);return}_setup9(id)};
var _quick9=quick;quick=function(){if(busy()){if(PARK.cur.id==S.last.id){resumeRun();return}askSwitch(_quick9,S.last.id);return}_quick9()};
var _go9=go;go=function(){if(busy()){askSwitch(_go9,cur.id);return}_go9()};

/* ===== v10: libraries on the More page: music, audiobooks, podcasts, strength (exercises, routines), yoga (poses, routines); add from local files ===== */
var LB0=null,LBQ="",LBK="",LBF="all",LBM="items",LBR=null,LBPK=false;
function lbS(){if(!S.lib)S.lib={};var l=S.lib;l.hide=l.hide||{};l.fav=l.fav||{};l.xr=l.xr||[];l.yr=l.yr||[];l.loc=l.loc||[];return l}
function lbBase(){if(!LB0&&AUD.music.length)LB0={music:AUD.music.slice(),books:AUD.books.slice(),pods:AUD.pods.slice(),ex:DBL.slice()};return LB0}
function lbApply(){var b=lbBase();if(!b)return;var h=lbS().hide,f=function(x){return!h[x.id]};AUD.music=b.music.filter(f);AUD.books=b.books.filter(f);AUD.pods=b.pods.filter(f);DBL=b.ex.filter(f)}
/* local files live in IndexedDB on this device only */
function idb(fn){return new Promise(function(ok,no){try{var r=indexedDB.open("clad5f",1);r.onupgradeneeded=function(){r.result.createObjectStore("f")};r.onsuccess=function(){var d=r.result,tx=d.transaction("f","readwrite"),st=tx.objectStore("f"),q=fn(st);tx.oncomplete=function(){ok(q&&q.result)};tx.onerror=no}; r.onerror=no}catch(e){no(e)}})}
function lbAddLocal(it,url){var b=lbBase();if(!b)return;it.f=url;it.local=1;(it.k=="books"?b.books:b.music).unshift(it)}
function lbRestore(){var l=lbS().loc;l.forEach(function(it){idb(function(st){return st.get(it.id)}).then(function(bl){if(bl)lbAddLocal(it,URL.createObjectURL(bl))}).then(lbApply).catch(function(){})})}
(function wait(){if(AUD.music.length){lbBase();lbRestore();lbApply()}else setTimeout(wait,400)})();
var LBD={
 music:{t:"Music library",key:"music",row:function(x){return[x.t,(x.a||"")+(x.al?" · "+x.al:"")+" · "+(x.lic||"")]}},
 books:{t:"Audiobook library",key:"books",row:function(x){return[x.t,(x.a||"")+" · "+(x.src||"")]}},
 pods:{t:"Podcasts",key:"pods",row:function(x){return[x.t,x.a+" · "+(x.g||"")]}},
 ex:{t:"Strength library",key:"ex",row:function(x){return[x.n,(x.d||[]).map(mname).join(", ")+" · "+x.eq+" · "+x.lv]}},
 yoga:{t:"Yoga library",key:"yoga",row:function(x){return[x.n,(x.sa||"")+" · "+(CATN[x.cat]||x.cat)]}}};
function lbItems(k){var b=lbBase();if(k=="yoga")return Object.keys(YA).map(function(i){var a=YA[i];return{id:i,n:a.n,sa:a.sa,cat:a.cat}}).sort(function(a,b){return a.n<b.n?-1:1});return b?b[LBD[k].key]:[]}
function lbHead(k){var d=LBD[k],two=k=="ex"||k=="yoga";return shHead(d.t)+(two?'<div id="lbm" style="display:flex;gap:6px;margin:4px 0 8px"></div>':'')}
function lbOpen(k){LBK=k;LBQ="";LBF="all";LBM="items";LBR=null;LBPK=false;lbDraw()}
function lbDraw(){var k=LBK,two=k=="ex"||k=="yoga",add=k=="music"||k=="books";
 sheet(lbHead(k)+'<div id="lbtop"></div><div id="lbl"></div><small id="lbn" style="display:block;margin:10px 2px"></small>');
 if(two){var tb=function(m,l){return'<button class="tx" style="padding:7px 14px;border-radius:14px;border:1px solid var(--line);font-size:14px;'+(LBM==m?'background:var(--tint,#d4efe9);font-weight:600':'')+'" onclick="LBM=\''+m+'\';LBR=null;lbDraw()">'+l+'</button>'};$id("lbm").innerHTML=tb("items",k=="ex"?"Exercises":"Poses")+tb("routines","Routines")}
 if(LBR)return lbBuild();
 if(two&&LBM=="routines")return lbRoutines();
 $id("lbtop").innerHTML=(add?'<button class="pri" style="width:100%;margin:2px 0 8px" onclick="lbSources()">+ Add '+(k=="music"?"music":"audiobooks")+'</button>':'')+'<input id="lbq" type="search" placeholder="Search" aria-label="Search" value="'+esc(LBQ)+'" oninput="LBQ=this.value;lbList()" style="width:100%;box-sizing:border-box;padding:10px 12px;border-radius:10px;border:1px solid var(--line);font:inherit;margin:2px 0 8px"><div id="lbf" style="display:flex;gap:6px;margin-bottom:8px"></div>';
 lbList()}
function lbF(f){LBF=f;lbList()}
function lbList(){var k=LBK,d=LBD[k],S1=lbS(),all=lbItems(k),q=LBQ.toLowerCase().trim(),canHide=k!="yoga",nh=all.filter(function(x){return S1.hide[x.id]}).length,nf=all.filter(function(x){return S1.fav[x.id]}).length,nv=all.length-nh;
 var L=all.filter(function(x){var r=d.row(x),hid=!!S1.hide[x.id];if(LBF=="hidden"?!hid:hid)return false;if(LBF=="fav"&&!S1.fav[x.id])return false;return!q||(r[0]+" "+r[1]).toLowerCase().indexOf(q)>=0});
 var tab=function(id,l){return'<button class="tx" style="padding:6px 10px;white-space:nowrap;font-size:13px;border-radius:14px;border:1px solid var(--line);'+(LBF==id?'background:var(--tint,#d4efe9);font-weight:600':'')+'" onclick="lbF(\''+id+'\')">'+l+'</button>'};
 $id("lbf").innerHTML=tab("all","In library · "+nv)+tab("fav","Favorites · "+nf)+(canHide?tab("hidden","Removed · "+nh):"");
 $id("lbl").innerHTML=L.length?'<div class="list">'+L.slice(0,80).map(function(x){var r=d.row(x),hid=!!S1.hide[x.id],fv=!!S1.fav[x.id],id=String(x.id).replace(/'/g,"");
  return'<div class="li" style="cursor:default"><span class="ltx"><span class="lt">'+esc(r[0])+'</span><small>'+esc(r[1])+'</small></span>'+(hid?'':'<button class="ib" aria-label="'+(fv?'Unfavorite':'Favorite')+'" onclick="lbFav(\''+id+'\')" style="font-size:20px;color:'+(fv?'#e0a100':'inherit')+'">'+(fv?'★':'☆')+'</button>')+(canHide?'<button class="tx" onclick="lbHide(\''+id+'\')">'+(hid?'Restore':'Remove')+'</button>':'')+'</div>'}).join("")+'</div>'+(L.length>80?'<small>Showing 80 of '+L.length+'. Search to narrow.</small>':''):'<p class="note" style="text-align:center;margin:18px 0">'+(LBF=="hidden"?"Nothing removed.":LBF=="fav"?"No favorites yet. Tap ☆.":"No matches.")+'</p>';
 $id("lbn").textContent=canHide?"Removing an item only hides it in Ponumika (mixes, suggestions and pickers). It is stored on this device and nothing is uploaded."+(k=="ex"?" Removed exercises are skipped when Ponumika builds a workout.":""):"Favorites are stored on this device."}
function lbFav(id){var f=lbS().fav;if(f[id])delete f[id];else f[id]=1;save();lbList()}
function lbHide(id){var h=lbS().hide;if(h[id])delete h[id];else{h[id]=1;delete lbS().fav[id]}save();lbApply();lbList()}
/* ---- add sources (music, audiobooks) ---- */
function lbSources(){var m=LBK=="music",net=function(ic,t,s){return'<div class="li" style="opacity:.75;cursor:default"><span class="lic">'+ic+'</span><span class="ltx"><span class="lt">'+t+'</span><small>'+s+'</small></span><span class="lv">iPhone app</span></div>'};
 sheet(shHead("Add "+(m?"music":"audiobooks"),"lbDraw()")+'<div class="list"><label class="li" style="cursor:pointer"><span class="lic">📁</span><span class="ltx"><span class="lt">Files on this device</span><small>Choose audio files from your drive. They stay on this device.</small></span><span class="lv">Choose</span><input type="file" accept="audio/*,.mp3,.m4a,.m4b,.flac,.ogg,.wav" multiple style="display:none" onchange="lbFiles(this.files)"></label>'+
 (m?net("🎼","Jamendo","Search Creative Commons tracks. License is kept for attribution.")+net("🍎","Apple Music","Add songs and playlists from your subscription with MusicKit."):net("🎧","LibriVox","Search free public-domain audiobooks and add whole books."))+'</div><small class="gf" style="display:block;margin:10px 2px">This web preview cannot reach outside websites, so '+(m?"Jamendo and Apple Music search":"LibriVox search")+' runs in the iPhone app. Local files work here. The app still needs no account and sends nothing to Parso.</small><div id="lbst"></div>')}
function lbFiles(fl){var m=LBK=="music",l=lbS(),n=0,list=[].slice.call(fl),st=function(t){var e=$id("lbst");if(e)e.textContent=t};
 (function next(){var f=list.shift();if(!f){save();lbApply();st(n+" added.");setTimeout(lbDraw,700);return}
  var id="loc_"+Date.now().toString(36)+Math.random().toString(36).slice(2,6),url=URL.createObjectURL(f),nm=f.name.replace(/\.[^.]+$/,"").replace(/[_]+/g," "),p=nm.split(" - "),a=new Audio();
  var fin=function(d){var it={id:id,k:m?"music":"books",t:p.length>1?p.slice(1).join(" - "):nm,a:p.length>1?p[0]:"Local file",f:"",d:Math.round(d||0),lic:"Local file",src:"Local file",al:"",ch:""};
   idb(function(s){return s.put(f,id)}).then(function(){l.loc.push({id:id,k:it.k,t:it.t,a:it.a,d:it.d,lic:"Local file",src:"Local file",al:"",ch:""});lbAddLocal(it,url);n++;next()}).catch(function(){st("Could not store "+f.name);next()})};
  a.preload="metadata";a.onloadedmetadata=function(){fin(a.duration)};a.onerror=function(){fin(0)};a.src=url})()}
/* ---- routines (strength and yoga) ---- */
function lbRoutines(){var y=LBK=="yoga",mine=y?lbS().yr:lbS().xr,built=y?YRT:PROG,row=function(t,sub,btns){return'<div class="li" style="cursor:default"><span class="ltx"><span class="lt">'+esc(t)+'</span><small>'+esc(sub)+'</small></span>'+btns+'</div>'},bt=function(l,f){return'<button class="tx" onclick="'+f+'">'+l+'</button>'};
 $id("lbtop").innerHTML='<button class="pri" style="width:100%;margin:2px 0 8px" onclick="lbNew()">+ Build my own routine</button>';
 $id("lbl").innerHTML='<h3 class="gh">My routines</h3>'+(mine.length?'<div class="list">'+mine.map(function(r,i){return row(r.n,r.items.length+" "+(y?"poses":"exercises"),bt("Edit","lbEdit("+i+")")+bt("Start","lbStart("+i+")")+bt("Delete","lbDel("+i+")"))}).join("")+'</div>':'<p class="note" style="margin:6px 2px 12px">None yet. Build one, or copy a built-in routine below.</p>')+
 '<h3 class="gh">Built-in routines</h3><div class="list">'+(y?built.map(function(r,i){return row(r.n,r.min+" min · "+r.lvl,bt("Copy","lbCopyY("+i+")")+bt("Start","lbStartB("+i+")"))}).join(""):PROG.map(function(p,i){return p.sessions.map(function(s,j){return row(p.n+(p.sessions.length>1?" · "+s.n:""),p.lv+" · "+s.items.length+" exercises",bt("Copy","lbCopyX("+i+","+j+")")+bt("Start","lbStartB("+i+","+j+")"))}).join("")}).join(""))+'</div>';
 $id("lbn").textContent="Routines are stored on this device."}
function lbNew(){LBR={i:-1,n:"",items:[]};lbDraw()}
function lbEdit(i){var y=LBK=="yoga",r=(y?lbS().yr:lbS().xr)[i];LBR={i:i,n:r.n,items:JSON.parse(JSON.stringify(r.items))};lbDraw()}
function lbDel(i){(LBK=="yoga"?lbS().yr:lbS().xr).splice(i,1);save();lbDraw()}
function lbCopyX(i,j){var p=PROG[i],s=p.sessions[j];lbS().xr.push({n:p.n+(p.sessions.length>1?" · "+s.n:"")+" (copy)",items:s.items.filter(function(x){return X(x.id)}).map(function(x){return{id:x.id,sets:x.sets,r0:(x.reps||x.rs||[8,8])[0],r1:(x.reps||x.rs||[8,8])[1]}})});save();lbDraw()}
function lbCopyY(i){var r=YRT[i],items=[];r.steps.forEach(function(s){if(s.p)items.push({p:s.p,h:s.h});else if(YFL[s.f])YFL[s.f].steps.forEach(function(q){if(YA[q.p||q.id])items.push({p:q.p||q.id,h:YA[q.p||q.id].hold||20})})});lbS().yr.push({n:r.n+" (copy)",items:items});save();lbDraw()}
function lbGo(id){closeSheet();setup(id)}
function lbStartB(i,j){if(LBK=="yoga"){yLoad(YRT[i].id);YP.rid=YRT[i].id}else loadProg(i,j||0);lbGo(LBK=="yoga"?"yoga":"str")}
function lbStart(i){if(LBK=="yoga"){var r=lbS().yr[i];YP.rid=null;YP.items=r.items.map(function(x){return{p:x.p,f:null,h:x.h,sd:"none",r:1,c:"",s:r.n}})}else{var r=lbS().xr[i];PL.items=r.items.filter(function(x){return X(x.id)}).map(function(x){var e=X(x.id);return{id:x.id,sets:x.sets,reps:[x.r0,x.r1],rest:e.mc=="compound"?120:75,u:e.cat=="stretching"?"s":undefined,done:[]}});PL.src="My routine · "+r.n}lbGo(LBK=="yoga"?"yoga":"str")}
/* builder */
function lbBuild(){var y=LBK=="yoga",R=LBR;
 if(LBPK){var q=LBQ.toLowerCase().trim(),all=y?lbItems("yoga"):DBL.slice(),d=y?LBD.yoga:LBD.ex,L=all.filter(function(x){var r=d.row(x);return!q||(r[0]+" "+r[1]).toLowerCase().indexOf(q)>=0}).slice(0,60);
  $id("lbtop").innerHTML='<button class="tx" onclick="LBPK=false;lbDraw()">‹ Back to routine</button><input id="lbq" type="search" placeholder="Search '+(y?"poses":"exercises")+'" value="'+esc(LBQ)+'" oninput="LBQ=this.value;lbBuild()" style="width:100%;box-sizing:border-box;padding:10px 12px;border-radius:10px;border:1px solid var(--line);font:inherit;margin:8px 0">';
  $id("lbl").innerHTML='<div class="list">'+L.map(function(x){var r=d.row(x);return'<button class="li" onclick="lbAddIt(\''+String(x.id).replace(/'/g,"")+'\')"><span class="ltx"><span class="lt">'+esc(r[0])+'</span><small>'+esc(r[1])+'</small></span><span class="lv">Add</span></button>'}).join("")+'</div>';var e=$id("lbq");if(e&&document.activeElement!==e){e.focus();e.setSelectionRange(e.value.length,e.value.length)}return}
 $id("lbtop").innerHTML='<button class="tx" onclick="LBR=null;lbDraw()">‹ Routines</button><input id="lbrn" placeholder="Routine name" value="'+esc(R.n)+'" oninput="LBR.n=this.value" style="width:100%;box-sizing:border-box;padding:10px 12px;border-radius:10px;border:1px solid var(--line);font:inherit;margin:8px 0">';
 var num=function(v,f,mn,mx){return'<input type="number" inputmode="numeric" min="'+mn+'" max="'+mx+'" value="'+v+'" onchange="'+f+'" style="width:54px;padding:6px;border-radius:8px;border:1px solid var(--line);font:inherit;text-align:center">'};
 $id("lbl").innerHTML=(R.items.length?'<div class="list">'+R.items.map(function(x,i){var nm=y?(YA[x.p]?YA[x.p].n:x.p):(X(x.id)?X(x.id).n:x.id),ctl=y?num(x.h,"lbSet("+i+",'h',this.value)",5,600)+' <small>sec</small>':num(x.sets,"lbSet("+i+",'sets',this.value)",1,10)+' <small>×</small> '+num(x.r0,"lbSet("+i+",'r0',this.value)",1,100)+' <small>reps</small>';
  return'<div class="li" style="cursor:default;flex-wrap:wrap"><span class="ltx" style="flex:1 1 100%"><span class="lt">'+(i+1)+". "+esc(nm)+'</span></span><span>'+ctl+'</span><button class="ib" aria-label="Move up" onclick="lbMv('+i+',-1)">↑</button><button class="ib" aria-label="Move down" onclick="lbMv('+i+',1)">↓</button><button class="tx" onclick="lbRm('+i+')">Remove</button></div>'}).join("")+'</div>':'<p class="note" style="text-align:center;margin:14px 0">No '+(y?"poses":"exercises")+' yet.</p>')+
 '<button class="pri" style="width:100%;margin:10px 0 6px;background:var(--card,#fff);color:inherit;border:1px solid var(--line)" onclick="LBPK=true;LBQ=\'\';lbBuild()">+ Add '+(y?"pose":"exercise")+'</button><button class="pri" style="width:100%" onclick="lbSave()">Save routine</button>'}
function lbAddIt(id){var y=LBK=="yoga";LBR.items.push(y?{p:id,h:(YA[id]&&YA[id].hold)||20}:{id:id,sets:3,r0:8,r1:8});LBPK=false;lbDraw()}
function lbSet(i,k,v){v=Math.max(1,parseInt(v,10)||1);var x=LBR.items[i];x[k]=v;if(k=="r0")x.r1=v}
function lbMv(i,d){var a=LBR.items,j=i+d;if(j<0||j>=a.length)return;var t=a[i];a[i]=a[j];a[j]=t;lbDraw()}
function lbRm(i){LBR.items.splice(i,1);lbDraw()}
function lbSave(){var l=lbS(),y=LBK=="yoga",a=y?l.yr:l.xr;if(!LBR.items.length)return;var r={n:(LBR.n||"").trim()||"My routine "+(a.length+1),items:LBR.items};if(LBR.i>=0)a[LBR.i]=r;else a.push(r);save();LBR=null;lbDraw()}
var _moreTab10=moreTab;moreTab=function(){_moreTab10();var h=document.querySelector("h1.lt");if(!h)return;
 var n=function(k){return lbItems(k).filter(function(x){return!lbS().hide[x.id]}).length};
 var g=grp("Your libraries",[li("🎵","Music library","Search and add from files, Jamendo, Apple Music",String(n("music")),"lbOpen('music')"),li("📖","Audiobook library","Add from files or LibriVox",String(n("books")),"lbOpen('books')"),li("🎙","Podcasts",null,String(n("pods")),"lbOpen('pods')"),li("🏋️","Strength library","Exercises and routines, build your own",String(n("ex")),"lbOpen('ex')"),li("🧘","Yoga library","Poses and routines, build your own",String(n("yoga")),"lbOpen('yoga')")]);
 var t=document.createElement("div");t.innerHTML=g;var nx=h.nextSibling;while(t.firstChild)h.parentNode.insertBefore(t.firstChild,nx)};

/* ===== v11: Today hero. A local, explainable recommendation engine (see RECOMMENDATION_ENGINE.md).
   Signals: time of day, weather (WeatherKit on iPhone; preview setting here), user history and habits, weekly goal progress, recovery.
   Everything is computed on this device. No account, no upload. ===== */
var RC={skip:0};
var RPR={ /* time-of-day priors: [startHour,endHour,weight] */
 str:[[6,9,.5],[16,20,.8]],run:[[6,9,.8],[16,19,.6]],walk:[[7,10,.5],[11,14,.5],[16,19,.6]],cyc:[[7,10,.4],[15,18,.5]],row:[[6,9,.3],[17,20,.3]],swim:[[6,9,.3],[17,20,.3]],ell:[[6,9,.3],[17,20,.3]],stairs:[[12,14,.3]],box:[[17,20,.5]],dance:[[18,21,.5]],
 yoga:[[6,9,.7],[19,22,.8]],med:[[5,9,.7],[12,14,.2],[20,23,.7]],clean:[[9,13,.4]],laundry:[[9,13,.3]],yard:[[9,12,.4],[15,18,.3]],cook:[[7,9,.3],[11,13,.4],[16,19,.7]],
 study:[[8,12,.6],[13,17,.5]],read:[[19,23,.7],[12,14,.2]],tasks:[[8,12,.6],[13,17,.5]],drive:[],sleep:[[21,24,.9],[0,5,.9]]};
var ROUT={run:1,walk:1,cyc:1,yard:1},RIND={str:1,yoga:1,ell:1,stairs:1,box:1,dance:1,row:1,swim:1},RHARD={run:1,box:1,row:1,swim:1,cyc:1,stairs:1},REX=["str","run","walk","cyc","row","swim","ell","stairs","box","dance","yoga"],RWD={study:1,tasks:1},RWE={clean:1,laundry:1,yard:1,cyc:1};
function rcGoals(){if(!S.goals)S.goals={week:150,focus:[]};return S.goals}
function rcDay(t){var d=new Date(t);return d.getFullYear()+"-"+(d.getMonth()+1)+"-"+d.getDate()}
function rcWx(){var w=S.wx;if(!w||w=="auto")return null;return{cold:{t:30,c:"dry",w:6},rain:{t:52,c:"rain",w:10},hot:{t:96,c:"clear",w:5},mild:{t:64,c:"clear",w:6}}[w]||null}
function rcTemp(t){return S.unit=="kg"?Math.round((t-32)*5/9)+"°C":Math.round(t)+"°F"}
function rcCtx(now){var d=new Date(now),h=d.getHours()+d.getMinutes()/60,dow=d.getDay(),H=S.hist.filter(function(x){return x.d&&now-x.d<60*864e5}),tk=rcDay(now),yk=rcDay(now-864e5);
 var ctx={now:now,h:h,dow:dow,we:dow==0||dow==6,wx:rcWx(),goals:rcGoals(),H:H,today:H.filter(function(x){return rcDay(x.d)==tk}),yest:H.filter(function(x){return rcDay(x.d)==yk})};
 var ws=new Date(now);ws.setHours(0,0,0,0);ws.setDate(ws.getDate()-((dow+6)%7));ctx.weekStart=ws.getTime();ctx.dayIdx=(dow+6)%7;
 ctx.weekMin=H.filter(function(x){return x.d>=ws.getTime()&&REX.indexOf(hid(x))>=0}).reduce(function(a,x){return a+(x.min||0)},0);
 ctx.last2=H.filter(function(x){return now-x.d<2*864e5}).reduce(function(a,x){return a+(x.min||0)},0);
 ctx.rested=!!(S.rest&&S.rest[tk]);return ctx}
function rcScore(id,c){var s=0,R=[],add=function(v,txt){if(!v)return;s+=v;if(v>0&&txt)R.push([v,txt])},h=c.h,pri=(RPR[id]||[]).reduce(function(a,w){return a+(h>=w[0]&&h<w[1]?w[2]:0)},0);
 var tod=h<11?"morning":h<17?"afternoon":h<21?"evening":"night";
 add(pri,{str:"Evenings are a good time to lift",yoga:h<12?"A gentle way to start the day":"A calm way to end the day",med:h<12?"A quiet start to the day":"A quiet way to wind down",sleep:"Time to wind down",read:"A good evening wind-down",cook:"Around mealtime",study:"A good focus window",tasks:"A good focus window"}[id]||("A good "+tod+" activity"));
 if(c.we&&RWE[id])add(.4,"Weekend is a good time for it");if(!c.we&&RWD[id])add(.3,"On a weekday focus block");
 /* habit: how often you did it within 2 hours of now */
 var hb=c.H.filter(function(x){return hid(x)==id&&Math.abs(new Date(x.d).getHours()-h)<=2}).length;add(Math.min(1.2,hb*.35),"You often do this around now");
 /* weather */
 var w=c.wx;if(w){var bad=w.c=="rain"||w.c=="snow"||w.t<32||w.t>92||w.w>25;
  if(ROUT[id]){if(w.c=="rain"||w.c=="snow")add(-1.4);else if(w.t<28)add(-.9);else if(w.t<40)add(-.3);else if(w.t>92)add(-1);else if(w.w>25)add(-.4);else if(w.t>=50&&w.t<=78)add(.7,"Pleasant out: "+rcTemp(w.t)+" and "+(w.c=="clear"?"clear":"dry"))}
  if(RIND[id]&&bad)add(.5,w.c=="rain"?"Rainy out, so indoors":w.t>92?"Hot out, so indoors":"Cold out, so indoors")}
 /* goal progress */
 var g=c.goals,exp=g.week*(c.dayIdx+(c.h>=12?.5:0))/7,def=exp-c.weekMin;
 if(REX.indexOf(id)>=0&&def>20&&!c.rested&&c.H.length>=3)add(Math.min(.9,def/80),"You are "+Math.round(def)+" min behind your weekly goal");
 if(REX.indexOf(id)>=0&&c.weekMin>=g.week)add(-.5);
 if(g.focus.indexOf(id)>=0)add(.5,"One of your focus activities");
 /* recovery and variety */
 var lastOf=function(i){var m=0;c.H.forEach(function(x){if(hid(x)==i&&x.d>m)m=x.d});return m},lt=lastOf(id),hrs=lt?(c.now-lt)/36e5:999;
 if(id=="str"){if(hrs<36)add(-1.6);else if(hrs>=40&&hrs<120)add(.5,"About "+Math.round(hrs/24)+" days since your last strength session");else if(hrs>=120)add(.3,"It has been a while since strength")}
 else if(RHARD[id]&&hrs<20)add(-.7);
 if(c.today.some(function(x){return hid(x)==id}))add(-1.2);
 if(c.yest.some(function(x){return hid(x)==id})&&id!="med"&&id!="read")add(-.2);
 /* after a hard day, favor gentle options */
 var hardY=c.yest.some(function(x){return hid(x)=="str"||RHARD[hid(x)]});if(hardY&&(id=="walk"||id=="yoga"||id=="med"))add(.6,"Light after yesterday's "+(c.yest.some(function(x){return hid(x)=="str"})?"strength session":"hard workout"));
 if(id=="drive")s=-9;if(id=="sleep"&&(h<21&&h>5))s=-9;
 return{id:id,s:s,R:R.sort(function(a,b){return b[0]-a[0]}).slice(0,2).map(function(r){return r[1]})}}
function rcDur(id,c){var m=c.H.filter(function(x){return hid(x)==id&&x.min}).slice(-5).map(function(x){return x.min}).sort(function(a,b){return a-b});if(m.length)return Math.max(5,Math.min(90,m[Math.floor(m.length/2)]));return{str:40,run:20,walk:20,cyc:30,row:20,swim:25,ell:25,stairs:15,box:20,yoga:15,med:10,clean:30,laundry:30,yard:30,cook:30,study:45,read:30,tasks:45,sleep:15}[id]||20}
function recommend(now){var c=rcCtx(now||Date.now()),L=A.map(function(a){return rcScore(a.id,c)}).sort(function(a,b){return b.s-a.s}).filter(function(x){return x.s>-5});
 /* rest candidate when the last two days were heavy or this is the third heavy day in a row */
 var rest=c.last2>=150&&!c.rested&&!c.today.length;
 if(rest)L.unshift({id:"rest",s:99,R:["You have been active for "+Math.round(c.last2)+" min over two days"]});
 L.forEach(function(x){if(x.id!="rest")x.min=rcDur(x.id,c)});return{ctx:c,list:L}}
function rcCtxLine(c){var p=[];if(c.wx)p.push((c.wx.c=="rain"?"Rainy":c.wx.t<40?"Cold and dry":c.wx.t>90?"Hot":"Mild and dry")+" out, "+rcTemp(c.wx.t)+".");
 if(c.yest.some(function(x){return hid(x)=="str"}))p.push("You lifted yesterday, so today can be lighter.");else if(c.yest.length)p.push("You were active yesterday.");else if(!c.H.length)p.push("Here is a good place to start.");else p.push("Nothing logged yesterday, so a fresh start.");return p.join(" ")}
function rcGreet(h){return h<5?"Still up?":h<12?"Good morning.":h<17?"Good afternoon.":h<21?"Good evening.":"Good night."}
function rcFig(id){return tileFig(id)}
var RNOUN={str:"strength session",run:"easy run",walk:"walk",cyc:"ride",row:"row",swim:"swim",ell:"elliptical",stairs:"stair climb",box:"boxing session",dance:"dance session",yoga:"yoga flow",med:"meditation",clean:"clean-up",laundry:"laundry",yard:"yard work",cook:"cooking",study:"study block",read:"reading",tasks:"task block",sleep:"wind-down"};
function rcDark(h){var m=/^#?([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$/i.exec(h);if(!m)return"#0d2330";return"#"+[1,2,3].map(function(i){return("0"+Math.round(parseInt(m[i],16)*.42).toString(16)).slice(-2)}).join("")}
function sugHtml(){if(busy())return"";var r=recommend(),c=r.ctx,L=r.list;if(!L.length)return"";var i=RC.skip%Math.min(L.length,6),p=L[i],isR=p.id=="rest",a=isR?{n:"Take it easy today",e:"",id:"sleep"}:aOf(p.id),g=ART[a.id]||["#2a6f6f","#10303a"],d=new Date(c.now),
 date=d.toLocaleDateString(undefined,{weekday:"long",month:"long",day:"numeric"}),why=p.R.length?p.R.join(". ")+".":"Matches your day.",ex=!isR&&REX.indexOf(p.id)>=0,
 title=isR?"Take it easy today":p.ev?(p.ev.title||a.n)+" at "+t12(p.ev.time):p.min+"-minute "+(RNOUN[p.id]||a.n.toLowerCase());
 RC.cur=p.id;
 var chk='<svg viewBox="0 0 24 24" width="16" height="16" fill="none" style="stroke:var(--acc)" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12l5 5 9-10"/></svg>',
 chips=c.today.map(function(x){var n=aOf(hid(x));return'<span class="dchip">'+chk+'<b>'+esc(n?n.n:x.n)+'</b><span>'+(x.min||1)+' min</span></span>'}).join("")+(c.rested?'<span class="dchip">'+chk+'<b>Rest day</b></span>':"");
 if(!chips)chips='<span class="dchip"><b>Nothing yet today</b><span>your first one counts</span></span>';
 return'<div class="tdyg"><div class="grt"><small>'+esc(date)+'</small><h1 class="lt">'+rcGreet(c.h)+'</h1><p>'+esc(rcCtxLine(c))+'</p></div>'+
 '<div class="hero" style="background:linear-gradient(160deg,'+g[0]+','+g[1]+')"><span class="hfg" aria-hidden="true">'+rcFig(a.id)+'</span><small class="hk">'+(p.ev?"On your calendar":"Suggested for you")+'</small>'+(!isR&&S.cfg&&S.cfg[p.id]?'<button class="hgear" aria-label="Change activity settings" onclick="setupFull(\''+p.id+'\')">⚙︎</button>':'')+
 '<div class="hb"><h2>'+esc(title)+'</h2><p class="hm">'+esc(why)+'</p></div>'+
 '<button class="hwhy" onclick="hWhy()">Why this? '+(ex?"WHO: 150 to 300 min a week.":"No source yet.")+'</button>'+
 '<div class="hact">'+(isR?'<button class="hgo" style="color:'+rcDark(g[0])+'" onclick="hRest()">Log a rest day</button>':'<button class="hgo" style="color:'+rcDark(g[0])+'" onclick="hStart(\''+p.id+'\','+p.min+')">Start</button>')+'<button class="hsw" onclick="hNext()">Something else</button></div></div>'+
 '<div class="tsf"><div class="tsh">Today so far</div><div class="dchips">'+chips+'</div></div></div>'}
function rcTile(id){var a=aOf(id),g=ART[id]||["#2a6f6f","#10303a"],live=busy()&&PARK.cur.id==id;return'<button class="tile tf" style="background:linear-gradient(180deg,'+g[0]+','+g[1]+')" onclick="setup(\''+id+'\')" aria-label="'+esc(a.n)+(live?', paused, tap to resume':'')+'">'+tileFig(id)+(live?'<i class="tpill">Paused</i>':'')+'<b>'+esc(a.n)+'</b></button>'}
function hAll(){RC.all=!RC.all;home(true)}
function hNext(){RC.skip++;home(true)}
function hStart(id,min){var go1=function(){setup(id);if(min&&sel&&!sel.open){sel.min=min;draw()}};if(busy())return askSwitch(go1,id);go1()}
function hRest(){var k=rcDay(Date.now());S.rest=S.rest||{};S.rest[k]=1;save();RC.skip=0;home(true)}
function hWhy(){var r=recommend(),c=r.ctx,p=r.list[RC.skip%Math.min(r.list.length,6)],g=c.goals,wx=S.wx||"auto",o=function(v,l){return'<button class="tx" style="padding:7px 12px;border-radius:14px;border:1px solid var(--line);margin:0 6px 6px 0;'+(wx==v?'background:var(--tint,#d4efe9);font-weight:600':'')+'" onclick="S.wx=\''+v+'\';save();hWhy();home(true)">'+l+'</button>'},
 gb=function(v){return'<button class="tx" style="padding:7px 12px;border-radius:14px;border:1px solid var(--line);margin:0 6px 6px 0;'+(g.week==v?'background:var(--tint,#d4efe9);font-weight:600':'')+'" onclick="rcGoals().week='+v+';save();hWhy();home(true)">'+v+'</button>'};
 sheet(shHead("Why this?")+'<p style="margin:4px 2px 10px">'+esc(p.R.length?p.R.join(". ")+".":"It fits the time of day and your recent activity.")+'</p>'+
 '<h3 class="gh">What Ponumika looks at</h3><div class="list"><div class="li" style="cursor:default"><span class="ltx"><span class="lt">Time of day</span><small>When this activity usually fits, and when you tend to do it.</small></span></div><div class="li" style="cursor:default"><span class="ltx"><span class="lt">Weather</span><small>'+(c.wx?"Using the preview weather below.":"Not connected in this preview. The iPhone app uses WeatherKit.")+'</small></span></div><div class="li" style="cursor:default"><span class="ltx"><span class="lt">Your history</span><small>Recent sessions, usual times, and typical length.</small></span></div><div class="li" style="cursor:default"><span class="ltx"><span class="lt">Goals and progress</span><small>'+Math.round(c.weekMin)+' of '+g.week+' active minutes this week.</small></span></div><div class="li" style="cursor:default"><span class="ltx"><span class="lt">Recovery</span><small>Strength gets 36 hours; hard days are followed by lighter ones.</small></span></div></div>'+
 '<h3 class="gh">Weekly active minutes goal</h3><div style="margin:0 16px">'+[90,150,200,300].map(gb).join("")+'</div><small class="gf">The WHO recommends 150 to 300 minutes of moderate activity a week for adults (<a href="https://doi.org/10.1136/bjsports-2020-102955" target="_blank" rel="noopener">Bull et al. 2020</a>). The activity-specific picks have no source yet; they come from your own habits.</small>'+
 '<h3 class="gh">Preview weather</h3><div style="margin:0 16px">'+o("auto","None")+o("mild","Mild")+o("cold","Cold")+o("rain","Rain")+o("hot","Hot")+'</div><small class="gf">Only for trying the engine here. Everything stays on this device.</small>')}
var _ag11=actGroups;actGroups=function(){var r=recommend(),alts=r.list.filter(function(x){return x.id!="rest"&&x.id!=RC.cur&&!busy()||busy()&&x.id!="rest"}).slice(0,2);
 return'<div class="tdyg"><div class="cah"><div class="tsh" style="margin:0">Or choose anything</div><button class="cal" onclick="hAll()">'+(RC.all?"Show less":"See all 20")+'</button></div>'+(RC.all?_ag11():'<div class="grid">'+alts.map(function(x){return rcTile(x.id)}).join("")+'</div>')+'</div>'};
var _home11=home;home=function(k){_home11(k);var h=document.querySelector("h1.lt");if(h&&h.textContent=="Today"&&document.querySelector(".grt"))h.parentNode.removeChild(h)};

/* ===== v12: remembered activity defaults (skip setup after the first run), live settings during an activity, "Activity settings" everywhere ===== */
var SETREM=true;
function cfgS(){if(!S.cfg)S.cfg={};return S.cfg}
function cfgSnap(){var o={};["open","amb","sp","bk","pr","ms","ex","iv","min","au","pk","kp"].forEach(function(k){if(sel[k]!==undefined)o[k]=sel[k]});return{sel:o,pg:cur.id=="str"?PL.goal:undefined}}
function cfgApply(id){var c=cfgS()[id];if(!c)return;for(var k in c.sel)sel[k]=c.sel[k];if(id=="str"&&c.pg&&GOALS[c.pg])PL.goal=c.pg}
var _setup12=setup;setup=function(id,force){if(busy()){_setup12(id);return}SETREM=true;
 if(!force&&cfgS()[id]){_setup12(id);cfgApply(id);go();return}_setup12(id)};
function setupFull(id){setup(id,true)}
var _go12=go;go=function(){if(PAGE=="setup"&&cur){if(SETREM)cfgS()[cur.id]=cfgSnap();else delete cfgS()[cur.id];save()}_go12()};
var _sp12=setupPage;setupPage=function(){_sp12();var b=document.querySelector(".startbar");if(b)b.innerHTML='<label class="rem"><input type="checkbox" id="remcb" '+(SETREM?"checked":"")+' onchange="SETREM=this.checked"> <span>Use these settings next time</span></label><button class="pri" onclick="go()">Start</button>'};
function hStart(id,min){var go1=function(){setup(id);if(!cfgS()[id]&&min&&sel&&!sel.open){sel.min=min;draw()}};if(busy())return askSwitch(go1,id);go1()}
/* ---- live changes while an activity runs ---- */
function liveOn(){return run&&!run.fin&&cur}
function liveCues(){if(!liveOn()||cur.id=="str"||!cur.cues)return;var tot=sel.min*60,op=!!sel.open&&!isIv(),base=op?1800:tot,reps=op?8:1;if(op)tot=base*reps;
 if(isIv()){var hp=hiitP(sel.pr);run.tot=hp.tot;run.cues=hp.cues.map(function(q){q.d=q.t<run.el?1:0;return q});run.cur=null;view();return}
 run.open=op;run.tot=tot;run.cues=[].concat.apply([],Array.apply(null,Array(reps)).map(function(_,k){return cur.cues.map(function(c,i){var x=exo(i,c[2]),t=c[0]*base+k*base;return{t:t,k:c[1],x:x[0],s:x[1]?undefined:SRC[(CITE[cur.id]||[])[i]],skip:skp(c[1],i),d:t<run.el?1:0}})}));run.cur=null;view()}
function liveAu(){if(!liveOn())return;try{clearInterval(run.mt)}catch(e){}if(ac){try{ac.close()}catch(e){}ac=null;mus=null}raStop();run.mix=null;run.aud=true;run.slAt=0;
 if(sel.au=="music"){run.mix=buildMix();run.ti=0}
 if(sel.au=="amb")ambStart(sel.amb);else if(sel.au=="music"&&(cur.bpm||sel.pk))music(run.mix[0].bpm);else if(cur.id=="drive")music(60);
 if(run.paused&&ac)ac.suspend();mpKey="";mpUpd();var e=$id("au");if(e)e.textContent=auLabel()}
var _setAu12=setAu;setAu=function(v){var was=sel.au;_setAu12(v);if(liveOn()&&v!=was)liveAu();cfgKeep()};
var _pick12=pick;pick=function(k,v){_pick12(k,v);if(!liveOn())return;if(k=="amb"||k=="pk")liveAu();else if(k=="bk"||k=="sp"){raStop();mpKey="";mpUpd()}else if(k=="ex")liveCues();cfgKeep()};
var _setLen12=setLen;setLen=function(m){_setLen12(m);if(liveOn())liveCues();cfgKeep()};
var _setPr12=setPr;setPr=function(i){_setPr12(i);if(liveOn())liveCues()};
function cfgKeep(){if(liveOn()&&cfgS()[cur.id]){cfgS()[cur.id]=cfgSnap();save()}}
/* ---- the gear on every run screen ---- */
function injGear(){if(!liveOn()||run.parked)return;var nr=document.querySelector(".nav .nr");if(nr&&!document.getElementById("actgear"))nr.insertAdjacentHTML("afterbegin",'<button class="ib" id="actgear" aria-label="Activity settings" onclick="actSet()">⚙︎</button>')}
["view","renderStr","yView","bView"].forEach(function(n){var f=window[n];if(typeof f!="function")return;window[n]=function(){var r=f.apply(this,arguments);injGear();return r}});
function actSet(){var isS=cur.id=="str",isY=cur.id=="yoga",isB=cur.id=="box",e=!isY&&!isB&&cur.ex&&cur.ex[sel.ex||0],rows=[],more=[],on=!!cfgS()[cur.id];
 if(IVA.indexOf(cur.id)>=0)rows.push(li("⚡","Format",null,sel.iv?"Intervals":"Steady","fmtSheet()"));
 if(!isS&&!isY&&!isB)rows.push(li("⏱",isIv()?"Protocol":"Length",null,esc(lenVal()),"lenSheet()"));
 rows.push(li("🎧","Audio",null,audVal(),"audSheet()"));
 if(cur.id=="med")rows.push(li("🔔","Guidance",null,medVal(),"medSheet()"));
 if(e)rows.push(li("📝",cur.wl?"Task type":"Routine",esc(e[4]||""),esc(e[0]),"routineSheet()"));
 more.push(li("🗣","Voice guidance",null,voiceOn()?"On":"Off","voiceToggle();actSet()"));more.push(li("🏃","Cartoon animation",null,animOn()?"On":"Off","animToggle();actSet()"));more.push(li("🗣","Coaching style",null,TFN[S.pref.tf],"coachSheet()"));
 if(HRACT.indexOf(cur.id)>=0)more.push(li("❤️","Heart-rate zones",null,"max "+S.hr.max,"hrSheet()"));
 if(!isS&&!isY&&cur.id!="med")more.push(li("💡","Tips and sources",null,cur.cues.length+" tips","tipsSheet()"));
 sheet(shHead("Activity settings")+'<small class="gf">Changes apply right now. Pause first if you like.</small>'+grp("",rows)+grp("",more)+grp("",[li("↺","Skip setup next time",on?"Starts with these settings":"Setup opens each time",on?"On":"Off","actDef()")]),actSet)}
function actDef(){var id=cur.id;if(cfgS()[id])delete cfgS()[id];else cfgS()[id]=cfgSnap();save();actSet()}
/* ---- More: activity defaults ---- */
function defSheet(){var ids=Object.keys(cfgS()).filter(function(i){return aOf(i)});sheet(shHead("Activity defaults")+'<small class="gf">Activities that skip setup and start with their saved settings. Open an activity and tap the gear to change anything while it runs.</small>'+(ids.length?'<div class="list">'+ids.map(function(i){var a=aOf(i);return'<div class="li" style="cursor:default"><span class="lic">'+a.e+'</span><span class="ltx"><span class="lt">'+esc(a.n)+'</span></span><button class="tx" onclick="closeSheet();setupFull(\''+i+'\')">Edit setup</button><button class="tx" onclick="delete cfgS()[\''+i+'\'];save();defSheet()">Reset</button></div>'}).join("")+'</div>':'<p class="note" style="margin:18px 2px">None yet. The first time you start an activity, leave "Use these settings next time" checked.</p>'),defSheet)}
var _moreTab12=moreTab;moreTab=function(){_moreTab12();var h=document.querySelector("h1.lt");if(!h)return;var t=document.createElement("div");t.innerHTML=grp("Activities",[li("↺","Activity defaults","Which activities skip setup",String(Object.keys(cfgS()).length),"defSheet()")]);var nx=h.nextSibling;while(t.firstChild)h.parentNode.insertBefore(t.firstChild,nx)};

/* ===== v13: custom activities and a Calendar tab (schedule activities at times, days of the week, and particular dates) ===== */
var CUB=["str","run","walk","cyc","row","swim","ell","stairs","box","dance","yoga","clean","laundry","yard","cook","study","read","tasks","med","sleep"],CATN4=["Exercise","Home","Focus","On the go and rest"];
function cuL(){if(!S.custom)S.custom=[];return S.custom}
function cuReg(c){if(aOf(c.id))return;var b=aOf(c.base)||aOf("str");A.push({id:c.id,n:c.n,e:"",bpm:b.bpm||0,mode:"glance",sub:"Your activity",custom:1,cues:[[0,"start","Begin when you are ready."],[.5,"halfway","Halfway. Keep a steady pace."],[.97,"finish","Nearly done. Finish well."]]});
 if(BUD[c.base])BUD[c.id]=BUD[c.base];if(ART[c.base])ART[c.id]=ART[c.base];var cat=CATS[c.cat]||CATS[0];if(cat[1].indexOf(c.id)<0)cat[1].push(c.id);if(c.cat==0&&REX.indexOf(c.id)<0)REX.push(c.id)}
function cuUnreg(id){var i=A.findIndex(function(a){return a.id==id});if(i>=0)A.splice(i,1);CATS.forEach(function(c){var j=c[1].indexOf(id);if(j>=0)c[1].splice(j,1)});var k=REX.indexOf(id);if(k>=0)REX.splice(k,1);delete BUD[id];delete ART[id]}
cuL().forEach(cuReg);
var CU=null,CUFROM=false;
function shTop(){var p=document.querySelector('#sheet .shp');return p?p.scrollTop:0}
function shSet(t){var p=document.querySelector('#sheet .shp');if(p)p.scrollTop=t}
function lenCtl(v,fn,inp){return seg([[15,'15'],[30,'30'],[45,'45'],[60,'60']],v,fn)+'<div class="frow" style="margin-top:8px"><span class="fl">Custom</span><input class="fin" type="number" inputmode="numeric" min="1" max="600" step="5" value="'+v+'" aria-label="Custom minutes" onchange="'+inp+'"><small>min</small></div>'}
function cuForm(id){var c=id&&cuL().find(function(x){return x.id==id});CU=c?JSON.parse(JSON.stringify(c)):{id:"",n:"",cat:0,base:"yoga",min:45};var ex=c&&calL().find(function(x){return x.act==id});CU.sch=ex?{time:ex.time,rep:ex.rep,date:ex.date||iso(new Date()),days:ex.days.slice()}:null;CU.schOpen=false;cuDraw()}
function schTxt(e){return e?(e.rep=="once"?isoDate(e.date).toLocaleDateString(undefined,{month:"short",day:"numeric"}):e.rep=="daily"?"Every day":DORD.filter(function(x){return e.days.indexOf(x)>=0}).map(function(x){return DN[x]}).join(", "))+" · "+t12(e.time):"Unscheduled"}
function cuDraw(){var tp=shTop(),c=CU,gb=CUB.map(function(i){var a=aOf(i);return'<button class="cuf'+(c.base==i?" on":"")+'" aria-label="'+esc(a.n)+'" aria-pressed="'+(c.base==i)+'" onclick="CU.base=\''+i+'\';cuDraw()">'+tileFig(i)+'<small>'+esc(a.n)+'</small></button>'}).join("");
 sheet(shHead(c.id?"Edit activity":"New activity")+'<h3 class="gh">Name</h3><input class="fin" id="cun" placeholder="Judo, Tai chi, Painting class" value="'+esc(c.n)+'" oninput="CU.n=this.value" maxlength="40">'+
 '<h3 class="gh">Category</h3>'+seg(CATN4.map(function(n,i){return[i,n.replace("On the go and rest","Rest")]}),c.cat,"cuCat")+'<h3 class="gh">Usual length</h3>'+lenCtl(c.min,"cuMin","cuMin(this.value)")+'<div class="list" style="margin-top:8px"><label class="li ckr"><input type="checkbox" '+(c.open?"checked":"")+' onchange="CU.open=this.checked||undefined"><span class="lt">Open-ended, count elapsed time</span></label></div>'+
 '<h3 class="gh">Looks like</h3><div class="cug">'+gb+'</div><small class="gf">Your activity uses this stick figure and its colors. It runs as a simple timer with start, halfway and finish cues.</small>'+
  cuSchHtml()+'<div style="margin:18px 16px 0"><button class="pri" style="width:100%" onclick="cuSave()">Save</button></div>'+(c.id?'<div style="margin:10px 16px 0"><button class="tx" style="width:100%;color:var(--bad)" onclick="cuDel()">Delete activity</button></div>':''),cuDraw);shSet(tp)}
function cuSchHtml(){var c=CU;if(CUFROM)return"";var o=c.schOpen,h='<h3 class="gh">Schedule</h3><div class="list"><button class="li" aria-expanded="'+!!o+'" onclick="cuSchTog()"><span class="lic">🗓</span><span class="ltx"><span class="lt">Schedule this activity</span></span><span class="lv">'+esc(schTxt(c.sch))+'</span><span class="chv" aria-hidden="true">'+(o?"⌄":"›")+'</span></button></div>';
 if(o&&c.sch){var e=c.sch;h+='<h3 class="gh">Starts at</h3><div class="frow"><input class="fin" type="time" value="'+e.time+'" aria-label="Start time" onchange="CU.sch.time=this.value||CU.sch.time;cuDraw()"></div><h3 class="gh">Repeat</h3>'+seg([["once","Once"],["weekly","Weekly"],["daily","Daily"]],e.rep,"cuSchRep")+
 (e.rep=="once"?'<h3 class="gh">Date</h3><div class="frow"><input class="fin" type="date" value="'+e.date+'" aria-label="Date" onchange="CU.sch.date=this.value||CU.sch.date;cuDraw()"></div>':'')+
 (e.rep=="weekly"?'<h3 class="gh">On these days</h3><div class="list" role="group" aria-label="Days of the week">'+DORD.map(function(x){return'<label class="li ckr"><input type="checkbox" '+(e.days.indexOf(x)>=0?"checked":"")+' onchange="cuSchDay('+x+',this.checked)"><span class="lt">'+FULLD[x]+'</span></label>'}).join("")+'</div>':'')+'<small class="gf">Uses the length above. An activity has one schedule. Add a routine or other setup from the Calendar.</small><div style="margin:8px 16px 0"><button class="tx" style="width:100%;color:var(--bad)" onclick="cuSchOff()">Remove schedule</button></div>'}
 return h}
function cuSchTog(){if(!CU.schOpen){CU.schOpen=true;if(!CU.sch)CU.sch={time:"18:00",rep:"once",date:iso(new Date()),days:[new Date().getDay()]}}else CU.schOpen=false;cuDraw()}
function cuSchOff(){CU.sch=null;CU.schOpen=false;cuDraw()}
function cuSchRep(v){CU.sch.rep=v;cuDraw()}
function cuSchDay(x,on){var d=CU.sch.days,i=d.indexOf(x);if(on&&i<0)d.push(x);if(!on&&i>=0)d.splice(i,1)}
function cuCat(v){CU.cat=+v;cuDraw()}function cuMin(v){CU.min=Math.max(1,Math.min(600,Math.round(+v)||CU.min));cuDraw()}
function cuSave(){var n=(CU.n||"").trim();if(!n){var e=$id("cun");if(e)e.focus();return}CU.n=n;var l=cuL(),sch=CU.sch,o0=!!CU.id;delete CU.sch;delete CU.schOpen;if(sch&&sch.rep=="weekly"&&!sch.days.length)sch.days=[new Date().getDay()];
 if(CU.id){var o=l.find(function(x){return x.id==CU.id});cuUnreg(CU.id);Object.assign(o,CU)}else{CU.id="c_"+Date.now().toString(36);l.push(CU)}
 cuReg(CU);if(!CUFROM){var olds=calL().filter(function(x){return x.act==CU.id}),old=olds[0];S.cal=calL().filter(function(x){return x.act!=CU.id});
 if(sch){S.cal.push({id:old?old.id:"e_"+Date.now().toString(36),act:CU.id,title:old?old.title:"",time:sch.time,dur:CU.min,rep:sch.rep,date:sch.date,days:sch.days.slice(),note:old?old.note:"",cfg:old?old.cfg:undefined,skip:old&&old.rep==sch.rep?old.skip:[],from:sch.rep=="once"?sch.date:(old&&old.from)||iso(new Date())});calInit();if(sch.rep=="once"){var d0=isoDate(sch.date);CAL.y=d0.getFullYear();CAL.m=d0.getMonth();CAL.sel=sch.date}}}
 save();if(CUFROM){CUFROM=false;closeSheet();EV.act=CU.id;EV.cfg=null;if(!EV.id)EV.dur=CU.min;calDraw();return}closeSheet();if(PAGE=="cal")calTab();else if(PAGE=="more")moreTab();else if(PAGE=="today")home(true)}
function cuDel(){var id=CU.id;cuUnreg(id);S.custom=cuL().filter(function(x){return x.id!=id});S.cal=calL().filter(function(e){return e.act!=id});save();closeSheet();if(PAGE=="more")moreTab();else if(PAGE=="cal")calTab();else home(true)}
function cuList(){sheet(shHead("My activities")+(cuL().length?'<div class="list">'+cuL().map(function(c){return'<button class="li" onclick="cuForm(\''+c.id+'\')"><span class="ltx"><span class="lt">'+esc(c.n)+'</span><small>'+CATN4[c.cat]+' · '+c.min+' min · '+esc(schTxt(calL().find(function(x){return x.act==c.id})))+'</small></span><span class="chv" aria-hidden="true">›</span></button>'}).join("")+'</div>':'<p class="note" style="margin:18px 2px">None yet. Add things like judo, tai chi or a painting class.</p>')+'<div style="margin:16px 16px 0"><button class="pri" style="width:100%" onclick="cuForm()">+ New activity</button></div>',cuList)}
/* ---- calendar data ---- */
function calL(){if(!S.cal)S.cal=[];return S.cal}
function iso(d){d=new Date(d);return d.getFullYear()+"-"+("0"+(d.getMonth()+1)).slice(-2)+"-"+("0"+d.getDate()).slice(-2)}
function isoDate(s){var p=s.split("-");return new Date(+p[0],+p[1]-1,+p[2])}
function t12(t){var p=t.split(":"),h=+p[0],m=p[1];return(h%12||12)+":"+m+(h<12?" am":" pm")}
function calOn(e,s){if((e.skip||[]).indexOf(s)>=0)return false;if(e.rep=="once")return e.date==s;if(s<(e.from||"0000"))return false;if(e.rep=="daily")return true;return e.days.indexOf(isoDate(s).getDay())>=0}
function calOcc(s){return calL().filter(function(e){return calOn(e,s)}).sort(function(a,b){return a.time<b.time?-1:a.time>b.time?1:0})}
function calDone(e,s){return S.hist.some(function(h){return h.d&&iso(h.d)==s&&hid(h)==e.act})}
function calName(e){var a=aOf(e.act);return e.title||(a?a.n:"Activity")}
var CAL=null,DN=["Sun","Mon","Tue","Wed","Thu","Fri","Sat"],DORD=[1,2,3,4,5,6,0];
function calInit(){if(!CAL){var n=new Date();CAL={y:n.getFullYear(),m:n.getMonth(),sel:iso(n)}}}
function calTab(){if(!(run&&run.parked)){stop();run=null;mpUpd()}calInit();PAGE="cal";tbar("cal");
 var y=CAL.y,m=CAL.m,first=new Date(y,m,1),lead=(first.getDay()+6)%7,dim=new Date(y,m+1,0).getDate(),today=iso(new Date()),cells="",i;
 for(i=0;i<lead;i++)cells+='<span></span>';
 for(i=1;i<=dim;i++){var s=y+"-"+("0"+(m+1)).slice(-2)+"-"+("0"+i).slice(-2),n=calOcc(s).length;cells+='<button class="cd'+(s==CAL.sel?" sel":"")+(s==today?" td":"")+'" aria-label="'+esc(isoDate(s).toLocaleDateString(undefined,{weekday:"long",month:"long",day:"numeric"}))+(n?", "+n+" scheduled":"")+'" onclick="CAL.sel=\''+s+'\';calTab()"><b>'+i+'</b><i'+(n?' class="on"':'')+'></i></button>'}
 var d=isoDate(CAL.sel),occ=calOcc(CAL.sel),isT=CAL.sel==today,now=new Date(),hm=("0"+now.getHours()).slice(-2)+":"+("0"+now.getMinutes()).slice(-2);
 var ag=occ.length?'<div class="list">'+occ.map(function(e){var a=aOf(e.act),dn=calDone(e,CAL.sel),rep=e.rep=="once"?"One time":e.rep=="daily"?"Every day":"Every "+DORD.filter(function(x){return e.days.indexOf(x)>=0}).map(function(x){return DN[x]}).join(", ");
  return'<div class="li" style="cursor:default"><span class="ctm">'+t12(e.time).replace(" ","<br>")+'</span><button class="ltx cbt" onclick="calEdit(\''+e.id+'\')"><span class="lt">'+esc(calName(e))+'</span><small>'+(e.open?'Open-ended':e.dur+' min')+' · '+rep+(evSum(e)?' · '+esc(evSum(e)):'')+(e.note?' · '+esc(e.note):'')+'</small></button>'+(dn?'<span class="cdn">Done</span>':(isT&&a?'<button class="tx" onclick="calGo(\''+e.act+'\',\''+e.id+'\')">Start</button>':''))+'</div>'}).join("")+'</div>':'<p class="note" style="margin:14px 4px">Nothing scheduled. Add a class, a regular workout or anything you want on the calendar.</p>';
 $('<h1 class="lt">Calendar</h1><div class="cmh"><button class="ib" aria-label="Previous month" onclick="calMo(-1)">‹</button><b>'+first.toLocaleDateString(undefined,{month:"long",year:"numeric"})+'</b><button class="ib" aria-label="Next month" onclick="calMo(1)">›</button><button class="tx" onclick="calToday()">Today</button></div>'+
 '<div class="cwk">'+DORD.map(function(x){return'<span>'+DN[x].slice(0,1)+'</span>'}).join("")+'</div><div class="cgr">'+cells+'</div>'+
 '<div class="cah2"><h3 class="gh" style="margin:0">'+esc(d.toLocaleDateString(undefined,{weekday:"long",month:"long",day:"numeric"}))+'</h3><button class="tx" onclick="calNew()">+ Schedule</button></div>'+ag+
 grp("",[li("＋","New activity",null,"","cuForm()"),li("✎","My activities",null,String(cuL().length),"cuList()")]))}
function calMo(k){CAL.m+=k;if(CAL.m<0){CAL.m=11;CAL.y--}if(CAL.m>11){CAL.m=0;CAL.y++}calTab()}
function calToday(){CAL=null;calTab()}
var _hs13=hStart;
function calGo(id,eid){var e=calL().find(function(x){return x.id==eid}),f=function(){
 if(e&&(e.cfg||e.open)){_setup12(id);var c=e.cfg||{sel:{}};for(var k in c.sel)sel[k]=c.sel[k];if(e.open&&id!="str"&&id!="yoga")sel.open=true;
  if(id=="str"){if(c.pg&&GOALS[c.pg])PL.goal=c.pg;if(c.pl){PL.items=cp(c.pl);PL.items.forEach(function(it){it.done=[]});PL.src=c.src||""}}
  if(id=="yoga"&&c.yp){YP.items=cp(c.yp);YP.rid=c.rid||null}
  if(id!="str"&&id!="yoga"&&!isIv()&&!sel.open&&e.dur)sel.min=e.dur;PAGE="calgo";go()}
 else _hs13(id,e?e.dur:undefined)};
 if(busy())return askSwitch(f,id);f()}
hStart=function(id,min){var s=iso(new Date()),n=new Date(),cur0=n.getHours()*60+n.getMinutes(),ev=calOcc(s).find(function(e){var p=e.time.split(":"),dt=+p[0]*60+ +p[1]-cur0;return e.act==id&&!calDone(e,s)&&dt<=90&&dt>=-e.dur});if(ev)calGo(id,ev.id);else _hs13(id,min)};
/* ---- schedule form ---- */
var EV=null;
function calNew(){calInit();EV={id:"",act:"yoga",title:"",time:"18:00",dur:60,rep:"once",date:CAL.sel,days:[isoDate(CAL.sel).getDay()],note:""};calDraw()}
function calEdit(id){var e=calL().find(function(x){return x.id==id});EV=JSON.parse(JSON.stringify(e));EV.occ=CAL.sel;calDraw()}
var FULLD=["Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"];
function evSum(e){var c=e.cfg;return c&&c.sum?c.sum:""}
function calDraw(){var tp=shTop(),e=EV,opts=A.map(function(a){return'<option value="'+a.id+'"'+(a.id==e.act?" selected":"")+'>'+esc(a.n)+'</option>'}).join("")+'<option value="__new">＋ New activity…</option>',a0=aOf(e.act),
 tmpl=grp("",[li("⚙️",(a0?a0.n:"Activity")+" setup",e.act=="str"?"Routine, exercises, audio":e.act=="yoga"?"Routine, poses, audio":"Audio, voice, options",e.cfg?(e.cfg.sum||"Customized"):"Default","schedSetup()")]);
 sheet(shHead(e.id?"Edit schedule":"Schedule")+'<h3 class="gh">Activity</h3><select class="fin" id="evact" onchange="evAct(this.value)">'+opts+'</select>'+tmpl+
 '<h3 class="gh">Title (optional)</h3><input class="fin" placeholder="Yoga class at the studio" value="'+esc(e.title)+'" oninput="EV.title=this.value" maxlength="50">'+
 '<h3 class="gh">Starts at</h3><div class="frow"><input class="fin" type="time" value="'+e.time+'" aria-label="Start time" onchange="EV.time=this.value||EV.time"></div>'+
 '<h3 class="gh">Length</h3>'+lenCtl(e.dur,"evDur","evDur(this.value)")+'<div class="list" style="margin-top:8px"><label class="li ckr"><input type="checkbox" '+(e.open?"checked":"")+' onchange="EV.open=this.checked||undefined"><span class="lt">Open-ended, count elapsed time</span></label></div>'+
 '<h3 class="gh">Repeat</h3>'+seg([["once","Once"],["weekly","Weekly"],["daily","Daily"]],e.rep,"evRep")+
 (e.rep=="once"?'<h3 class="gh">Date</h3><div class="frow"><input class="fin" type="date" value="'+e.date+'" aria-label="Date" onchange="EV.date=this.value||EV.date"></div>':'')+
 (e.rep=="weekly"?'<h3 class="gh">On these days</h3><div class="list" role="group" aria-label="Days of the week">'+DORD.map(function(x){return'<label class="li ckr"><input type="checkbox" '+(e.days.indexOf(x)>=0?"checked":"")+' onchange="evDay('+x+',this.checked)"><span class="lt">'+FULLD[x]+'</span></label>'}).join("")+'</div>':'')+
 '<h3 class="gh">Notes (optional)</h3><input class="fin" placeholder="Studio on Elm St, bring mat" value="'+esc(e.note)+'" oninput="EV.note=this.value" maxlength="60">'+
 '<div style="margin:18px 16px 0"><button class="pri" style="width:100%" onclick="evSave()">Save</button></div>'+
 (e.id?(e.rep!="once"?'<div style="margin:10px 16px 0"><button class="tx" style="width:100%" onclick="evSkip()">Skip '+esc(isoDate(e.occ||CAL.sel).toLocaleDateString(undefined,{month:"short",day:"numeric"}))+' only</button></div>':'')+'<div style="margin:6px 16px 0"><button class="tx" style="width:100%;color:var(--bad)" onclick="evDel()">'+(e.rep=="once"?"Delete":"Delete all")+'</button></div>':''),calDraw);shSet(tp)}
function evDur(v){EV.dur=Math.max(1,Math.min(600,Math.round(+v)||EV.dur));calDraw()}
function evAct(v){if(v=="__new"){CUFROM=true;cuForm();return}EV.act=v;EV.cfg=null;var c=cuL().find(function(x){return x.id==v});if(!EV.id){EV.dur=c?c.min:v=="yoga"?60:v=="str"?45:EV.dur;EV.open=c&&c.open||undefined}calDraw()}
function evRep(v){EV.rep=v;if(v=="weekly"&&!EV.days.length)EV.days=[isoDate(EV.date||CAL.sel).getDay()];calDraw()}
function evDay(x,on){var i=EV.days.indexOf(x);if(on&&i<0)EV.days.push(x);if(!on&&i>=0)EV.days.splice(i,1)}
/* ---- an activity is the template: its own setup page, saved with the schedule ---- */
var SCHED=false,SCH_KEEP=null;
function cp(o){return JSON.parse(JSON.stringify(o))}
function schedSetup(){var id=EV.act;if(busy()&&(id=="str"||id=="yoga")){var m=document.getElementById("evmsg");if(!m){m=document.createElement("p");m.id="evmsg";m.className="note";m.style.margin="6px 18px";m.textContent="Finish or stop the paused activity first to set this one up.";var q=document.querySelector("#sheet .shp .list");if(q)q.after(m)}return}
 SCH_KEEP={pl:cp(PL.items),src:PL.src,goal:PL.goal,yp:cp(YP.items),rid:YP.rid};SCHED=true;closeSheet();setup(id,true);var c=EV.cfg;
 if(c){for(var k in c.sel)sel[k]=c.sel[k];if(id=="str"){if(c.pg&&GOALS[c.pg])PL.goal=c.pg;if(c.pl){PL.items=cp(c.pl);PL.src=c.src||""}}if(id=="yoga"&&c.yp){YP.items=cp(c.yp);YP.rid=c.rid||null}}
 else if(id!="str"&&!sel.open&&!isIv())sel.min=EV.dur;
 draw()}
function schedSave(){var id=cur.id,sn=cfgSnap(),c={sel:sn.sel,pg:sn.pg};
 if(id=="str"){c.pl=cp(PL.items);c.src=PL.src;c.sum=(PL.items.length?PL.items.length+" exercises":"Suggested workout")+(PL.src&&/^(My routine|Suggested)/.test(PL.src)?"":"")}
 else if(id=="yoga"){c.yp=cp(YP.items);c.rid=YP.rid;c.sum=YP.items.length+" poses"}
 else c.sum=lenVal()+" · "+audVal();
 EV.cfg=c;if(id!="str"&&!isIv()&&!sel.open&&sel.min)EV.dur=sel.min;schedEnd()}
function schedEnd(){SCHED=false;if(SCH_KEEP){PL.items=SCH_KEEP.pl;PL.src=SCH_KEEP.src;PL.goal=SCH_KEEP.goal;YP.items=SCH_KEEP.yp;YP.rid=SCH_KEEP.rid;SCH_KEEP=null}var e=EV;calTab();EV=e;calDraw()}
var _sp13=setupPage;setupPage=function(){_sp13();var sb=document.querySelector(".startbar");
 if(cur&&(cur.id=="str"||cur.id=="yoga")&&sb){var nm=cur.id=="str"?(PL.src||"Pick a saved routine or a program"):(YP.rid?"Built-in routine":"Pick a saved or built-in routine");(document.querySelector(".hero.sm")||sb).insertAdjacentHTML(document.querySelector(".hero.sm")?"afterend":"beforebegin",grp("",[li("📋","Choose a routine",esc(nm),"","rtSheet()")]))}
 if(SCHED&&sb){sb.innerHTML='<button class="pri" onclick="schedSave()">Save to schedule</button>';document.querySelectorAll('.nav .ib[onclick="home()"]').forEach(function(b){b.setAttribute("onclick","schedEnd()")})}};
function rtSheet(){var y=cur.id=="yoga",L=lbS(),mine=y?L.yr:L.xr,h=shHead("Choose a routine");
 h+='<h3 class="gh">My routines</h3>'+(mine.length?'<div class="list">'+mine.map(function(r,i){return li("📋",esc(r.n),r.items.length+(y?" poses":" exercises"),"","rtMine("+i+")")}).join("")+'</div>':'<p class="note" style="margin:6px 18px">None yet. Build one in More, Your libraries.</p>');
 h+='<h3 class="gh">Built in</h3><div class="list">'+(y?YRT.map(function(r){return li("🧘",esc(r.n),null,"","rtYoga(&quot;"+r.id+"&quot;)")}).join(""):PROG.map(function(p,i){return p.sessions.map(function(s,j){return li("🏋️",esc(p.n+(p.sessions.length>1?" · "+s.n:"")),p.lv+" · "+p.dpw+" days/week","","rtProg("+i+","+j+")")}).join("")}).join(""))+'</div>';sheet(h,rtSheet)}
function rtMine(i){var y=cur.id=="yoga",r=(y?lbS().yr:lbS().xr)[i];
 if(y){YP.rid=null;YP.items=r.items.map(function(x){return{p:x.p,f:null,h:x.h,sd:"none",r:1,c:"",s:r.n}})}
 else{PL.items=r.items.filter(function(x){return X(x.id)}).map(function(x){var e=X(x.id);return{id:x.id,sets:x.sets,reps:[x.r0,x.r1],rest:e.mc=="compound"?120:75,u:e.cat=="stretching"?"s":undefined,done:[]}});PL.src="My routine · "+r.n}
 closeSheet();draw()}
function rtYoga(id){yLoad(id);closeSheet();draw()}
function rtProg(i,j){loadProg(i,j);closeSheet();draw()}
function evSave(){var e=EV;if(e.rep=="weekly"&&!e.days.length)return;if(cuL().some(function(c){return c.id==e.act}))S.cal=calL().filter(function(x){return x.act!=e.act||x.id==e.id});var o={id:e.id||"e_"+Date.now().toString(36),act:e.act,title:(e.title||"").trim(),time:e.time,dur:e.dur,open:(e.open&&e.act!="str"&&e.act!="yoga")||undefined,rep:e.rep,date:e.date,days:e.days.slice(),note:(e.note||"").trim(),cfg:e.cfg||undefined,skip:e.skip||[],from:e.from||(e.rep=="once"?e.date:iso(new Date()))},l=calL(),i=l.findIndex(function(x){return x.id==o.id});if(i>=0)l[i]=o;else l.push(o);
 if(o.rep=="once")CAL=null;save();closeSheet();if(PAGE=="cal"){calInit();if(o.rep=="once"){var d=isoDate(o.date);CAL.y=d.getFullYear();CAL.m=d.getMonth();CAL.sel=o.date}calTab()}else home(true)}
function evSkip(){var l=calL(),e=l.find(function(x){return x.id==EV.id});if(e){(e.skip=e.skip||[]).push(EV.occ||CAL.sel);save()}closeSheet();calTab()}
function evDel(){S.cal=calL().filter(function(x){return x.id!=EV.id});save();closeSheet();calTab()}
/* ---- tab bar ---- */
TBI.cal=svgI('<rect x="4" y="5" width="16" height="15" rx="2.5"/><path d="M4 10h16M9 3v4M15 3v4"/>');
tbar=function(a){var el=$id("tb");if(!el){el=document.createElement("nav");el.id="tb";el.setAttribute("aria-label","Sections");document.body.appendChild(el)}
 el.style.display="flex";el.innerHTML=[["today","Today","home()"],["cal","Calendar","calTab()"],["prog","Progress","prog()"],["more","More","moreTab()"]].map(function(t){return'<button class="tbb'+(a==t[0]?" on":"")+'"'+(a==t[0]?' aria-current="page"':"")+' onclick="'+t[2]+'">'+TBI[t[0]]+'<span>'+t[1]+'</span></button>'}).join("");$id("app").classList.add("hastb")};
/* ---- Today: scheduled items lead the suggestions ---- */
var _rcScore13=rcScore;rcScore=function(id,c){var r=_rcScore13(id,c),s=iso(c.now),n=new Date(c.now),cur=n.getHours()*60+n.getMinutes();
 calOcc(s).forEach(function(e){if(e.act!=id||calDone(e,s))return;var p=e.time.split(":"),st=+p[0]*60+ +p[1],dt=st-cur;if(dt<=90&&dt>=-e.dur){r.s+=4;r.ev=e;r.R.unshift("On your calendar at "+t12(e.time))}});return r};
var _rec13=recommend;recommend=function(now){var r=_rec13(now);r.list.forEach(function(x){if(x.ev)x.min=x.ev.dur});r.list.sort(function(a,b){return b.s-a.s});return r};
var _home13=home;
var _moreTab13=moreTab;moreTab=function(){_moreTab13();var h=document.querySelector("h1.lt");if(!h)return;var t=document.createElement("div");t.innerHTML=grp("Your activities",[li("＋","New activity","Judo, tai chi, a painting class",String(cuL().length),"cuList()")]);var nx=h.nextSibling;while(t.firstChild)h.parentNode.insertBefore(t.firstChild,nx)};

/* ===== v14: Apple Watch mockup alongside the phone prototype (shared data) ===== */
function wSheet(){sheet(shHead("Apple Watch")+'<p class="note" style="margin:6px 16px 10px">A watch-first mockup that shares this prototype\'s calendar, custom activities, saved settings and history.</p><iframe class="wfr" src="watch.html" title="Ponumika for Apple Watch mockup"></iframe>',wSheet)}
var _moreTab14=moreTab;moreTab=function(){_moreTab14();var g=Array.prototype.find.call(document.querySelectorAll("#app .list"),function(l){return/New activity/.test(l.textContent)});var h=document.querySelector("h1.lt");if(!h)return;var t=document.createElement("div");t.innerHTML=grp("Devices",[li("⌚","Apple Watch","Watch-first mockup","","wSheet()"),li("📱","iPad","Sidebar layout preview","","ipadTab()"),li("🎨","Design system","Tokens shared by phone, iPad and watch","","window.open('system.html','_blank')")]);var nx=h.nextSibling;while(t.firstChild)h.parentNode.insertBefore(t.firstChild,nx)};
window.addEventListener("storage",function(e){if(e.key!="clad5"||!e.newValue)return;try{var n=JSON.parse(e.newValue);for(var k in n)S[k]=n[k];(S.custom||[]).forEach(cuReg);if(!run||run.parked){if(PAGE=="today")home(true);else if(PAGE=="cal")calTab();else if(PAGE=="more")moreTab()}}catch(x){}});
(function(){try{if(window.top!==window||innerWidth<1180||document.documentElement.dataset.dev==="ipad")return;var f=document.createElement("iframe");f.id="wside";f.src="watch.html";f.title="Ponumika for Apple Watch mockup";document.body.appendChild(f);document.body.classList.add("withwatch")}catch(e){}})();
TBI.watch=svgI('<rect x="7" y="6.5" width="10" height="11" rx="3"/><path d="M9 6.5l.6-3.5h4.8l.6 3.5M9 17.5l.6 3.5h4.8l.6-3.5"/>');
tbar=function(a){var el=$id("tb");if(!el){el=document.createElement("nav");el.id="tb";el.setAttribute("aria-label","Sections");document.body.appendChild(el)}
 el.style.display="flex";el.innerHTML=[["today","Today","home()"],["cal","Calendar","calTab()"],["watch","Watch","watchTab()"],["prog","Progress","prog()"],["more","More","moreTab()"]].map(function(t){return'<button class="tbb'+(a==t[0]?" on":"")+'"'+(a==t[0]?' aria-current="page"':"")+' onclick="'+t[2]+'">'+TBI[t[0]]+'<span>'+t[1]+'</span></button>'}).join("");$id("app").classList.add("hastb")};
function watchTab(){if(!(run&&run.parked)){stop();run=null;mpUpd()}PAGE="watch";tbar("watch");$('<iframe class="wtabf" src="watch.html" title="Ponumika for Apple Watch mockup"></iframe>')}

var _is15=initSel;initSel=function(id,l){var s=_is15(id,l),c=cuL().find(function(x){return x.id==id});if(c&&c.open&&(!l||l.open===undefined))s.open=true;return s};

/* iPad support: device tab (a bezel around index.html?d=ipad), and the section list.
   Inside the iPad frame (html[data-dev=ipad]) the tab bar becomes a sidebar (ipad.css),
   and the preview-only Watch/iPad tabs are hidden: they are not part of the real app. */
var IPAD=document.documentElement.dataset.dev==="ipad";
TBI.cal=TBI.cal||TBI.act;
TBI.ipad=svgI('<rect x="5" y="3" width="14" height="18" rx="2.5"/><path d="M11 18h2"/>');
tbar=function(a){var el=$id("tb");if(!el){el=document.createElement("nav");el.id="tb";el.setAttribute("aria-label","Sections");document.body.appendChild(el)}
 var L=[["today","Today","home()"],["cal","Calendar","calTab()"]];
 if(!IPAD)L.push(["watch","Watch","watchTab()"],["ipad","iPad","ipadTab()"]);
 L.push(["prog","Progress","prog()"],["more","More","moreTab()"]);
 el.style.display="flex";
 el.innerHTML=(IPAD?'<div class="sbt">Ponumika</div>':'')+L.map(function(t){return'<button class="tbb'+(a==t[0]?" on":"")+'"'+(a==t[0]?' aria-current="page"':"")+' onclick="'+t[2]+'">'+TBI[t[0]]+'<span>'+NT(t[1])+'</span></button>'}).join("");
 $id("app").classList.add("hastb")}
var IPO="p";
function ipadTab(){if(!(run&&run.parked)){stop();run=null;mpUpd()}PAGE="ipad";tbar("ipad");
 $('<div class="ips"><div class="ipc"><div class="seg" role="group" aria-label="Orientation"><button id="ipp" onclick="ipadO(\'p\')">Portrait</button><button id="ipl" onclick="ipadO(\'l\')">Landscape</button></div><a class="tx" href="index.html?d=ipad" target="_blank" rel="noopener">Open full size ↗</a></div><div class="ipw" id="ipw"><div class="ipb" id="ipb"><iframe class="ipf" src="index.html?d=ipad" title="Ponumika on iPad"></iframe></div></div><p class="note" style="text-align:center">iPad layout: sidebar navigation, wider Today grid, centered sheets. Same data and features as the phone.</p></div>');
 ipadO(IPO)}
function ipadO(o){IPO=o;var b=$id("ipb"),w=$id("ipw");if(!b||!w)return;
 var W=o=="p"?820:1180,H=o=="p"?1180:820,pad=22,avail=Math.min(w.parentNode.clientWidth||innerWidth-32,1100),
 sc=Math.min(1,avail/(W+pad*2),(innerHeight-190)/(H+pad*2));if(sc<.2)sc=.2;
 b.style.width=(W+pad*2)+"px";b.style.height=(H+pad*2)+"px";b.style.transform="scale("+sc+")";
 w.style.width=((W+pad*2)*sc)+"px";w.style.height=((H+pad*2)*sc)+"px";
 var f=b.querySelector("iframe");f.style.width=W+"px";f.style.height=H+"px";
 ["p","l"].forEach(function(k){var e=$id("ip"+k);if(e){e.classList.toggle("on",k==o);e.setAttribute("aria-pressed",k==o)}})}
window.addEventListener("resize",function(){if(PAGE=="ipad")ipadO(IPO)});

/* ===== depth.js: the hidden-depth layer (docs/SUPERSET.md). More is a short list of doors;
   every capability from Platterhead, Voxglass and Cladiron lives one level down. Nothing here touches Today or Run. ===== */
function dp(){var d=S.dp=S.dp||{},D={health:0,ready:null,goal:"general",exp:"beginner",kp:1,xf:0,norm:0,rg:0,cf:0,sil:0,spd:1,slp:0,eqb:[0,0,0,0,0,0,0,0,0,0],eqp:"Flat",src:{},lang:"en",bl:["en"],sync:0,wifi:1,cache:1,sup:0,tests:{},listen:{},rw:{},rwv:"",rwr:1};
 for(var k in D)if(d[k]===undefined)d[k]=D[k];return d}
function pg(title,back,body,right){PAGE="more";tbar("more");$(nav(back||"moreTab()",title,right||"")+'<h1 class="lt">'+esc(title)+'</h1>'+body+'<div style="height:30px"></div>')}
function tgl(ico,t,sub,on,fn){return'<div class="li" style="cursor:default">'+(ico?'<span class="lic" aria-hidden="true">'+ico+'</span>':'')+'<span class="ltx"><span class="lt">'+t+'</span>'+(sub?'<small>'+sub+'</small>':'')+'</span><button class="tg'+(on?" on":"")+'" role="switch" aria-checked="'+(!!on)+'" aria-label="'+esc(t)+'" onclick="'+fn+'"><i></i></button></div>'}
function dset(k,v,redraw){dp()[k]=v;save();if(redraw)try{eval(redraw)}catch(e){}}
function dtog(k,redraw){dset(k,dp()[k]?0:1,redraw)}
/* ---------- i18n for navigation labels (first drafts, same status as Cladiron's: needs native review) ---------- */
var LANGS=[["en","English","ltr"],["de","Deutsch","ltr"],["fr","Français","ltr"],["es","Español","ltr"],["it","Italiano","ltr"],["pt","Português (Brasil)","ltr"],["nl","Nederlands","ltr"],["fi","Suomi","ltr"],["el","Ελληνικά","ltr"],["ja","日本語","ltr"],["zh","简体中文","ltr"],["ru","Русский","ltr"],["pl","Polski","ltr"],["he","עברית","rtl"],["fa","فارسی","rtl"]];
var NAVT={de:["Heute","Kalender","Fortschritt","Mehr","Watch","iPad"],fr:["Aujourd’hui","Calendrier","Progrès","Plus","Watch","iPad"],es:["Hoy","Calendario","Progreso","Más","Watch","iPad"],it:["Oggi","Calendario","Progressi","Altro","Watch","iPad"],pt:["Hoje","Calendário","Progresso","Mais","Watch","iPad"],nl:["Vandaag","Agenda","Voortgang","Meer","Watch","iPad"],fi:["Tänään","Kalenteri","Edistyminen","Lisää","Watch","iPad"],el:["Σήμερα","Ημερολόγιο","Πρόοδος","Περισσότερα","Watch","iPad"],ja:["今日","カレンダー","進捗","その他","Watch","iPad"],zh:["今天","日历","进度","更多","Watch","iPad"],ru:["Сегодня","Календарь","Прогресс","Ещё","Watch","iPad"],pl:["Dziś","Kalendarz","Postępy","Więcej","Watch","iPad"],he:["היום","יומן","התקדמות","עוד","Watch","iPad"],fa:["امروز","تقویم","پیشرفت","بیشتر","Watch","iPad"]};
var NAVI={"Today":0,"Calendar":1,"Progress":2,"More":3,"Watch":4,"iPad":5};
function NT(l){var t=NAVT[dp().lang];return t&&NAVI[l]!==undefined?t[NAVI[l]]:l}
function applyLang(){var L=dp().lang,m=LANGS.filter(function(x){return x[0]==L})[0]||LANGS[0],h=document.documentElement;h.lang=L;h.dir=m[2]}
applyLang();
/* ---------- More: a short list of doors ---------- */
moreTab=function(){stop();run=null;mpUpd();var d=dp(),nsrc=Object.keys(d.src).filter(function(k){return d.src[k]}).length;
 PAGE="more";tbar("more");
 $('<h1 class="lt">More'+(d.sup?' <span class="badge" title="Supporter">♥ Supporter</span>':"")+'</h1><form class="find" onsubmit="findGo(event)" role="search"><input id="fq" type="search" placeholder="Find music, books, exercises, poses…" aria-label="Find" autocomplete="off"></form>'+
 grp("Your activities",[li("＋","New activity","Judo, tai chi, a painting class","","cuList()"),li("↺","Activity defaults","Which activities skip setup","","defSheet()")])+
 grp("",[li("📚","Libraries","Music, books, podcasts, radio, strength, yoga","","libPage()"),li("🎓","Coach","Readiness, goals, tests, research","","coachPage()"),li("🎚","Playback","Speed, sleep timer, sound","","playbackPage()"),li("🔗","Sources",nsrc?nsrc+" connected":"Connect your own libraries","","sourcesPage()"),li("🗂","Data","Backup, export, downloads","","dataPage()")])+
 grp("",[li("⚙️","Settings","","","settingsPage()"),li("🌐","Language",(LANGS.filter(function(x){return x[0]==d.lang})[0]||LANGS[0])[1],"","langPage()"),li("🚪","Shortcuts and widgets","Siri, widgets, Control Center, CarPlay","","doorsPage()"),li("📱","Devices","Apple Watch and iPad previews, design system","","devicesPage()"),li("ⓘ","About and support","","","aboutPage()")])+'<div style="height:30px"></div>')};
function devicesPage(){pg("Devices","moreTab()",grp("",[li("⌚","Apple Watch","Watch-first mockup","","wSheet()"),li("📱","iPad","Sidebar layout preview","","ipadTab()"),li("🎨","Design system","Tokens shared by phone, iPad and watch","","window.open('system.html','_blank')")]))}
/* ---------- Find: one search over everything ---------- */
function findGo(e){if(e)e.preventDefault();var q=($id("fq")||{}).value||"";findPage(q)}
function findPage(q){q=(q||"").trim();var ql=q.toLowerCase(),hit=function(s){return s.toLowerCase().indexOf(ql)>=0},sec=[];
 if(q){lbBase();[["music","🎵","Music"],["books","📖","Audiobooks"],["pods","🎙","Podcasts"],["ex","🏋️","Exercises"],["yoga","🧘","Yoga poses"]].forEach(function(k){var r=LBD[k[0]].row,L=lbItems(k[0]).filter(function(x){var a=r(x);return hit(a[0]+" "+a[1])});if(L.length)sec.push([k,L])});
  var rs=RADIO.filter(function(s){return hit(s[1]+" "+s[2])});if(rs.length)sec.push([["radio","📻","Radio and talk"],rs.map(function(s){return{id:s[0],n:s[1]}})]);
  var tx=RTEXT.filter(function(t){return hit(t.t+" "+t.a)});if(tx.length)sec.push([["read","🔊","Read with AI"],tx])}
 var body=!q?'<p class="note">Search music, audiobooks, podcasts, radio, exercises, yoga poses and books to read aloud.</p>':sec.length?sec.map(function(s){var k=s[0],L=s[1];return'<h3 class="gh">'+k[1]+' '+k[2]+' · '+L.length+'</h3><div class="list">'+L.slice(0,4).map(function(x){var nm=x.t||x.n,sub=k[0]=="read"?x.a:(LBD[k[0]]?LBD[k[0]].row(x)[1]:"");return'<button class="li" onclick="findOpen(\''+k[0]+'\')"><span class="ltx"><span class="lt">'+esc(nm)+'</span>'+(sub?'<small>'+esc(sub)+'</small>':"")+'</span><span class="chv">›</span></button>'}).join("")+(L.length>4?'<button class="li" onclick="findOpen(\''+k[0]+'\')"><span class="ltx"><span class="lt">All '+L.length+' results</span></span><span class="chv">›</span></button>':"")+'</div>'}).join(""):'<p class="note">Nothing matches “'+esc(q)+'”.</p>';
 PAGE="more";tbar("more");FQ=q;$(nav("moreTab()","Find","")+'<form class="find" onsubmit="findGo(event)" role="search"><input id="fq" type="search" value="'+esc(q)+'" placeholder="Find" aria-label="Find" autocomplete="off"></form>'+body+'<div style="height:30px"></div>');if(!q)try{$id("fq").focus()}catch(e){}}
var FQ="";
function findOpen(k){if(k=="radio")return radioPage();if(k=="read")return readList();LBK=k;LBQ=FQ;LBF="all";LBM="items";LBR=null;LBPK=false;lbDraw()}
/* ---------- Libraries ---------- */
function libPage(){lbBase();var n=function(k){return lbItems(k).length};
 pg("Libraries","moreTab()",grp("Listen",[li("🎵","Music","Search and add from files, Jamendo, Apple Music",n("music"),"lbOpen('music')"),li("📖","Audiobooks","LibriVox and your own files",n("books"),"lbOpen('books')"),li("🔊","Read with AI","Public-domain books read aloud on this device",RTEXT.length,"readList()"),li("🎙","Podcasts","",n("pods"),"lbOpen('pods')"),li("📻","Radio and talk","Live streams from the station itself",RADIO.length,"radioPage()")])+
 grp("Train",[li("🏋️","Strength","Exercises and routines, build your own",n("ex"),"lbOpen('ex')"),li("🧘","Yoga","Poses and routines, build your own",n("yoga"),"lbOpen('yoga')")],"Libraries are stored on this device. Removing an item only hides it in Ponumika."))}
/* ---------- Coach ---------- */
function coachPage(){var d=dp();pg("Coach","moreTab()",grp("",[li("❤️","Readiness",d.health?"Using Health and your check-in":"Off","","readyPage()"),li("🎯","Goals and experience",gName(d.goal)+" · "+d.exp,"","goalSheet()"),li("📏","Tests","Strength and fitness checks you can repeat","","testsPage()")])+
 grp("Why you can trust it",[li("📚","Research and bibliography","Every study the coach cites","","regSheet()"),li("🧭","How the coach decides","Rules, in plain language","","methodSheet()")],"The coach suggests; it never prescribes. Your own plan and targets always win, and every suggestion has a way out."))}
var CGOALS=[["general","General fitness"],["strength","Strength"],["muscle","Muscle size"],["endurance","Endurance"],["calm","Calm and recovery"]];
function gName(g){return(CGOALS.filter(function(x){return x[0]==g})[0]||CGOALS[0])[1]}
function goalSheet(){var d=dp();sheet(shHead("Goals and experience")+'<h3 class="gh">Goal</h3><div class="list">'+CGOALS.map(function(g){return opt(g[1],d.goal==g[0],"dset('goal','"+g[0]+"');goalSheet();if(PAGE=='more')coachPage()")}).join("")+'</div><h3 class="gh">Experience</h3>'+seg([["beginner","New"],["intermediate","Some"],["advanced","Experienced"]],d.exp,"setExp")+'<p class="note">Goal and experience set progression: how fast loads rise, when a deload is suggested, and how hard intervals are.</p>',goalSheet)}
function setExp(v){dset("exp",v);goalSheet();if(PAGE=="more"&&$id("app").querySelector("h1")&&$id("app").querySelector("h1").textContent=="Coach")coachPage()}
function readyPage(){var d=dp(),t=new Date().toDateString(),r=d.ready&&d.ready.d==t?d.ready.v:0,
 fused=r?(r>=4&&d.health?"Ready":r>=4?"Ready":r==3?"Steady":"Take it easy"):"No check-in yet",
 why=r?'<p class="note">Sample reading for this prototype: you said '+r+'/5'+(d.health?', resting heart rate and HRV are near your 7-day baseline and you slept 7 h 10 min':"")+'. Health signals are blended with what you tell the coach, and never override it.</p>':"";
 pg("Readiness","coachPage()",grp("",[tgl("❤️","Use Apple Health","HRV, resting heart rate and sleep. Read on this device only.",d.health,"dtog('health','readyPage()')")])+
 '<h3 class="gh">How do you feel today?</h3><div class="card">'+seg([["1","1"],["2","2"],["3","3"],["4","4"],["5","5"]],""+r,"setReady")+'<div class="bar" style="margin-top:12px"><span>Readiness</span><b>'+fused+'</b></div>'+why+'</div>'+
 '<p class="note" style="margin:10px 16px">A low day changes the suggestion on Today to something gentler. A high day never forces a hard one. You can ignore all of this and the app works the same.</p>')}
function setReady(v){var d=dp();d.ready={d:new Date().toDateString(),v:+v};save();readyPage()}
function methodSheet(){sheet(shHead("How the coach decides")+'<div class="card"><ol class="how"><li><b>Eligibility.</b> Same-lift recovery, muscle-group windows, and a lower-body collision check rule things out first, with the time each becomes available again.</li><li><b>Balance.</b> What is left is scored against a balanced week: strength sets per muscle on a 4 / 8 / 12 scale, cardio minutes, and yoga as its own ring.</li><li><b>You.</b> Your goal, experience, equipment, alternatives you picked before, and readiness shape the pick. Your stated weekly targets always win.</li><li><b>Explain.</b> “Why this?” shows what was ruled out, why the winner won, and a tappable study for every claim. Without a source, the app says “No source yet”.</li></ol><p class="note">Rules are deterministic and run on this device. There is no AI guessing and no server.</p></div>')}
/* ---------- Tests (assessments) ---------- */
var TESTS=[["e1rm","Strength: estimated 1-rep max","lb or kg","Estimated from a set of 2 to 10 reps","Brzycki, JOPERD 1993","10.1080/07303084.1993.10606684",8],
 ["push","Push-ups","reps","Max reps with good form, no time limit","Yang et al., JAMA Netw Open 2019","10.1001/jamanetworkopen.2018.8341",6],
 ["pull","Pull-ups","reps","Max strict reps","",null,6],
 ["plank","Plank hold","seconds","Forearm plank until form breaks","Strand et al., J Hum Kinet 2014","10.2478/hukin-2014-0011",6],
 ["hollow","Hollow hold","seconds","Hold until your lower back lifts","",null,6],
 ["cooper","Cooper 12-minute run","metres","Farthest distance in 12 minutes, estimates VO2max","Cooper, JAMA 1968","10.1001/jama.1968.03140030033008",12],
 ["wingate","Wingate anaerobic test","watts","30 s all-out on a bike with resistance","Bar-Or, Sports Med 1987","10.2165/00007256-198704060-00001",12]];
var TB="coachPage()";function testsPage(b){TB=b||"coachPage()";var d=dp();pg("Tests",TB,'<p class="note" style="margin:0 16px 8px">Optional checks you can repeat. Results feed the coach’s starting loads and show your trend. Retest about every 6 to 12 weeks.</p>'+grp("",TESTS.map(function(t){var h=d.tests[t[0]]||[],l=h[h.length-1];return li("📏",t[1],l?"Last "+l[1]+" "+t[2]+" · "+new Date(l[0]).toLocaleDateString(undefined,{month:"short",day:"numeric"}):t[3],h.length?h.length+"×":"","testSheet('"+t[0]+"')")})))}
function testSheet(id){var t=TESTS.filter(function(x){return x[0]==id})[0],h=dp().tests[id]||[],mx=Math.max.apply(null,h.map(function(x){return x[1]}).concat([1])),due=h.length?Math.max(0,Math.round((new Date(h[h.length-1][0]).getTime()+t[6]*7*864e5-Date.now())/864e5)):0;
 sheet(shHead(t[1])+'<div class="card"><p>'+t[3]+'.</p>'+(h.length?'<div class="spark" role="img" aria-label="Past results">'+h.slice(-12).map(function(x){return'<i style="height:'+Math.max(8,Math.round(x[1]/mx*56))+'px" title="'+x[1]+'"></i>'}).join("")+'</div><small>'+(due?"Retest in about "+due+" days.":"Time to retest.")+'</small>':'<small>No result yet.</small>')+
 '<div class="bar" style="margin-top:12px"><span>Result ('+t[2]+')</span><input id="tr" type="number" inputmode="decimal" min="0" style="width:110px" aria-label="Result"></div><button class="pri" style="width:100%;margin-top:10px" onclick="testSave(\''+id+'\')">Save result</button></div><p class="note">'+(t[5]?'<a class="tx" href="https://doi.org/'+t[5]+'" target="_blank" rel="noopener">The science › '+esc(t[4])+'</a>':'No source yet')+'</p>',function(){testSheet(id)})}
function testSave(id){var v=parseFloat(($id("tr")||{}).value);if(!(v>=0))return;var d=dp();(d.tests[id]=d.tests[id]||[]).push([Date.now(),v]);save();testSheet(id);if(PAGE=="more")testsPage(TB)}
/* ---------- Playback ---------- */
var EQB=["32","64","125","250","500","1k","2k","4k","8k","16k"],EQP={Flat:[0,0,0,0,0,0,0,0,0,0],Voice:[-3,-2,-1,0,2,3,3,2,0,-1],"Bass boost":[6,5,4,2,0,0,0,0,0,0],Loudness:[5,3,0,-1,-1,0,1,3,4,5]};
function playbackPage(){var d=dp();pg("Playback","moreTab()",
 grp("Spoken word",[ '<div class="li" style="display:block;cursor:default"><span class="lt">Default speed</span><div class="seg3" style="margin-top:8px">'+seg([["1","1×"],["1.25","1.25×"],["1.5","1.5×"],["2","2×"],["3","3×"]],""+d.spd,"setSpd")+'</div><small>Each book remembers its own speed. Range 0.5× to 3.5×.</small></div>','<div class="li" style="display:block;cursor:default"><span class="lt">Sleep timer</span><div style="margin-top:8px">'+seg([["0","Off"],["15","15 min"],["30","30 min"],["60","60 min"],["ch","Chapter"]],""+d.slp,"setSlp")+'</div><small>Fades out. Wind-down always sets one for you.</small></div>',tgl("🤫","Skip silence","Shortens long pauses at your speed",d.sil,"dtog('sil','playbackPage()')")])+
 grp("Music",[tgl("🔁","Keep Playing","When the queue runs out, add tracks that match the last one: tempo within 8% and a compatible key.",d.kp,"dtog('kp','playbackPage()')"),'<div class="li" style="display:block;cursor:default"><div class="bar"><span class="lt">Crossfade</span><b id="cfv">'+(d.cf?d.cf+" s":"Off")+'</b></div><input type="range" min="0" max="12" value="'+d.cf+'" aria-label="Crossfade seconds" oninput="dset(\'cf\',+this.value);$id(\'cfv\').textContent=this.value>0?this.value+\' s\':\'Off\'"></div>',tgl("🔉","Even out volume","Normalize loudness across tracks and books",d.norm,"dtog('norm','playbackPage()')")])+
 dis("Advanced sound",d.eqp,'<div class="card">'+seg(Object.keys(EQP).map(function(k){return[k,k]}),d.eqp,"setEqp")+'<div class="eq">'+EQB.map(function(b,i){return'<label><input type="range" min="-12" max="12" value="'+d.eqb[i]+'" orient="vertical" aria-label="'+b+' Hz" oninput="setEqb('+i+',+this.value)"><small>'+b+'</small></label>'}).join("")+'</div></div>'+grp("",[tgl("📐","ReplayGain","Use gain tags in files",d.rg,"dtog('rg','playbackPage()')"),tgl("🎧","Crossfeed","Softer stereo on headphones",d.xf,"dtog('xf','playbackPage()')")]))+
 '<p class="note" style="margin:10px 16px">Preview: this prototype keeps these settings; the iPhone app applies them to every source. They never change what Today looks like.</p>')}
function setSpd(v){dset("spd",+v);playbackPage()}function setSlp(v){dset("slp",v);playbackPage()}
function setEqp(k){var d=dp();d.eqp=k;d.eqb=EQP[k].slice();save();playbackPage();var a=document.querySelector("details.dis");if(a)a.open=true}
function setEqb(i,v){var d=dp();d.eqb[i]=v;d.eqp="Custom";save()}
/* ---------- Sources ---------- */
var PROV=[["archive","archive.org","🏛","Public items, lists, collections and favorites","URL only (private lists: username and password)"],["jamendo","Jamendo","🎼","Free Creative Commons music by genre","No sign-in"],["dropbox","Dropbox","📦","Read-only access to folders you pick","OAuth with PKCE"],["gdrive","Google Drive","🗂","Only the files you choose in Google’s picker","OAuth, drive.file scope"],["onedrive","OneDrive","☁️","Read-only access to folders","OAuth with PKCE"],["pcloud","pCloud","☁️","Read-only access","OAuth"],["box","Box","📦","Read-only access","OAuth"],["subsonic","Subsonic / Navidrome","🖥","Your own server. Also Ampache and Funkwhale","Server URL, username and password"],["webdav","WebDAV","🖥","Nextcloud, ownCloud, rclone or a NAS","Server URL, username and password"],["jellyfin","Jellyfin","🖥","Your music library","Server URL, username and password"],["emby","Emby","🖥","Your music library","Server URL, username and password"],["plex","Plex","🖥","Advanced: direct server URL","Server URL and token"]];
function sourcesPage(){var d=dp();pg("Sources","moreTab()",'<p class="note" style="margin:0 16px 8px">Ponumika talks only to services you connect. Nothing is connected by default, credentials stay in this device’s Keychain, and nothing passes through a Parso server.</p>'+
 grp("Music and audio libraries",PROV.map(function(p){return li(p[2],p[1],p[3],d.src[p[0]]?"Connected":"","provSheet('"+p[0]+"')")}))+
 grp("Books",[li("🌍","Book languages",d.bl.length+" selected","","bookLangs()")],"Direct libraries appear only for languages you turn on, and every item shows its licence.")+
 grp("Sensors",[li("🫀","Heart-rate strap","Bluetooth chest strap","","sensorSheet()")]))}
function provSheet(id){var p=PROV.filter(function(x){return x[0]==id})[0],on=dp().src[id];sheet(shHead(p[1])+'<div class="card"><p>'+p[3]+'.</p><div class="bar"><span>Sign-in</span><b style="font-weight:500">'+p[4]+'</b></div><small>Preview of the connection flow. Ponumika asks Apple Keychain to hold credentials, reads only what you allow, and never copies your music.</small><button class="'+(on?"":"pri")+'" style="width:100%;margin-top:12px" onclick="provTog(\''+id+'\')">'+(on?"Disconnect":"Connect")+'</button></div>',function(){provSheet(id)})}
function provTog(id){var d=dp();d.src[id]=d.src[id]?0:1;save();provSheet(id);if(PAGE=="more")sourcesPage()}
var BLANG=[["en","English"],["de","German"],["fr","French"],["es","Spanish"],["it","Italian"],["pt","Portuguese"],["nl","Dutch"],["pl","Polish"],["fi","Finnish"],["ja","Japanese"],["zh","Chinese"],["he","Hebrew"],["fa","Persian"],["la","Latin"],["grc","Ancient Greek"]];
var BDIR={pl:["Wolne Lektury","audio + books"],it:["Liber Liber","audio + books"],fr:["Litteratureaudio","audio, CC or public domain only"],ja:["Aozora Bunko","text, public domain in Japan"],he:["Project Ben-Yehuda","text, “Public domain in Israel”"],zh:["Kanripo","text, CC BY-SA 4.0"],fa:["Ganjoor","audio, reciters allow free reuse"],la:["Perseus","text, CC BY-SA"],grc:["Perseus and First1KGreek","text, CC BY-SA"]};
function bookLangs(){var d=dp();sheet(shHead("Book languages")+'<p class="note">Choose the languages you read and listen in. Leaving all off includes every language. This is separate from the app’s own language.</p><div class="list">'+BLANG.map(function(l){var on=d.bl.indexOf(l[0])>=0,x=BDIR[l[0]];return tgl("",l[1],on&&x?x[0]+": "+x[1]:"",on,"blTog('"+l[0]+"')")}).join("")+'</div>',bookLangs)}
function blTog(c){var d=dp(),i=d.bl.indexOf(c);if(i<0)d.bl.push(c);else d.bl.splice(i,1);save();bookLangs();if(PAGE=="more")sourcesPage()}
function sensorSheet(){sheet(shHead("Heart-rate strap")+'<div class="card"><p>Pair a Bluetooth chest strap for live zones during cardio, with automatic reconnection and battery level. On Apple Watch, heart rate comes from the watch.</p><small>Available in the iPhone app.</small></div>')}
/* ---------- Data ---------- */
function dataPage(){var d=dp();pg("Data","moreTab()",grp("Backup",[li("⬇️","Export everything","One file with activities, schedules, history, library and positions","","exportAll()"),'<label class="li" style="cursor:pointer"><span class="lic">⬆️</span><span class="ltx"><span class="lt">Restore from a backup</span><small>Choose a Ponumika .json file</small></span><span class="chv">›</span><input type="file" accept=".json,application/json" style="display:none" onchange="importAll(this.files)"></label>'],'<span id="dst">Your data never leaves this device unless you export it.</span>')+
 grp("Export",[li("📄","Workouts as CSV","For spreadsheets","","exportCsv()"),li("⌚","Garmin FIT","Strength workouts, importable again","","fitSheet()"),li("🗂","Sample history",S.hist.length+" sessions","","dataSheet()")])+
 grp("Downloads",[tgl("📶","Wi-Fi only","Large downloads wait for Wi-Fi",d.wifi,"dtog('wifi','dataPage()')"),tgl("💾","Remember what I stream","Played audio is there offline next time",d.cache,"dtog('cache','dataPage()')"),li("🧹","Clear cached audio","Your library and positions stay","","clearCache()")])+
 grp("Sync",[tgl("☁️","iCloud sync","Optional. Off by default. No account of ours.",d.sync,"dtog('sync','dataPage()')")]))}
function dl(name,type,txt){var a=document.createElement("a");a.href=URL.createObjectURL(new Blob([txt],{type:type}));a.download=name;document.body.appendChild(a);a.click();setTimeout(function(){URL.revokeObjectURL(a.href);a.remove()},500)}
function exportAll(){var o={app:"Ponumika",v:1,at:new Date().toISOString(),state:S};dl("ponumika-backup-"+new Date().toISOString().slice(0,10)+".json","application/json",JSON.stringify(o));var e=$id("dst");if(e)e.textContent="Backup saved to your downloads."}
function importAll(fl){var f=fl&&fl[0];if(!f)return;var r=new FileReader();r.onload=function(){var e=$id("dst");try{var o=JSON.parse(r.result);if(o.app!="Ponumika"||!o.state)throw 0;/* never delete: merge, keeping anything already here that the backup lacks */
 for(var k in o.state)if(o.state[k]!=null)S[k]=o.state[k];save();if(e)e.textContent="Restored "+((o.state.hist||[]).length)+" sessions. Nothing here was deleted.";mpUpd()}catch(x){if(e)e.textContent="That file is not a Ponumika backup. Nothing was changed."}};r.readAsText(f)}
function exportCsv(){var rows=[["date","activity","minutes"]];S.hist.forEach(function(h){rows.push([new Date(h.d||0).toISOString().slice(0,10),h.n||h.id||"",Math.round((h.min||0)*10)/10])});dl("ponumika-history.csv","text/csv",rows.map(function(r){return r.join(",")}).join("\n"))}
function clearCache(){try{caches&&caches.keys().then(function(k){k.forEach(function(x){caches.delete(x)})})}catch(e){}var e=$id("dst");if(e)e.textContent="Cached audio cleared."}
/* ---------- Language ---------- */
function langPage(){var d=dp();pg("Language","moreTab()",'<p class="note" style="margin:0 16px 8px">Ponumika follows your iPhone’s language. Pick one here only to preview. Hebrew and Persian mirror the whole layout.</p>'+grp("",LANGS.map(function(l){return opt(l[1]+(l[2]=="rtl"?" · right to left":""),d.lang==l[0],"setLang('"+l[0]+"')")}),"Translations are first drafts and need a native speaker’s review before release. Book titles, authors and exercise names come from their catalogs."))}
function setLang(c){dset("lang",c);applyLang();langPage()}
/* ---------- Shortcuts, widgets, CarPlay ---------- */
function doorsPage(){pg("Shortcuts and widgets","moreTab()",'<p class="note" style="margin:0 16px 8px">Ways to start or resume without opening the app. Previews of the iPhone experience.</p>'+
 '<h3 class="gh">Home Screen widget</h3><div class="door wd"><small>Today</small><b>Walk · 20 min</b><span>Clear, 62° · good for outside</span></div>'+
 '<h3 class="gh">Lock Screen Live Activity</h3><div class="door la"><span>🏃 Running</span><b>12:40</b><div class="meter"><i style="width:42%"></i></div></div>'+
 '<h3 class="gh">Control Center</h3><div class="door cc"><span>⏯ Pause</span><span>😴 Sleep timer</span><span>▶ Start today’s</span></div>'+
 '<h3 class="gh">Siri and Shortcuts</h3><div class="list"><div class="li"><span class="ltx"><span class="lt">“Start my walk in Ponumika”</span></span></div><div class="li"><span class="ltx"><span class="lt">“Resume my book”</span></span></div><div class="li"><span class="ltx"><span class="lt">“Sleep timer 30 minutes”</span></span></div></div>'+
 '<h3 class="gh">CarPlay</h3><div class="door cp"><b>Driving</b><div class="cpr"><span>📖 Resume: The Art of War</span><span>🎵 Drive playlist</span><span>🎙 Podcasts</span></div></div>'+
 '<h3 class="gh">Share to Ponumika</h3><div class="list"><div class="li"><span class="ltx"><span class="lt">Add a link or file from any app</span><small>An archive.org item, a podcast feed or an audio file goes straight to your library.</small></span></div></div>')}

/* ===== depth2.js: spoken word and music depth (Read with AI, radio, listening, Keep Playing), Progress and About hooks ===== */
var RADIO=[["soma_groove","SomaFM Groove Salad","Chilled electronic","https://ice1.somafm.com/groovesalad-128-mp3"],["soma_drone","SomaFM Drone Zone","Ambient","https://ice1.somafm.com/dronezone-128-mp3"],["soma_space","SomaFM Deep Space One","Space ambient","https://ice1.somafm.com/deepspaceone-128-mp3"],["kexp","KEXP 90.3 Seattle","Music and talk","https://kexp.streamguys1.com/kexp160.aac"],["bbcws","BBC World Service","News and talk","https://stream.live.vc.bbcmedia.co.uk/bbc_world_service"],["rsc","Radio Swiss Classic","Classical","https://stream.srg-ssr.ch/m/rsc_de/mp3_128"]];
var RAD=null,RADI=null,RADS="";
function radioPage(){pg("Radio and talk","libPage()",'<p class="note" style="margin:0 16px 8px">Live streams play straight from the station. Nothing passes through Parso, and nothing is recorded or tracked.</p>'+grp("",RADIO.map(function(s){var on=RADI==s[0];return'<button class="li" onclick="radTog(\''+s[0]+'\')"><span class="lic">'+(on?"⏸":"▶")+'</span><span class="ltx"><span class="lt">'+esc(s[1])+'</span><small>'+esc(on&&RADS?RADS:s[2])+'</small></span></button>'})))}
function radTog(id){var s=RADIO.filter(function(x){return x[0]==id})[0];if(RADI==id){radStop();return radioPage()}radStop();try{if(typeof raStop=="function")raStop();speechSynthesis.cancel();RW.on=false}catch(e){}
 RAD=new Audio();RAD.src=s[3];RADI=id;RADS="Connecting…";RAD.onplaying=function(){RADS="Live";if(PAGE=="more"&&RADI==id)radioPage()};RAD.onerror=function(){RADS="Couldn’t connect. Check your connection.";if(PAGE=="more")radioPage()};RAD.play().catch(function(){});radioPage()}
function radStop(){if(RAD){try{RAD.pause();RAD.removeAttribute("src");RAD.load()}catch(e){}}RAD=null;RADI=null;RADS=""}
/* ---------- Read with AI (on-device voices; Web Speech here, AVSpeechSynthesizer on iPhone) ---------- */
var RTEXT=[{id:"pp",t:"Pride and Prejudice",a:"Jane Austen",src:"Project Gutenberg #1342",u:"https://www.gutenberg.org/ebooks/1342",p:["It is a truth universally acknowledged, that a single man in possession of a good fortune, must be in want of a wife.","However little known the feelings or views of such a man may be on his first entering a neighbourhood, this truth is so well fixed in the minds of the surrounding families, that he is considered the rightful property of some one or other of their daughters.","“My dear Mr. Bennet,” said his lady to him one day, “have you heard that Netherfield Park is let at last?”","Mr. Bennet replied that he had not."]},
 {id:"alice",t:"Alice’s Adventures in Wonderland",a:"Lewis Carroll",src:"Project Gutenberg #11",u:"https://www.gutenberg.org/ebooks/11",p:["Alice was beginning to get very tired of sitting by her sister on the bank, and of having nothing to do: once or twice she had peeped into the book her sister was reading, but it had no pictures or conversations in it, “and what is the use of a book,” thought Alice “without pictures or conversations?”"]},
 {id:"med",t:"Meditations",a:"Marcus Aurelius, trans. George Long",src:"Project Gutenberg #2680",u:"https://www.gutenberg.org/ebooks/2680",p:["Begin the morning by saying to thyself, I shall meet with the busy-body, the ungrateful, arrogant, deceitful, envious, unsocial."]}];
var RW={id:null,i:0,on:false,S:[]};
function rtSent(t){var o=[];t.p.forEach(function(p,pi){(p.match(/[^.!?]+[.!?”"]*\s*/g)||[p]).forEach(function(s){if(s.trim())o.push([pi,s])})});return o}
function readList(sh){var h=RTEXT.map(function(t){var i=dp().rw[t.id]||0;return li("📖",esc(t.t),esc(t.a)+" · "+esc(t.src),i?"Resume":"","readOpen('"+t.id+"')")}).join("");
 var foot='<p class="note">Excerpts here. The iPhone app reads the whole book from the Project Gutenberg mirror, and other public-domain text libraries, with the voices on your device. Nothing is sent anywhere.</p>';
 if(sh)sheet(shHead("Read with AI")+'<div class="list">'+h+'</div>'+foot);else pg("Read with AI","libPage()",'<div class="list">'+h+'</div>'+foot)}
function readOpen(id){var t=RTEXT.filter(function(x){return x.id==id})[0];if(RW.id!=id){rdStop();RW.id=id;RW.S=rtSent(t);RW.i=dp().rw[id]||0}readDraw()}
function readDraw(){var t=RTEXT.filter(function(x){return x.id==RW.id})[0],d=dp(),n=0,vs=[];try{vs=speechSynthesis.getVoices()||[]}catch(e){}
 var body=t.p.map(function(p,pi){var h="";RW.S.forEach(function(s,k){if(s[0]==pi){h+='<span class="rs'+(k==RW.i?" on":"")+'" id="rs'+k+'" onclick="readGo('+k+')">'+esc(s[1])+'</span>'}});return'<p>'+h+'</p>'}).join("");
 sheet(shHead(t.t,"rdClose()")+'<p class="note" style="margin:0 0 6px">'+esc(t.a)+' · <a class="tx" href="'+t.u+'" target="_blank" rel="noopener">'+esc(t.src)+'</a></p><div class="reader">'+body+'</div><div class="rdc"><button class="ib" aria-label="Previous sentence" onclick="readGo(RW.i-1)">⏮</button><button class="ib big" aria-label="'+(RW.on?"Pause":"Play")+'" onclick="readTog()">'+(RW.on?"⏸":"▶")+'</button><button class="ib" aria-label="Next sentence" onclick="readGo(RW.i+1)">⏭</button></div>'+seg([["0.85","0.85×"],["1","1×"],["1.2","1.2×"],["1.5","1.5×"]],""+d.rwr,"readRate")+(vs.length?'<div class="li" style="cursor:default;margin-top:10px"><span class="ltx"><span class="lt">Voice</span></span><select aria-label="Voice" onchange="readVoice(this.value)">'+vs.slice(0,60).map(function(v){return'<option'+(v.name==d.rwv?" selected":"")+'>'+esc(v.name)+'</option>'}).join("")+'</select></div>':'<small style="display:block;margin-top:10px">No voice is available in this browser. The iPhone app uses the voices installed on the device.</small>'),readDraw)}
function rdClose(){closeSheet();rdPill()}
function readTog(){if(RW.on){rdStop();}else{RW.on=true;try{radStop();if(typeof raStop=="function")raStop()}catch(e){}readSay()}readDraw()}
function readGo(i){i=Math.max(0,Math.min(RW.S.length-1,i));RW.i=i;dp().rw[RW.id]=i;save();if(RW.on){try{speechSynthesis.cancel()}catch(e){}readSay()}readDraw();var e=$id("rs"+i);if(e&&e.scrollIntoView)try{e.scrollIntoView({block:"nearest"})}catch(x){}}
function readSay(){if(!RW.on||RW.i>=RW.S.length){RW.on=false;rdPill();return}try{var u=new SpeechSynthesisUtterance(RW.S[RW.i][1]),d=dp(),id=RW.id;u.rate=d.rwr;var vs=speechSynthesis.getVoices();vs.forEach(function(v){if(v.name==d.rwv)u.voice=v});
 u.onend=function(){if(RW.on&&RW.id==id){RW.i++;d.rw[id]=RW.i>=RW.S.length?0:RW.i;save();if($id("rs"+RW.i)||document.querySelector(".reader"))readDraw2();readSay()}};speechSynthesis.cancel();speechSynthesis.speak(u)}catch(e){RW.on=false}}
function readDraw2(){var r=document.querySelectorAll(".reader .rs");r.forEach(function(e,k){e.classList.toggle("on",k==RW.i)});var e=$id("rs"+RW.i);if(e&&e.scrollIntoView)try{e.scrollIntoView({block:"nearest"})}catch(x){}}
function rdStop(){RW.on=false;try{speechSynthesis.cancel()}catch(e){}rdPill()}
function readRate(v){dp().rwr=+v;save();if(RW.on){try{speechSynthesis.cancel()}catch(e){}readSay()}readDraw()}
function readVoice(n){dp().rwv=n;save();if(RW.on){try{speechSynthesis.cancel()}catch(e){}readSay()}}
function rdPill(){var e=$id("rdpill");if(!RW.on||$id("sheet").style.display=="block"){if(e)e.remove();return}if(!e){e=document.createElement("button");e.id="rdpill";e.onclick=function(){readOpen(RW.id)};document.body.appendChild(e)}var t=RTEXT.filter(function(x){return x.id==RW.id})[0];e.textContent="🔊 Reading · "+t.t}
var _cs=closeSheet;closeSheet=function(){_cs();rdPill()};
/* ---------- Listening time ---------- */
setInterval(function(){var k=null,id=null,t=null;try{if(RA&&!RA.paused&&RQ){k=RQ.kind;var x=RQ.list[RQ.i]||{};id=x.id;t=x.t}else if(RW.on){k="read";id=RW.id;t=(RTEXT.filter(function(x){return x.id==RW.id})[0]||{}).t}else if(RAD&&RADI&&RADS=="Live"){k="radio";id=RADI;t=(RADIO.filter(function(x){return x[0]==RADI})[0]||[])[1]}}catch(e){}
 if(!k)return;var d=dp(),day=new Date().toISOString().slice(0,10),L=d.listen[day]=d.listen[day]||{};L[k]=(L[k]||0)+10;var T=d.lt=d.lt||{};if(id!=null){T[id]=T[id]||[0,t||"",k];T[id][0]+=10}save()},10000);
var LKN={music:"Music",book:"Audiobooks",pod:"Podcasts",read:"Read with AI",radio:"Radio"};
function listenPage(b){var d=dp(),days=[];for(var i=6;i>=0;i--){var x=new Date(Date.now()-i*864e5).toISOString().slice(0,10);days.push([x,d.listen[x]||{}])}
 var tot=function(o){return Object.keys(o).reduce(function(a,k){return a+o[k]},0)},mx=Math.max.apply(null,days.map(function(x){return tot(x[1])}).concat([60])),wk={};days.forEach(function(x){for(var k in x[1])wk[k]=(wk[k]||0)+x[1][k]});
 var top=Object.keys(d.lt||{}).map(function(k){return d.lt[k]}).sort(function(a,b){return b[0]-a[0]}).slice(0,5),mn=function(s){return s<60?"<1 min":s<3600?Math.round(s/60)+" min":(s/3600).toFixed(1)+" h"};
 pg("Listening",b||"prog()",'<div class="card"><div class="bars7" role="img" aria-label="Listening this week">'+days.map(function(x){var t=tot(x[1]);return'<div><i style="height:'+Math.max(3,Math.round(t/mx*70))+'px"></i><small>'+new Date(x[0]+"T12:00").toLocaleDateString(undefined,{weekday:"narrow"})+'</small></div>'}).join("")+'</div><div class="bar" style="margin-top:8px"><span>This week</span><b>'+mn(tot(wk))+'</b></div></div>'+
 (Object.keys(wk).length?grp("By kind",Object.keys(wk).map(function(k){return'<div class="li" style="cursor:default"><span class="ltx"><span class="lt">'+(LKN[k]||k)+'</span></span><span class="lv">'+mn(wk[k])+'</span></div>'})):"")+
 (top.length?grp("Most played",top.map(function(x){return'<div class="li" style="cursor:default"><span class="ltx"><span class="lt">'+esc(x[1])+'</span><small>'+(LKN[x[2]]||x[2])+'</small></span><span class="lv">'+mn(x[0])+'</span></div>'})):'<p class="note">Listening time appears here as you play music, books, podcasts or radio. It is counted on this device only.</p>'))}
/* ---------- Keep Playing: strict tempo + Camelot-key chain over a (sample) Sound Index ---------- */
function sidx(x){if(!x.ix){var h=0,s=String(x.id);for(var i=0;i<s.length;i++)h=(h*31+s.charCodeAt(i))>>>0;x.bpm=x.bpm||60+h%90;x.key=x.key||(((h>>>8)%12)+1)+((h>>>4)%2?"A":"B");x.ix=1}return x}
function camOK(a,b){var an=parseInt(a),bn=parseInt(b),dn=Math.abs(an-bn);return an==bn||(a.slice(-1)==b.slice(-1)&&(dn==1||dn==11))}
function kpPick(last,used){var c=AUD.music.filter(function(x){return!used[x.id]&&x.f&&(sidx(x),Math.abs(x.bpm-last.bpm)/last.bpm<=.08&&camOK(x.key,last.key))});return c.length?c[Math.floor(Math.random()*c.length)]:null}
function kpExtend(){var used={};RQ.list.forEach(function(x){used[x.id]=1});var last=sidx(RQ.list[RQ.list.length-1]),n=0;while(n<5){var x=kpPick(last,used);if(!x)break;var c=Object.assign({},x);c._why=[last.t,last.bpm,last.key];RQ.list.push(c);used[x.id]=1;last=x;n++}
 if(!n){var r=AUD.music.filter(function(x){return!used[x.id]&&x.f});if(r.length){var y=Object.assign({},r[Math.floor(Math.random()*r.length)]);y._why="shuffle";RQ.list.push(y)}}}
var _raEnded=raEnded;raEnded=function(){if(RQ&&RQ.kind=="music"&&!RQ.preview&&dp().kp&&RQ.i>=RQ.list.length-1)kpExtend();_raEnded()};
function whySheet(){var x=RQ&&RQ.list[RQ.i];if(!x)return;sidx(x);var w=x._why,body;
 if(!w)body='<p>You chose this track.</p>';else if(w=="shuffle")body='<p><b>Shuffled · no match.</b> Nothing unplayed fit the last track closely enough, so Ponumika never forces a bad blend. It picked something else instead.</p>';
 else{var dif=Math.round((x.bpm-w[1])/w[1]*1000)/10;body='<p>Added by <b>Keep Playing</b> after “'+esc(w[0])+'” ('+w[1]+' BPM, key '+w[2]+').</p><div class="bar"><span>This track</span><b>'+x.bpm+' BPM · '+x.key+'</b></div><div class="bar"><span>Tempo change</span><b>'+(dif>0?"+":"")+dif+'%</b></div><small>Rule: tempo within 8% and a key that is the same, one step around the wheel, or the relative major or minor.</small>'}
 sheet(shHead("Why this track?")+'<div class="card"><b>'+esc(x.t)+'</b><small style="display:block;margin-bottom:8px">'+esc(x.a||"")+'</small>'+body+'</div><p class="note">Preview: tempo and key are sample values in this prototype. The iPhone app analyses your own files on the device.</p>')}
var _audSheet=audSheet;audSheet=function(){_audSheet();var p=document.querySelector("#sheet .shp");if(!p)return;var h="";if(RQ&&RQ.kind=="music")h+=li("❓","Why this track?",esc(RQ.list[RQ.i].t),"","whySheet()");if(["read","study","sleep","clean","laundry","yard","cook","med","walk"].indexOf(cur.id)>=0)h+=li("🔊","Read with AI","Hear a public-domain book read aloud","","readList(1)");if(h)p.insertAdjacentHTML("beforeend",'<div class="list" style="margin-top:12px">'+h+'</div>')};
/* ---------- Progress and About hooks ---------- */
var _prog2=prog;prog=function(){_prog2();var l=document.querySelector("#app .list");if(l)l.insertAdjacentHTML("beforeend",li("📏","Tests","Strength and fitness checks","","testsPage('prog()')")+li("🎧","Listening","Time spent listening, on this device","","listenPage('prog()')"))};
var _about=aboutPage;aboutPage=function(){_about();var h=$id("app").querySelector("h3.gh");if(h)h.insertAdjacentHTML("beforebegin",grp("Support",[li("♥","Supporter badge",dp().sup?"Thank you":"Free forever. Optional, $29.99 once, unlocks nothing","","supSheet()")]))};
function supSheet(){var on=dp().sup;sheet(shHead("Support Ponumika")+'<div class="card"><p>Ponumika is free forever: every feature, no ads, no account, no tracking. If it helps you, you can make a one-time $29.99 contribution to development.</p><p><b>It unlocks nothing.</b> It only adds a Supporter badge as a thank you.</p><button class="'+(on?"":"pri")+'" style="width:100%" onclick="supTog()">'+(on?"Remove badge":"Contribute $29.99 (preview)")+'</button></div><p class="note">Preview only: nothing is charged here.</p>',supSheet)}
function supTog(){dtog("sup");supSheet();if(PAGE=="about")aboutPage()}

/* ===== Dance: its own tile, after Boxing in the Exercise group ===== */
CITE.dance=["-","-","-","-"];
ART.dance=["#ff6aa8","#4b1d6e",'<g fill="#fff" opacity=".9"><circle cx="112" cy="146" r="9"/><rect x="119" y="96" width="4" height="50"/><path d="M123 96q16 4 18 18"/><circle cx="318" cy="130" r="8"/><rect x="324" y="88" width="4" height="42"/></g><circle cx="216" cy="62" r="11" fill="#fff"/><path d="M216 74v32M216 86l-30-22M216 86l30-18M216 106l-16 22M216 106l20 18" stroke="#fff" stroke-width="6" stroke-linecap="round" fill="none"/>'];
BUD.dance=function(c){function P(lh,rh,lf,rf,ub,by){var a=arm(ub,lh[0],lh[1]+by,0,1),b=arm(ub,rh[0],rh[1]+by,0,1),l=leg(lf[0],lf[1]+by,1,-.3),r=leg(rf[0],rf[1]+by,1,-.3);return{aL:a[0],fL:a[1],aR:b[0],fR:b[1],lL:l[0],sL:l[1],lR:r[0],sR:r[1],ub:ub,by:by}}
 var A1=P([54,16],[110,70],[64,120],[90,120],5,0),B1=P([58,26],[102,26],[70,112],[90,120],0,-5),A2=P([48,70],[104,16],[70,120],[96,120],-5,0),B2=P([58,26],[102,26],[70,120],[90,112],0,-5);
 var s=PK([A1,B1,A2,B2],2.0,1);s.bg=bdGround(2.0,c)+'<g fill="'+c+'" stroke="none" opacity=".7" style="'+AN("s",.9,1.12,1,0,"30px 26px")+'"><circle cx="26" cy="30" r="4"/><rect x="29" y="14" width="2" height="16"/></g>';return s};
BDFWD.push("dance");

/* ===== boxr.js: boxing routines. Amateur (default) and Pro, plus Custom. Round and rest always configurable.
   Amateur: 2 jump rope, 2 shadow, 4 heavy bag, 1 speed bag, 1 abs. Pro: every section doubled. 5 min warm-up and cool-down. ===== */
BXR=[{id:"am",n:"Amateur",s:[2,2,4,1,1],rt:120,rs:30},{id:"pro",n:"Pro",s:[4,4,8,2,2],rt:180,rs:60},{id:"custom",n:"Custom",s:null}];
(function(){var b=S.bx=S.bx||{};if(!b.v2){b.v2=1;b.r="am";b.rt=120;b.rs=30}if(b.wu==null)b.wu=300;if(b.cd==null)b.cd=300;if(!b.c)b.c=[2,2,4,1,1]})();
var BXW="Easy jog in place, arm circles, light shadow boxing. Build up slowly and loosen your shoulders and hips.",BXC="Walk it out. Slow breathing, then gentle stretches for shoulders, hips and calves.";
function bxR(){if(S.bx.r=="custom")return{id:"custom",n:"Custom",s:S.bx.c};return BXR.find(function(r){return r.id==S.bx.r})||BXR[0]}
function bxRounds(r){return r.s.reduce(function(a,b){return a+b},0)}
function bxSecs(r){var n=bxRounds(r);return(S.bx.wu||0)+(S.bx.cd||0)+n*S.bx.rt+Math.max(0,n-1)*S.bx.rs}
function bxMinOf(r){return Math.round(bxSecs(r)/60)}
function bxSteps(){var r=bxR(),N=bxRounds(r),out=[],t=0,g=0;
 if(S.bx.wu>0){out.push({type:"warm",t0:0,dur:S.bx.wu,n:"Warm-up",f:BXW,g:0,G:N});t+=S.bx.wu}
 r.s.forEach(function(cnt,si){for(var k=0;k<cnt;k++){g++;var S0=BXS[si];out.push({type:"work",t0:t,dur:S.bx.rt,si:si,n:S0.n,rd:k+1,rds:cnt,g:g,G:N,f:S0.f[k%S0.f.length]});t+=S.bx.rt;
  if(g<N){var nxs=k+1<cnt?si:si+1;while(nxs<r.s.length&&!r.s[nxs])nxs++;var nx=k+1<cnt?{n:S0.n,rd:k+2,rds:cnt}:{n:BXS[nxs].n,rd:1,rds:r.s[nxs]};out.push({type:"rest",t0:t,dur:S.bx.rs,si:si,n:"Rest",nx:nx,g:g,G:N});t+=S.bx.rs}}});
 if(S.bx.cd>0)out.push({type:"cool",t0:t,dur:S.bx.cd,n:"Cool-down",f:BXC,g:N,G:N});
 return out}
function bxCues(st){return st.map(function(s){var x=s.type=="work"?s.n+", round "+s.g+" of "+s.G+". "+s.f:s.type=="rest"?"Rest. Next up: "+s.nx.n+", round "+s.nx.rd+" of "+s.nx.rds+".":s.n+". "+s.f;return{t:s.t0,k:"round",x:x,s:null,skip:false,d:0}})}
function bxLab(n){return n.type=="work"?n.n+" · round "+n.rd+" of "+n.rds:n.type=="rest"?"Rest":n.n}
function bUpd(){var r=run,st=r.bs,e=$id;if(!st||!e("bhd"))return;var i=0;while(i<st.length-1&&r.el>=st[i+1].t0)i++;var s=st[i];
 if(i!=r.bi){r.bi=i;var w=s.type=="work";e("bsec").textContent=w?s.n.toUpperCase()+" · ROUND "+s.rd+" OF "+s.rds:s.type=="rest"?"REST":s.n.toUpperCase();
  e("bst").innerHTML=(s.type=="warm"||s.type=="cool")?"":w?'<b style="color:var(--warm)">Work</b>':s.type=="rest"?'<b style="color:var(--mut)">Rest · next: '+esc(s.nx.n)+'</b>':'<b style="color:var(--mut)">'+s.n+'</b>';
  e("cue").textContent=w?s.f:s.type=="rest"?"Breathe, shake out your hands and sip some water. Next: "+s.nx.n+", round "+s.nx.rd+" of "+s.nx.rds+".":s.f;
  e("bnx").innerHTML=st.slice(i+1,i+3).map(function(n){return'<div class="li"><span class="ltx"><span class="lt">'+esc(bxLab(n))+'</span><small>'+fmt(n.dur)+'</small></span></div>'}).join("")||'<div class="li"><span class="ltx"><small>Last one</small></span></div>';
  sfx(w?"bell3":"bell1")}
 var left=Math.max(0,s.t0+s.dur-r.el);e("bhd").textContent=fmt(left);e("bov").textContent=s.g&&(s.type=="work"||s.type=="rest")?"Round "+s.g+" of "+s.G+" overall":"";e("tm").textContent=fmt(r.tot-r.el);e("pg").style.width=Math.min(100,r.el/r.tot*100)+"%";
 if(s.type=="work"&&left<=10&&left>0&&s.dur>=30&&!r.b10[i]){r.b10[i]=1;sfx("clack")}mpUpd()}
function bxInfo(id){var r=id=="custom"?{s:S.bx.c}:BXR.find(function(x){return x.id==id}),n=bxRounds(r),rt=id=="custom"?S.bx.rt:S.bx.rt,tot=(S.bx.wu||0)+(S.bx.cd||0)+n*S.bx.rt+(n-1)*S.bx.rs;return n+" rounds · "+Math.round(tot/60)+" min · "+r.s.join("/")}
function mmLabel(s){return s==0?"Off":s>=60?(s%60?Math.floor(s/60)+":"+("0"+s%60).slice(-2)+" min":s/60+" min"):s+" sec"}
function boxBody(){var r=bxR(),cu=S.bx.r=="custom";
 return grp("Workout",[li("🥊","Routine",esc(bxInfo(S.bx.r)),esc(r.n),"bxSheet('r')"),li("⏱","Round time",null,mmLabel(S.bx.rt),"bxSheet('t')"),li("⏸","Rest between rounds",null,mmLabel(S.bx.rs),"bxSheet('s')"),li("🔥","Warm-up",null,mmLabel(S.bx.wu),"bxSheet('wu')"),li("🧊","Cool-down",null,mmLabel(S.bx.cd),"bxSheet('cd')")],"Amateur is the default. Pro doubles every section. Round time and rest are yours to set. Drills are standard gym practice, not from a trial.")+
 grp("Sections",BXS.map(function(s,i){return'<div class="li" style="cursor:default"><span class="lic" aria-hidden="true">'+s.e+'</span><span class="ltx"><span class="lt">'+esc(s.n)+'</span><small>'+r.s[i]+(r.s[i]==1?" round":" rounds")+'</small></span></div>'}))}
function bxStep(k,v){return'<div class="li" style="cursor:default"><span class="ltx"><span class="lt">Custom</span></span><span class="bxs"><button aria-label="Less" onclick="bxNudge(\''+k+'\',-1)">−</button><b>'+mmLabel(v)+'</b><button aria-label="More" onclick="bxNudge(\''+k+'\',1)">+</button></span></div>'}
var BXN={t:[15,30,600,"rt"],s:[5,10,180,"rs"],wu:[60,0,1200,"wu"],cd:[60,0,1200,"cd"]};
function bxNudge(k,d){var c=BXN[k];if(k=="c0"){return}var v=S.bx[c[3]]+d*c[0];S.bx[c[3]]=Math.max(c[1],Math.min(c[2],v));save();bxSheet(k);if(PAGE=="setup")draw();if(OPTON())optDraw()}
function OPTON(){return typeof OPTID!="undefined"&&OPTID&&document.querySelector("#sheet .ophead")}
function bxSheet(k){var h,o;
 if(k=="r"){h="Routine";o=BXR.map(function(r){return opt(esc(r.n),S.bx.r==r.id,"bxSet('r','"+r.id+"')",esc(bxInfo(r.id)))})}
 else if(k=="c"){h="Rounds";o=BXS.map(function(s,i){return'<div class="li" style="cursor:default"><span class="lic">'+s.e+'</span><span class="ltx"><span class="lt">'+esc(s.n)+'</span></span><span class="bxs"><button aria-label="Fewer" onclick="bxRd('+i+',-1)">−</button><b>'+S.bx.c[i]+'</b><button aria-label="More" onclick="bxRd('+i+',1)">+</button></span></div>'})}
 else if(k=="t"){h="Round time";o=[120,180].map(function(v){return opt(v/60+" minutes",S.bx.rt==v,"bxSet('t',"+v+")",v==180?"Pro round":"Amateur round")}).concat([bxStep("t",S.bx.rt)])}
 else if(k=="s"){h="Rest between rounds";o=[30,60].map(function(v){return opt(v==60?"1 minute":"30 seconds",S.bx.rs==v,"bxSet('s',"+v+")",v==60?"Pro rest":"Amateur rest")}).concat([bxStep("s",S.bx.rs)])}
 else{h=k=="wu"?"Warm-up":"Cool-down";o=[0,300,600].map(function(v){return opt(v?v/60+" minutes":"Off",S.bx[k]==v,"bxSet('"+k+"',"+v+")",v==300?"Default":"")}).concat([bxStep(k,S.bx[k])])}
 sheet(shHead(h)+'<div class="list" role="radiogroup">'+o.join("")+'</div>'+(k=="r"?'<div style="margin:10px 0"><button class="tx" onclick="bxSet(\'r\',\'custom\');bxSheet(\'c\')">Set rounds yourself</button></div>':""),function(){bxSheet(k)})}
function bxRd(i,d){S.bx.c[i]=Math.max(0,Math.min(12,S.bx.c[i]+d));if(!bxRounds({s:S.bx.c}))S.bx.c[i]=1;S.bx.r="custom";save();bxSheet("c");if(PAGE=="setup")draw();if(OPTON())optDraw()}
function bxSet(k,v){if(k=="r"){S.bx.r=v;var d=BXR.find(function(x){return x.id==v});if(d&&d.rt){S.bx.rt=d.rt;S.bx.rs=d.rs}}else if(k=="t")S.bx.rt=v;else if(k=="s")S.bx.rs=v;else S.bx[k]=v;save();if(k=="r"&&v=="custom")return;var op=OPTON();if(!op)closeSheet();if(PAGE=="setup")draw();if(op)optDraw()}

/* ===== calm.js: the "Wizard of Oz" pass. One big button per moment, almost no text, the stick figure everywhere.
   Everything that existed is still here, one gesture deeper: long-press / the ⋯ button for options, ⓘ for sources,
   More for libraries, coach, sound, data and settings. Loaded last so it only changes presentation. ===== */
function pgAttr(){try{document.body.dataset.pg=PAGE;if(PAGE!="run")document.body.dataset.sr=""}catch(e){}}
var _tbarC=tbar;tbar=function(a){var r=_tbarC(a);pgAttr();return r};
var _noTbC=noTb;noTb=function(){_noTbC();pgAttr()};
/* ---------- one-tap start: no setup page unless you ask ---------- */
var _setupC=setup;
function begin(id,min){var go1=function(){_setupC(id);cfgApply(id);if(min&&sel&&!sel.open)sel.min=min;go()};
 if(busy()){if(PARK.cur.id==id){resumeRun();return}askSwitch(go1,id);return}go1()}
setup=function(id,force){if(force){_setupC(id,true);return}begin(id)};
hStart=function(id,min){begin(id,min)};
SETREM=true;
var _goC=go;go=function(){if(cur&&sel&&cfgS){cfgS()[cur.id]=cfgSnap();save()}_goC()};
/* ---------- Today ---------- */
function cmGo(id,min){begin(id,min)}
function cmFig(id){return'<span class="cmfig" aria-hidden="true">'+rcFig(id)+'</span>'}
home=function(k){if(!(k===true||(run&&run.parked))){stop();run=null;PARK=null}mpUpd();PAGE="today";tbar("today");
 var r=recommend(),c=r.ctx,L=r.list,d=new Date(c.now),date=d.toLocaleDateString(undefined,{weekday:"long",month:"long",day:"numeric"}),
 wx=c.wx?'<span class="cmwx">'+(c.wx.c=="rain"?"🌧":c.wx.t<40?"❄️":c.wx.t>90?"🔥":"☀️")+" "+esc(rcTemp(c.wx.t))+"</span>":"",
 hero="",tot=0;
 c.today.forEach(function(x){tot+=x.min||0});
 if(busy()){var pc=PARK.cur,g0=ART[pc.id]||["#2a6f6f","#10303a"];RC.cur=pc.id;
  hero='<div class="cmhero" style="background:linear-gradient(160deg,'+g0[0]+','+g0[1]+')">'+cmFig(pc.id)+'<div class="cmt"><h2>'+esc(pc.n)+'</h2><span>'+fmt(run.el)+'</span></div><button class="cmgo" style="color:'+rcDark(g0[0])+'" onclick="resumeRun()">Resume</button></div>'}
 else if(L.length){var i=RC.skip%Math.min(L.length,6),p=L[i],isR=p.id=="rest",a=isR?{n:"Rest day",e:"",id:"sleep"}:aOf(p.id),g=ART[a.id]||["#2a6f6f","#10303a"];RC.cur=p.id;
  var sub=isR?"You earned it":p.ev?t12(p.ev.time):(p.id=="str"?"":p.min+" min"),ttl=p.ev&&p.ev.title?p.ev.title:a.n;
  hero='<div class="cmhero" style="background:linear-gradient(160deg,'+g[0]+','+g[1]+')">'+
   '<div class="cmtools"><button class="cmi" aria-label="Why this" onclick="hWhy()">ⓘ</button><button class="cmi" aria-label="Something else" onclick="hNext()">⇄</button>'+(isR?'':'<button class="cmi" aria-label="Options" onclick="optSheet(\''+p.id+'\')">⋯</button>')+'</div>'+
   cmFig(a.id)+'<div class="cmt"><h2>'+esc(ttl)+'</h2>'+(sub?'<span>'+esc(sub)+'</span>':"")+'</div>'+
   (isR?'<button class="cmgo" style="color:'+rcDark(g[0])+'" onclick="hRest()">Log rest</button>':'<button class="cmgo" data-id="'+p.id+'" style="color:'+rcDark(g[0])+'" onclick="cmGo(\''+p.id+'\','+(p.min||0)+')">Start</button>')+'</div>'}
 var alts=L.filter(function(x){return x.id!="rest"&&x.id!=RC.cur}).slice(0,2);
 $('<div class="cm"><div class="cph"><small>'+esc(date)+wx+'</small><h1 class="lt">'+rcGreet(c.h)+'</h1></div>'+hero+
  (RC.all?'<div class="tdyg">'+_ag11()+'</div>':'<div class="grid cmalt">'+alts.map(function(x){return rcTile(x.id)}).join("")+'</div>')+
  '<div class="cmfoot"><button class="cal" onclick="hAll()">'+(RC.all?"Show less":"All activities")+'</button>'+(tot?'<button class="cal" onclick="prog()">'+Math.round(tot)+' min today</button>':"")+'</div></div>')};
/* long-press (or right-click) any Start or tile for its options */
(function(){var T=null,LP=false;
 function idOf(el){var t=el.closest&&el.closest(".tile,.cmgo");if(!t)return null;if(t.dataset&&t.dataset.id)return t.dataset.id;var m=/setup\('([a-z]+)'/.exec(t.getAttribute("onclick")||"");return m?m[1]:null}
 document.addEventListener("pointerdown",function(e){LP=false;var id=idOf(e.target);if(!id||PAGE!="today")return;clearTimeout(T);T=setTimeout(function(){LP=true;optSheet(id)},480)},true);
 ["pointerup","pointercancel","pointermove"].forEach(function(n){document.addEventListener(n,function(){clearTimeout(T)},true)});
 document.addEventListener("click",function(e){if(LP){LP=false;e.stopPropagation();e.preventDefault()}},true);
 document.addEventListener("contextmenu",function(e){var id=idOf(e.target);if(id&&PAGE=="today"){e.preventDefault();optSheet(id)}},true)})();
/* ---------- options: three things, then "More" ---------- */
var OPTID=null;
function optSheet(id){if(busy())return;var a=aOf(id);if(!a)return;cur=a;sel=initSel(id,S.last.id==id?S.last:{});cfgApply(id);OPTID=id;optDraw()}
function optSave(){cfgS()[OPTID]=cfgSnap();save()}
function optDraw(){var a=cur,isS=a.id=="str",isY=a.id=="yoga",isB=a.id=="box",iv=isIv(),g=ART[a.id]||["#2a6f6f","#10303a"],
 box=isB?'<div class="oprow"><b>Routine</b>'+seg([["am","Amateur"],["pro","Pro"],["custom","Custom"]],S.bx.r,"optBx")+'</div><div class="oprow"><b>Round</b>'+seg([["120","2 min"],["180","3 min"]],String(S.bx.rt),"optBt")+'</div><div class="oprow"><b>Rest</b>'+seg([["30","30 s"],["60","1 min"]],String(S.bx.rs),"optBs")+'</div>':"",
 lens=(isS||isY||isB||a.id=="med"||iv)?"":'<div class="oprow"><b>Length</b>'+seg([["15","15"],["30","30"],["45","45"],["60","60"],["0","∞"]],sel.open?"0":String(sel.min),"optLen")+'</div>',
 au=[["music","Music"]];if(AMBA.indexOf(a.id)>=0)au.push(["amb","Calm"]);au.push(["book","Book"],["pod","Talk"],["none","Quiet"]);
 sheet('<div class="ophead" style="background:linear-gradient(160deg,'+g[0]+','+g[1]+')">'+cmFig(a.id)+'<h2>'+esc(a.n)+'</h2></div>'+lens+box+
  '<div class="oprow"><b>With</b>'+seg(au,sel.au,"optAu")+'</div>'+
  '<div class="opmore"><button class="tx" onclick="closeSheet();setup(\''+a.id+'\',true)">More options</button></div>'+
  '<button class="pri opgo" onclick="closeSheet();cmGo(\''+a.id+'\',0)">Start</button>',optDraw)}
function optBx(v){bxSet('r',v);if(v=='custom'){closeSheet();bxSheet('c')}else optDraw()}function optBt(v){bxSet('t',+v)}function optBs(v){bxSet('s',+v)}
function optLen(v){if(v=="0"){sel.open=true;sel.min=30}else{sel.open=false;sel.min=+v}optSave();optDraw()}
function optAu(v){sel.au=v;optSave();optDraw()}
/* ---------- run: figure, time, one line, one button ---------- */
function rvInit(){var ok=PAGE=="run"&&$id("buddy")&&$id("cue")&&$id("pz");if(!ok){if(document.body.dataset.rv=="1")document.body.dataset.rv="";return false}
 if(document.body.dataset.rv=="1"&&$id("pz").className=="cmpz")return true;document.body.dataset.rv="1";
 var g=ART[cur.id]||["#2a6f6f","#10303a"],b=$id("buddy");if(b)b.style.cssText="position:relative;overflow:hidden";
 document.documentElement.style.setProperty("--rv1",g[0]);document.documentElement.style.setProperty("--rv2",g[1]);
 var f=document.querySelector("button[onclick='done()']");if(f){f.textContent="End";f.className="cmend"}
 $id("pz").className="cmpz";return true}
var _viewC=view;view=function(){_viewC();rvInit()};
var _updC=upd;upd=function(){_updC();if(!rvInit())return;var c=$id("cue"),q=run&&run.cur;if(!c)return;
 var key=q?q.x:"";if(c.dataset.k===key&&c.firstChild&&c.firstChild.className=="cx")return;if(!q&&!c.innerHTML)return;c.dataset.k=key;
 c.innerHTML=q?'<span class="cx">'+esc(q.x)+'</span><button class="ci" aria-label="Source" onclick="cueSrc()">ⓘ</button>':"";c.classList.toggle("empty",!q)};
function cueSrc(){var q=run&&run.cur;if(!q)return;sheet(shHead("Source")+'<div class="card"><p>'+esc(q.x)+'</p><small>'+srcLine(q.s)+'</small></div>')}
/* the pause button label is rewritten by pause(); keep it short */
var _pauseC=pause;pause=function(){_pauseC();var z=$id("pz");if(z)z.textContent=run&&run.paused?"Resume":"Pause"};
/* ---------- summary: a smile, one line, Done ---------- */
var _doneR=doneRender;doneRender=function(o){_doneR(o);var app=$id("app"),h=app.querySelector("h1.lt");if(!h)return;
 var line=app.querySelector(".card p");var big=document.createElement("div");big.className="cmsum";var gs=ART[cur.id]||["#2a6f6f","#10303a"];big.style.background="linear-gradient(160deg,"+gs[0]+","+gs[1]+")";big.innerHTML=cmFig(cur.id)+'<h1 class="lt">Nice.</h1><p>'+(line?line.textContent:"")+'</p>';
 var firstCard=h.nextElementSibling;h.replaceWith(big);if(firstCard&&firstCard.classList.contains("card"))firstCard.remove();
 var n=null;app.querySelectorAll("h3.gh").forEach(function(x){if(!n&&/^Notes$/.test(x.textContent))n=x});var btn=app.querySelector("button.pri");
 if(n&&btn){var d=document.createElement("details");d.className="dis cmmore";d.innerHTML='<summary><span>More</span></summary><div class="disb"></div>';var box=d.querySelector(".disb"),x=n;while(x&&x!==btn){var nx=x.nextElementSibling;box.appendChild(x);x=nx}btn.parentNode.insertBefore(d,btn)}};
/* ---------- More: six doors ---------- */
function actHub(){pg("Activities","moreTab()",grp("",[li("＋","New activity","","","cuList()"),li("↺","Saved settings","","","defSheet()")]))}
function setHub(){var d=dp();pg("Settings","moreTab()",grp("",[li("⚙️","Preferences","","","settingsPage()"),li("🌐","Language","","","langPage()"),li("🚪","Widgets and Siri","","","doorsPage()"),li("📱","Devices","","","devicesPage()"),li("♥","About and support",d.sup?"Supporter":"","","aboutPage()")]))}
moreTab=function(){stop();run=null;mpUpd();var d=dp();PAGE="more";tbar("more");
 $('<div class="cm"><div class="cph"><h1 class="lt">More'+(d.sup?' <span class="badge" title="Supporter">♥</span>':"")+'</h1></div><form class="find" onsubmit="findGo(event)" role="search"><input id="fq" type="search" placeholder="Find" aria-label="Find" autocomplete="off"></form>'+
 grp("",[li("🏃","Activities","","","actHub()"),li("📚","Library","","","libPage()"),li("🎓","Coach","","","coachPage()"),li("🎚","Sound","","","playbackPage()"),li("🗂","Data","","","dataPage()"),li("⚙️","Settings","","","setHub()")])+'<div style="height:30px"></div></div>')};
/* Library gains the connect rows so More stays short */
var _libPageC=libPage;libPage=function(){_libPageC();var l=document.querySelectorAll("#app .list");if(l.length)l[l.length-1].insertAdjacentHTML("beforeend",li("🔗","Connect","","","sourcesPage()"))};
/* shorter lead-ins on the second level */
(function(){var rep=[[/<p class="note" style="margin:0 16px 8px">Ponumika talks only[^<]*<\/p>/,'<p class="note" style="margin:0 16px 8px">Nothing is connected unless you connect it.</p>'],
 [/<p class="note" style="margin:0 16px 8px">Optional checks you can repeat[^<]*<\/p>/,'']];
 var _sp=sourcesPage;sourcesPage=function(){_sp();var n=document.querySelector("#app .note");if(n)n.textContent="Nothing is connected unless you connect it."};
 var _tp=testsPage;testsPage=function(b){_tp(b);var n=document.querySelector("#app .note");if(n)n.remove()};
 var _lp=langPage;langPage=function(){_lp();var n=document.querySelector("#app .note");if(n)n.textContent="Hebrew and Persian mirror the layout."};
 var _dp=doorsPage;doorsPage=function(){_dp();var n=document.querySelector("#app .note");if(n)n.remove()}})();
/* ===================== second pass: Strength, Yoga, Boxing, Calendar, Progress ===================== */
/* ---- Strength run: figure, one exercise, weight and reps, Log set ---- */
function strCalm(){var a=$id("app");if(!a)return;document.body.dataset.sr="1";var g=ART.str||["#2a6f6f","#10303a"];document.documentElement.style.setProperty("--rv1",g[0]);document.documentElement.style.setProperty("--rv2",g[1]);
 var lp=$id("lp");if(lp&&!lp.closest("details")){var lab=lp.closest("label");if(lab){var d=document.createElement("details");d.className="dis effort";d.innerHTML='<summary><span>Effort</span></summary><div class="disb"></div>';lab.parentNode.insertBefore(d,lab);d.querySelector(".disb").appendChild(lab)}}
 var h=null;a.querySelectorAll("h3.gh").forEach(function(x){if(/^Up next$/i.test(x.textContent))h=x});
 if(h){var l=h.nextElementSibling;if(l&&l.classList.contains("list")){var li=l.children;for(var i=li.length-2;i>=1;i--)li[i].remove();var last=l.lastElementChild;if(last&&li.length>1){}h.remove()}}
 var r=$id("rest");if(r)r.style.display=(run&&run.rest>0)?"":"none"}
var _rsC=renderStr;renderStr=function(){_rsC.apply(this,arguments);strCalm()};
var _usC=updStr;updStr=function(){_usC.apply(this,arguments);var r=$id("rest");if(r&&run)r.style.display=run.rest>0?"":"none"};
var _rmC=runMoreSheet;runMoreSheet=function(){_rmC();var l=document.querySelector("#sheet .shp .list");if(l)l.insertAdjacentHTML("afterbegin",li("⚙︎","Settings","","","actSet()"))};
var _bkC=backRun;backRun=function(){document.body.dataset.sr="";return _bkC.apply(this,arguments)};
/* ---- Calendar: the month, the day, one plus ---- */
var _calC=calTab;calTab=function(){_calC();var a=$id("app");if(!a)return;
 var tail=a.lastElementChild;if(tail&&tail.classList.contains("list")&&/New activity/.test(tail.textContent))tail.remove();else a.querySelectorAll(".list").forEach(function(x){if(/My activities/.test(x.textContent))x.remove()});
 var sc=a.querySelector(".cah2 .tx");if(sc){sc.className="cmplus";sc.setAttribute("aria-label","Schedule");sc.textContent="＋"}
 var n=a.querySelector("p.note");if(n&&/Nothing scheduled/.test(n.textContent)){var f=document.createElement("div");f.className="cmempty";f.innerHTML='<span class="cmfig" aria-hidden="true" style="background:linear-gradient(160deg,'+(ART.yoga||["#2a6f6f"])[0]+','+(ART.yoga||["","#10303a"])[1]+')">'+tileFig("yoga")+'</span><span>Nothing planned</span>';n.replaceWith(f)}};
/* ---- Progress: one number, a row per activity ---- */
function pth(id){var g=ART[id]||["#2a6f6f","#10303a"];return'<span class="pth" style="background:linear-gradient(160deg,'+g[0]+','+g[1]+')" aria-hidden="true">'+tileFig(id)+'</span>'}
function prRow(t,sub,val,fn,id){return'<button class="li prr" onclick="'+fn+'">'+(id?pth(id):'')+'<span class="ltx"><span class="lt">'+t+'</span>'+(sub?'<small>'+sub+'</small>':'')+'</span><span class="lv">'+(val||"")+'</span><span class="chv" aria-hidden="true">›</span></button>'}
prog=function(){stop();run=null;mpUpd();PAGE="prog";tbar("prog");var per=PG.per,m={},tr=0,AB=allBadges(),earned=AB.filter(function(b){return b.e}).length;
 S.hist.forEach(function(h){if(!inPer(h,per))return;var id=hid(h);m[id]=(m[id]||0)+h.min;tr+=h.min});
 var ids=Object.keys(m).filter(function(i){return aOf(i)}).sort(function(a,b){return m[b]-m[a]}),acc=0,st=ids.map(function(id){var i=A.indexOf(aOf(id)),a0=acc/tr*100;acc+=m[id];return PC[(i<0?13:i)%PC.length]+" "+a0.toFixed(2)+"% "+(acc/tr*100).toFixed(2)+"%"}).join(","),
 ring=tr?'conic-gradient('+st+')':'var(--line)';
 $('<div class="cm"><div class="cph"><h1 class="lt">Progress</h1></div>'+seg([["today","Today"],["week","Week"],["all","All"]],per,"setPer")+
 '<div class="prh"><div class="pie" role="img" aria-label="Time by activity" style="background:'+ring+'"><span>'+(tr?dm(tr):"0")+'</span></div></div>'+
 (ids.length?'<div class="list">'+ids.map(function(id){return prRow(esc(aOf(id).n),"",dm(m[id]),"progAct('"+id+"')",id)}).join("")+'</div>':'<div class="cmempty"><span>Nothing yet</span></div>')+
 '<div class="list" style="margin-top:16px">'+prRow("Awards","",earned+" of "+AB.length,"awardsSheet()")+prRow("Tests","","","testsPage('prog()')")+prRow("Listening","","","listenPage('prog()')")+prRow("Data","",S.hist.length+"","dataSheet()")+'</div><div style="height:30px"></div></div>')};
var _paC=progAct;progAct=function(id){_paC(id);var a=$id("app"),ac=aOf(id),s=aStats(id),now=Date.now(),g=ART[id]||["#2a6f6f","#10303a"],days=[],dl=[],mx=1;
 for(var i=6;i>=0;i--){var d0=dayStart(now)-i*DAY,v=sum(s.L.filter(function(h){return h.d>=d0&&h.d<d0+DAY}),function(h){return h.min});days.push(v);mx=Math.max(mx,v);dl.push(new Date(d0).toLocaleDateString(undefined,{weekday:"narrow"}))}
 var nav=a.querySelector(".nav"),rest=[];var x=nav&&nav.nextElementSibling;while(x){rest.push(x);x=x.nextElementSibling}
 var box=document.createElement("details");box.className="dis cmmore";box.innerHTML='<summary><span>More</span></summary><div class="disb"></div>';rest.forEach(function(n){box.querySelector(".disb").appendChild(n)});
 var top=document.createElement("div");top.className="cm";top.innerHTML='<div class="cmsum" style="background:linear-gradient(160deg,'+g[0]+','+g[1]+')">'+cmFig(id)+'<h1 class="lt">'+esc(ac.n)+'</h1></div>'+
  '<div class="pnum"><div><b>'+dm(s.wm)+'</b><small>This week</small></div><div><b>'+dm(s.min)+'</b><small>All time</small></div></div><div class="spark7" role="img" aria-label="Last 7 days">'+days.map(function(v,i){return'<div><i style="height:'+Math.max(4,Math.round(v/mx*64))+'px"></i><small>'+dl[i]+'</small></div>'}).join("")+'</div>';
 top.appendChild(box);nav.insertAdjacentElement("afterend",top)};
/* ===================== third pass: the remaining pages ===================== */
/* ---- Drive (voice only): same figure, time, Pause ---- */
var _viewV=view;view=function(){_viewV();var v=document.querySelector("#app .voice");if(!v){if(document.body.dataset.rv=="v")document.body.dataset.rv="";return}
 document.body.dataset.rv="v";var g=ART[cur.id]||["#2a6f6f","#10303a"];document.documentElement.style.setProperty("--rv1",g[0]);document.documentElement.style.setProperty("--rv2",g[1]);
 var pz=$id("pz");if(pz)pz.className="cmpz";var e=v.querySelector("button[onclick='done()']");if(e){e.className="cmend";e.textContent="End"}
 v.querySelectorAll("small,p").forEach(function(x){if(/Eyes on the road|voice only/.test(x.textContent))x.remove()})};
/* ---- About: a figure, the name, four rows ---- */
var _aboutC=aboutPage;aboutPage=function(){_aboutC();var a=$id("app"),nav=a.querySelector(".nav");if(!nav)return;var sup=dp().sup;
 var cards=[],h=null;a.querySelectorAll("h3.gh").forEach(function(x){cards.push([x.textContent,x.nextElementSibling])});
 var get=function(t){var r=cards.filter(function(c){return c[0]==t})[0];return r?r[1].outerHTML:""};
 var g=ART.yoga||["#2a6f6f","#10303a"];
 var body='<div class="cm"><div class="cmsum" style="background:linear-gradient(160deg,'+g[0]+','+g[1]+')">'+cmFig("yoga")+'<h1 class="lt">Ponumika</h1><p>by Parso</p></div>'+
  grp("",[li("♥","Supporter badge",sup?"Thank you":"","","supSheet()"),li("🔒","Principles","","","abSheet('Principles')"),li("📚","Evidence and credits","","","abSheet('Credits')"),li("⚕︎","Please note","","","abSheet('Please note')")])+'</div>';
 window.AB_HTML={Principles:get("Principles"),Credits:get("Credits")+get("Evidence behind the tips")+get("Music and sound credits"),"Please note":get("Please note")};
 nav.insertAdjacentHTML("afterend",body);var x=nav.nextElementSibling.nextElementSibling;while(x){var n=x.nextElementSibling;x.remove();x=n}var h=a.querySelector("h1.lt:not(.cmsum h1)");if(h&&!h.closest(".cm"))h.remove()};
function abSheet(k){sheet(shHead(k)+(AB_HTML[k]||""))}
/* ---- Awards: a figure and a row of dots per activity ---- */
awardsSheet=function(){var AB=allBadges(),ge=globalBadges(),dots=function(L){return'<span class="dots">'+L.map(function(b){return'<i class="'+(b.e?"on":"")+'" title="'+esc(b.l)+'"></i>'}).join("")+'</span>'};
 sheet(shHead("Awards")+'<div class="list">'+(ge.length?'<div class="li" style="cursor:default"><span class="pth" style="background:linear-gradient(160deg,#ffc247,#f07e3a)"></span><span class="ltx"><span class="lt">Overall</span></span>'+dots(ge)+'</div>':"")+
  A.map(function(a){var L=ladder(a.id);return L.length?'<div class="li" style="cursor:default">'+pth(a.id)+'<span class="ltx"><span class="lt">'+esc(a.n)+'</span></span>'+dots(L)+'</div>':""}).join("")+'</div>',awardsSheet)};
/* ---- Audio: choose, then play ---- */
var _audC=audSheet;audSheet=function(){_audC();var p=document.querySelector("#sheet .shp");if(!p)return;var info=[];
 p.querySelectorAll(":scope>small.gf,:scope>.card,:scope>p.note").forEach(function(x){if(/Music matched|bundled|No pick|No sound/.test(x.textContent))info.push(x)});
 if(info.length){var d=document.createElement("details");d.className="dis";d.innerHTML='<summary><span>About this</span></summary><div class="disb"></div>';info.forEach(function(x){d.querySelector(".disb").appendChild(x)});p.appendChild(d)}};
/* ---- empty states get the figure ---- */
function emptyFig(t,id){return'<div class="cmempty"><span class="cmfig" aria-hidden="true" style="background:linear-gradient(160deg,'+(ART[id]||["#2a6f6f"])[0]+','+(ART[id]||["","#10303a"])[1]+')">'+tileFig(id)+'</span><span>'+t+'</span></div>'}
var _cuC=cuList;cuList=function(){_cuC();document.querySelectorAll("#sheet .note").forEach(function(n){if(/None yet/.test(n.textContent))n.outerHTML=emptyFig("Nothing yet","yoga")})};
var _dfC=defSheet;defSheet=function(){_dfC();document.querySelectorAll("#sheet .shp > p, #sheet .shp > small").forEach(function(n){if(/Activities that skip setup|None yet/.test(n.textContent))n.remove()});var q=document.querySelector("#sheet .shp");if(q&&/None yet/.test(q.textContent)){q.querySelectorAll("p,small,.note").forEach(function(n){if(/None yet|first time you start/.test(n.textContent))n.outerHTML=emptyFig("Nothing saved","walk")})}};

/* Sync 2026-12-27 with Cladiron 1.x: Race plan (Coach), Import history (Data), Apple Weather credit (About) */
var RGOALS=[["5k","5 km",5,8,1],["10k","10 km",10,14,1],["half","Half marathon",21.1,18,2],["mar","Marathon",42.2,31,2],["sprint","Sprint triathlon",0,8,1],["oly","Olympic triathlon",0,14,2]];
function rg(){var d=dp();d.race=d.race||{g:"10k",wk:12,lr:6};return d.race}
function rgOf(id){return RGOALS.filter(function(x){return x[0]==id})[0]||RGOALS[1]}
function racePlan(){var r=rg(),g=rgOf(r.g),n=Math.max(3,Math.min(30,r.wk)),tp=Math.min(g[4],n-2),cur=Math.max(3,r.lr),out=[];
 for(var i=1;i<=n;i++){var ph,lr;
  if(i>n-tp){ph="Taper";lr=Math.max(3,Math.round(cur*(i==n?.5:.7)*10)/10)}
  else if(i%4==0&&i<n-tp){ph="Lighter";lr=Math.round(cur*.8*10)/10}
  else{ph="Build";cur=Math.min(Math.max(g[3],cur),cur*1.1);cur=Math.round(cur*10)/10;lr=cur}
  out.push([i,ph,lr])}
 return out}
function racePage(){var r=rg(),g=rgOf(r.g),P=racePlan(),mx=Math.max.apply(null,P.map(function(x){return x[2]})),
 stp=function(k,v,lbl,u){return'<div class="rpst"><span>'+lbl+'</span><button class="ib" aria-label="Fewer" onclick="rgStep(\''+k+'\',-1)">−</button><b>'+v+(u||"")+'</b><button class="ib" aria-label="More" onclick="rgStep(\''+k+'\',1)">+</button></div>'};
 pg("Race plan","coachPage()",'<div class="cm">'+seg(RGOALS.slice(0,4).map(function(x){return[x[0],x[1].replace(" marathon","").replace("Half","Half")]}),r.g,"rgSet")+seg(RGOALS.slice(4).map(function(x){return[x[0],x[1]]}),r.g,"rgSet")+
  stp("wk",r.wk," weeks to race"," ").replace("<b>"+r.wk+" </b>","<b>"+r.wk+"</b>")+stp("lr",r.lr," longest run, last 30 days"," km")+'</div>'+
  grp("Your longest run each week",P.map(function(x){var w=Math.max(8,Math.round(x[2]/mx*100));return'<div class="li rprow"><span class="ltx"><span class="lt">Week '+x[0]+' · '+x[1]+'</span></span><span class="rpbar"><i class="rp'+x[1][0]+'" style="width:'+w+'%"></i></span><b>'+x[2]+' km</b></div>'}),(mx<g[3]*.9?"At this pace you reach "+mx+" km, short of the "+g[3]+" km a "+g[1].toLowerCase()+" plan builds to. Add weeks or start from a longer run. ":"")+"No run grows more than 10% past your longest run in the last 30 days. With less than 3 km on record a plan starts at 3 km. The last "+Math.min(g[4],P.length-2)+" week"+(Math.min(g[4],P.length-2)>1?"s":"")+" cut volume and keep the same intensity.")+
  grp("",[li("📚","The science","Four studies, each with its link","","rgSci()")],r.g=="sprint"||r.g=="oly"?"In the app a triathlon plan steps run, ride and swim the same way. The ride and swim step is a cautious default, not tested by the study.":"Race plans are built on the device from your own training. Nothing is sent anywhere."))}
function rgSet(v){rg().g=v;save();racePage()}
function rgStep(k,d){var r=rg();if(k=="wk")r.wk=Math.max(3,Math.min(30,r.wk+d));else r.lr=Math.max(3,Math.min(60,r.lr+d));save();racePage()}
function rgSci(){sheet(shHead("The science")+'<div class="list">'+[
 ["Longest step: no run more than 10% past your longest in 30 days","Frandsen et al. 2025, Br J Sports Med 59(17). Observational; applied to rides and swims as a cautious default.","10.1136/bjsports-2024-109380"],
 ["Taper: about half the volume, same intensity","Bosquet et al. 2007, Med Sci Sports Exerc 39(8). Two weeks with 41 to 60% less volume.","10.1249/mss.0b013e31806010e0"],
 ["Taper in endurance athletes, up to 21 days","Wang et al. 2023, PLoS One 18(5).","10.1371/journal.pone.0282838"],
 ["Half and full marathon: grow weekly distance and the long run","Doherty et al. 2020, J Sci Med Sport 23(2). Association, not cause.","10.1016/j.jsams.2019.09.013"],
 ["Marathon longest run of 31 km, mostly easy","Knopp et al. 2024, Sports Med Open 10(1). Describes common practice, not which plan works best.","10.1186/s40798-024-00717-5"]].map(function(c){return'<div class="li" style="align-items:flex-start"><span class="ltx"><span class="lt">'+c[0]+'</span><small>'+c[1]+' <a href="https://doi.org/'+c[2]+'" target="_blank" rel="noopener">doi.org/'+c[2]+'</a></small></span></div>'}).join("")+'</div>')}
var _coachS=coachPage;coachPage=function(){_coachS();var a=$id("app"),f=a.querySelector(".list .li");if(!f)return;var l=f.parentElement;l.insertAdjacentHTML("beforeend",li("🏁","Race plan","Build weeks to a 5 km, 10 km, half, marathon or triathlon","","racePage()"))};
/* Import history */
function impSheet(){sheet(shHead("Import history")+grp("",[li("🟧","Strava","Your account export (.zip)","","impGo('Strava')"),li("⌚","Garmin","Your account export (.zip)","","impGo('Garmin')"),li("📄","FIT, GPX or TCX files","From any device or app","","impGo('files')")],"Read on this device. Activities already here are matched by start time and skipped. Nothing is deleted or changed. Your files are not sent anywhere."))}
function impGo(k){var i=$id("impf");if(!i){i=document.createElement("input");i.type="file";i.id="impf";i.multiple=true;i.style.display="none";i.accept=".zip,.fit,.gpx,.tcx";i.onchange=function(){impDone(i.dataset.k,i.files);i.value=""};document.body.appendChild(i)}i.dataset.k=k;i.click()}
function impDone(k,f){if(!f||!f.length)return;var n=f.length,sz=0;for(var i=0;i<n;i++)sz+=f[i].size;sheet(shHead("Import history")+'<div class="cm" style="text-align:center;padding:12px"><p><b>'+n+' file'+(n>1?"s":"")+' chosen</b></p><p class="note">'+(sz/1024>1024?(sz/1048576).toFixed(1)+" MB":Math.ceil(sz/1024)+" KB")+' from '+esc(k=="files"?"your files":k)+'. The native app reads them here, adds new activities and skips ones you already have. The web prototype does not read them.</p><button class="cmgo" onclick="closeSheet()">Done</button></div>')}
var _dataS=dataPage;dataPage=function(){_dataS();var a=$id("app"),hs=a.querySelectorAll("h3.gh"),ex=null;hs.forEach(function(h){if(/^Export$/i.test(h.textContent.trim()))ex=h});if(ex)ex.insertAdjacentHTML("beforebegin",'<h3 class="gh">Import</h3><div class="list">'+li("⤵️","Import history","Strava, Garmin, FIT, GPX, TCX","","impSheet()")+'</div>')};
/* Apple Weather credit, required wherever weather data is shown */
var _aboutS=aboutPage;aboutPage=function(){_aboutS();if(window.AB_HTML)AB_HTML.Credits+='<div class="card"><h3 class="gh">Weather</h3><p class="note">Weather data from Apple Weather. <a href="https://weatherkit.apple.com/legal-attribution.html" target="_blank" rel="noopener">Other data sources</a></p></div>'};

/* ---- start ---- */
home();load().then(function(){if(!cur&&!run)home()});

/* Ponumika design system, runtime snapping. Legacy screens set sizes, radii and heights
   inline in many places; this assigns each element a token class (data-t, data-r, data-h)
   as it is rendered, so the CSS tokens in ds.css are the single source of truth. */
(function(){
if(document.getElementById("dev")||document.getElementById("wv"))return; // the watch has its own tokens
var TXT=/[A-Za-z0-9]/;
function own(e){for(var n=e.firstChild;n;n=n.nextSibling)if(n.nodeType==3&&TXT.test(n.nodeValue))return true;return false}
function one(e){
 if(e.nodeType!=1||e.closest("svg,.buddy,.tfg,.hfg,script,style"))return;
 var c=getComputedStyle(e),r=e.getBoundingClientRect(),tag=e.tagName;
 if(c.display=="none"||!r.width)return;
 if(own(e)){var fs=parseFloat(c.fontSize),t=null;
  if(tag=="H1")t="title";else if(tag=="H2")t=e.closest(".hero,.grt,.cmhero,.ophead")?"title":"cap";else if(fs>=40)t=null;
  else if(fs<=14.9)t="cap";else if(fs<=21.9)t="body";else t=(e.closest(".big,.mpi"))?null:"title";
  if(t)e.dataset.t=t}
 var rd=parseFloat(c.borderTopLeftRadius)||0,bl=parseFloat(c.borderBottomLeftRadius)||0,w=r.width,h=r.height;
 if(rd>0&&c.borderTopLeftRadius.indexOf("%")<0&&Math.min(w,h)>=14){
  var k;if(Math.abs(bl-rd)>2)k="sheet";
  else if(Math.abs(w-h)<4&&rd>=w/2-1)k=null;                      // circle
  else if(rd>=h/2-1&&/(^| )(cmgo|cmpz|opgo)( |$)/.test(e.className))k="pill";
  else if(rd>=h/2-1&&h<=46&&(tag!="BUTTON"||/(^| )(chip|dchip|dc)( |$)/.test(e.className)))k="pill";
  else k=Math.min(w,h)<=72?"ctl":"card";
  if(k)e.dataset.r=k}
 if(tag=="BUTTON"&&!e.closest("#tb")&&w>=100&&h>=30&&h<=120&&!/(^| )(tile|tf|cuf|cd|dc|li|ib|tx|tbb)( |$)/.test(e.className)&&!e.closest(".seg,.cgr,.cug")){
  e.dataset.h=/(^| )(pri|hgo|cmgo|cmpz)( |$)/.test(e.className)?"cta":"ctl"}
 else if(tag=="BUTTON"&&(/(^| )(ib|tx|dc)( |$)/.test(e.className)||e.closest(".seg")))e.dataset.h="cmp";
}
function walk(n){if(n.nodeType!=1)return;one(n);var a=n.querySelectorAll("*");for(var i=0;i<a.length;i++)one(a[i])}
var q=[],raf=0;
function flush(){raf=0;var l=q;q=[];l.forEach(function(n){if(n.isConnected)walk(n)})}
new MutationObserver(function(ms){ms.forEach(function(m){m.addedNodes.forEach(function(n){if(n.nodeType==1)q.push(n)})});if(!raf)raf=requestAnimationFrame(flush)}).observe(document.body,{childList:true,subtree:true});
window.dsApply=function(){walk(document.body)};
dsApply();
})();
