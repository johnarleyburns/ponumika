/* ===== Dance: its own tile, after Boxing in the Exercise group ===== */
CITE.dance=["-","-","-","-"];
ART.dance=["#ff6aa8","#4b1d6e",'<g fill="#fff" opacity=".9"><circle cx="112" cy="146" r="9"/><rect x="119" y="96" width="4" height="50"/><path d="M123 96q16 4 18 18"/><circle cx="318" cy="130" r="8"/><rect x="324" y="88" width="4" height="42"/></g><circle cx="216" cy="62" r="11" fill="#fff"/><path d="M216 74v32M216 86l-30-22M216 86l30-18M216 106l-16 22M216 106l20 18" stroke="#fff" stroke-width="6" stroke-linecap="round" fill="none"/>'];
BUD.dance=function(c){function P(lh,rh,lf,rf,ub,by){var a=arm(ub,lh[0],lh[1]+by,0,1),b=arm(ub,rh[0],rh[1]+by,0,1),l=leg(lf[0],lf[1]+by,1,-.3),r=leg(rf[0],rf[1]+by,1,-.3);return{aL:a[0],fL:a[1],aR:b[0],fR:b[1],lL:l[0],sL:l[1],lR:r[0],sR:r[1],ub:ub,by:by}}
 var A1=P([54,16],[110,70],[64,120],[90,120],5,0),B1=P([58,26],[102,26],[70,112],[90,120],0,-5),A2=P([48,70],[104,16],[70,120],[96,120],-5,0),B2=P([58,26],[102,26],[70,120],[90,112],0,-5);
 var s=PK([A1,B1,A2,B2],2.0,1);s.bg=bdGround(2.0,c)+'<g fill="'+c+'" stroke="none" opacity=".7" style="'+AN("s",.9,1.12,1,0,"30px 26px")+'"><circle cx="26" cy="30" r="4"/><rect x="29" y="14" width="2" height="16"/></g>';return s};
BDFWD.push("dance");
