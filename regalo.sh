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
LUNA=( # los dos primeros aparecen y desaparecen, el ultimo se escribe
  "creo q esa era Luna"
  "no importa"
  "se fue a donde te voy a redirigir después de mostrarte algo q no creo q te importe pero igual quiero mostrarte"
)
PREGUNTA="qres ver q te traje?"
SI_NO="[Y] si          [N] no"
SI_DICE_NO="igual t voy a mostrar perra"
CON_FLORES=(
  "esto es para ti"
  "no tengo forma d dartelas ahora pero te las programé :)"
  "las vas a poder ver en 3d si le das a Y y juegas la otra wbd q te aparecerá"
  "justamente por eso te pregunté hace unos días si preferías ver jugar o jugar"
  "bueno, go?"
)
OPCIONES="[Y] continuar      [N] cerrar la terminal y romperme el corazón"
TRAMPA="solo peudes poner Y"
COLUMNAS=132   # que tan grande se ve la letra: menos columnas = letra mas grande
# ========================

export LC_ALL=en_US.UTF-8 2>/dev/null
[ -r /dev/tty ] && [ -w /dev/tty ] || { echo "Abre esto desde la Terminal, porfa :)"; return 1; }
exec 3</dev/tty 4>/dev/tty
local ANTES TMP B4=0 LETRA="" BAJA=""; ANTES=$(stty -g <&3); TMP=$(mktemp -d "${TMPDIR:-/tmp}/regalo.XXXXXX") || return 1
[ "${BASH_VERSINFO[0]}" -ge 4 ] && B4=1
mac(){ osascript "$@" 2>/dev/null; }
sale(){ stty "$ANTES" <&3 2>/dev/null; printf '\033[0m\033[?25h' >&4; [ "$TERM_PROGRAM" = mintty ] && printf '\033]7770;\a\033[10;0t' >&4; printf '\033[9;0t\033[?1049l' >&4
  [ -n "$LETRA" ] && mac -e "tell application \"Terminal\"" -e "set font size of window 1 to $LETRA" -e "set zoomed of window 1 to false" -e "end tell" >/dev/null
  [ -n "$BAJA" ] && kill $BAJA 2>/dev/null; rm -rf "${TMP:?}"; }
