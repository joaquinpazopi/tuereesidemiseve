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
LUNA=(
  "creo q esa era Luna"
  "no importa"
  "se fue a donde te voy a redirigir después de mostrarte algo q no creo q te importe pero igual quiero mostrarte"
)
CON_FLORES=(
  "son para ti, solo q no las puedes ver bien ahora pq estamos en la terminal de tu laptop de mrd"
  "se supone que vas a buscarla en un jueguito -> por eso te pregunté si preferías ver jugar o jugar (de eso dependía esto)"
  "suerte uwu"
)
OPCIONES="[Y] continuar      [N] cerrar la terminal y romperme el corazón"
TRAMPA="solo peudes poner Y"
# ========================

export LC_ALL=en_US.UTF-8 2>/dev/null
[ -r /dev/tty ] && [ -w /dev/tty ] || { echo "Abre esto desde la Terminal, porfa :)"; return 1; }
exec 3</dev/tty 4>/dev/tty
local ANTES TMP; ANTES=$(stty -g <&3); TMP=$(mktemp -d "${TMPDIR:-/tmp}/regalo.XXXXXX") || return 1
sale(){ stty "$ANTES" <&3 2>/dev/null; printf '\033[0m\033[?25h\033[10;0t\033[9;0t\033[?1049l' >&4; [ -n "$BAJA" ] && kill $BAJA 2>/dev/null; rm -rf "$TMP"; }
trap 'sale; exit 130' INT TERM HUP
stty -echo -icanon min 0 time 0 <&3
local E=$'\033' N=$'\033[48;5;16m' AL AN CAMBIO=0 BAJA=""
printf '%s' "$E[?1049h$E[?25l$N$E[2J" >&4
mide(){ read -r AL AN < <(stty size <&3 2>/dev/null); [ "${AN:-0}" -ge 20 ] 2>/dev/null || { AL=24; AN=80; }; }
mide; trap 'CAMBIO=1' WINCH
local RAROS=('#' '%' '&' '@' '$' '?' '!' '/' '\' '|' '=' '+' '*' '<' '>' '~' '^' '0' '1' '7' 'x' 'z' 'Q' 'W' '§' '¿' '¡' '░' '▒' '▓' '█')
local TONOS=(27 33 39 63 69 75 111 147 189 201 51) NR=31 NT=11

# --- los dibujos (Luna y las flores) se bajan mientras "carga" ---
local COLOR=c; case "$COLORTERM" in truecolor|24bit) COLOR=t;; esac
[ "$TERM_PROGRAM" = Apple_Terminal ] && [ "$(sw_vers -productVersion 2>/dev/null | cut -d. -f1)" -ge 26 ] 2>/dev/null && COLOR=t
( for t in m g p; do curl -fsSL --retry 2 -m 60 "$BASE/arte-$t$COLOR.gz" -o "$TMP/$t.x" 2>/dev/null && mv "$TMP/$t.x" "$TMP/$t.gz"; done; : >"$TMP/ya" ) & BAJA=$!
local -a CU; local TALLA="" ARTE=0 ACH=15 NL=0 NB=0 NF=0 AY=1 PREP="" MIO=0
prepara(){ # elige el tamaño que cabe y centra el dibujo en la ventana
  local t=p cw ch; [ $AN -ge 120 ] && [ $AL -ge 40 ] && t=m; [ $AN -ge 152 ] && [ $AL -ge 49 ] && t=g
  [ -f "$TMP/$t.gz" ] || { if [ -f "$TMP/ya" ]; then [ -f "$TMP/p.gz" ] && t=p || return 1; else return 1; fi; }
  read -r cw ch NL NB NF < <(gunzip -c "$TMP/$t.gz" 2>/dev/null | head -n 1); [ -n "$NF" ] || return 1
  ACH=$ch; AY=$(( (AL-ch-7)/2 )); [ $AY -lt 0 ] && AY=0; MIO=$((MIO+1)); CU=(); ARTE=0; rm -f "$TMP/f"* ; PREP="$TMP/f$MIO"
  ( gunzip -c "$TMP/$t.gz" | awk -v nl=$NL -v yl=$(( (AL-ch)/2+1 )) -v yf=$((AY+1)) -v x=$(( (AN-cw)/2+1 )) 'NR>1{ y=(NR-1<=nl)?yl:yf; n=split($0,a,"~"); for(i=2;i<=n;i++){ p=index(a[i],";"); split(substr(a[i],1,p-1),c,","); printf "\033[%d;%dH%s",c[1]+y,c[2]+x,substr(a[i],p+1) } printf "\n" }' >"$PREP.x"; mv "$PREP.x" "$PREP" ) 2>/dev/null &
}
lee(){ # va leyendo de a pocos para que nada se trabe
  [ $ARTE = 1 ] && return; if [ -z "$PREP" ]; then prepara; return; fi; [ -f "$PREP" ] || return; [ ${#CU[@]} = 0 ] && exec 5<"$PREP"
  local i p; for ((i=0;i<${1:-3};i++)); do if IFS= read -r -u 5 p; then CU[${#CU[@]}]="$p"; else ARTE=1; exec 5<&-; return; fi; done; }

# --- texto que aparece todo revuelto y se va acomodando ---
local -a LE SE LR LC LT; local LN=0 TF=0 TOPE=0 LISTO=1 TXT="" FILA=1 DICHO="" DONDE=medio
escribe(){ # texto, donde: medio | flores | arriba | abajo
  local s="$1" w=$((AN-8)) p linea="" i j n=0 l; DICHO="$1"; DONDE="$2"; [ $w -gt 76 ] && w=76; LT=(); LE=(); SE=(); LC=(); LR=()
  local -a pal; set -f; pal=($s); set +f
  for p in "${pal[@]}"; do if [ -n "$linea" ] && [ $(( ${#linea}+1+${#p} )) -gt $w ]; then LT[${#LT[@]}]="$linea"; linea="$p"; else linea="${linea:+$linea }$p"; fi; done; [ -n "$linea" ] && LT[${#LT[@]}]="$linea"
  LN=${#LT[@]}; TOPE=0; TF=0; LISTO=0
  case $DONDE in flores) FILA=$((AY+ACH+2));; arriba) FILA=$((AL/4));; abajo) FILA=$((AL*3/4));; *) FILA=$(( (AL-LN)/2+1 ));; esac
  for ((i=0;i<LN;i++)); do l="${LT[i]}"; LR[i]=$n
    case $DONDE in arriba) LC[i]=$((AN/7+1));; abajo) LC[i]=$((AN*5/7));; *) LC[i]=$(( (AN-${#l})/2+1 ));; esac
    for ((j=0;j<${#l};j++)); do LE[n]="${l:j:1}"; SE[n]=$((6+n/5+RANDOM%18)); [ ${SE[n]} -gt $TOPE ] && TOPE=${SE[n]}; n=$((n+1)); done; done; LR[LN]=$n
}
texto(){ # un cuadro del texto -> TXT
  [ $LISTO = 1 ] && return; local i j n=${LR[LN]} o="$N" c
  for ((i=0;i<LN;i++)); do o+="$E[$((FILA+i));${LC[i]}H"
    for ((j=LR[i];j<LR[i+1];j++)); do
      if [ $TF -ge ${SE[j]} ]; then o+="$E[38;5;255m${LE[j]}"
      elif [ $((TF*4)) -lt $((j-LR[i])) ] || [ "${LE[j]}" = " " ]; then o+=" "
      elif [ $((RANDOM%5)) -lt 3 ]; then c="${LE[$((RANDOM%n))]}"; o+="$E[38;5;${TONOS[$((RANDOM%NT))]}m$c"
      else o+="$E[38;5;${TONOS[$((RANDOM%NT))]}m${RAROS[$((RANDOM%NR))]}"; fi; done; done
  TF=$((TF+1)); [ $TF -gt $TOPE ] && LISTO=1; TXT="$o"
}
borra(){ # se borra letra por letra, de derecha a izquierda
  [ -n "$DICHO" ] || return; local i=$((LN-1)) j n=${LR[LN]} k=1 o c; k=$((1+n/34)); j=$((n-1))
  while [ $j -ge 0 ]; do o="$N"; for ((c=0;c<k&&j>=0;c++)); do while [ $j -lt ${LR[i]} ]; do i=$((i-1)); done; o+="$E[$((FILA+i));$((LC[i]+j-LR[i]))H "; j=$((j-1)); done
    DICHO="${DICHO:0:$((j+1))}"; EXTRA+="$o"; cuadro; done; DICHO=""; LISTO=1; }

# --- cosas que parecen importantes ---
local PC=0 BF=0 BA="" BARRA=0 LL1="" LL2="" LL3="" FINAL=0
codigo(){ local h1 h2 h3 a=$((RANDOM%997)) b=$((RANDOM%64)) c=$((RANDOM%9999)); printf -v h1 '%04x%04x' $RANDOM $RANDOM; printf -v h2 '%04x%04x%04x' $RANDOM $RANDOM $RANDOM; printf -v h3 '%04x' $RANDOM
  LL1="$LL2"; LL2="$LL3"
  case $((RANDOM%14)) in
    0) LL3="ld64: relocating __TEXT,__const 0x$h2 -> 0x$h1 (addend $a)";; 1) LL3="vm_map_enter(0x$h2, PROT_READ|PROT_EXEC, MAP_JIT) = 0x$h1";;
    2) LL3="mesh::weld<f32x4> verts=$c tris=$((c*2-b)) eps=1e-$((b%9)) [ok]";; 3) LL3="sha256 $h2$h1$h2$h3 == $h2..$h3";;
    4) LL3="[gpu0] vkQueueSubmit fence=0x$h2 semaphore=$b  0.$a ms";; 5) LL3="async fn poll_$h3(&mut self) -> Poll<Ready<u$b>>";;
    6) LL3="quat.slerp(q[$b], q[$a], t=0.$c) => {0.$a, -0.$c, 0.$b}";; 7) LL3="irq/$b-pcie: ctx_switch $h1 >>> $h2";;
    8) LL3="llvm-ir: %$a = phi <4 x float> [ %$b, %bb$a ], [ undef, %$h3 ]";; 9) LL3="tcp 0x$h3 SYN_SENT seq=$c$a win=65535 <mss 1460,sackOK>";;
    10) LL3="shader_cache.miss(0x$h1) recompiling glsl/caustics.frag:$a";; 11) LL3="kd_tree.rebalance(depth=$b, leaf=$a) nodes=$c";;
    12) LL3="inflate: dist=$c len=$b crc32=0x$h1";; *) LL3="lua_pcall(L, $((b%5)), LUA_MULTRET, 0x$h3) stack=$a";; esac; }
