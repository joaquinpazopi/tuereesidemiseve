#!/bin/bash
# :)
# Todo esto solo escribe en la pantalla y al final abre una pagina. No instala ni toca nada.
main(){

# ====== EDITA AQUI ======
BASE="${REGALO_BASE:-https://joaquinpazopi.github.io/tuereesidemiseve}"
JUEGO="$BASE/juego/"
HOLA="hola de nuevo :D"
MENSAJES=(
  "perate q está cargando todo, esta es la parte q más m costó por la creatividad y toda esa wbd"
  "perdon si te decepciona lo que vas a ver, solo intento hacerte felizxd:p"
)
CON_FLORES=(
  "son para ti, solo q no las puedes ver bien ahora pq estamos en la terminal de tu laptop de mrd"
  "se supone que vas a buscarla en un jueguito -> por eso te pregunté si preferías ver jugar o jugar (de eso dependía esto)"
  "suerte uwu"
)
OPCIONES="[Y] continuar      [N] cerrar la terminal y romperme el corazón"
TRAMPA="solo peudes poner Y"
CARGAS=("cargando flores" "peinando a Luna" "secando a Luna porque se cayó al lago" "contando renos" "descongelando el lago" "buscando dónde dejé los conejos" "fingiendo que esto carga algo" "normalllll.exe dejó de funcionar" "escondiendo cosas en la nieve" "cargando la carga de lo que carga" "ya casi" "mentira, falta")
# ========================

export LC_ALL=en_US.UTF-8 2>/dev/null
[ -r /dev/tty ] && [ -w /dev/tty ] || { echo "Abre esto desde la Terminal, porfa :)"; return 1; }
exec 3</dev/tty 4>/dev/tty
local ANTES TMP; ANTES=$(stty -g <&3); TMP=$(mktemp -d "${TMPDIR:-/tmp}/regalo.XXXXXX") || return 1
sale(){ stty "$ANTES" <&3 2>/dev/null; printf '\033[0m\033[?25h\033[?1049l' >&4; rm -rf "$TMP"; }
trap 'sale; exit 130' INT TERM HUP
stty -echo -icanon min 0 time 0 <&3
printf '\033[?1049h\033[?25l\033[48;5;232m\033[2J' >&4
local E=$'\033' AL AN
read -r AL AN < <(stty size <&3); [ "${AN:-0}" -ge 20 ] 2>/dev/null || { AL=24; AN=80; }
local RAROS=('#' '%' '&' '@' '$' '?' '!' '/' '\' '|' '=' '+' '*' '<' '>' '~' '^' '0' '1' '7' 'x' 'z' 'Q' 'W' 'ñ' '§' '¿' '¡' '░' '▒' '▓' '█')
local TONOS=(27 33 39 63 69 75 111 147 189 201 51)

# --- las flores: se dibujan por adelantado mientras "carga" ---
local FN=36 FH=$((AL-8)); [ $FH -lt 9 ] && FH=9; [ $FH -gt 26 ] && FH=26
awk -v W="$AN" -v H="$FH" -v N="$FN" '
function pon(x,y,z,c,k,  i){ x=int(x+.5); y=int(y+.5); if (x<0||x>=W-1||y<0||y>=H) return; i=y*W+x; if (!(i in Z) || z>Z[i]){ Z[i]=z; Q[i]=c; K[i]=k } }
function flor(cx,cy,R,k,gi,ti,fase,  L,j,m,th,a,ro,f,r,h,x,y,z,yy,zz,b,ct,st,n,rr,cp){
  ct=cos(ti); st=sin(ti)
  for (y=0;y<H-cy;y+=.5){ x=cx+sin(y*.22+fase)*R*.10; pon(x,cy+y,-9,(int(y*2)%4==1)?"i":"|",65) }
  y=(H-cy)*.52; for (j=1;j<=R*.62;j++){ pon(cx+j*1.4,cy+y+3-j*.42,-8,substr("hojita",j%6+1,1),71); if (cy+y+4-j*.42<H) pon(cx-j*1.4,cy+y+4-j*.42,-8,substr("hojita",j%6+1,1),65) }
  for (L=0;L<4;L++){ rr=RL[L]*R; m=int(14+rr*7); n=int(3+rr*1.5)
    for (j=0;j<m;j++){ th=j/m*6.28318; a=k*(th+L*3.14159/k)/2; cp=cos(a); if (cp<0) cp=-cp; f=.34+.66*cp^.62
      for (i=0;i<=n;i++){ ro=i/n; r=ro*rr*f; h=(HL[L]+SL[L]*ro*ro)*R; x=r*cos(th+gi); z=r*sin(th+gi); yy=h*ct-z*st; zz=h*st+z*ct
        if (L<3 && cp<.34-.06*L && ro>.3) continue; b=.02+.27*L+.20*ro*ro+.10*cp+.06*cos(th+gi+2.2); b=int(b*12); if (b<0) b=0; if (b>11) b=11
        pon(cx+x*2.05,cy-yy,zz,(L==3)?substr("*o+",i%3+1,1):substr(T,(j*3+i*5+L*7)%length(T)+1,1),(L==3)?((i%2)?221:229):P[b]) } } } }
BEGIN{ split("20 21 26 27 33 33 39 75 75 117 153 195",p," "); for(i=1;i<=12;i++) P[i-1]=p[i]; T="camigfloresparatiluna"
  RL[0]=1.08;RL[1]=.70;RL[2]=.40;RL[3]=.17; HL[0]=0;HL[1]=.08;HL[2]=.16;HL[3]=.30; SL[0]=.10;SL[1]=.22;SL[2]=.30;SL[3]=.05
  g=6.28318/N; R=H*.36; if (R>W/9.2) R=W/9.2
  for (q=0;q<N;q++){ split("",Z); w=q*g
    flor(W*.19,H*.50+sin(w)*.4,R*.76,5,w/5,1.14+.12*sin(w),0)
    flor(W*.81,H*.47+sin(w+2)*.4,R*.78,6,-w/6,1.14+.12*sin(w+2),2)
    flor(W*.5,H*.41+sin(w+4)*.4,R*1.02,5,w/5,1.16+.10*sin(w+4),4)
    s=""; for (y=0;y<H;y++){ s=s sprintf("\033[%d;1H",y+1); u=-1; for (x=0;x<W-1;x++){ i=y*W+x; if (i in Z){ if (K[i]!=u){ u=K[i]; s=s "\033[38;5;" u "m" } s=s Q[i] } else s=s " " } }
    printf "%s\036",s } }' </dev/null >"$TMP/flores" 2>/dev/null &
local TAREA=$!

# --- texto que aparece todo revuelto y se va acomodando ---
local -a LE FI SE LR LC LT; local NL=0 TF=0 TOPE=0 LISTO=1 TXT="" FILA=1 BORRA=""
escribe(){ # texto, fila donde empieza
  local s="$1" w=$((AN-8)) p linea="" i j n=0 l; [ $w -gt 74 ] && w=74; LT=(); LE=(); SE=(); LC=(); LR=()
  local -a pal; set -f; pal=($s); set +f
  for p in "${pal[@]}"; do if [ -n "$linea" ] && [ $(( ${#linea}+1+${#p} )) -gt $w ]; then LT[${#LT[@]}]="$linea"; linea="$p"; else linea="${linea:+$linea }$p"; fi; done; LT[${#LT[@]}]="$linea"
  BORRA=""; for ((i=0;i<4;i++)); do BORRA+="$E[$(($2+i));1H$E[2K"; done
  NL=${#LT[@]}; FILA=$2; TOPE=0
  for ((i=0;i<NL;i++)); do l="${LT[i]}"; LR[i]=$n; for ((j=0;j<${#l};j++)); do LE[n]="${l:j:1}"; SE[n]=$((6+n/5+RANDOM%18)); [ ${SE[n]} -gt $TOPE ] && TOPE=${SE[n]}; n=$((n+1)); done; done; LR[NL]=$n
  TF=0; LISTO=0
}
texto(){ # un cuadro del texto -> TXT
  [ $LISTO = 1 ] && return; local i j n=${LR[NL]} o="$BORRA" c; BORRA=""
  for ((i=0;i<NL;i++)); do o+="$E[$((FILA+i));$(( (AN-${#LT[i]})/2+1 ))H"
    for ((j=LR[i];j<LR[i+1];j++)); do
      if [ $TF -ge ${SE[j]} ]; then o+="$E[38;5;255m${LE[j]}"
      elif [ $((TF*4)) -lt $((j-LR[i])) ] || [ "${LE[j]}" = " " ]; then o+=" "
      elif [ $((RANDOM%5)) -lt 3 ]; then c="${LE[$((RANDOM%n))]}"; o+="$E[38;5;${TONOS[$((RANDOM%${#TONOS[@]}))]}m$c"
      else o+="$E[38;5;${TONOS[$((RANDOM%${#TONOS[@]}))]}m${RAROS[$((RANDOM%${#RAROS[@]}))]}"; fi; done; done
  TF=$((TF+1)); [ $TF -gt $TOPE ] && LISTO=1; TXT="$o"
}

# --- barrita que carga cualquier cosa ---
local PC=0 BF=0 CG=0 BA="" BARRA=0
barra(){ local k i a="" w=26 l="${CARGAS[$CG]}..."
  BF=$((BF+1)); [ $((BF%24)) = 0 ] && { k=$CG; while [ $CG = $k ]; do CG=$((RANDOM%${#CARGAS[@]})); done; }
  case $((RANDOM%14)) in 0) PC=$((PC-17));; 1) PC=$((PC+9));; *) PC=$((PC+RANDOM%3));; esac; [ $PC -gt 99 ] && PC=$((12+RANDOM%40)); [ $PC -lt 0 ] && PC=3
  k=$((PC*w/100)); for ((i=0;i<w;i++)); do [ $i -lt $k ] && a+="█" || a+="░"; done
  local g="${RAROS[$((RANDOM%${#RAROS[@]}))]}"
  BA="$E[$((AL-2));1H$E[2K$E[$((AL-2));$(( (AN-w-7)/2+1 ))H$E[38;5;33m$a $E[38;5;111m$PC% $g$E[$((AL-1));1H$E[2K$E[$((AL-1));$(( (AN-${#l})/2+1 ))H$E[38;5;244m$l"
}

local -a FLOR; local FLORES=0 FF=0 EXTRA="" TECLA=""
cuadro(){ local o=""; TXT=""; [ $FLORES = 1 ] && { o="${FLOR[$FF]}"; FF=$(((FF+1)%${#FLOR[@]})); }; [ $BARRA = 1 ] && { barra; o+="$BA"; }; texto; printf '%s' "$o$TXT$EXTRA" >&4; EXTRA=""; sleep .04; }
tecla(){ TECLA=$(dd bs=1 count=1 <&3 2>/dev/null); }
vacia(){ dd bs=1024 count=8 <&3 >/dev/null 2>&1; }
di(){ local i; escribe "$1" "$2"; while [ $LISTO = 0 ]; do cuadro; done; for ((i=0;i<$3;i++)); do cuadro; done; }
limpia(){ printf '%s' "$E[2J" >&4; }

# 1. cargando cargando cargandoooooooo
local i j p o n
printf '%s' "$E[2;3H$E[38;5;255m" >&4
for p in "cargando" " cargando" " cargand"; do for ((i=0;i<${#p};i++)); do printf '%s' "${p:i:1}" >&4; sleep .05; done; sleep .35; done
n=$((AN*5)); [ $n -gt 520 ] && n=520; j=1
for ((i=0;i<n;i+=j)); do o=""; for ((p=0;p<j;p++)); do [ $((RANDOM%60)) -lt $((i*22/n)) ] && o+="$E[38;5;${TONOS[$((RANDOM%${#TONOS[@]}))]}m${RAROS[$((RANDOM%${#RAROS[@]}))]}$E[38;5;255m" || o+="o"; done; printf '%s' "$o" >&4; j=$((1+i/22)); sleep .03; done
# 2. se buguea todo
for ((i=0;i<34;i++)); do o=""
  for ((j=0;j<26+i*2;j++)); do o+="$E[$((1+RANDOM%AL));$((1+RANDOM%(AN-1)))H$E[38;5;${TONOS[$((RANDOM%${#TONOS[@]}))]}m${RAROS[$((RANDOM%${#RAROS[@]}))]}"; done
  [ $((i%6)) = 2 ] && { p="cargando"; [ $i -gt 14 ] && p="cagrnado"; [ $i -gt 24 ] && p="c4rg@nd0??"; o+="$E[$((2+RANDOM%(AL-3)));$((2+RANDOM%(AN-14)))H$E[48;5;255m$E[38;5;232m $p $E[48;5;232m"; }
  printf '%s' "$o" >&4; sleep .04; done
sleep .25; limpia; sleep .7

# 3. hola de nuevo
di "$HOLA" $((AL/2-1)) 38
BARRA=1
for p in "${MENSAJES[@]}"; do di "$p" $((AL/2-2)) $((26+${#p}*3/4)); done
di "" $((AL/2-2)) 34

# 4. flores
while kill -0 $TAREA 2>/dev/null; do cuadro; done
while IFS= read -r -d $'\036' p; do FLOR[${#FLOR[@]}]="$p"; done <"$TMP/flores"
BARRA=0; limpia; [ ${#FLOR[@]} -gt 0 ] && FLORES=1
for ((i=0;i<26;i++)); do cuadro; done
for p in "${CON_FLORES[@]}"; do di "$p" $((FH+2)) $((26+${#p}*3/4)); done

# 5. Y o N (o sea, Y)
local COL=$(( (AN-${#OPCIONES})/2+1 )); [ $COL -lt 1 ] && COL=1
EXTRA="$E[$((AL-1));${COL}H$E[38;5;111m$OPCIONES"; vacia
while :; do cuadro; tecla
  case "$TECLA" in y|Y) break;; "") ;; *) EXTRA="$E[$((AL-1));1H$E[2K$E[$((AL-1));$((AN/2-1))H$E[38;5;111m[Y]"; vacia; [ $LISTO = 1 ] && escribe "$TRAMPA" $((FH+2));; esac
done

# 6. al jueguito
EXTRA="$E[$((AL-1));1H$E[2K"
if curl -fsIL -m 6 "$JUEGO" >/dev/null 2>&1; then
  di "ya, ahí se te abre" $((FH+2)) 20; sale; trap - INT TERM HUP
  if [ "$(uname)" = Darwin ]; then open "$JUEGO"; elif command -v cygpath >/dev/null 2>&1; then cmd //c start "" "$JUEGO"; else xdg-open "$JUEGO" >/dev/null 2>&1; fi
  echo; echo "Si no se abrió solo, entra aquí: $JUEGO"; echo
else
  di "todavía estoy terminando el jueguito, vuelve en un ratito" $((FH+2)) 60; sale; trap - INT TERM HUP
fi
}
main
