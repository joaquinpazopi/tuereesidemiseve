#!/bin/bash
# :)
# Escribe en la pantalla y al final abre el juego. No instala nada.
# El juego lo sirve esta misma compu (solo para ella, en 127.0.0.1) y eso se apaga solo.
# Lo unico que deja es una notita que se abre al terminar: "feliz navidad", en tu carpeta de usuario.
main(){

# ====== EDITA AQUI ======
BASE="${REGALO_BASE:-https://joaquinpazopi.github.io/tuereesidemiseve}"
JUEGO="$BASE/juego/seissiete.html"
NOTA=( # la notita que se abre en TextEdit cuando termina el juego
  "feliz navidad :)"
  ""
  "por si quieres volver a jugar algún día, aquí está todo:"
  "https://github.com/joaquinpazopi/tuereesidemiseve"
  ""
  "entra a la carpeta juego, abre seissiete.html y dale al botón de descargar. después lo abres con doble click y ya"
)
HOLA="hola"
MENSAJES=( # con | se baja de linea
  "me costó mucho hacer esta parte, espero que la aprecies; me consumió mucha creatividad, aunque no lo pueda llegar a parecer|deja q cargue la wbd"
  "no te decepciones de mí q m pongo tristecito"
)
LUNA=(
  "por si no tenías idea de q era esa cosa moviéndose"
  "era Luna"
)
ARREPENTIDO=( # escribe la primera, borra hasta donde son iguales y sigue con la segunda
  "se fue a dnd tmb podrás ir si es que dejas de hablarle a cesar"
  "se fue a dnd tmb podrás ir si es que no cierras la terminal cada que haya una opción para hacerlo"
)
DE_GOLPE=("pero antes quiero mostrarte algo" "deja voy") # estos aparecen y desaparecen
PREGUNTA="qres ver q te traje?"
SI_NO="[Y] si          [N] no"
SI_DICE_NO="igual t voy a mostrar perra"
MENTIRA="son peonias azules en un ramo que para nada lo copié de internet porque no tengo idea de cómo crear peonias desde cero en mi cabeza para luego transcribirlas a typ" # esto lo borra de una
CON_FLORES=(
  "estas son peonias azules, solo que no se ven bien porque sino ya no tendría sentido lo q se viene luego de esto"
  "actualmente no puedo dártelas irl, así que te las programé :)"
  "dale a Y y vas a poder descubrir más"
  "btw justamente por eso te pregunté hace unos días si preferías ver jugar o jugar"
  "bueno, go?"
)
ANIMO=(serio feliz feliz serio feliz) # mi cara en cada texto de arriba
OPCIONES="[Y] continuar      [N] cerrar la terminal y romperme el corazón"
TRAMPA="solo peudes poner Y"
ESCANEANDO="escaneando rostro para personaje"
ERES_TU=( # salen debajo del dibujo de ella
  "esta eres tú"
  "ns cómo vaya a reflejarse en un juego 3d hecho speedrunneando (no dormí)"
  "suerteeee"
)
COLUMNAS=132   # que tan grande se ve la letra: menos columnas = letra mas grande
# ========================

export LC_ALL=en_US.UTF-8 2>/dev/null
[ -r /dev/tty ] && [ -w /dev/tty ] || { echo "Abre esto desde la Terminal, porfa :)"; return 1; }
exec 3</dev/tty 4>/dev/tty
local ANTES TMP B4=0 LETRA="" BAJA=""; ANTES=$(stty -g <&3); TMP=$(mktemp -d "${TMPDIR:-/tmp}/regalo.XXXXXX") || return 1
[ "${BASH_VERSINFO[0]}" -ge 4 ] && B4=1
mac(){ osascript "$@" 2>/dev/null; }
# busca el juego donde sea que haya quedado en el repo y lo baja
busca(){ local u crudo="https://raw.githubusercontent.com/joaquinpazopi/tuereesidemiseve"; [ -n "${REGALO_BASE:-}" ] && crudo="$REGALO_BASE/crudo"
  for u in "$BASE/juego/seissiete.html" "$BASE/seissiete.html" "$crudo/main/juego/seissiete.html" "$crudo/main/seissiete.html" "$BASE/juego/index.html" "$crudo/main/juego/index.html"; do
    curl -fsSL --retry 1 --connect-timeout 8 -m 60 -o "$TMP/baja.html" "$u?v=$RANDOM$RANDOM" 2>/dev/null && grep -q 'window.EDITA' "$TMP/baja.html" 2>/dev/null || continue
    case "$u" in "$BASE"*) printf %s "$u" >"$TMP/donde";; esac; mv "$TMP/baja.html" "$TMP/juego.html"; : >"$TMP/hay"; return 0
  done; return 0; }