barra(){ local k i a="" w=$((AN/3)) y=$((AL-6)) l o; [ $w -lt 26 ] && w=26; [ $w -gt 56 ] && w=56; BF=$((BF+1)); [ $((BF%3)) = 0 ] && codigo
  if [ $FINAL = 1 ]; then PC=$((PC+4)); [ $PC -gt 100 ] && PC=100; else case $((RANDOM%26)) in 0) PC=$((PC-5));; 1) PC=$((PC+7));; 2|3|4|5|6|7|8) PC=$((PC+1));; esac; [ $PC -gt 97 ] && PC=93; [ $PC -lt 0 ] && PC=1; fi
  k=$((PC*w/100)); for ((i=0;i<w;i++)); do [ $i -lt $k ] && a+="█" || a+="░"; done; o="$N"; i=0
  for l in "$LL1" "$LL2" "$LL3"; do l="${l:0:$((AN-4))}"; o+="$E[$((y+i));1H$E[2K$E[$((y+i));$(( (AN-${#l})/2+1 ))H$E[38;5;$((238+i*4))m$l"; i=$((i+1)); done
  BA="$o$E[$((y+4));1H$E[2K$E[$((y+4));$(( (AN-w-5)/2+1 ))H$E[38;5;33m$a $E[38;5;111m$PC%"
}