trap 'sale; exit 130' INT TERM HUP
if [ $B4 = 1 ]; then stty -echo -icanon min 1 time 0 <&3; else stty -echo -icanon min 0 time 0 <&3; fi
local E=$'\033' N=$'\033[48;5;16m' AL AN CAMBIO=0
printf '%s' "$E[?1049h$E[?25l$N$E[2J" >&4
mide(){ read -r AL AN < <(stty size <&3 2>/dev/null); [ "${AN:-0}" -ge 20 ] 2>/dev/null || { AL=24; AN=80; }; }
mide; trap 'CAMBIO=1' WINCH
local TECLA=""
toma(){ TECLA=""; if [ $B4 = 1 ]; then IFS= read -rsn1 -t $1 -u 3 TECLA; else sleep $1; [ "$2" = k ] && TECLA=$(dd bs=1 count=1 <&3 2>/dev/null); fi; return 0; }
vacia(){ if [ $B4 = 1 ]; then while IFS= read -rsn1 -t .01 -u 3 TECLA; do :; done; else dd bs=1024 count=8 <&3 >/dev/null 2>&1; fi; TECLA=""; }
local RAROS=('#' '%' '&' '@' '$' '?' '!' '/' '\' '|' '=' '+' '*' '<' '>' '~' '^' '0' '1' '7' 'x' 'z' 'Q' 'W' '§' '¿' '¡' '{' '}' '[' ']')
local TONOS=(27 33 39 63 69 75 111 147 189 201 51) NR=31 NT=11

# --- los dibujos se bajan mientras "carga" ---
( curl -fsSL --retry 2 -m 90 "$BASE/arte.tgz" 2>/dev/null | tar -xzf - -C "$TMP" 2>/dev/null; : >"$TMP/ya" ) & BAJA=$!
local -a CL CR; local LISTA=0 NL=0 NA=0 NF=0 RH=17 AY=1 V=0 LEE=""
corta(){ # archivo, destino, fila de mas, columna de mas: acomoda el dibujo al tamaño de la ventana
  awk -v oy=$3 -v ox=$4 -v H=$AL -v W=$AN 'NR>1{ n=split($0,a,"\037"); for(i=1;i<=n;i++){ s=a[i]; if(s=="")continue; p=index(s,","); y=substr(s,1,p-1)+oy; s=substr(s,p+1); p=index(s,","); x=substr(s,1,p-1)+ox; s=substr(s,p+1); p=index(s,","); q=substr(s,1,p-1); s=substr(s,p+1); if(y<1||y>H)continue; if(x<1){ s=substr(s,2-x); x=1 } if(x>W)continue; s=substr(s,1,W-x+1); if(s!="") printf "\033[%d;%dH\033[38;5;%dm%s",y,x,q,s } printf "\n" }' "$1" >"$2.x" && mv "$2.x" "$2"; }
prepara(){ # elige los dibujos del tamaño justo
  [ -f "$TMP/ya" ] || return 1; [ -f "$TMP/lago0" ] || return 1; local i w h l=3 r=0
  for i in 3 2 1 0; do read -r w h NL <"$TMP/lago$i"; [ $w -ge $AN ] && [ $h -ge $AL ] && l=$i; done; read -r w h NL <"$TMP/lago$l"; V=$((V+1))
  local ly=$(( (AL-h)/2+1 )) lx=$(( (AN-w)/2+1 ))
  for i in 0 1 2 3 4 5; do read -r w h NA NF <"$TMP/ramo$i"; [ $h -le $((AL-6)) ] && r=$i; done; read -r w h NA NF <"$TMP/ramo$r"; RH=$h; AY=$(( (AL-h-6)/2 )); [ $AY -lt 0 ] && AY=0
  LEE="$TMP/v$V"; CL=(); CR=(); LISTA=1; ( corta "$TMP/lago$l" "$LEE.r0" $ly $lx; corta "$TMP/ramo$r" "$LEE.l" $((AY+1)) $(( (AN-w)/2+1 )); mv "$LEE.l" "$LEE.r" ) 2>/dev/null & }
lee(){ # va leyendo de a pocos para que nada se trabe
  [ $LISTA = 3 ] && return; [ $LISTA = 0 ] && { prepara; return; }; [ $LISTA = 1 ] && { [ -f "$LEE.r" ] || return; exec 5<"$LEE.r0" 6<"$LEE.r"; LISTA=2; }
  local i p; for ((i=0;i<${1:-4};i++)); do if IFS= read -r -u 5 p; then CL[${#CL[@]}]="$p"; elif IFS= read -r -u 6 p; then CR[${#CR[@]}]="$p"; else LISTA=3; exec 5<&- 6<&-; return; fi; done; }

# --- textos ---
local -a LE SE LR LC LT; local LN=0 TF=0 TOPE=0 LISTO=1 TXT="" FILA=1 DICHO="" DONDE=medio
parte(){ # texto, donde: medio | flores | arriba | abajo
  local s="$1" w=$((AN-8)) p linea="" i l; DICHO="$1"; DONDE="$2"; [ $w -gt 76 ] && w=76; LT=(); LC=()
  local -a pal; set -f; pal=($s); set +f
  for p in "${pal[@]}"; do if [ -n "$linea" ] && [ $(( ${#linea}+1+${#p} )) -gt $w ]; then LT[${#LT[@]}]="$linea"; linea="$p"; else linea="${linea:+$linea }$p"; fi; done; [ -n "$linea" ] && LT[${#LT[@]}]="$linea"
  LN=${#LT[@]}; case $DONDE in flores) FILA=$((AY+RH+2));; arriba) FILA=$((AL/4));; abajo) FILA=$((AL*3/4));; *) FILA=$(( (AL-LN)/2+1 ));; esac
  for ((i=0;i<LN;i++)); do l="${LT[i]}"; case $DONDE in arriba) LC[i]=$((AN/6));; abajo) LC[i]=$((AN*2/3));; *) LC[i]=$(( (AN-${#l})/2+1 ));; esac; done; }
revuelve(){ parte "$1" "$2"; local i j n=0 l; LE=(); SE=(); LR=(); TOPE=0; TF=0; LISTO=0
  for ((i=0;i<LN;i++)); do l="${LT[i]}"; LR[i]=$n; for ((j=0;j<${#l};j++)); do LE[n]="${l:j:1}"; SE[n]=$((6+n/5+RANDOM%18)); [ ${SE[n]} -gt $TOPE ] && TOPE=${SE[n]}; n=$((n+1)); done; done; LR[LN]=$n; }
texto(){ [ $LISTO = 1 ] && return; local i j n=${LR[LN]} o="$N" c
  for ((i=0;i<LN;i++)); do o+="$E[$((FILA+i));${LC[i]}H"
    for ((j=LR[i];j<LR[i+1];j++)); do
      if [ $TF -ge ${SE[j]} ]; then o+="$E[38;5;255m${LE[j]}"
      elif [ $((TF*4)) -lt $((j-LR[i])) ] || [ "${LE[j]}" = " " ]; then o+=" "
      elif [ $((RANDOM%5)) -lt 3 ]; then c="${LE[$((RANDOM%n))]}"; o+="$E[38;5;${TONOS[$((RANDOM%NT))]}m$c"
      else o+="$E[38;5;${TONOS[$((RANDOM%NT))]}m${RAROS[$((RANDOM%NR))]}"; fi; done; done
  TF=$((TF+1)); [ $TF -gt $TOPE ] && LISTO=1; TXT="$o"; }
pon(){ local i; for ((i=0;i<LN;i++)); do EXTRA+="$E[38;5;255m$E[$((FILA+i));${LC[i]}H${LT[i]}"; done; }
quita(){ local i l; for ((i=0;i<LN;i++)); do printf -v l '%*s' ${#LT[i]} ''; EXTRA+="$E[$((FILA+i));${LC[i]}H$l"; done; DICHO=""; LISTO=1; }
borra(){ # de derecha a izquierda; $1 = que tan rapido
  [ -n "$DICHO" ] || return; local i j l k=${1:-0} n=0; for ((i=0;i<LN;i++)); do n=$((n+${#LT[i]})); done; [ $k = 0 ] && k=$((2+n/30))
  for ((i=LN-1;i>=0;i--)); do l=${#LT[i]}; j=$l; while [ $j -gt 0 ]; do n=$k; [ $n -gt $j ] && n=$j; j=$((j-n)); EXTRA+="$E[$((FILA+i));$((LC[i]+j))H${ESP:0:$n}"; LT[i]="${LT[i]:0:$j}"; cuadro; done; done; DICHO=""; LISTO=1; }
maquina(){ # se escribe letra por letra, rapidito
  borra; parte "$1" "$2"; local i j l k=1; [ ${#1} -gt 34 ] && k=2; local -a T=("${LT[@]}"); LT=()
  for ((i=0;i<${#T[@]};i++)); do l="${T[i]}"; for ((j=0;j<${#l};j+=k)); do EXTRA+="$E[38;5;255m$E[$((FILA+i));$((LC[i]+j))H${l:j:k}"; LT[i]="${l:0:$((j+k))}"; cuadro; done; done; pausa $3; }
di(){ borra; revuelve "$1" "$2"; while [ $LISTO = 0 ]; do cuadro; done; pausa $3; }
local ESP="          "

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
  k=$((PC*w/100)); for ((i=0;i<w;i++)); do [ $i -lt $k ] && a+="#" || a+="."; done; o="$N"; i=0
  for l in "$LL1" "$LL2" "$LL3"; do l="${l:0:$((AN-4))}"; o+="$E[$((y+i));1H$E[2K$E[$((y+i));$(( (AN-${#l})/2+1 ))H$E[38;5;$((240+i*4))m$l"; i=$((i+1)); done
  BA="$o$E[$((y+4));1H$E[2K$E[$((y+4));$(( (AN-w-7)/2+1 ))H$E[38;5;33m[$a] $E[38;5;111m$PC%"; }

# --- un cuadro de todo ---
local QUE="" FF=0 EXTRA="" PIDE=0 OPC=""
acomoda(){ # si cambia el tamaño de la ventana, se vuelve a centrar todo
  local a=$AL b=$AN i d="$DICHO"; CAMBIO=0; mide; [ "$a $b" = "$AL $AN" ] && return; printf '%s' "$N$E[2J" >&4; [ $LISTA != 0 ] && { exec 5<&- 6<&-; LISTA=0; }
  if [ -n "$QUE" ]; then i=0; while [ $LISTA != 3 ] && [ $i -lt 600 ]; do lee 60; i=$((i+1)); [ $LISTA = 1 ] && sleep .02; done
    if [ $QUE = luna ]; then for ((i=0;i<=FF;i++)); do printf '%s' "${CL[i]}" >&4; done; else for ((i=0;i<=FF;i++)); do printf '%s' "${CR[i]}" >&4; done; fi; fi
  [ -n "$d" ] && { parte "$d" $DONDE; pon; LISTO=1; }; [ $PIDE = 1 ] && opciones; return 0; }
cuadro(){ local o=""; [ $CAMBIO = 1 ] && acomoda; TXT=""; [ "$QUE" = flores ] && { FF=$((FF+1)); [ $FF -gt $((NA+NF)) ] && FF=$((NA+1)); o="${CR[$FF]}"; }; [ $BARRA = 1 ] && { barra; o+="$BA"; }; texto; printf '%s' "$o$TXT$EXTRA" >&4; EXTRA=""; lee; toma .045 $1; }
pausa(){ local z; for ((z=0;z<$1;z++)); do cuadro; done; }
limpia(){ DICHO=""; LISTO=1; EXTRA=""; printf '%s' "$N$E[2J" >&4; }
opciones(){ local y=$((AY+RH+6)); [ "$QUE" = flores ] || y=$((AL/2+9)); [ $y -gt $AL ] && y=$AL; EXTRA+="$N$E[$y;1H$E[2K$E[$y;$(( (AN-${#OPC})/2+1 ))H$E[38;5;111m$OPC"; }

# 1. cargando cargando cargandoooooooo (cada vez mas rapido, hasta media terminal)
local i j p o n f=0 OO="oooooooooo"; for ((i=0;i<6;i++)); do OO+="$OO"; done
printf '%s' "$E[$((AL/4+1));3H$E[38;5;255m" >&4
for p in "cargando" " cargando" " cargand"; do for ((i=0;i<${#p};i++)); do printf '%s' "${p:i:1}" >&4; toma .05; done; toma .3; done
n=$((AN*(AL/2)-28)); i=0
while [ $i -lt $n ]; do f=$((f+1)); j=$((1+f*f*f/900)); [ $((i+j)) -gt $n ] && j=$((n-i)); o=""; p=$j
  while [ $p -gt 0 ]; do local q=$((1+RANDOM%(6+160*(n-i)/n))); [ $q -gt $p ] && q=$p; o+="${OO:0:$((q-1))}"; [ $i -gt $((n/6)) ] && o+="$E[38;5;${TONOS[$((RANDOM%NT))]}m${RAROS[$((RANDOM%NR))]}$E[38;5;255m" || o+="o"; p=$((p-q)); done
  printf '%s' "$o" >&4; i=$((i+j)); toma .03; done
# 2. se buguea todo
for ((i=0;i<34;i++)); do o=""
  for ((j=0;j<30+i*2;j++)); do o+="$E[$((1+RANDOM%AL));$((1+RANDOM%(AN-1)))H$E[38;5;${TONOS[$((RANDOM%NT))]}m${RAROS[$((RANDOM%NR))]}"; done
  [ $((i%6)) = 2 ] && { p="cargando"; [ $i -gt 14 ] && p="cagrnado"; [ $i -gt 24 ] && p="c4rg@nd0??"; o+="$E[$((2+RANDOM%(AL-3)));$((2+RANDOM%(AN-14)))H$E[48;5;255m$E[38;5;232m $p $N"; }
  printf '%s' "$o" >&4; toma .04; done
# 3. todo negro, la ventana se pone grande y la letra tambien
toma .2; limpia; printf '%s' "$E[9;1t$E[10;1t" >&4
if [ "$TERM_PROGRAM" = Apple_Terminal ]; then
  LETRA=$(mac -e 'tell application "Terminal" to get font size of window 1'); mac -e 'tell application "Terminal" to set zoomed of window 1 to true' >/dev/null; sleep .5; mide
  case "$LETRA" in ''|*[!0-9]*) LETRA="";; *) p=$((LETRA*AN/COLUMNAS)); [ $p -lt $LETRA ] && p=$LETRA; [ $p -gt 28 ] && p=28
    mac -e 'tell application "Terminal"' -e "set font size of window 1 to $p" -e 'delay 0.2' -e 'set zoomed of window 1 to false' -e 'set zoomed of window 1 to true' -e 'end tell' >/dev/null;; esac
elif [ "$TERM_PROGRAM" = mintty ]; then toma .5; for ((i=0;i<14;i++)); do mide; [ $AN -le $COLUMNAS ] && break; [ $AL -le 32 ] && break; printf '\033]7770;+1\a' >&4; toma .12; done; fi
sleep .6; CAMBIO=0; mide; limpia

# 4. hola de nuevo
di "$HOLA" medio 30
BARRA=1
for p in "${MENSAJES[@]}"; do di "$p" medio $((22+${#p}*3/5)); done
borra; i=0; while [ $LISTA != 3 ] && [ $i -lt 900 ] && ! { [ -f "$TMP/ya" ] && [ ! -f "$TMP/lago0" ]; }; do cuadro; i=$((i+1)); done
FINAL=1; while [ $PC -lt 100 ]; do cuadro; done; pausa 10; BARRA=0; limpia; pausa 12

# 5. Luna sale del lago
if [ $LISTA = 3 ]; then QUE=luna; for ((FF=0;FF<NL;FF++)); do [ $CAMBIO = 1 ] && acomoda; printf '%s' "${CL[FF]}" >&4; toma .066; done; QUE=""; fi
limpia; pausa 22
for i in 0 1; do parte "${LUNA[i]}" $([ $i = 0 ] && echo arriba || echo abajo); pon; pausa 34; quita; pausa 8; done
maquina "${LUNA[2]}" medio 60; borra; pausa 12

# 6. yo, en palitos
local PX PY PD=1 CARA="- -" BOCA="_" MT=$((AN/2-6))
local -a C1=('     /|\     ' '     <|\     ' '     (|)     ' '     /|>     ') C2=('    / | \    ' '      | )    ' '      |      ' '    ( |      ') C4=('     / \     ' '     /|      ' '      |      ' '      |\     ') C5=('    /   \    ' '    / |      ' '      |\     ' '     /  \    ')
yo(){ local x=$1 k=$2 b="$E[38;5;33m" l="$E[38;5;117m" h="$E[38;5;137m" c="$E[38;5;255m"
  EXTRA+="$E[$PY;${x}H$h   ,&%@&,    $E[$((PY+1));${x}H$h  @%&@%&%@   $E[$((PY+2));${x}H$h  &$c| $CARA |$h%  $E[$((PY+3));${x}H$c   |  $BOCA  |   $E[$((PY+4));${x}H$c    '---'    $E[$((PY+5));${x}H$b${C1[k]}$E[$((PY+6));${x}H$b${C2[k]}$E[$((PY+7));${x}H$b      |      $E[$((PY+8));${x}H$l${C4[k]}$E[$((PY+9));${x}H$l${C5[k]}"; }
globo(){ # texto: globito al lado de la cabeza, se escribe solo
  local s="$1" x=$((MT+12)) n=${#1} r j; printf -v r '%*s' $((n+4)) ''; local g="${r// /-}"; local v="$E[38;5;255m"
  EXTRA+="$v$E[$((PY-3));${x}H .$g. $E[$((PY-2));${x}H | $r|$E[$((PY-1));${x}H '--.$E[$((PY-1));$((x+5))H .${g:0:$((n-1))}' $E[$PY;${x}H   |/ "
  EXTRA+="$E[$((PY-2));${x}H |$r| "; for ((j=0;j<n;j++)); do EXTRA+="$v$E[$((PY-2));$((x+4+j))H${s:j:1}"; [ $((j%2)) = 0 ] && BOCA="o" || BOCA="_"; yo $MT 0; cuadro; done; BOCA="_"; yo $MT 0; cuadro; }
singlobo(){ local x=$((MT+12)) i; for ((i=-3;i<1;i++)); do EXTRA+="$E[$((PY+i));${x}H$E[K"; done; }
elige(){ # espera Y o N
  vacia; while :; do cuadro k; case "$TECLA" in y|Y|s|S) TECLA=y; return;; n|N) TECLA=n; return;; esac; BF=$((BF+1)); [ $((BF%50)) = 0 ] && { CARA="o o"; yo $MT 0; }; [ $((BF%50)) = 14 ] && { CARA="- -"; yo $MT 0; }
    [ $CAMBIO = 1 ] && { mide; CAMBIO=0; limpia; MT=$((AN/2-6)); PY=$((AL/2-4)); yo $MT 0; opciones; }; done; }
PY=$((AL/2-4)); j=0; for ((PX=1;PX<MT;PX+=1+(AN>100))); do yo $PX $((j/2%4)); j=$((j+1)); cuadro; done; printf '%s' "$E[2J" >&4; yo $MT 0; pausa 12
globo "$PREGUNTA"; OPC="$SI_NO"; opciones; elige; local RESP="$TECLA"
OPC=""; opciones; singlobo; cuadro
[ "$RESP" = n ] && { pausa 6; CARA="> <"; globo "$SI_DICE_NO"; pausa 34; CARA="- -"; }
pausa 6; limpia; pausa 10

# 7. las flores
[ $LISTA = 3 ] && { FF=-1; QUE=flores; pausa $((NA+22)); }
for p in "${CON_FLORES[@]}"; do maquina "$p" flores $((20+${#p}*3/5)); done

# 8. Y o N (o sea, Y)
OPC="$OPCIONES"; PIDE=1; opciones; vacia
while :; do cuadro k
  case "$TECLA" in y|Y) break;; "") ;; *) OPC="[Y]"; opciones; [ "$DICHO" = "$TRAMPA" ] || maquina "$TRAMPA" flores 4; vacia;; esac
done
PIDE=0

# 9. al jueguito
OPC=""; opciones
if curl -fsIL -m 6 "$JUEGO" >/dev/null 2>&1; then
  maquina "ya, ahí se te abre" flores 18; sale; trap - INT TERM HUP
  if [ "$(uname)" = Darwin ]; then open "$JUEGO"; elif command -v cygpath >/dev/null 2>&1; then cmd //c start "" "$JUEGO"; else xdg-open "$JUEGO" >/dev/null 2>&1; fi
  echo; echo "Si no se abrió solo, entra aquí: $JUEGO"; echo
else
  maquina "todavía estoy terminando el jueguito, vuelve en un ratito" flores 50; sale; trap - INT TERM HUP
fi
}
main