# le sirve el juego a esta compu. asi, al terminar, el juego puede pedir que se abra la notita
casita(){ local en=linux p; [ -f "$TMP/juego.html" ] && command -v perl >/dev/null 2>&1 || return 0
  if [ "$(uname)" = Darwin ]; then en=mac; elif command -v cygpath >/dev/null 2>&1; then en=win; fi
  cat >"$TMP/casita.pl" <<'PERL'
use strict; use IO::Socket::INET; use IO::Select; use POSIX (); use Encode ();
my ($html,$aviso,$en,@nota)=@ARGV; open(my $f,"<",$html) or exit 1; binmode $f; my $juego=do{ local $/; <$f> }; close $f;
$juego=~/window\.EDITA/ or exit 1; $SIG{PIPE}="IGNORE"; $SIG{CHLD}="IGNORE"; my ($s,$puerto);
# si quedo una de antes, le pide que se apague
if (my $v=IO::Socket::INET->new(PeerAddr=>"127.0.0.1",PeerPort=>6767,Proto=>"tcp",Timeout=>1)){ print $v "POST /chau HTTP/1.0\r\nHost: 127.0.0.1:6767\r\nX-Regalo: 1\r\n\r\n"; $v->flush; select(undef,undef,undef,.6); close $v; }
for my $p (6767,16767,26767){ $s=IO::Socket::INET->new(LocalAddr=>"127.0.0.1",LocalPort=>$p,Proto=>"tcp",Listen=>20,ReuseAddr=>1); if ($s){ $puerto=$p; last } } exit 1 unless $s;
my $h=fork; exit 1 unless defined $h; if ($h){ open(my $a,">",$aviso) or exit 1; print $a $puerto; close $a; exit 0 }
POSIX::setsid(); chdir "/"; open(STDIN,"<","/dev/null"); open(STDOUT,">","/dev/null"); open(STDERR,">","/dev/null"); for my $i (3..40){ POSIX::close($i) unless $i==fileno($s) }
sub notita { my $casa=$ENV{HOME}||"/tmp"; my $n; my @l=map{ Encode::decode("UTF-8",$_) }@nota;
  if ($en eq "mac"){ $n="$casa/feliz navidad.rtf"; my $t=join("",map{ my $x=$_; $x=~s/([\\{}])/\\$1/g; $x=~s/([^\x00-\x7f])/"\\u".ord($1)."?"/ge; $x=~/^https?:/ ? "{\\field{\\*\\fldinst{HYPERLINK \"$x\"}}{\\fldrslt $x}}\\par\n" : "$x\\par\n" }@l);
    open(my $o,">",$n) or return 0; print $o "{\\rtf1\\ansi\\ansicpg1252\\deff0{\\fonttbl{\\f0\\fswiss Helvetica;}}\\f0\\fs32\n$t}\n"; close $o; }
  else { $n="$casa/feliz navidad.txt"; open(my $o,">",$n) or return 0; binmode $o; print $o "\xEF\xBB\xBF",map{ Encode::encode("UTF-8",$_)."\r\n" }@l; close $o; }
  local $SIG{CHLD}="DEFAULT"; my @c=$en eq "mac"?("open","-a","TextEdit",$n):$en eq "win"?("notepad.exe",do{ my $w=`cygpath -w "$n"`; $w=~s/\s+$//; $w }):("xdg-open",$n);
  if ($en eq "win"){ my $k=fork; if (defined $k&&!$k){ exec @c; exit 1 } return 1 } return system(@c)==0 }
my $ojo=IO::Select->new($s); my $quieto=0; my $yo=$$;
while ($quieto<60){ if (!$ojo->can_read(60)){ $quieto++; next } $quieto=0; my $c=$s->accept or next; my $k=fork; if (!defined $k||$k){ close $c; next }
  close $s; alarm 30; binmode $c; my $p=""; while ($p!~/\r?\n\r?\n/){ my $n=sysread($c,my $b,4096); last unless $n; $p.=$b; last if length $p>32768 } exit 0 unless $p=~m{^(\w+) ([^ ?]*)};
  my ($m,$r)=($1,$2); my $mia=$p=~/^Host: 127\.0\.0\.1:$puerto\s*$/mi; my $sena=$mia&&$p=~/^X-Regalo: 1\s*$/mi; my ($e,$t,$x)=("404 Not Found","text/plain","");
  if ($mia&&$m eq "GET"&&$r eq "/"){ ($e,$t,$x)=("200 OK","text/html; charset=utf-8",$juego) } elsif ($sena&&$r eq "/hola"){ $e="200 OK"; $x="hola" }
  elsif ($sena&&$m eq "POST"&&$r eq "/fin"){ if (notita()){ $e="200 OK"; $x="ya" } else { $e="500 Error" } } elsif ($p=~/^X-Regalo: 1\s*$/mi&&$m eq "POST"&&$r eq "/chau"){ $e="200 OK"; kill "TERM",$yo }
  alarm 0; my $d="HTTP/1.1 $e\r\nContent-Type: $t\r\nContent-Length: ".length($x)."\r\nCache-Control: no-store\r\nConnection: close\r\n\r\n".$x; my $i=0; while ($i<length $d){ my $n=syswrite($c,$d,65536,$i); last unless $n; $i+=$n } shutdown($c,1); close $c; exit 0 }
PERL
  perl "$TMP/casita.pl" "$TMP/juego.html" "$TMP/puerto" $en "${NOTA[@]}" >/dev/null 2>&1 </dev/null || return 0
  p=$(cat "$TMP/puerto" 2>/dev/null); case "$p" in ''|*[!0-9]*) return 0;; esac
  curl -fsS --noproxy '*' -m 5 -H 'X-Regalo: 1' "http://127.0.0.1:$p/hola" >/dev/null 2>&1 && { PUBLICO="$JUEGO"; JUEGO="http://127.0.0.1:$p/"; }; return 0; }
sale(){ silencio; stty "$ANTES" <&3 2>/dev/null; printf '\033[0m\033[?25h' >&4; [ "$TERM_PROGRAM" = mintty ] && printf '\033]7770;\a\033[10;0t' >&4; printf '\033[9;0t\033[?1049l' >&4
  [ -n "$LETRA" ] && mac -e "tell application \"Terminal\"" -e "set font size of window 1 to $LETRA" -e "set zoomed of window 1 to false" -e "end tell" >/dev/null
  [ -n "$BAJA" ] && kill $BAJA 2>/dev/null; rm -rf "${TMP:?}"; }
cierra(){ # cierra SOLO esta ventana, y solo si no tiene otras pestañas abiertas
  case "$TERM_PROGRAM" in
    Apple_Terminal) case "$1" in /dev/tty*) ;; *) return;; esac
      perl -e 'use POSIX; exit if fork; POSIX::setsid(); open(STDIN,"</dev/null"); open(STDOUT,">/dev/null"); open(STDERR,">/dev/null"); exec @ARGV' osascript -e 'delay 1.2' -e 'tell application "Terminal"' -e 'repeat with w in windows' -e 'try' -e "if (count of tabs of w) is 1 and tty of tab 1 of w is \"$1\" then" -e 'close w saving no' -e 'exit repeat' -e 'end if' -e 'end try' -e 'end repeat' -e 'end tell' ;;
    mintty) sleep .6; kill -HUP $PPID 2>/dev/null;;
  esac; return 0; }