# --- un cuadro de todo ---
local QUE="" FF=0 EXTRA="" TECLA="" ULT=-1
sigueflor(){ FF=$((FF+1)); [ $FF -gt $((NL+NB+NF)) ] && FF=$((NL+NB+1)); }
acomoda(){ # si cambia el tamaño de la ventana, se vuelve a centrar todo
  local a=$AL b=$AN i d="$DICHO"; CAMBIO=0; mide; [ "$a $b" = "$AL $AN" ] && return; printf '%s' "$N$E[2J" >&4
  [ -n "$PREP" ] && { exec 5<&-; PREP=""; ARTE=0; prepara; }
  if [ -n "$QUE" ]; then i=0; while [ $ARTE = 0 ] && [ $i -lt 400 ]; do lee 40; i=$((i+1)); [ -f "$PREP" ] || sleep .03; done; printf '%s' "$N$E[2J" >&4
    i=$NL; [ $QUE = luna ] && i=0; for ((;i<=FF;i++)); do printf '%s' "${CU[$i]}" >&4; done; fi
  [ -n "$d" ] && { escribe "$d" $DONDE; TF=$TOPE; }; [ $PIDE = 1 ] && opciones; return 0; }
cuadro(){ local o=""; [ $CAMBIO = 1 ] && acomoda; TXT=""; [ "$QUE" = flores ] && { sigueflor; o="${CU[$FF]}"; }; [ $BARRA = 1 ] && { barra; o+="$BA"; }; texto; printf '%s' "$o$TXT$EXTRA" >&4; EXTRA=""; lee; sleep .04; }
tecla(){ TECLA=$(dd bs=1 count=1 <&3 2>/dev/null); }
vacia(){ dd bs=1024 count=8 <&3 >/dev/null 2>&1; }
pausa(){ local z; for ((z=0;z<$1;z++)); do cuadro; done; }
di(){ borra; escribe "$1" "$2"; while [ $LISTO = 0 ]; do cuadro; done; pausa $3; }
limpia(){ DICHO=""; LISTO=1; printf '%s' "$N$E[2J" >&4; }
local PIDE=0 OPC="$OPCIONES"
opciones(){ local y=$((AY+ACH+6)); [ $y -gt $AL ] && y=$AL; EXTRA+="$N$E[$y;1H$E[2K$E[$y;$(( (AN-${#OPC})/2+1 ))H$E[38;5;111m$OPC"; }

