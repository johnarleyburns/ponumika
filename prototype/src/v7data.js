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