# --- sonido: en la Mac con afplay (ya viene), en Windows con el reproductor del sistema ---
local SON=0 PIDS="" W=""
if command -v afplay >/dev/null 2>&1; then SON=m
elif command -v cygpath >/dev/null 2>&1 && command -v powershell.exe >/dev/null 2>&1; then SON=w; W=$(cygpath -w "$TMP")
  exec 7> >(powershell.exe -NoProfile -Command "\$q=[char]34; Add-Type -Name M -Namespace W -MemberDefinition ('[DllImport('+\$q+'winmm.dll'+\$q+',CharSet=CharSet.Unicode)] public static extern int mciSendStringW(string c,System.Text.StringBuilder s,int n,System.IntPtr h);'); function m(\$c){ [void][W.M]::mciSendStringW(\$c,\$null,0,[IntPtr]::Zero) }; while((\$l=[Console]::In.ReadLine()) -ne \$null){ if(\$l -eq 'q'){break}; \$n=\$l.Substring(2); m ('close '+\$n); if(\$l[0] -eq 'p'){ m ('open '+\$q+'$W\\'+\$n+'.wav'+\$q+' type waveaudio alias '+\$n); m ('play '+\$n) } }" >/dev/null 2>&1)
fi
suena(){ [ -f "$TMP/$1.wav" ] || return 0; case $SON in m) afplay "$TMP/$1.wav" >/dev/null 2>&1 & eval "P_$1=$!"; PIDS="$PIDS $!"; disown $! 2>/dev/null;; w) echo "p $1" >&7 2>/dev/null;; *) [ -n "$REGALO_PRUEBA" ] && echo "p $1" >>"$REGALO_PRUEBA";; esac; return 0; }
calla(){ local p; case $SON in m) eval "p=\${P_$1:-}"; [ -n "$p" ] && kill $p 2>/dev/null;; w) echo "c $1" >&7 2>/dev/null;; *) [ -n "$REGALO_PRUEBA" ] && echo "c $1" >>"$REGALO_PRUEBA";; esac; return 0; }
silencio(){ case $SON in m) [ -n "$PIDS" ] && kill $PIDS 2>/dev/null;; w) echo q >&7 2>/dev/null; exec 7>&-;; esac; return 0; }
local VZ=voz1 VOZ=0; habla(){ HABLA=1; [ $VOZ = 1 ] || return 0; VZ=voz$((1+RANDOM%4)); suena $VZ; }; shh(){ [ $VOZ = 1 ] && calla $VZ; HABLA=0; }
trap 'sale; exit 130' INT TERM HUP
if [ $B4 = 1 ]; then stty -echo -icanon min 1 time 0 <&3; else stty -echo -icanon min 0 time 0 <&3; fi
local E=$'\033' N=$'\033[48;5;16m' AL AN AY=1 CAMBIO=0
printf '%s' "$E[?1049h$E[?25l$N$E[2J" >&4
mide(){ read -r AL AN < <(stty size <&3 2>/dev/null); [ "${AN:-0}" -ge 20 ] 2>/dev/null || { AL=24; AN=80; }; }
mide; trap 'CAMBIO=1' WINCH
local TECLA=""
toma(){ TECLA=""; if [ $B4 = 1 ]; then IFS= read -rsn1 -t $1 -u 3 TECLA; else sleep $1; [ "$2" = k ] && TECLA=$(dd bs=1 count=1 <&3 2>/dev/null); fi; return 0; }
vacia(){ if [ $B4 = 1 ]; then while IFS= read -rsn1 -t .01 -u 3 TECLA; do :; done; else dd bs=1024 count=8 <&3 >/dev/null 2>&1; fi; TECLA=""; }
local RAROS=('#' '%' '&' '@' '$' '?' '!' '/' '\' '|' '=' '+' '*' '<' '>' '~' '^' '0' '1' '7' 'x' 'z' 'Q' 'W' '§' '¿' '¡' '{' '}' '[' ']')
local TONOS=(27 33 39 63 69 75 111 147 189 201 51) NR=31 NT=11

# --- los dibujos se bajan mientras "carga" ---
( curl -fsSL --retry 2 -m 20 "$BASE/sonidos6.tgz" 2>/dev/null | tar -xzf - -C "$TMP" 2>/dev/null; : >"$TMP/ya0"; curl -fsSL --retry 2 -m 90 "$BASE/arte8.tgz" 2>/dev/null | tar -xzf - -C "$TMP" 2>/dev/null; : >"$TMP/ya" ) & BAJA=$!
for ((AY=0;AY<40;AY++)); do [ -f "$TMP/ya0" ] && break; toma .1; done
local -a CL CR; AY=1; local DIB=ramo LISTA=0 NL=0 NA=0 NF=0 RH=17 V=0 PR=3 G=1 PYP=20 BX=20 HX=4 IW=60 LEE=""
corta(){ # archivo, destino, fila de mas, columna de mas: acomoda el dibujo al tamaño de la ventana
  awk -v oy=$3 -v ox=$4 -v H=$AL -v W=$AN 'NR>1{ n=split($0,a,"\037"); for(i=1;i<=n;i++){ s=a[i]; if(s=="")continue; p=index(s,","); y=substr(s,1,p-1)+oy; s=substr(s,p+1); p=index(s,","); x=substr(s,1,p-1)+ox; s=substr(s,p+1); p=index(s,","); q=substr(s,1,p-1); s=substr(s,p+1); if(y<1||y>H)continue; if(x<1){ s=substr(s,2-x); x=1 } if(x>W)continue; s=substr(s,1,W-x+1); if(s!=""){ gsub(/\001/,"▀",s); gsub(/\002/,"♥",s); printf "\033[%d;%dH\033[38;5;%sm%s%s",y,x,q,s,(q~/;/?"\033[48;5;16m":"") } } printf "\n" }' "$1" >"$2.x" && mv "$2.x" "$2"; }
prepara(){ # elige los dibujos del tamaño justo
  [ -f "$TMP/ya" ] || return 1; [ -f "$TMP/lago0" ] || return 1; local i w h l=3 r=0
  for i in 3 2 1 0; do read -r w h NL <"$TMP/lago$i"; [ $w -ge $AN ] && [ $h -ge $AL ] && l=$i; done; read -r w h NL <"$TMP/lago$l"; V=$((V+1))
  local ly=$(( (AL-h)/2+1 )) lx=$(( (AN-w)/2+1 ))
  for i in 0 1 2 3 4 5; do read -r w h NA NF <"$TMP/$DIB$i"; [ $h -le $((AL-8)) ] && r=$i; done; read -r w h NA NF <"$TMP/$DIB$r"; RH=$h; medidas
  LEE="$TMP/v$V"; CL=(); CR=(); LISTA=1; ( if [ $DIB = ramo ]; then corta "$TMP/lago$l" "$LEE.r0" $ly $lx; else : >"$LEE.r0"; fi; corta "$TMP/$DIB$r" "$LEE.l" $((AY+1)) $(( (AN-w)/2+1 )); mv "$LEE.l" "$LEE.r" ) 2>/dev/null & }
medidas(){ local lib=$((AL-RH-7)); G=0; [ $lib -ge 2 ] && G=1; AY=$(( (lib-G)/2 )); [ $AY -lt 0 ] && AY=0; PYP=$((AY+RH+G+1)); [ $((PYP+6)) -gt $AL ] && PYP=$((AL-6)); IW=$((AN-6)); [ $IW -gt 112 ] && IW=112; BX=$(( (AN-IW-2)/2+1 )); HX=$((BX+3)); }
lee(){ # va leyendo de a pocos para que nada se trabe
  [ $LISTA = 3 ] && return; [ $LISTA = 0 ] && { prepara; return; }; [ $LISTA = 1 ] && { [ -f "$LEE.r" ] || return; exec 5<"$LEE.r0" 6<"$LEE.r"; LISTA=2; }
  local i p; for ((i=0;i<${1:-4};i++)); do if IFS= read -r -u 5 p; then CL[${#CL[@]}]="$p"; elif IFS= read -r -u 6 p; then CR[${#CR[@]}]="$p"; else LISTA=3; exec 5<&- 6<&-; return; fi; done; }

# --- textos ---
local -a LE SE LR LC LT; local LN=0 TF=0 TOPE=0 LISTO=1 TXT="" FILA=1 DICHO="" DONDE=medio
parte(){ # texto, donde: medio | fijo | panel | arriba | abajo
  local s="$1" w=$((AN-8)) p linea="" i l; DICHO="$1"; DONDE="$2"; [ $w -gt 76 ] && w=76; [ $DONDE = panel ] && w=$((IW-22)); LT=(); LC=()
  local -a pal; set -f; pal=(${s//|/ | }); set +f
  for p in "${pal[@]}"; do if [ "$p" = "|" ]; then LT[${#LT[@]}]="$linea"; LT[${#LT[@]}]=""; linea=""; elif [ -n "$linea" ] && [ $(( ${#linea}+1+${#p} )) -gt $w ]; then LT[${#LT[@]}]="$linea"; linea="$p"; else linea="${linea:+$linea }$p"; fi; done; [ -n "$linea" ] && LT[${#LT[@]}]="$linea"
  LN=${#LT[@]}; case $DONDE in panel) FILA=$((PYP+1+(5-LN)/2));; centro) FILA=$((PYP+2));; pie) FILA=$((AY+RH+G+2));; arriba) FILA=$((AL/4));; abajo) FILA=$((AL*3/4));; fijo) FILA=$((AL/2));; *) FILA=$(( (AL-LN)/2+1 ));; esac
  for ((i=0;i<LN;i++)); do l="${LT[i]}"; case $DONDE in panel) LC[i]=$((HX+16));; fijo) LC[i]=$(( (AN-w)/2+1 ));; arriba) LC[i]=$((AN/6));; abajo) LC[i]=$((AN*2/3));; *) LC[i]=$(( (AN-${#l})/2+1 ));; esac; done; }
revuelve(){ parte "$1" "$2"; local i j n=0 l tarde=0; LE=(); SE=(); LR=(); TOPE=0; TF=0; LISTO=0
  for ((i=0;i<LN;i++)); do l="${LT[i]}"; [ -z "$l" ] && tarde=26; LR[i]=$n; for ((j=0;j<${#l};j++)); do LE[n]="${l:j:1}"; SE[n]=$((6+n/5+RANDOM%18+tarde)); [ ${SE[n]} -gt $TOPE ] && TOPE=${SE[n]}; n=$((n+1)); done; done; LR[LN]=$n; }
texto(){ [ $LISTO = 1 ] && return; local i j n=${LR[LN]} o="$N" c
  for ((i=0;i<LN;i++)); do o+="$E[$((FILA+i));${LC[i]}H"
    for ((j=LR[i];j<LR[i+1];j++)); do
      if [ $TF -ge ${SE[j]} ]; then o+="$E[38;5;255m${LE[j]}"
      elif [ $((TF*4)) -lt $((j-LR[i])) ] || [ $((SE[j]-TF)) -gt 34 ] || [ "${LE[j]}" = " " ]; then o+=" "
      elif [ $((RANDOM%5)) -lt 3 ]; then c="${LE[$((RANDOM%n))]}"; o+="$E[38;5;${TONOS[$((RANDOM%NT))]}m$c"
      else o+="$E[38;5;${TONOS[$((RANDOM%NT))]}m${RAROS[$((RANDOM%NR))]}"; fi; done; done
  TF=$((TF+1)); [ $TF -gt $TOPE ] && LISTO=1; TXT="$o"; }
pon(){ local i; for ((i=0;i<LN;i++)); do EXTRA+="$E[38;5;255m$E[$((FILA+i));${LC[i]}H${LT[i]}"; done; }
quita(){ local i l; for ((i=0;i<LN;i++)); do printf -v l '%*s' ${#LT[i]} ''; EXTRA+="$E[$((FILA+i));${LC[i]}H$l"; done; DICHO=""; LISTO=1; }
borra(){ # de derecha a izquierda; $1 = cuantas letras deja
  [ -n "$DICHO" ] || return; local i j n k dejo=${1:-0} m; local -a IN; n=0; for ((i=0;i<LN;i++)); do IN[i]=$n; n=$((n+${#LT[i]}+1)); done; k=$((2+n/30)); [ $dejo -gt 0 ] && k=2
  suena teclas; for ((i=LN-1;i>=0;i--)); do m=$((dejo-IN[i])); [ $m -lt 0 ] && m=0; j=${#LT[i]}; while [ $j -gt $m ]; do n=$k; [ $n -gt $((j-m)) ] && n=$((j-m)); j=$((j-n)); EXTRA+="$N$E[$((FILA+i));$((LC[i]+j))H${ESP:0:$n}"; LT[i]="${LT[i]:0:$j}"; cuadro; done; done; calla teclas; [ $dejo = 0 ] && DICHO=""; LISTO=1; }
maquina(){ # texto, donde, pausa, letras que ya estan: se escribe letra por letra, rapidito
  local ya=${4:-0} ac=${5:-0}; [ $ya = 0 ] && { case $DONDE in panel|centro) [ -n "$DICHO" ] && quita;; *) borra;; esac; }; parte "$1" "$2"; local i j l k=1 n=0; [ ${#1} -gt 34 ] && k=2; [ $ya -gt 0 ] && k=1; local -a T=("${LT[@]}"); LT=(); habla
  for ((i=0;i<${#T[@]};i++)); do l="${T[i]}"; j=0; while [ $j -lt ${#l} ]; do [ $ac = 1 ] && k=$((1+(n+j)/34)); LT[i]="${l:0:$((j+k))}"; [ $((n+j)) -ge $ya ] && { EXTRA+="$N$E[38;5;255m$E[$((FILA+i));$((LC[i]+j))H${l:j:k}"; cuadro; }; j=$((j+k)); done; n=$((n+${#l}+1)); done; shh; pausa $3; }
di(){ borra; revuelve "$1" "$2"; habla; while [ $LISTO = 0 ]; do cuadro; done; shh; pausa $3; }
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
local QUE="" FF=0 EXTRA="" PIDE=0 OPC="" HABLA=0 CABEZA=0 PANEL=0 CARA="- -" BOCA=" _ " MUS=""
local OJOS="- -" REP=" _ "; BOCA=" _ "
cara(){ case $1 in feliz) OJOS="^ ^"; REP='\_/';; molesto) OJOS="> <"; REP=" _ ";; *) OJOS="- -"; REP=" _ ";; esac; CARA="$OJOS"; [ $HABLA = 1 ] || BOCA="$REP"; }
gesto(){ BF=$((BF+1)); if [ $HABLA = 1 ]; then case $((BF/2%4)) in 0) BOCA=" o ";; 2) BOCA=" O ";; *) BOCA=" _ ";; esac; else BOCA="$REP"; fi; CARA="$OJOS"; [ "$OJOS" = "- -" ] && [ $((BF%70)) -gt 58 ] && CARA="o o"; }
# --- el cuadro grande de abajo, con mi cabeza adentro ---
cabeza(){ # cuantas filas se ven, de abajo para arriba
  local n=${1:-5} i c="$E[38;5;255m" h="$E[38;5;137m"; local -a F=("$h   ,&%@&,   " "$h  @%&@%&%@  " "$h  &$c| $CARA |$h% " "$c   | $BOCA |  " "$c    '---'   "); for ((i=5-n;i<5;i++)); do EXTRA+="$N$E[$((PYP+1+i));${HX}H${F[i]}"; done; }
panel(){ # ancho de adentro; crece desde el centro
  local n=$1 g e i x; x=$(( (AN-n-2)/2+1 )); printf -v e '%*s' $n ''; g="${e// /=}"; EXTRA+="$N$E[38;5;255m$E[$PYP;${x}H+$g+"; for ((i=1;i<=5;i++)); do EXTRA+="$E[$((PYP+i));${x}H|$e|"; done; EXTRA+="$E[$((PYP+6));${x}H+$g+"; }
abrepanel(){ local k; PANEL=1; for ((k=1;k<=8;k++)); do panel $((IW*k/8)); cuadro; done; pausa 3; for ((k=1;k<=5;k++)); do cabeza $k; cuadro; done; CABEZA=1; pausa 8; }
sincabeza(){ local i; CABEZA=0; for ((i=1;i<=5;i++)); do EXTRA+="$N$E[$((PYP+i));${HX}H             "; done; }
acomoda(){ # si cambia el tamaño de la ventana, se vuelve a centrar todo
  local a=$AL b=$AN i d="$DICHO"; CAMBIO=0; mide; [ "$a $b" = "$AL $AN" ] && return; printf '%s' "$N$E[2J" >&4; [ $LISTA != 0 ] && { exec 5<&- 6<&-; LISTA=0; }
  if [ -n "$QUE" ]; then i=0; while [ $LISTA != 3 ] && [ $i -lt 600 ]; do lee 60; i=$((i+1)); [ $LISTA = 1 ] && sleep .02; done
    if [ $QUE = luna ]; then for ((i=0;i<=FF;i++)); do printf '%s' "${CL[i]}" >&4; done; else for ((i=0;i<=FF;i++)); do printf '%s' "${CR[i]}" >&4; done; fi; fi
  [ $PANEL = 1 ] && { medidas; panel $IW; [ $CABEZA = 1 ] && cabeza; }; [ -n "$d" ] && { parte "$d" $DONDE; pon; LISTO=1; }; [ $PIDE = 1 ] && opciones; return 0; }
cuadro(){ local o=""; [ $CAMBIO = 1 ] && acomoda; TXT=""; [ "$QUE" = flores ] && { FF=$((FF+1)); [ $FF -gt $((NA+NF)) ] && FF=$((NA+1)); o="${CR[$FF]}"; }; [ $BARRA = 1 ] && { barra; o+="$BA"; }; [ $CABEZA = 1 ] && { gesto; cabeza; }; [ -n "$MUS" ] && [ $((SECONDS-MUS)) -ge 70 ] && { suena musica; MUS=$SECONDS; }; texto; printf '%s' "$o$TXT$EXTRA" >&4; EXTRA=""; lee; toma .045 $1; }
pausa(){ local z; for ((z=0;z<$1;z++)); do cuadro; done; }
limpia(){ DICHO=""; LISTO=1; EXTRA=""; printf '%s' "$N$E[2J" >&4; }
opciones(){ local y=$((PYP+4)); [ $PANEL = 1 ] || y=$((AL/2+9)); [ $y -gt $AL ] && y=$AL; local v; if [ $PANEL = 1 ]; then printf -v v '%*s' $IW ''; EXTRA+="$N$E[$y;$((BX+1))H$v"; else EXTRA+="$N$E[$y;1H$E[2K"; fi; EXTRA+="$E[$y;$(( (AN-${#OPC})/2+1 ))H$E[38;5;111m$OPC"; }

# 1. cargando cargando cargandoooooooo (cada vez mas rapido, hasta media terminal)
local i j p o n f=0 OO="oooooooooo"; for ((i=0;i<6;i++)); do OO+="$OO"; done
printf '%s' "$E[$((AL/4+1));3H$E[38;5;255m" >&4
suena cargando; for p in "cargando" " cargando" " cargand"; do for ((i=0;i<${#p};i++)); do printf '%s' "${p:i:1}" >&4; toma .05; done; toma .3; done
n=$((AN*(AL/2)-28)); i=0
while [ $i -lt $n ]; do f=$((f+1)); j=$((1+f*f*f/900)); [ $((i+j)) -gt $n ] && j=$((n-i)); o=""; p=$j
  while [ $p -gt 0 ]; do local q=$((1+RANDOM%(6+160*(n-i)/n))); [ $q -gt $p ] && q=$p; o+="${OO:0:$((q-1))}"; [ $i -gt $((n/6)) ] && o+="$E[38;5;${TONOS[$((RANDOM%NT))]}m${RAROS[$((RANDOM%NR))]}$E[38;5;255m" || o+="o"; p=$((p-q)); done
  printf '%s' "$o" >&4; i=$((i+j)); toma .03; done
# 2. se buguea todo
calla cargando; suena glitch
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

# 4. hola
di "$HOLA" medio 28
BARRA=1
for p in "${MENSAJES[@]}"; do di "$p" medio $((24+${#p}*3/5)); done
borra; i=0; while [ $LISTA != 3 ] && [ $i -lt 1400 ] && ! { [ -f "$TMP/ya" ] && [ ! -f "$TMP/lago0" ]; }; do cuadro; i=$((i+1)); done
FINAL=1; while [ $PC -lt 100 ]; do cuadro; done; pausa 12; BARRA=0; limpia; pausa 12

# 5. Luna sale del lago
local -a SF SN; [ -f "$TMP/sonidos" ] && while read -r i p; do SF[${#SF[@]}]=$i; SN[${#SN[@]}]=$p; done <"$TMP/sonidos"
if [ $LISTA = 3 ]; then QUE=luna; j=0; for ((FF=0;FF<NL;FF++)); do [ $CAMBIO = 1 ] && acomoda; printf '%s' "${CL[FF]}" >&4
    while [ $j -lt ${#SF[@]} ] && [ ${SF[j]} -le $FF ]; do case "${SN[j]}" in -*) calla ${SN[j]#-};; *) suena ${SN[j]};; esac; j=$((j+1)); done; toma .07; done; QUE=""; calla bosque; fi
limpia; pausa 22
for p in "${LUNA[@]}"; do maquina "$p" medio $((20+${#p}*2/5)); done; borra
maquina "${ARREPENTIDO[0]}" fijo 1
n=0; while [ "${ARREPENTIDO[0]:$n:1}" = "${ARREPENTIDO[1]:$n:1}" ]; do n=$((n+1)); done; borra $n; maquina "${ARREPENTIDO[1]}" fijo 50 $n; borra; pausa 8
for p in "${DE_GOLPE[@]}"; do parte "$p" medio; pon; suena aparece; habla; pausa 9; shh; pausa 24; quita; pausa 7; done

# 6. yo, en palitos
VOZ=1; cara serio; local PX PY MT=$((AN/2-6))
local -a C1=('     /|\     ' '     <|\     ' '     (|)     ' '     /|>     ') C2=('    / | \    ' '      | )    ' '      |      ' '    ( |      ') C4=('     / \     ' '     /|      ' '      |      ' '      |\     ') C5=('    /   \    ' '    / |      ' '      |\     ' '     /  \    ')
yo(){ local x=$1 k=$2 b="$E[38;5;33m" l="$E[38;5;117m" h="$E[38;5;137m" c="$E[38;5;255m"
  EXTRA+="$E[$PY;${x}H$h   ,&%@&,    $E[$((PY+1));${x}H$h  @%&@%&%@   $E[$((PY+2));${x}H$h  &$c| $CARA |$h%  $E[$((PY+3));${x}H$c   | $BOCA |   $E[$((PY+4));${x}H$c    '---'    $E[$((PY+5));${x}H$b${C1[k]}$E[$((PY+6));${x}H$b${C2[k]}$E[$((PY+7));${x}H$b      |      $E[$((PY+8));${x}H$l${C4[k]}$E[$((PY+9));${x}H$l${C5[k]}"; }
globo(){ # texto: globito al lado de la cabeza, se escribe solo
  local s="$1" x=$((MT+12)) n=${#1} r j; printf -v r '%*s' $((n+4)) ''; local g="${r// /-}"; local v="$E[38;5;255m"
  EXTRA+="$v$E[$((PY-3));${x}H .$g. $E[$((PY-2));${x}H | $r|$E[$((PY-1));${x}H '--.$E[$((PY-1));$((x+5))H .${g:0:$((n-1))}' $E[$PY;${x}H   |/ "
  habla; EXTRA+="$E[$((PY-2));${x}H |$r| "; for ((j=0;j<n;j++)); do EXTRA+="$v$E[$((PY-2));$((x+4+j))H${s:j:1}"; gesto; yo $MT 0; cuadro; done; shh; gesto; yo $MT 0; cuadro; }
singlobo(){ local x=$((MT+12)) i; for ((i=-3;i<1;i++)); do EXTRA+="$E[$((PY+i));${x}H$E[K"; done; }
elige(){ # espera Y o N
  vacia; while :; do cuadro k; case "$TECLA" in y|Y|s|S) TECLA=y; return;; n|N) TECLA=n; return;; esac; gesto; yo $MT 0
    [ $CAMBIO = 1 ] && { mide; CAMBIO=0; limpia; MT=$((AN/2-6)); PY=$((AL/2-4)); yo $MT 0; opciones; }; done; }
PY=$((AL/2-4)); j=0; suena pasos; for ((PX=1;PX<MT;PX+=1+(AN>100))); do yo $PX $((j/2%4)); j=$((j+1)); cuadro; done; calla pasos; printf '%s' "$E[2J" >&4; yo $MT 0; pausa 12
cara feliz; globo "$PREGUNTA"; OPC="$SI_NO"; opciones; elige; local RESP="$TECLA"; [ "$RESP" = n ] && suena no || suena si
OPC=""; opciones; singlobo; cuadro
if [ "$RESP" = n ]; then cara molesto; gesto; yo $MT 0; pausa 8; globo "$SI_DICE_NO"; pausa 32; else yo $MT 0; pausa 12; fi; cara serio
pausa 6; limpia; pausa 10

# 7. las flores, con mi cabeza hablando abajo
suena musica; MUS=$SECONDS
[ $LISTA = 3 ] || medidas; [ $LISTA = 3 ] && { FF=-1; QUE=flores; pausa $((NA+22)); }
abrepanel; maquina "$MENTIRA" panel 0 0 1; suena borron
i=0; for p in "${CON_FLORES[@]}"; do cara ${ANIMO[i]:-serio}; maquina "$p" panel $((22+${#p}*3/5)); i=$((i+1)); done

# 8. Y o N (o sea, Y)
p="$DICHO"; quita; sincabeza; parte "$p" centro; pon; OPC="$OPCIONES"; PIDE=1; opciones; vacia
while :; do cuadro k
  case "$TECLA" in y|Y) break;; "") ;; *) suena no; OPC="[Y]"; opciones; [ "$DICHO" = "$TRAMPA" ] || maquina "$TRAMPA" centro 4; vacia;; esac
done
PIDE=0; suena si

# 9. escanea y la dibuja
OPC=""; opciones; ( busca; : >"$TMP/vi" ) &
QUE=""; PANEL=0; pausa 6; limpia; calla musica; MUS=""; pausa 10
DIB=cami; LISTA=0; FF=0; exec 5<&- 6<&-; p="$ESCANEANDO"
avance(){ # titulo, porcentaje
  local w=24 k a="" i l; k=$(($2*w/100)); for ((i=0;i<w;i++)); do [ $i -lt $k ] && a+="#" || a+="."; done; l="$1  [$a] $2%"; [ ${#l} -gt $((AN-2)) ] && l="[$a] $2%"
  EXTRA+="$N$E[$((AY+RH+G+2));1H$E[2K$E[$((AY+RH+G+2));$(( (AN-${#l})/2+1 ))H$E[38;5;51m$l"; }
if [ -f "$TMP/cami0" ]; then
  i=0; while [ $LISTA != 3 ] && [ $i -lt 400 ]; do lee 40; [ $LISTA = 1 ] && toma .03; i=$((i+1)); done
  if [ $LISTA = 3 ]; then
    QUE=flores; FF=-1; suena glitch; while [ $FF -lt $((NA-1)) ]; do avance "$p" $(( (FF+2)*100/NA )); cuadro; [ $((FF%26)) = 20 ] && suena teclas; done
    suena si; avance "$p" 100; pausa 14; EXTRA+="$N$E[$((AY+RH+G+2));1H$E[2K"; DICHO=""; VOZ=1
    for p in "${ERES_TU[@]}"; do maquina "$p" pie $((26+${#p}*3/5)); done; borra; pausa 6
  fi
fi
QUE=""; limpia; pausa 8
# 10. carga cualquier cosa y se va al jueguito
suena cargando; PC=8; FINAL=0; LL1=""; LL2=""; LL3=""; BARRA=1; for ((i=0;i<44;i++)); do PC=$((PC+RANDOM%3)); cuadro; done; i=0; while [ ! -f "$TMP/vi" ] && [ $i -lt 900 ]; do cuadro; i=$((i+1)); done
FINAL=1; while [ $PC -lt 100 ]; do cuadro; done; pausa 6; calla cargando; BARRA=0; limpia
if [ -f "$TMP/hay" ]; then
  local ABRIO=0 VENT; [ -s "$TMP/donde" ] && JUEGO=$(cat "$TMP/donde"); casita; VENT=$(tty <&3 2>/dev/null); sale; trap - INT TERM HUP
  if [ "$(uname)" = Darwin ]; then open "$JUEGO" && ABRIO=1; elif command -v cygpath >/dev/null 2>&1; then cmd //c start "" "$JUEGO" && ABRIO=1; else xdg-open "$JUEGO" >/dev/null 2>&1 && ABRIO=1; fi
  echo; echo "Si no se abrió solo, entra aquí: ${PUBLICO:-$JUEGO}"; echo
  [ $ABRIO = 1 ] && cierra "$VENT"
else
  maquina "el juego ya está listo, pero parece que se te fue el internet xd|conéctate y vuelve a pegar el comando" medio 50; sale; trap - INT TERM HUP; echo; echo "O entra directo aquí: $JUEGO"; echo
fi
}
main
