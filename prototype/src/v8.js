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