# 1. cargando cargando cargandoooooooo (cada vez mas rapido, hasta media terminal)
local i j p o n f=0 OO="oooooooooo"; for ((i=0;i<6;i++)); do OO+="$OO"; done
printf '%s' "$E[$((AL/4+1));3H$E[38;5;255m" >&4
for p in "cargando" " cargando" " cargand"; do for ((i=0;i<${#p};i++)); do printf '%s' "${p:i:1}" >&4; sleep .05; done; sleep .3; done
n=$((AN*(AL/2)-28)); i=0
while [ $i -lt $n ]; do f=$((f+1)); j=$((1+f*f*f/900)); [ $((i+j)) -gt $n ] && j=$((n-i)); o=""; p=$j
  while [ $p -gt 0 ]; do local q=$((1+RANDOM%(6+160*(n-i)/n))); [ $q -gt $p ] && q=$p; o+="${OO:0:$((q-1))}"; [ $i -gt $((n/6)) ] && o+="$E[38;5;${TONOS[$((RANDOM%NT))]}m${RAROS[$((RANDOM%NR))]}$E[38;5;255m" || o+="o"; p=$((p-q)); done
  printf '%s' "$o" >&4; i=$((i+j)); sleep .03; done
# 2. se buguea todo
for ((i=0;i<34;i++)); do o=""
  for ((j=0;j<30+i*2;j++)); do o+="$E[$((1+RANDOM%AL));$((1+RANDOM%(AN-1)))H$E[38;5;${TONOS[$((RANDOM%NT))]}m${RAROS[$((RANDOM%NR))]}"; done
  [ $((i%6)) = 2 ] && { p="cargando"; [ $i -gt 14 ] && p="cagrnado"; [ $i -gt 24 ] && p="c4rg@nd0??"; o+="$E[$((2+RANDOM%(AL-3)));$((2+RANDOM%(AN-14)))H$E[48;5;255m$E[38;5;232m $p $N"; }
  printf '%s' "$o" >&4; sleep .04; done
# 3. todo negro y la ventana se pone grande
sleep .2; limpia; printf '%s' "$E[9;1t$E[10;1t" >&4
[ "$TERM_PROGRAM" = Apple_Terminal ] && osascript -e 'tell application "Terminal" to set zoomed of front window to true' >/dev/null 2>&1
sleep .9; CAMBIO=0; mide; limpia

# 4. hola de nuevo
di "$HOLA" medio 34
BARRA=1
for p in "${MENSAJES[@]}"; do di "$p" medio $((26+${#p}*3/4)); done
borra; i=0; while [ $ARTE = 0 ] && [ $i -lt 900 ] && ! { [ -f "$TMP/ya" ] && [ ! -f "$TMP/p.gz" ]; }; do cuadro; i=$((i+1)); done
FINAL=1; while [ $PC -lt 100 ]; do cuadro; done; pausa 12; BARRA=0; limpia; pausa 14

# 5. Luna sale del lago
if [ $ARTE = 1 ]; then QUE=luna; for ((FF=0;FF<NL;FF++)); do [ $CAMBIO = 1 ] && acomoda; printf '%s' "${CU[$FF]}" >&4; sleep .05; done; QUE=""; fi
limpia; pausa 30
di "${LUNA[0]}" arriba 26; di "${LUNA[1]}" abajo 22; di "${LUNA[2]}" medio $((26+${#LUNA[2]}*3/4)); borra; limpia; pausa 16

# 6. las flores
[ $ARTE = 1 ] && { FF=$((NL-1)); QUE=flores; }
pausa $((NB+16))
for p in "${CON_FLORES[@]}"; do di "$p" flores $((26+${#p}*3/4)); done

# 7. Y o N (o sea, Y)
PIDE=1; opciones; vacia
while :; do cuadro; tecla
  case "$TECLA" in y|Y) break;; "") ;; *) OPC="[Y]"; opciones; vacia; [ $LISTO = 1 ] && { [ "$DICHO" = "$TRAMPA" ] || borra; escribe "$TRAMPA" flores; };; esac
done
PIDE=0

# 8. al jueguito
OPC=""; opciones
if curl -fsIL -m 6 "$JUEGO" >/dev/null 2>&1; then
  di "ya, ahí se te abre" flores 20; sale; trap - INT TERM HUP
  if [ "$(uname)" = Darwin ]; then open "$JUEGO"; elif command -v cygpath >/dev/null 2>&1; then cmd //c start "" "$JUEGO"; else xdg-open "$JUEGO" >/dev/null 2>&1; fi
  echo; echo "Si no se abrió solo, entra aquí: $JUEGO"; echo
else
  di "todavía estoy terminando el jueguito, vuelve en un ratito" flores 60; sale; trap - INT TERM HUP
fi
}
main
