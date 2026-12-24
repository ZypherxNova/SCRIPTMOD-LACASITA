# Architecture preflight; does not change the menu or key format.
case "$(uname -m)" in
    x86_64|amd64) CASITA_ARCH=amd64; CASITA_MACHINE=3e00 ;;
    aarch64|arm64) CASITA_ARCH=arm64; CASITA_MACHINE=b700 ;;
    *) echo "Arquitectura no soportada" >&2; exit 1 ;;
esac

casita_native_elf() {
    local path="$1" magic hdr machine
    [[ -s "$path" ]] || return 1
    magic="$(od -An -tx1 -N4 -- "$path" | tr -d '[:space:]')" || return 1
    # Ordinary scripts are permitted; embedded binaries need separate review.
    [[ "$magic" = 7f454c46 ]] || return 0
    hdr="$(od -An -tx1 -N6 -- "$path" | tr -d '[:space:]')" || return 1
    machine="$(od -An -tx1 -j18 -N2 -- "$path" | tr -d '[:space:]')" || return 1
    if [[ "$hdr" != 7f454c460201 || "$machine" != "$CASITA_MACHINE" ]]; then
        printf 'ERROR: ELF incompatible con %s: %s\n' "$CASITA_ARCH" "$path" >&2
        return 1
    fi
}

clear
CTRL_C(){
rm -rf LACASITA.sh
  exit
}

if [ `whoami` != 'root' ]
	then 
     echo -e "\e[1;31mPARA PODER USAR EL INSTALADOR ES NECESARIO SER ROOT\nAUN NO SABES COMO INICAR COMO ROOT?\nDIJITA ESTE COMANDO EN TU TERMINAL ( sudo -i )\e[0m" 
     exit 
fi
trap "CTRL_C" INT TERM EXIT
time_reboot(){

REBOOT_TIMEOUT="$1"
  echo -e "	\e[1;97m\e[1;100mREINICIANDO VPS EN$1 SEGUNDOS\e[0m"
while [ $REBOOT_TIMEOUT -gt 0 ]; do
msg -ne "	-$REBOOT_TIMEOUT-\r"
     sleep 2
     : $((REBOOT_TIMEOUT--))
  done
  sudo reboot
}
v1=$(curl -sSL "https://raw.githubusercontent.com/lacasitamx/version/master/vercion")
  echo "$v1" > /etc/versin_script
msg () {

  v22=$(cat /etc/versin_script)
vesaoSCT="\033[1;37mVersion \033[1;32m$v22\033[1;31m]" 
BRAN='\033[1;37m' && ROJO='\e[91m' && VERMELHO='\e[91m' && VERDE='\e[92m' && AMARELO='\e[93m'
AZUL='\e[94m' && MAGENTA='\e[95m' && MAG='\033[1;96m' &&NEGRITO='\e[1m' && SEMCOR='\e[0m'
 case $1 in
  -ne)cor="${VERMELHO}${NEGRITO}" && echo -ne "${cor}${2}${SEMCOR}";;
    -nazu) cor="${ROJO}${NEGRITO}" && echo -ne "${cor}${2}${SEMCOR}";;
    -nverd)cor="${VERDE}${NEGRITO}" && echo -ne "${cor}${2}${SEMCOR}";;
    -nama) cor="${AMARELO}${NEGRITO}" && echo -ne "${cor}${2}${SEMCOR}";;
  -ama)cor="${AMARELO}${NEGRITO}" && echo -e "${cor}${2}${SEMCOR}";;
  -verm)cor="${AMARELO}${NEGRITO}${VERMELHO}" && echo -e "${cor}${2}${SEMCOR}";;
  -azu)cor="${MAG}${NEGRITO}" && echo -e "${cor}${2}${SEMCOR}";;
  -verd)cor="${VERDE}${NEGRITO}" && echo -e "${cor}${2}${SEMCOR}";;
  -bra)cor="${BRAN}" && echo -ne "${cor}${2}${SEMCOR}";;
  -tit)echo -e "\e[91m≪━━─━━─━─━─━─━─━━─━━─━─━─◈─━━─━─━─━─━━─━─━━─━─━━─━≫ \e[0m\n  \e[2;97m\e[3;93m❯❯❯❯❯❯ ꜱᴄʀɪᴩᴛ ᴍᴏᴅ ʟᴀᴄᴀꜱɪᴛᴀᴍx ❮❮❮❮❮❮\033[0m \033[1;31m[\033[1;32m$vesaoSCT\n\e[91m≪━━─━─━━━─━─━─━─━─━━─━─━─◈─━─━─━─━─━━━─━─━─━━━─━─━≫   \e[0m" && echo -e "${SEMCOR}${cor}${SEMCOR}";;
  "-bar2"|"-bar")cor="${VERMELHO}————————————————————————————————————————————————————" && echo -e "${SEMCOR}${cor}${SEMCOR}";;
 esac
}

fun_ip () {
  MIP2=$(wget -qO- ipv4.icanhazip.com)
MIP=$(wget -qO- whatismyip.akamai.com)
if [ $? -eq 0 ]; then
   IP="$MIP"
else
   IP="$MIP2"
fi
echo "$IP" >/bin/IPca
}  

sistem56(){
# ============================================================
# DETECTAR SISTEMA OPERATIVO LINUX
# Soporte: Debian 8 → última versión / Ubuntu 18.04 → última versión
# ============================================================

detectar_sistema() {
    local distro=""
    local version=""
    local nombre_codigo=""
    local arquitectura=""

    # Obtener arquitectura
    arquitectura=$(uname -m)

    # MÉTODO 1: /etc/os-release (estándar en todas las distros modernas)
    # Existe en Debian 8+, Ubuntu 18.04+, y casi todas las distros modernas
    if [[ -f /etc/os-release ]]; then
        # Cargar variables del archivo
        . /etc/os-release
        
        distro="$ID"
        version="$VERSION_ID"
        nombre_codigo="$VERSION_CODENAME"
        
        # Para algunas versiones de Debian testing/unstable, VERSION_ID puede estar vacío
        if [[ -z "$version" && "$distro" == "debian" ]]; then
            if [[ -f /etc/debian_version ]]; then
                version=$(cat /etc/debian_version | cut -d'/' -f1)
                # Si es testing/sid, extraer solo el número
                if [[ "$version" == *"sid"* ]] || [[ "$version" == *"testing"* ]]; then
                    version="testing/sid"
                fi
            fi
        fi

    # MÉTODO 2: /etc/lsb-release (fallback para sistemas antiguos)
    elif [[ -f /etc/lsb-release ]]; then
        . /etc/lsb-release
        distro=$(echo "$DISTRIB_ID" | tr '[:upper:]' '[:lower:]')
        version="$DISTRIB_RELEASE"
        nombre_codigo="$DISTRIB_CODENAME"

    # MÉTODO 3: /etc/debian_version (fallback específico para Debian/Ubuntu)
    elif [[ -f /etc/debian_version ]]; then
        local deb_ver=$(cat /etc/debian_version)
        version=$(echo "$deb_ver" | cut -d'.' -f1)
        
        # Determinar si es Debian o Ubuntu
        if [[ -f /etc/lsb-release ]] || command -v lsb_release &>/dev/null; then
            distro=$(lsb_release -si 2>/dev/null | tr '[:upper:]' '[:lower:]')
            [[ -z "$distro" ]] && distro="ubuntu"
        else
            distro="debian"
        fi
    else
        distro="desconocido"
        version="desconocida"
    fi

    # ============================================================
    # CLASIFICAR Y VALIDAR VERSIONES
    # ============================================================
    local clasificacion=""
    local soportado=false

    case "$distro" in
        debian)
            # Verificar que sea Debian 8 o superior
            if [[ "$version" =~ ^[0-9]+$ ]] && (( version >= 8 )); then
                soportado=true
                # Mapear número a nombre clave
                case "$version" in
                    8)  nombre_codigo="${nombre_codigo:-jessie}" ;;
                    9)  nombre_codigo="${nombre_codigo:-stretch}" ;;
                    10) nombre_codigo="${nombre_codigo:-buster}" ;;
                    11) nombre_codigo="${nombre_codigo:-bullseye}" ;;
                    12) nombre_codigo="${nombre_codigo:-bookworm}" ;;
                    13) nombre_codigo="${nombre_codigo:-trixie}" ;;
                    14) nombre_codigo="${nombre_codigo:-forky}" ;;
                    *)  nombre_codigo="${nombre_codigo:-versión-nueva}" ;;
                esac
                clasificacion="Debian ${version} (${nombre_codigo})"
            elif [[ "$version" == "testing/sid" ]]; then
                soportado=true
                clasificacion="Debian Testing/Sid"
            else
                clasificacion="Debian ${version} (versión antigua, no soportada)"
            fi
            ;;

        ubuntu)
            # Verificar que sea Ubuntu 18.04 o superior
            local ver_mayor=$(echo "$version" | cut -d'.' -f1)
            if [[ "$ver_mayor" =~ ^[0-9]+$ ]] && (( ver_mayor >= 18 )); then
                soportado=true
                # Mapear versiones LTS comunes
                case "$version" in
                    "18.04") nombre_codigo="${nombre_codigo:-bionic}" ;;
                    "20.04") nombre_codigo="${nombre_codigo:-focal}" ;;
                    "22.04") nombre_codigo="${nombre_codigo:-jammy}" ;;
                    "24.04") nombre_codigo="${nombre_codigo:-noble}" ;;
                    "24.10") nombre_codigo="${nombre_codigo:-oracular}" ;;
                    "25.04") nombre_codigo="${nombre_codigo:-plucky}" ;;
                esac
                clasificacion="Ubuntu ${version} (${nombre_codigo})"
            else
                clasificacion="Ubuntu ${version} (versión antigua, no soportada)"
            fi
            ;;

        *)
            clasificacion="${distro} ${version}"
            ;;
    esac

    # ============================================================
    # DEVOLVER RESULTADOS (variables globales)
    # ============================================================
    DETECT_DISTRO="$distro"
    DETECT_VERSION="$version"
    DETECT_CODENAME="$nombre_codigo"
    DETECT_ARQUITECTURA="$arquitectura"
    DETECT_CLASIFICACION="$clasificacion"
    DETECT_SOPORTADO="$soportado"
    echo "$distro $version" >/tmp/distro
    mkdir -p /etc/VPS-MX
    echo "$distro $version" >/etc/VPS-MX/SO
}

# ============================================================
# EJEMPLO DE USO
# ============================================================
detectar_sistema

echo "	=== INFORMACIÓN DEL SISTEMA ==="
echo "	Distribución:    $DETECT_DISTRO"
echo "	Versión:         $DETECT_VERSION"
echo "	Nombre código:   $DETECT_CODENAME"
echo "	Arquitectura:    $DETECT_ARQUITECTURA"
echo "	Clasificación:   $DETECT_CLASIFICACION"
echo "	Soportado:       $DETECT_SOPORTADO"
echo ""
echo "	Texto listo para usar:"
echo "	$DETECT_CLASIFICACION"

}

os_system(){
v3=$(curl -sSL "https://raw.githubusercontent.com/lacasitamx/version/master/anio")
  echo "$v3" > /etc/anio
#code by rufu99
  sistem56

  if [[ "$DETECT_SOPORTADO" != "true" ]]; then
      echo "Sistema no soportado"
      exit 1
  fi

  case "$DETECT_DISTRO" in
      ubuntu) distro="Ubuntu" ;;
      debian) distro="Debian" ;;
  esac

  vercion="$DETECT_VERSION"
  VERSION_ID="$DETECT_VERSION"
  system="$distro $vercion"


  link="https://raw.githubusercontent.com/rudi9999/ADMRufu/main/Repositorios/${vercion}.list"

  case $vercion in
    8|9|10|11|16.04|18.04|20.04|20.10|21.04|21.10|22.04);; #wget -O /etc/apt/sources.list ${link} &>/dev/null;;
	12*|24.04*);; #fixDeb12Ubu24;;
  esac
}
repo_install(){
  link="https://raw.githubusercontent.com/rudi9999/ADMRufu/main/Repositorios/$VERSION_ID.list"
  case $VERSION_ID in
    8*|9*|10*|11*|16.04*|18.04*|20.04*|20.10*|21.04*|21.10*|22.04*);; #[[ ! -e /etc/apt/sources.list.back ]] && cp /etc/apt/sources.list /etc/apt/sources.list.back
                                                                #    wget -O /etc/apt/sources.list ${link} &>/dev/null;;
	12*|24.04*);; # fixDeb12Ubu24;;
  esac
}
stop_install(){
 	msg -verm "	INSTALACION CANCELADA"
 	exit
 }

function printTitle
{
    echo ""
    echo -e "\033[1;92m$1\033[1;91m"
    printf '%0.s-' $(seq 1 ${#1})
    echo ""
}
del(){
  for (( i = 0; i < $1; i++ )); do
    tput cuu1 && tput dl1
  done
}

rootvps(){
if [[ "$CASITA_ARCH" == arm64 ]]; then
    echo "Asistente root no disponible para ARM64; entra con sudo -i autorizado." >&2
    return 1
fi
msg -tit
echo -e "\033[31m     OPTENIENDO ACCESO ROOT    "
wget https://raw.githubusercontent.com/lacasitamx/VPSMX/master/SR/root.sh &>/dev/null -O /usr/bin/rootlx &>/dev/null
chmod 775 /usr/bin/rootlx &>/dev/null
rootlx
clear
echo -e "\033[31m     ACCESO ROOT CON ÉXITO    "
sleep 1
rm -rf /usr/bin/rootlx
}
	msg -bar
	echo -e "\033[1;93m  YA TIENES ACCESO ROOT A TU VPS?\n  ESTO SOLO FUNCIONA PARA (AWS,GOOGLECLOUD,AZURE,ETC)\n  SI YA TIENES ACCESO A ROOT SOLO IGNORA ESTE MENSAJE\n  Y SIGUE CON LA INSTALACION NORMAL..."
   msg -bar
   read -p "Responde [ s | n ]: " -e -i n rootvps
   [[ "$rootvps" = "s" || "$rootvps" = "S" ]] && rootvps
   
	msg -bar
	echo "\e[1;92m╭╮\e[93m╱╱╱\e[93m╭━━━╮\e[94m╭━━━╮\e[95m╭━━━╮\e[96m╭━━━╮\e[97m╭━━╮\e[93m╭━━━━╮\e[92m╭━━━╮\e[91m╭━╮╭━╮\e[93m╭━╮╭━╮\e[0m
\e[92m┃┃\e[93m╱╱╱\e[93m┃╭━╮┃\e[94m┃╭━╮┃\e[95m┃╭━╮┃\e[96m┃╭━╮┃\e[97m╰┫┣╯\e[93m┃╭╮╭╮┃\e[92m┃╭━╮┃\e[91m┃┃╰╯┃┃\e[93m╰╮╰╯╭╯\e[95m
┃┃\e[93m╱╱╱\e[94m┃┃\e[91m╱\e[96m┃┃┃┃\e[91m╱\e[97m╰╯┃┃\e[91m╱\e[93m┃┃┃╰━━╮\e[91m╱\e[94m┃┃\e[91m╱\e[93m╰╯┃\e[94 ┃╰╯┃┃\e[91m╱\e[97m┃┃\e[93m┃╭╮╭╮┃\e[91m╱\e[94m╰╮╭╯\e[91m╱\e[0m
\e[92m┃\e[93m┃\e[91m╱\e[93m╭╮┃\e[94m╰━╯┃\e[95m┃┃\e[91m╱\e[97m╭╮┃╰━╯┃\e[93m╰━━╮┃\e[91m╱\e[93m┃\e[91m┃\e[93m╱╱╱\e[96m┃┃\e[93m╱╱\e[913m┃╰━╯┃┃┃┃┃┃┃\e[91m╱\e[93m╭╯╰╮\e[91m╱\e[0m
\e[93m┃╰━╯┃\e[94m┃╭━╮┃\e[91m┃╰━╯┃\e[97m┃╭━╮┃\e[95m┃╰━╯┃\e[97m╭┫┣╮\e[93m╱╱\e[94m┃┃\e[93m╱╱\e[94m┃╭━╮┃\e[97m┃┃\e[94m┃┃\e[93m┃┃\e[97m╭╯╭╮╰╮\e[0m
\e[94m╰━━━╯\e[93m╰╯\e[91m╱╰╯\e[93m╰━━━╯\e[97m╰╯\e[91m╱\e[95m╰╯╰━━━╯\e[94m╰━━╯\e[93m╱╱\e[94m╰╯\e[93m╱╱\e[94m╰╯\e[91m╱\e[91m╰╯\e[93m╰╯\e[94m╰╯\e[95m╰╯\e[97m╰━╯\e[93m╰━╯\e[0m
\e[1;93m╱╱╱╱╱╱╱╱╱╱╱╱╱\e[91m╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱\e[94m╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱\e[95m╱╱╱╱\e[0m
\e[1;93m╱╱╱╱╱╱╱╱╱╱╱╱╱\e[91m╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱\e[94m╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱\e[95m╱╱╱╱\e[0m" >/bin/last12
	clear
	
dependencias(){
msg -tit
msg -ama "               PREPARANDO INSTALACION"
msg -bar2

clear

printTitle "Limpieza de caché local"
apt-get clean
clear
printTitle "Actualizando paquetes"
dpkg --configure -a &>/dev/null
#apt -f install -y >/dev/null 2>&1
apt install sudo -y &>/dev/null
clear
os_system

msg -tit
echo "$distro $vercion" >/tmp/distro
echo -e "\e[1;31m	🖥SISTEMA: \e[33m$distro $vercion   " 
echo -e "\e[1;31m	🖥IP: \e[33m$IP   "
#clear; clear

echo -e "  \033[41m   -- INSTALACION DE PAQUETES |$(cat /etc/anio) --    \e[49m"

msg -bar
	soft="sudo bsdmainutils zip unzip ufw curl python python3 python3-pip openssl screen cron iptables lsof nano at mlocate gawk figlet grep bc jq curl socat netcat net-tools cowsay lolcat figlet toilet pv perl apache2"

	for install in $soft; do
		leng="${#install}"
		puntos=$(( 21 - $leng))
		pts="."
		for (( a = 0; a < $puntos; a++ )); do
			pts+="."
		done
		msg -nazu "   INSTALANDO $install $(msg -ama "$pts")"
		if [[ $(dpkg --get-selections|grep -w "${install}"|head -1) ]] || sudo apt-get install ${install} -y &>/dev/null; then
			msg -verd " INSTALADO"
		else
			msg -verm2 " FALLA"
			sleep 2
			del 1
			if [[ $install = "python" ]]; then
				pts=$(echo ${pts:1})
				msg -nazu "   INSTALANDO python2 $(msg -ama "$pts")"
				if apt-get install python2 -y &>/dev/null ; then
			# INSTALA PYTHON AO PYTHON2
    apt-get install python -y >/dev/null 2>&1
    apt-get install python2 -y >/dev/null 2>&1
    # INSTALA PYTHON3.6 AO PYTHON3.9
    apt-get install python3.6 -y >/dev/null 2>&1
    apt-get install python3.7 -y >/dev/null 2>&1
    apt-get install python3.8 -y >/dev/null 2>&1
    apt-get install python3.9 -y >/dev/null 2>&1
    # CRIA ALTERNATIVAS PYTHON
    update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.6 1 >/dev/null 2>&1
    update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.8 3 >/dev/null 2>&1
    update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.7 2 >/dev/null 2>&1
    update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.9 4 >/dev/null 2>&1
    # INSTALA PIP
    apt install pip -y &>/dev/null
    apt install python3-pip -y &>/dev/null
    # INSTALA SOCAT
    apt install socat -y &>/dev/null
    #SETAR PYTHON3
    update-alternatives --set python3 /usr/bin/python3.6
					
					msg -verd " INSTALADO"
				else
					msg -verm2 " FALLA"
				fi
				continue
			fi
			msg -ama " aplicando fix a $install"
			dpkg --configure -a &>/dev/null
			sleep 2
			del 1
			msg -nazu "   INSTALANDO $install $(msg -ama "$pts")"
			if sudo apt install $install -y &>/dev/null ; then
				msg -verd " INSTALADO"
			else
				msg -verm2 " FALLA"
			fi
		fi
	done
	sudo apt-get install apache2 -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "apache2"|head -1) ]] || apt-get install apache2 -y &>/dev/null
sed -i "s;Listen 80;Listen 81;g" /etc/apache2/ports.conf > /dev/null 2>&1
service apache2 restart > /dev/null 2>&1
clear
}
install_start(){
clear
os_system
msg -bar
echo -e "\e[1;31m	🖥SISTEMA: \e[33m$distro $vercion   " 
msg -bar
    repo_install
# apt update -y; apt upgrade -y
#  [[ "$VERSION_ID" = '9' ]] && source <(curl -sL https://deb.nodesource.com/setup_10.x)

}

install_continue(){
dependencias
apt autoremove -y &>/dev/null
 # [[ "$VERSION_ID" = '9' ]] && apt remove unscd -y &>/dev/null
}

   clear
cd $HOME

rm $(pwd)/$0 &> /dev/null
SCPdir="/etc/VPS-MX"
SCPinstal="$HOME/install"
SCPidioma="${SCPdir}/idioma"
SCPusr="${SCPdir}/controlador"
SCPfrm="${SCPdir}/herramientas"
SCPinst="${SCPdir}/protocolos"

rm -rf /etc/localtime &>/dev/null
ln -s /usr/share/zoneinfo/America/Chihuahua /etc/localtime &>/dev/null
rm -rf /usr/local/lib/systemubu1 &> /dev/null
### COLORES Y BARRA 
clear

### FIXEADOR PARA SISTEMAS 86_64

clear
fun_ipe () {
MIP=$(ip addr | grep 'inet' | grep -v inet6 | grep -vE '127\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}' | grep -o -E '[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}' | head -1)
MIP2=$(wget -qO- ipv4.icanhazip.com)
[[ "$MIP" != "$MIP2" ]] && IP="$MIP2" || IP="$MIP"
echo "$IP" >/bin/IPca
}  

function_verify () {
    [[ -s "$HOME/lista-arq" ]] || {
        invalid_key
        return 1
    }
    return 0
}
idioma () {

clear
clear
msg -bar2
echo -e "$(cat /bin/last12)"
pv="$(echo es)"
[[ ${#id} -gt 2 ]] && id="es" || id="$pv"
byinst="true"
}


# CASITA V13X | Validacion local de instalacion

casita_confirm_install() {
    local endpoint receipt_json receipt payload sistema

    casita_install_check || return 1

    [[ "${REQUEST:-}" =~ ^[a-f0-9]{10}$ ]] || return 1
    [[ "${IP:-}" =~ ^[0-9.]+$ ]] || return 1

    endpoint="http://${IP}:8888/${REQUEST}"

    receipt_json="$(curl -fsS \
        --connect-timeout 5 \
        --max-time 15 \
        -X POST \
        "${endpoint}/install-receipt")" || return 1

    receipt="$(printf '%s' "$receipt_json" |
        python3 -c 'import sys,json; print(json.load(sys.stdin)["receipt"])')" || return 1

    [[ "$receipt" =~ ^[A-Za-z0-9_-]{43}$ ]] || return 1

    sistema="$(uname -srm)"

    if [[ -r /etc/os-release ]]; then
        sistema="$(. /etc/os-release; printf '%s %s' "$PRETTY_NAME" "$(uname -m)")"
    fi

    payload="$(python3 - "$receipt" "$sistema" <<'CASITA_JSON'
import json
import sys
print(json.dumps({
    "receipt": sys.argv[1],
    "sistema": sys.argv[2]
}))
CASITA_JSON
)" || return 1

    curl -fsS \
        --connect-timeout 5 \
        --max-time 30 \
        -H 'Content-Type: application/json' \
        --data "$payload" \
        "${endpoint}/install-confirm" >/dev/null
}

casita_install_check() {
    local archivo

    for archivo in \
        "${SCPdir}/menu" \
        "${SCPdir}/message.txt" \
        "${SCPdir}/ID" \
        "${SCPdir}/tmp/name" \
        "${SCPdir}/tmp/adminkey" \
        "${SCPdir}/key.txt"
    do
        [[ -s "$archivo" ]] || return 1
    done

    [[ -x "${SCPdir}/menu" ]] || return 1
    [[ -x /usr/bin/menu ]] || return 1

    return 0
}

install_fim () {
msg -ama "               Finalizando Instalacion" && msg bar2
#rm -rf /etc/VPS-MX/controlador/nombre.log &>/dev/null
[[ $(find /etc/VPS-MX/controlador -name nombre.log|grep -w "nombre.log"|head -1) ]] || wget -O /etc/VPS-MX/controlador/nombre.log https://github.com/lacasitamx/VPSMX/raw/master/ArchivosUtilitarios/nombre.log &>/dev/null
[[ $(find /etc/VPS-MX/controlador -name IDT.log|grep -w "IDT.log"|head -1) ]] || wget -O /etc/VPS-MX/controlador/IDT.log https://github.com/lacasitamx/VPSMX/raw/master/ArchivosUtilitarios/IDT.log &>/dev/null
[[ $(find /etc/VPS-MX/controlador -name tiemlim.log|grep -w "tiemlim.log"|head -1) ]] || wget -O /etc/VPS-MX/controlador/tiemlim.log https://github.com/lacasitamx/VPSMX/raw/master/ArchivosUtilitarios/tiemlim.log &>/dev/null
touch /usr/share/lognull &>/dev/null
if [[ "$CASITA_ARCH" != arm64 ]]; then
wget https://raw.githubusercontent.com/lacasitamx/VPSMX/master/SR/SPR &>/dev/null -O /usr/bin/SPR &>/dev/null
fi
if [[ "$CASITA_ARCH" != arm64 ]]; then
chmod 775 /usr/bin/SPR &>/dev/null
fi
[[ -z $(cat /etc/resolv.conf | grep "8.8.8.8") ]] && echo "nameserver	8.8.8.8" >> /etc/resolv.conf
[[ -z $(cat /etc/resolv.conf | grep "1.1.1.1") ]] && echo "nameserver	1.1.1.1" >> /etc/resolv.conf
casita_local_support() (
    set -o pipefail
    local root="${1:-}"
    local t

    t=$(mktemp -d) || exit 1
    trap 'rm -rf -- "$t"' EXIT
    printf '%s' 'I2J5IEBsYWNhc2l0YW14IC0gQGNvbmVjdGVkbXhfdmlwIF9AY29uZWN0ZWRteF9ib3QKI0BhbGV4bW9kODAKI3VzYW5kbyBsb3MgYmluYXJpb3Mgb2ZpY2lhbGVzCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CiMgICAgICAgICBIQ1IgU0VSVkVSIMK3IFBBTkVMIERFIEdFU1RJw5NOIFBST0ZFU0lPTkFMCiMgICAgICAgICBJbnRlZ3JhIGluc3RhbGwuc2ggb2ZpY2lhbCArIGJpbmFyaW8gaGNyLXNlcnZlcgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQptc2cgKCkgewoKICB2MjI9JChjYXQgL2V0Yy92ZXJzaW5fc2NyaXB0KQp2ZXNhb1NDVD0iXDAzM1sxOzM3bVZlcnNpb24gXDAzM1sxOzMybSR2MjJcMDMzWzE7MzFtXSIgCkJSQU49J1wwMzNbMTszN20nICYmIFJPSk89J1xlWzkxbScgJiYgVkVSTUVMSE89J1xlWzkxbScgJiYgVkVSREU9J1xlWzkybScgJiYgQU1BUkVMTz0nXGVbOTNtJwpBWlVMPSdcZVs5NG0nICYmIE1BR0VOVEE9J1xlWzk1bScgJiYgTUFHPSdcMDMzWzE7OTZtJyAmJk5FR1JJVE89J1xlWzFtJyAmJiBTRU1DT1I9J1xlWzBtJwogY2FzZSAkMSBpbgogIC1uZSljb3I9IiR7VkVSTUVMSE99JHtORUdSSVRPfSIgJiYgZWNobyAtbmUgIiR7Y29yfSR7Mn0ke1NFTUNPUn0iOzsKICAgIC1uYXp1KSBjb3I9IiR7Uk9KT30ke05FR1JJVE99IiAmJiBlY2hvIC1uZSAiJHtjb3J9JHsyfSR7U0VNQ09SfSI7OwogICAgLW52ZXJkKWNvcj0iJHtWRVJERX0ke05FR1JJVE99IiAmJiBlY2hvIC1uZSAiJHtjb3J9JHsyfSR7U0VNQ09SfSI7OwogICAgLW5hbWEpIGNvcj0iJHtBTUFSRUxPfSR7TkVHUklUT30iICYmIGVjaG8gLW5lICIke2Nvcn0kezJ9JHtTRU1DT1J9Ijs7CiAgLWFtYSljb3I9IiR7QU1BUkVMT30ke05FR1JJVE99IiAmJiBlY2hvIC1lICIke2Nvcn0kezJ9JHtTRU1DT1J9Ijs7CiAgIi12ZXJtInwiLXZlcm0yIiljb3I9IiR7QU1BUkVMT30ke05FR1JJVE99JHtWRVJNRUxIT30iICYmIGVjaG8gLWUgIiR7Y29yfSR7Mn0ke1NFTUNPUn0iOzsKICAKICAtYXp1KWNvcj0iJHtCUkFOfSR7TkVHUklUT30iICYmIGVjaG8gLWUgIiR7Y29yfSR7Mn0ke1NFTUNPUn0iOzsKICAtdmVyZCljb3I9IiR7VkVSREV9JHtORUdSSVRPfSIgJiYgZWNobyAtZSAiJHtjb3J9JHsyfSR7U0VNQ09SfSI7OwogIC1icmEpY29yPSIke0JSQU59IiAmJiBlY2hvIC1uZSAiJHtjb3J9JHsyfSR7U0VNQ09SfSI7OwogIC10aXQpZWNobyAtZSAiXGVbOTFt4omq4pSB4pSB4pSA4pSB4pSB4pSA4pSB4pSA4pSB4pSA4pSB4pSA4pSB4pSA4pSB4pSB4pSA4pSB4pSB4pSA4pSB4pSA4pSB4pSA4peI4pSA4pSB4pSB4pSA4pSB4pSA4pSB4pSA4pSB4pSA4pSB4pSB4pSA4pSB4pSA4pSB4pSB4pSA4pSB4pSA4pSB4pSB4pSA4pSB4omrIFxlWzBtXG4gIFxlWzI7OTdtXGVbMzs5M23ina/ina/ina/ina/ina/ina8g6pyx4bSEyoDJquG0qeG0myDhtI3htI/htIUgyp/htIDhtIThtIDqnLHJquG0m+G0gOG0jXgg4p2u4p2u4p2u4p2u4p2u4p2uXDAzM1swbSBcMDMzWzE7MzFtW1wwMzNbMTszMm0kdmVzYW9TQ1RcblxlWzkxbeKJquKUgeKUgeKUgOKUgeKUgOKUgeKUgeKUgeKUgOKUgeKUgOKUgeKUgOKUgeKUgOKUgeKUgOKUgeKUgeKUgOKUgeKUgOKUgeKUgOKXiOKUgOKUgeKUgOKUgeKUgOKUgeKUgOKUgeKUgOKUgeKUgeKUgeKUgOKUgeKUgOKUgeKUgOKUgeKUgeKUgeKUgOKUgeKUgOKUgeKJqyAgIFxlWzBtIiAmJiBlY2hvIC1lICIke1NFTUNPUn0ke2Nvcn0ke1NFTUNPUn0iOzsKICAiLWJhcjIifCItYmFyIiljb3I9IiR7VkVSTUVMSE994oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCU4oCUIiAmJiBlY2hvIC1lICIke1NFTUNPUn0ke2Nvcn0ke1NFTUNPUn0iOzsKIGVzYWMKfQojIOKUgOKUgCBDb2xvcmVzIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgApST0pPPSdcMDMzWzE7OTFtJwpWRVJERT0nXDAzM1sxOzkybScKQU1BUklMTE89J1wwMzNbMTs5M20nCkFaVUw9J1wwMzNbMTszNG0nCkNZQU49J1wwMzNbMDszNm0nCk1BR0VOVEE9J1wwMzNbMDszNW0nCkJMQU5DTz0nXDAzM1sxOzk3bScKRk9ORE9fUk9KTz0nXDAzM1s0MW0nCkZPTkRPX1ZFUkRFPSdcMDMzWzQybScKTkVHUklUQT0nXDAzM1sxbScKTkM9J1wwMzNbMG0nCgojIOKUgOKUgCBSdXRhcyDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAKSENSX0RJUj0iL29wdC9oY3IiCiNta2RpciAtcCAvb3B0L2hjcgpJTlNUQUxMX1NDUklQVD0iJHtIQ1JfRElSfS9pbnN0YWxsLnNoIgpCSU5BUklPPSIke0hDUl9ESVJ9L2hjci1zZXJ2ZXIiCkNFUlQ9IiR7SENSX0RJUn0vZnVsbGNoYWluLnBlbSIKTExBVkU9IiR7SENSX0RJUn0vcHJpdmtleS5wZW0iClNFUlZJQ0lPPSJoY3Itc2VydmVyIgoKIyDilIDilIAgQ29uZmlndXJhY2nDs24gcG9yIGRlZmVjdG8g4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAClBVRVJUT19ERUY9IjgwODAiClRSQU5TUE9SVEVfREVGPSJhdXRvIgoKIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KIyBGVU5DSU9ORVMgQVVYSUxJQVJFUwojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQoKdmVyaWZpY2FyX3Jvb3QoKSB7CiAgICBpZiBbWyAkRVVJRCAtbmUgMCBdXTsgdGhlbgogICAgICAgIGVjaG8gLWUgIiR7Uk9KT33imqDvuI8gRWplY3V0YSBjb246IHN1ZG8gJDAke05DfSIKICAgICAgICBleGl0IDEKICAgIGZpCn0KW1sgISAtZCAvdXNyL2xvY2FsL2xpYi9zcGVkL2Z1biBdXSAmJiBleGl0CiMg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSACiMgMC4gREVTQ0FSR0FSIGFyY2hpdm9zIG9maWNpYWxlcyBkZXNkZSBHaXRIdWIKIyDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAKCmNhc2l0YV9oY3JfdmVyaWZ5X2luc3RhbGxlcigpIHsKICAgIHByaW50ZiAnJXMgICVzXG4nIFwKICAgICAgICAnZDhmZWEwMjIzODAyMDgyNjk1NDg3ZTdkZjBkZWVjZjY1ZDNjNzAzN2M1NDllMjEyMjg1ZjVlNjhmNTE1NDkwYicgIiRJTlNUQUxMX1NDUklQVCIgfAogICAgICAgIHNoYTI1NnN1bSAtLXF1aWV0IC1jIC0KfQoKY2FzaXRhX2hjcl9sb2NhbF9pbnN0YWxsZXIoKSAoCiAgICBzZXQgLW8gcGlwZWZhaWwKCiAgICBsb2NhbCB0bXAKICAgIHRtcD0kKG1rdGVtcCAiJEhDUl9ESVIvaW5zdGFsbC5YWFhYWFhYWCIpIHx8IGV4aXQgMQoKICAgIHRyYXAgJ3JtIC1mIC0tICIkdG1wIicgRVhJVAoKICAgIHByaW50ZiAnJXMnICdJeUV2ZFhOeUwySnBiaTlsYm5ZZ1ltRnphQW9qYzJWMElDMWxkVzhnY0dsd1pXWmhhV3dLQ2xCQlZFZzlJaTkxYzNJdmMySnBiam92ZFhOeUwySnBiam92YzJKcGJqb3ZZbWx1SWdwTVExOUJURXc5SWtNaUNreEJUa2M5SWtNaUNtVjRjRzl5ZENCUVFWUklJRXhEWDBGTVRDQk1RVTVIQ2dwVFJWSldTVU5GWDA1QlRVVTlJbWhqY2kxelpYSjJaWElpQ2xOWlUxUkZUVVJmUkVsU1BTSXZaWFJqTDNONWMzUmxiV1F2YzNsemRHVnRJZ3BRVDFKVVBTSTRNRGd3SWdwUVQxSlVYMU5GVkQwaVptRnNjMlVpQ2sxQldGOUVUMWRPVEU5QlJGOUdVa0ZOUlQwaU5qRTBOQ0lLUkU5WFRreFBRVVJmVUU5TVRGOVVTVTFGVDFWVVBTSTRjeUlLVkZKQlRsTlFUMUpVUFNKaGRYUnZJZ3BVVWtGT1UxQlBVbFJmVTBWVVBTSm1ZV3h6WlNJS1FVTlVTVTlPUFNKcGJuTjBZV3hzSWdvS1ZFVk5VRjlWVGtsVVBTSWlDZ3BtWVdsc0tDa2dld29KWldOb2J5QWlSWEp5YjNJNklDUXFJaUErSmpJS0NXVjRhWFFnTVFwOUNncGpiMjF0WVc1a0lDMTJJSEpsWVdSc2FXNXJJRDR2WkdWMkwyNTFiR3dnTWo0bU1TQjhmQ0JtWVdsc0lDSnlaV0ZrYkdsdWF5QjNZWE1nYm05MElHWnZkVzVrTGlJS1UwTlNTVkJVWDFCQlZFZzlJaVFvY21WaFpHeHBibXNnTFdZZ0xTMGdJaVI3UWtGVFNGOVRUMVZTUTBWYk1GMTlJaWtpQ2xORFVrbFFWRjlFU1ZJOUlpUW9aR2x5Ym1GdFpTQXRMU0FpSkh0VFExSkpVRlJmVUVGVVNIMGlLU0lLUWtsT1FWSlpYMUJCVkVnOUlpUjdVME5TU1ZCVVgwUkpVbjB2YUdOeUxYTmxjblpsY2lJS1ZFeFRYME5GVWxSZlVFRlVTRDBpSkh0VFExSkpVRlJmUkVsU2ZTOW1kV3hzWTJoaGFXNHVjR1Z0SWdwVVRGTmZTMFZaWDFCQlZFZzlJaVI3VTBOU1NWQlVYMFJKVW4wdmNISnBkbXRsZVM1d1pXMGlDbFZPU1ZSZlUwOVZVa05GWDFCQlZFZzlJaVI3VTBOU1NWQlVYMFJKVW4wdkpIdFRSVkpXU1VORlgwNUJUVVY5TG5ObGNuWnBZMlVpQ2xWT1NWUmZURWxPUzE5UVFWUklQU0lrZTFOWlUxUkZUVVJmUkVsU2ZTOGtlMU5GVWxaSlEwVmZUa0ZOUlgwdWMyVnlkbWxqWlNJS0NuVnpZV2RsS0NrZ2V3b0pZMkYwSUR3OEowVlBSaWNLU1c1emRHRnNiQ0JJUTFJZ1UyVnlkbVZ5SUdGeklHRWdjM2x6ZEdWdFpDQnpaWEoyYVdObElHWnliMjBnYjI1bElITmxiR1l0WTI5dWRHRnBibVZrSUdScGNtVmpkRzl5ZVM0S0NsVnpZV2RsT2dvZ0lITjFaRzhnTGk5cGJuTjBZV3hzTG5Ob0lGc3RMWEJ2Y25RZ1BERXROalUxTXpVK1hTQmJMUzEwY21GdWMzQnZjblFnUEhSc2MzeHdiR0ZwYm54aGRYUnZQbDBLSUNCemRXUnZJQzR2YVc1emRHRnNiQzV6YUNBdExYVnVhVzV6ZEdGc2JBb2dJQzR2YVc1emRHRnNiQzV6YUNBdExXaGxiSEFLQ2s5d2RHbHZibk02Q2lBZ0xTMXdiM0owSUR4dWRXMWlaWEkrSUNBZ0lDQk1hWE4wWlc1bGNpQndiM0owTGlCRVpXWmhkV3gwT2lBNE1EZ3dDaUFnTFMxMGNtRnVjM0J2Y25RZ1BHMXZaR1UrSUNCVFpYSjJaWElnZEhKaGJuTndiM0owTGlCRVpXWmhkV3gwT2lCaGRYUnZDaUFnSUNBZ0lDQWdJQ0FnSUNBZ0lDQWdJQ0FnSUNCMGJITWdJQ0JoWTJObGNIUnpJRlJNVXlCdmJteDVDaUFnSUNBZ0lDQWdJQ0FnSUNBZ0lDQWdJQ0FnSUNCd2JHRnBiaUJoWTJObGNIUnpJRzV2YmkxVVRGTWdTRU5TSUc5dWJIa0tJQ0FnSUNBZ0lDQWdJQ0FnSUNBZ0lDQWdJQ0FnSUdGMWRHOGdJR0ZqWTJWd2RITWdWRXhUSUdGdVpDQnViMjR0VkV4VElFaERVaUJ2YmlCMGFHVWdjMkZ0WlNCd2IzSjBDaUFnTFMxMWJtbHVjM1JoYkd3Z0lDQWdJQ0FnSUNCVGRHOXdJR0Z1WkNCMWJteHBibXNnZEdobElITmxjblpwWTJVZ2QybDBhRzkxZENCa1pXeGxkR2x1WnlCMGFHbHpJR1JwY21WamRHOXllUW9nSUMxb0xDQXRMV2hsYkhBZ0lDQWdJQ0FnSUNBZ1UyaHZkeUIwYUdseklHaGxiSEFLQ2xKbGNYVnBjbVZrSUc1bGVIUWdkRzhnYVc1emRHRnNiQzV6YURvS0lDQm9ZM0l0YzJWeWRtVnlJQ0FnSUNBZ0lDQWdJRUpwYm1GeWVTQm1iM0lnZEdobElHTjFjbkpsYm5RZ1RHbHVkWGdnWVhKamFHbDBaV04wZFhKbENpQWdablZzYkdOb1lXbHVMbkJsYlNBZ0lDQWdJQ0JTWlhGMWFYSmxaQ0JpZVNCMGJITWdZVzVrSUdGMWRHOEtJQ0J3Y21sMmEyVjVMbkJsYlNBZ0lDQWdJQ0FnSUZKbGNYVnBjbVZrSUdKNUlIUnNjeUJoYm1RZ1lYVjBid29LVkdobElHZGxibVZ5WVhSbFpDQm9ZM0l0YzJWeWRtVnlMbk5sY25acFkyVWdZV3h6YnlCemRHRjVjeUJ1WlhoMElIUnZJSFJvYVhNZ2MyTnlhWEIwTGlCUGJteDVJSE41YzNSbGJXUUtjM2x0YkdsdWEzTWdZWEpsSUdOeVpXRjBaV1FnYjNWMGMybGtaU0IwYUdseklHUnBjbVZqZEc5eWVTNGdWR2hsSUdsdWMzUmhiR3hsY2lCa2IyVnpJRzV2ZENCamNtVmhkR1VLWW1sdVlYSjVJR0poWTJ0MWNITWdiM0lnY205c2JHSmhZMnNnWm1sc1pYTXVDa1ZQUmdwOUNncHdZWEp6WlY5aGNtZHpLQ2tnZXdvSmQyaHBiR1VnV3lBaUpDTWlJQzFuZENBd0lGMDdJR1J2Q2drSlkyRnpaU0FpSkRFaUlHbHVDZ2tKQ1MwdGNHOXlkQ2tLQ1FrSkNWc2dJaVFqSWlBdFoyVWdNaUJkSUh4OElHWmhhV3dnSWkwdGNHOXlkQ0J5WlhGMWFYSmxjeUJoSUhaaGJIVmxMaUlLQ1FrSkNWQlBVbFE5SWlReUlnb0pDUWtKVUU5U1ZGOVRSVlE5SW5SeWRXVWlDZ2tKQ1FsemFHbG1kQ0F5Q2drSkNRazdPd29KQ1FrdExYUnlZVzV6Y0c5eWRDa0tDUWtKQ1ZzZ0lpUWpJaUF0WjJVZ01pQmRJSHg4SUdaaGFXd2dJaTB0ZEhKaGJuTndiM0owSUhKbGNYVnBjbVZ6SUdFZ2RtRnNkV1V1SWdvSkNRa0pWRkpCVGxOUVQxSlVQU0lrTWlJS0NRa0pDVlJTUVU1VFVFOVNWRjlUUlZROUluUnlkV1VpQ2drSkNRbHphR2xtZENBeUNna0pDUWs3T3dvSkNRa3RMWFZ1YVc1emRHRnNiQ2tLQ1FrSkNVRkRWRWxQVGowaWRXNXBibk4wWVd4c0lnb0pDUWtKYzJocFpuUUtDUWtKQ1RzN0Nna0pDUzFvZkMwdGFHVnNjQ2tLQ1FrSkNYVnpZV2RsQ2drSkNRbGxlR2wwSURBS0NRa0pDVHM3Q2drSkNTb3BJR1poYVd3Z0lsVnVhMjV2ZDI0Z2IzQjBhVzl1T2lBa01TSWdPenNLQ1FsbGMyRmpDZ2xrYjI1bENnbGpZWE5sSUNJa2UxUlNRVTVUVUU5U1ZIMGlJR2x1Q2drSmRHeHpmSEJzWVdsdWZHRjFkRzhwSURzN0Nna0pLaWtnWm1GcGJDQWlMUzEwY21GdWMzQnZjblFnYlhWemRDQmlaU0IwYkhNc0lIQnNZV2x1TENCdmNpQmhkWFJ2TGlJZ096c0tDV1Z6WVdNS0NXTmhjMlVnSWlSN1VFOVNWSDBpSUdsdUNna0pJaUo4S2xzaE1DMDVYU29wSUdaaGFXd2dJaTB0Y0c5eWRDQnRkWE4wSUdKbElHRWdiblZ0WW1WeUlHSmxkSGRsWlc0Z01TQmhibVFnTmpVMU16VXVJaUE3T3dvSlpYTmhZd29KSXlCQ1lYTnBjeUJ6WlhCMWJIVm9JR1JwY0dGcmMyRTZJRzVwYkdGcElHSmxjbUYzWVd4aGJpQnViMndnYzJWd1pYSjBhU0F3TURnd0lHRnJZVzRnWkdsMFlXWnphWEpyWVc0Z2MyVmlZV2RoYVNCdmEzUmhiQzRLQ1dsbUlGc2dJaVFvS0RFd0l5UjdVRTlTVkgwcEtTSWdMV3gwSURFZ1hTQjhmQ0JiSUNJa0tDZ3hNQ01rZTFCUFVsUjlLU2tpSUMxbmRDQTJOVFV6TlNCZE95QjBhR1Z1Q2drSlptRnBiQ0FpTFMxd2IzSjBJRzExYzNRZ1ltVWdZU0J1ZFcxaVpYSWdZbVYwZDJWbGJpQXhJR0Z1WkNBMk5UVXpOUzRpQ2dsbWFRb0pVRTlTVkQwaUpDZ29NVEFqSkh0UVQxSlVmU2twSWdvSmFXWWdXeUFpSkh0QlExUkpUMDU5SWlBOUlDSjFibWx1YzNSaGJHd2lJRjA3SUhSb1pXNEtDUWxiSUNJa2UxUlNRVTVUVUU5U1ZGOVRSVlI5SWlBOUlDSm1ZV3h6WlNJZ1hTQjhmQ0JtWVdsc0lDSXRMWFJ5WVc1emNHOXlkQ0JqWVc1dWIzUWdZbVVnWTI5dFltbHVaV1FnZDJsMGFDQXRMWFZ1YVc1emRHRnNiQzRpQ2drSld5QWlKSHRRVDFKVVgxTkZWSDBpSUQwZ0ltWmhiSE5sSWlCZElIeDhJR1poYVd3Z0lpMHRjRzl5ZENCallXNXViM1FnWW1VZ1kyOXRZbWx1WldRZ2QybDBhQ0F0TFhWdWFXNXpkR0ZzYkM0aUNnbG1hUXA5Q2dweVpYRjFhWEpsWDJOdmJXMWhibVFvS1NCN0NnbGpiMjF0WVc1a0lDMTJJQ0lrTVNJZ1BpOWtaWFl2Ym5Wc2JDQXlQaVl4SUh4OElHWmhhV3dnSWlReElIZGhjeUJ1YjNRZ1ptOTFibVF1SWdwOUNncHlaWEYxYVhKbFgyVnVkbWx5YjI1dFpXNTBLQ2tnZXdvSld5QWlKQ2hwWkNBdGRTa2lJQzFsY1NBd0lGMGdmSHdnWm1GcGJDQWlVblZ1SUhSb2FYTWdhVzV6ZEdGc2JHVnlJR0Z6SUhKdmIzUXVJZ29KV3lBaUpDaDFibUZ0WlNBdGN5a2lJRDBnSWt4cGJuVjRJaUJkSUh4OElHWmhhV3dnSWxSb2FYTWdhVzV6ZEdGc2JHVnlJSE4xY0hCdmNuUnpJRXhwYm5WNElHOXViSGt1SWdvSlptOXlJR052YlcxaGJtUmZibUZ0WlNCcGJpQnpkR0YwSUhONWMzUmxiV04wYkNCemVYTjBaVzFrTFdGdVlXeDVlbVVnWm14dlkyc2diRzRnYlhZZ2JXdDBaVzF3SUhOc1pXVndPeUJrYndvSkNYSmxjWFZwY21WZlkyOXRiV0Z1WkNBaUpIdGpiMjF0WVc1a1gyNWhiV1Y5SWdvSlpHOXVaUW9KYVdZZ1d5QWlKSHRCUTFSSlQwNTlJaUE5SUNKcGJuTjBZV3hzSWlCZElDWW1JSHNLQ1FsYklDSWtlMVJTUVU1VFVFOVNWSDBpSUQwZ0luUnNjeUlnWFNCOGZDQmJJQ0lrZTFSU1FVNVRVRTlTVkgwaUlEMGdJbUYxZEc4aUlGMDdDZ2w5T3lCMGFHVnVDZ2tKY21WeGRXbHlaVjlqYjIxdFlXNWtJRzl3Wlc1emMyd0tDV1pwQ2dsemVYTjBaVzFqZEd3Z2MyaHZkeUF0TFhCeWIzQmxjblI1UFZabGNuTnBiMjRnTFMxMllXeDFaU0ErTDJSbGRpOXVkV3hzSURJK0pqRWdmSHdLQ1FsbVlXbHNJQ0pVYUdVZ2MzbHpkR1Z0WkNCemVYTjBaVzBnYldGdVlXZGxjaUJwY3lCdWIzUWdZWFpoYVd4aFlteGxMaUlLQ1dsbUlGdGJJQ0VnSWlSN1UwTlNTVkJVWDBSSlVuMGlJRDErSUY0dld5MUJMVnBoTFhvd0xUa3VYeTlBS3pwZEt5UWdYVjA3SUhSb1pXNEtDUWxtWVdsc0lDSlVhR1VnYVc1emRHRnNiR1Z5SUdScGNtVmpkRzl5ZVNCamIyNTBZV2x1Y3lCMWJuTjFjSEJ2Y25SbFpDQmphR0Z5WVdOMFpYSnpPaUFrZTFORFVrbFFWRjlFU1ZKOUlnb0pabWtLZlFvS1lXTnhkV2x5WlY5cGJuTjBZV3hzWDJ4dlkyc29LU0I3Q2dsbGVHVmpJRGs4SWlSN1UxbFRWRVZOUkY5RVNWSjlJaUI4ZkNCbVlXbHNJQ0pVYUdVZ2MzbHpkR1Z0WkNCMWJtbDBJR1JwY21WamRHOXllU0JqYjNWc1pDQnViM1FnWW1VZ2IzQmxibVZrSUdadmNpQnNiMk5yYVc1bkxpSUtDV1pzYjJOcklDMXVJRGtnZkh3Z1ptRnBiQ0FpUVc1dmRHaGxjaUJJUTFJZ1UyVnlkbVZ5SUdsdWMzUmhiR3hsY2lCcGN5QmhiSEpsWVdSNUlISjFibTVwYm1jdUlncDlDZ3B0YjJSbFgybHpYM2R5YVhSaFlteGxYMko1WDI5MGFHVnljeWdwSUhzS0NTZ29JQ2c0SXlReElDWWdPQ013TWpJcElDRTlJREFnS1NrS2ZRb0tkbUZzYVdSaGRHVmZjMlZqZFhKbFgyUnBjbVZqZEc5eWVTZ3BJSHNLQ1d4dlkyRnNJR04xY25KbGJuUTlJaVI3VTBOU1NWQlVYMFJKVW4waUNnbHNiMk5oYkNCdGIyUmxDZ2wzYUdsc1pTQTZPeUJrYndvSkNWc2dMV1FnSWlSN1kzVnljbVZ1ZEgwaUlGMGdKaVlnV3lBaElDMU1JQ0lrZTJOMWNuSmxiblI5SWlCZElIeDhDZ2tKQ1daaGFXd2dJbEJoZEdnZ1kyOXRjRzl1Wlc1MElHMTFjM1FnWW1VZ1lTQnlaV0ZzSUdScGNtVmpkRzl5ZVRvZ0pIdGpkWEp5Wlc1MGZTSUtDUWxiSUNJa0tITjBZWFFnTFdNZ0p5VjFKeUF0TFNBaUpIdGpkWEp5Wlc1MGZTSXBJaUE5SUNJd0lpQmRJSHg4Q2drSkNXWmhhV3dnSWxCaGRHZ2dZMjl0Y0c5dVpXNTBJRzExYzNRZ1ltVWdiM2R1WldRZ1lua2djbTl2ZERvZ0pIdGpkWEp5Wlc1MGZTSUtDUWx0YjJSbFBTSWtLSE4wWVhRZ0xXTWdKeVZoSnlBdExTQWlKSHRqZFhKeVpXNTBmU0lwSWdvSkNXMXZaR1ZmYVhOZmQzSnBkR0ZpYkdWZllubGZiM1JvWlhKeklDSWtlMjF2WkdWOUlpQW1KZ29KQ1FsbVlXbHNJQ0pRWVhSb0lHTnZiWEJ2Ym1WdWRDQnRkWE4wSUc1dmRDQmlaU0JuY205MWNDMGdiM0lnZDI5eWJHUXRkM0pwZEdGaWJHVTZJQ1I3WTNWeWNtVnVkSDBpQ2drSld5QWlKSHRqZFhKeVpXNTBmU0lnUFNBaUx5SWdYU0FtSmlCaWNtVmhhd29KQ1dOMWNuSmxiblE5SWlRb1pHbHlibUZ0WlNBdExTQWlKSHRqZFhKeVpXNTBmU0lwSWdvSlpHOXVaUXA5Q2dwMllXeHBaR0YwWlY5eWIyOTBYMlpwYkdVb0tTQjdDZ2xzYjJOaGJDQmxlR1ZqZFhSaFlteGxQU0lrTVNJS0NXeHZZMkZzSUd4aFltVnNQU0lrTWlJS0NXeHZZMkZzSUhCaGRHZzlJaVF6SWdvSmJHOWpZV3dnYlc5a1pRb0pXeUF0WmlBaUpIdHdZWFJvZlNJZ1hTQW1KaUJiSUNFZ0xVd2dJaVI3Y0dGMGFIMGlJRjBnZkh3S0NRbG1ZV2xzSUNJa2UyeGhZbVZzZlNCdGRYTjBJR0psSUdFZ2NtVm5kV3hoY2lCbWFXeGxPaUFrZTNCaGRHaDlJZ29KV3lBaUpDaHpkR0YwSUMxaklDY2xkU2NnTFMwZ0lpUjdjR0YwYUgwaUtTSWdQU0FpTUNJZ1hTQjhmQW9KQ1daaGFXd2dJaVI3YkdGaVpXeDlJRzExYzNRZ1ltVWdiM2R1WldRZ1lua2djbTl2ZERvZ0pIdHdZWFJvZlNJS0NXMXZaR1U5SWlRb2MzUmhkQ0F0WXlBbkpXRW5JQzB0SUNJa2UzQmhkR2g5SWlraUNnbHRiMlJsWDJselgzZHlhWFJoWW14bFgySjVYMjkwYUdWeWN5QWlKSHR0YjJSbGZTSWdKaVlLQ1FsbVlXbHNJQ0lrZTJ4aFltVnNmU0J0ZFhOMElHNXZkQ0JpWlNCbmNtOTFjQzBnYjNJZ2QyOXliR1F0ZDNKcGRHRmliR1U2SUNSN2NHRjBhSDBpQ2dscFppQmJJQ0lrZTJWNFpXTjFkR0ZpYkdWOUlpQTlJQ0owY25WbElpQmRJQ1ltSUZzZ0lTQXRlQ0FpSkh0d1lYUm9mU0lnWFRzZ2RHaGxiZ29KQ1daaGFXd2dJaVI3YkdGaVpXeDlJRzExYzNRZ1ltVWdaWGhsWTNWMFlXSnNaVG9nSkh0d1lYUm9mU0lLQ1dacENuMEtDblpoYkdsa1lYUmxYM1Z1YVhSZmJHbHVheWdwSUhzS0NXbG1JRnNnTFV3Z0lpUjdWVTVKVkY5TVNVNUxYMUJCVkVoOUlpQmRPeUIwYUdWdUNna0pXeUFpSkNoeVpXRmtiR2x1YXlBdExTQWlKSHRWVGtsVVgweEpUa3RmVUVGVVNIMGlLU0lnUFNBaUpIdFZUa2xVWDFOUFZWSkRSVjlRUVZSSWZTSWdYU0I4ZkFvSkNRbG1ZV2xzSUNKQklHUnBabVpsY21WdWRDQWtlMU5GVWxaSlEwVmZUa0ZOUlgwdWMyVnlkbWxqWlNCemVXMXNhVzVySUdGc2NtVmhaSGtnWlhocGMzUnpMaUlLQ1dWc2FXWWdXeUF0WlNBaUpIdFZUa2xVWDB4SlRrdGZVRUZVU0gwaUlGMDdJSFJvWlc0S0NRbG1ZV2xzSUNKQklHNXZiaTF6ZVcxc2FXNXJJSFZ1YVhRZ1lXeHlaV0ZrZVNCbGVHbHpkSE02SUNSN1ZVNUpWRjlNU1U1TFgxQkJWRWg5SWdvSlpta0tmUW9LYkc5aFpHVmtYMlp5WVdkdFpXNTBYM0JoZEdnb0tTQjdDZ2x6ZVhOMFpXMWpkR3dnYzJodmR5QXRMWEJ5YjNCbGNuUjVQVVp5WVdkdFpXNTBVR0YwYUNBdExYWmhiSFZsSUNJa2UxTkZVbFpKUTBWZlRrRk5SWDB1YzJWeWRtbGpaU0lnTWo0dlpHVjJMMjUxYkd3Z2ZId2dkSEoxWlFwOUNncDJZV3hwWkdGMFpWOXNiMkZrWldSZlpuSmhaMjFsYm5Rb0tTQjdDZ2xqWVhObElDSWtNU0lnYVc0S0NRa2lJbndpSkh0VlRrbFVYMU5QVlZKRFJWOVFRVlJJZlNKOElpUjdWVTVKVkY5TVNVNUxYMUJCVkVoOUlpa2dPenNLQ1FrcUtTQm1ZV2xzSUNKemVYTjBaVzFrSUd4dllXUmxaQ0FrZTFORlVsWkpRMFZmVGtGTlJYMHVjMlZ5ZG1salpTQm1jbTl0SUdGdUlIVnVaWGh3WldOMFpXUWdkVzVwZERvZ0pERWlJRHM3Q2dsbGMyRmpDbjBLQ25aaGJHbGtZWFJsWDJKcGJtRnllVjlwWkdWdWRHbDBlU2dwSUhzS0NXeHZZMkZzSUhCaGRHZzlJaVF4SWdvSmJHOWpZV3dnYjNWMGNIVjBDZ2x2ZFhSd2RYUTlJaVFvSWlSN2NHRjBhSDBpSUMxMlpYSnphVzl1SURJK0wyUmxkaTl1ZFd4c0tTSWdmSHdLQ1FsbVlXbHNJQ0pVYUdVZ1ltbHVZWEo1SUdSdlpYTWdibTkwSUhOMWNIQnZjblFnTFhabGNuTnBiMjR1SWdvSlcxc2dJaVI3YjNWMGNIVjBmU0lnUFg0Z1htaGpjaTF6WlhKMlpYSmNJSFpsY25OcGIyNWNJRnN3TFRsZEsxd3VXekF0T1YwclhDNWJNQzA1WFNzb1hDQXRYQ0JRWVhSamFGd2dXekV0T1YxYk1DMDVYU29wUHlRZ1hWMGdmSHdLQ1FsbVlXbHNJQ0pVYUdVZ1ltbHVZWEo1SUhKbGRIVnlibVZrSUdGdUlIVnVaWGh3WldOMFpXUWdkbVZ5YzJsdmJpQnpkSEpwYm1jdUlncDlDZ3AyWVd4cFpHRjBaVjkwYkhOZmNHRnBjaWdwSUhzS0NXeHZZMkZzSUdObGNuUnBabWxqWVhSbFgzQjFZbXhwWTE5clpYa0tDV3h2WTJGc0lIQnlhWFpoZEdWZmNIVmliR2xqWDJ0bGVRb0piM0JsYm5OemJDQjROVEE1SUMxcGJpQWlKSHRVVEZOZlEwVlNWRjlRUVZSSWZTSWdMVzV2YjNWMElENHZaR1YyTDI1MWJHd2dNajRtTVNCOGZBb0pDV1poYVd3Z0lsUm9aU0JVVEZNZ1kyVnlkR2xtYVdOaGRHVWdZMjkxYkdRZ2JtOTBJR0psSUhCaGNuTmxaQzRpQ2dsalpYSjBhV1pwWTJGMFpWOXdkV0pzYVdOZmEyVjVQU0lrS0c5d1pXNXpjMndnZURVd09TQXRhVzRnSWlSN1ZFeFRYME5GVWxSZlVFRlVTSDBpSUMxd2RXSnJaWGtnTFc1dmIzVjBJREkrTDJSbGRpOXVkV3hzS1NJZ2ZId0tDUWxtWVdsc0lDSlVhR1VnVkV4VElHTmxjblJwWm1sallYUmxJSEIxWW14cFl5QnJaWGtnWTI5MWJHUWdibTkwSUdKbElISmxZV1F1SWdvSmNISnBkbUYwWlY5d2RXSnNhV05mYTJWNVBTSWtLRzl3Wlc1emMyd2djR3RsZVNBdGFXNGdJaVI3VkV4VFgwdEZXVjlRUVZSSWZTSWdMWEJoYzNOcGJpQndZWE56T2lBdGNIVmliM1YwSURJK0wyUmxkaTl1ZFd4c0tTSWdmSHdLQ1FsbVlXbHNJQ0pVYUdVZ1ZFeFRJSEJ5YVhaaGRHVWdhMlY1SUdOdmRXeGtJRzV2ZENCaVpTQndZWEp6WldRZ2QybDBhRzkxZENCaElIQmhjM053YUhKaGMyVXVJZ29KV3lBaUpIdGpaWEowYVdacFkyRjBaVjl3ZFdKc2FXTmZhMlY1ZlNJZ1BTQWlKSHR3Y21sMllYUmxYM0IxWW14cFkxOXJaWGw5SWlCZElIeDhDZ2tKWm1GcGJDQWlWR2hsSUZSTVV5QmpaWEowYVdacFkyRjBaU0JoYm1RZ2NISnBkbUYwWlNCclpYa2daRzhnYm05MElHMWhkR05vTGlJS2ZRb0tkbUZzYVdSaGRHVmZZbWx1WVhKNUtDa2dld29KZG1Gc2FXUmhkR1ZmY205dmRGOW1hV3hsSUhSeWRXVWdJa2hEVWlCaWFXNWhjbmtpSUNJa2UwSkpUa0ZTV1Y5UVFWUklmU0lLQ1haaGJHbGtZWFJsWDJKcGJtRnllVjlwWkdWdWRHbDBlU0FpSkh0Q1NVNUJVbGxmVUVGVVNIMGlDbjBLQ25aaGJHbGtZWFJsWDJKMWJtUnNaU2dwSUhzS0NXeHZZMkZzSUd0bGVWOXRiMlJsQ2dsMllXeHBaR0YwWlY5elpXTjFjbVZmWkdseVpXTjBiM0o1Q2dsMllXeHBaR0YwWlY5eWIyOTBYMlpwYkdVZ2RISjFaU0FpU1c1emRHRnNiR1Z5SWlBaUpIdFRRMUpKVUZSZlVFRlVTSDBpQ2dsMllXeHBaR0YwWlY5aWFXNWhjbmtLQ1dsbUlGc2dMV1VnSWlSN1ZVNUpWRjlUVDFWU1EwVmZVRUZVU0gwaUlGMGdmSHdnV3lBdFRDQWlKSHRWVGtsVVgxTlBWVkpEUlY5UVFWUklmU0lnWFRzZ2RHaGxiZ29KQ1haaGJHbGtZWFJsWDNKdmIzUmZabWxzWlNCbVlXeHpaU0FpUjJWdVpYSmhkR1ZrSUhONWMzUmxiV1FnZFc1cGRDSWdJaVI3VlU1SlZGOVRUMVZTUTBWZlVFRlVTSDBpQ2dsbWFRb0phV1lnV3lBaUpIdFVVa0ZPVTFCUFVsUjlJaUE5SUNKMGJITWlJRjBnZkh3Z1d5QWlKSHRVVWtGT1UxQlBVbFI5SWlBOUlDSmhkWFJ2SWlCZE95QjBhR1Z1Q2drSmRtRnNhV1JoZEdWZmNtOXZkRjltYVd4bElHWmhiSE5sSUNKVVRGTWdZMlZ5ZEdsbWFXTmhkR1VpSUNJa2UxUk1VMTlEUlZKVVgxQkJWRWg5SWdvSkNYWmhiR2xrWVhSbFgzSnZiM1JmWm1sc1pTQm1ZV3h6WlNBaVZFeFRJSEJ5YVhaaGRHVWdhMlY1SWlBaUpIdFVURk5mUzBWWlgxQkJWRWg5SWdvSkNXdGxlVjl0YjJSbFBTSWtLSE4wWVhRZ0xXTWdKeVZoSnlBdExTQWlKSHRVVEZOZlMwVlpYMUJCVkVoOUlpa2lDZ2tKS0NnZ0tEZ2pKSHRyWlhsZmJXOWtaWDBnSmlBNEl6QTNOeWtnUFQwZ01DQXBLU0I4ZkFvSkNRbG1ZV2xzSUNKVVRGTWdjSEpwZG1GMFpTQnJaWGtnYlhWemRDQnViM1FnWW1VZ1lXTmpaWE56YVdKc1pTQmllU0JuY205MWNDQnZjaUJ2ZEdobGNpQjFjMlZ5Y3k0aUNna0pkbUZzYVdSaGRHVmZkR3h6WDNCaGFYSUtDV1pwQ24wS0NuSmxibVJsY2w5MWJtbDBLQ2tnZXdvSmJHOWpZV3dnZEd4elgyRnlaM1Z0Wlc1MGN6MGlJZ29KYVdZZ1d5QWlKSHRVVWtGT1UxQlBVbFI5SWlBOUlDSjBiSE1pSUYwZ2ZId2dXeUFpSkh0VVVrRk9VMUJQVWxSOUlpQTlJQ0poZFhSdklpQmRPeUIwYUdWdUNna0pkR3h6WDJGeVozVnRaVzUwY3owaUlDMHRkR3h6TFdObGNuUWdKSHRVVEZOZlEwVlNWRjlRUVZSSWZTQXRMWFJzY3kxclpYa2dKSHRVVEZOZlMwVlpYMUJCVkVoOUlnb0pabWtLQ1ZSRlRWQmZWVTVKVkQwaUpDaHRhM1JsYlhBZ0lpUjdVME5TU1ZCVVgwUkpVbjB2TGlSN1UwVlNWa2xEUlY5T1FVMUZmUzVZV0ZoWVdGZ3VjMlZ5ZG1salpTSXBJZ29KWTJodGIyUWdNRFl3TUNBaUpIdFVSVTFRWDFWT1NWUjlJZ29KWTJGMElENGlKSHRVUlUxUVgxVk9TVlI5SWlBOFBFVlBSZ3BiVlc1cGRGMEtSR1Z6WTNKcGNIUnBiMjQ5U0VOU0lISmxiR0Y1Q2tSdlkzVnRaVzUwWVhScGIyNDlabWxzWlRva2UxTkRVa2xRVkY5RVNWSjlMMUpGUVVSTlJTNXRaQXBYWVc1MGN6MXVaWFIzYjNKckxXOXViR2x1WlM1MFlYSm5aWFFLUVdaMFpYSTlibVYwZDI5eWF5MXZibXhwYm1VdWRHRnlaMlYwSUhOemFDNXpaWEoyYVdObElITnphR1F1YzJWeWRtbGpaUXBUZEdGeWRFeHBiV2wwU1c1MFpYSjJZV3hUWldNOU5qQUtVM1JoY25STWFXMXBkRUoxY25OMFBUTUtDbHRUWlhKMmFXTmxYUXBVZVhCbFBXVjRaV01LVlhObGNqMXliMjkwQ2tkeWIzVndQWEp2YjNRS1YyOXlhMmx1WjBScGNtVmpkRzl5ZVQwa2UxTkRVa2xRVkY5RVNWSjlDa1Y0WldOVGRHRnlkRDBrZTBKSlRrRlNXVjlRUVZSSWZTQXRMV3hwYzNSbGJpQTZKSHRRVDFKVWZTQXRMWFJoY21kbGRDQXhNamN1TUM0d0xqRTZNaklnTFMxMGNtRnVjM0J2Y25RZ0pIdFVVa0ZPVTFCUFVsUjlKSHQwYkhOZllYSm5kVzFsYm5SemZTQXRMVzFoZUMxa2IzZHViRzloWkMxbWNtRnRaU0FrZTAxQldGOUVUMWRPVEU5QlJGOUdVa0ZOUlgwZ0xTMWtiM2R1Ykc5aFpDMXdiMnhzTFhScGJXVnZkWFFnSkh0RVQxZE9URTlCUkY5UVQweE1YMVJKVFVWUFZWUjlDbEpsYzNSaGNuUTliMjR0Wm1GcGJIVnlaUXBTWlhOMFlYSjBVMlZqUFRWekNsUnBiV1Z2ZFhSVGRHOXdVMlZqUFRFMWN3cExhV3hzVTJsbmJtRnNQVk5KUjFSRlVrMEtWVTFoYzJzOU1EQTNOd3BPYjA1bGQxQnlhWFpwYkdWblpYTTlkSEoxWlFwRFlYQmhZbWxzYVhSNVFtOTFibVJwYm1kVFpYUTlDa0Z0WW1sbGJuUkRZWEJoWW1sc2FYUnBaWE05Q2xCeWFYWmhkR1ZVYlhBOWRISjFaUXBRY21sMllYUmxSR1YyYVdObGN6MTBjblZsQ2xCeWIzUmxZM1JUZVhOMFpXMDljM1J5YVdOMENsQnliM1JsWTNSSWIyMWxQWEpsWVdRdGIyNXNlUXBRY205MFpXTjBRMjl1ZEhKdmJFZHliM1Z3Y3oxMGNuVmxDbEpsYzNSeWFXTjBRV1JrY21WemMwWmhiV2xzYVdWelBVRkdYMGxPUlZRZ1FVWmZTVTVGVkRZZ1FVWmZWVTVKV0FwU1pYTjBjbWxqZEU1aGJXVnpjR0ZqWlhNOWRISjFaUXBOWlcxdmNubEVaVzU1VjNKcGRHVkZlR1ZqZFhSbFBXWmhiSE5sQ2xKbFlXUlBibXg1VUdGMGFITTlKSHRUUTFKSlVGUmZSRWxTZlFwTWFXMXBkRTVQUmtsTVJUMDBNRGsyQ2t4cGJXbDBRMDlTUlQwd0NsUmhjMnR6VFdGNFBUVXhNZ3BOWlcxdmNubE5ZWGc5TXpnMFRRcFRkR0Z1WkdGeVpFOTFkSEIxZEQxcWIzVnlibUZzQ2xOMFlXNWtZWEprUlhKeWIzSTlhbTkxY201aGJBcFRlWE5zYjJkSlpHVnVkR2xtYVdWeVBXaGpjaTF6WlhKMlpYSUtDbHRKYm5OMFlXeHNYUXBYWVc1MFpXUkNlVDF0ZFd4MGFTMTFjMlZ5TG5SaGNtZGxkQXBGVDBZS0NXTm9iVzlrSURBMk5EUWdJaVI3VkVWTlVGOVZUa2xVZlNJS0NYTjVjM1JsYldRdFlXNWhiSGw2WlNCMlpYSnBabmtnSWlSN1ZFVk5VRjlWVGtsVWZTSUtmUW9LWTJ4bFlXNTFjQ2dwSUhzS0NXeHZZMkZzSUdWNGFYUmZZMjlrWlQwa1B3b0pkSEpoY0NBdElFVllTVlFLQ1hObGRDQXJaUW9KV3lBdGJpQWlKSHRVUlUxUVgxVk9TVlI5SWlCZElDWW1JSEp0SUMxbUlDMHRJQ0lrZTFSRlRWQmZWVTVKVkgwaUNnbGxlR2wwSUNJa2UyVjRhWFJmWTI5a1pYMGlDbjBLQ25abGNtbG1lVjl6WlhKMmFXTmxYMmhsWVd4MGFDZ3BJSHNLQ1d4dlkyRnNJR2x1YVhScFlXeGZjR2xrQ2dscGJtbDBhV0ZzWDNCcFpEMGlKQ2h6ZVhOMFpXMWpkR3dnYzJodmR5QXRMWEJ5YjNCbGNuUjVQVTFoYVc1UVNVUWdMUzEyWVd4MVpTQWlKSHRUUlZKV1NVTkZYMDVCVFVWOUxuTmxjblpwWTJVaUtTSUtDVnRiSUNJa2UybHVhWFJwWVd4ZmNHbGtmU0lnUFg0Z1hsc3hMVGxkV3pBdE9WMHFKQ0JkWFNCOGZDQm1ZV2xzSUNKVWFHVWdjMlZ5ZG1salpTQmthV1FnYm05MElISmxjRzl5ZENCaElISjFibTVwYm1jZ2NISnZZMlZ6Y3k0aUNnbHpiR1ZsY0NBekNnbHplWE4wWlcxamRHd2dhWE10WVdOMGFYWmxJQzB0Y1hWcFpYUWdJaVI3VTBWU1ZrbERSVjlPUVUxRmZTNXpaWEoyYVdObElpQjhmQW9KQ1daaGFXd2dJbFJvWlNCelpYSjJhV05sSUdScFpDQnViM1FnY21WdFlXbHVJR0ZqZEdsMlpTQmtkWEpwYm1jZ2RHaGxJSE4wWVhKMGRYQWdZMmhsWTJzdUlnb0pXeUFpSkNoemVYTjBaVzFqZEd3Z2MyaHZkeUF0TFhCeWIzQmxjblI1UFUxaGFXNVFTVVFnTFMxMllXeDFaU0FpSkh0VFJWSldTVU5GWDA1QlRVVjlMbk5sY25acFkyVWlLU0lnUFNBaUpIdHBibWwwYVdGc1gzQnBaSDBpSUYwZ2ZId0tDUWxtWVdsc0lDSlVhR1VnYzJWeWRtbGpaU0J5WlhOMFlYSjBaV1FnWkhWeWFXNW5JSFJvWlNCemRHRnlkSFZ3SUdOb1pXTnJMaUlLZlFvS2FXNXpkR0ZzYkY5elpYSjJhV05sS0NrZ2V3b0pkbUZzYVdSaGRHVmZkVzVwZEY5c2FXNXJDZ2wyWVd4cFpHRjBaVjlzYjJGa1pXUmZabkpoWjIxbGJuUWdJaVFvYkc5aFpHVmtYMlp5WVdkdFpXNTBYM0JoZEdncElnb0pjbVZ1WkdWeVgzVnVhWFFLQ1cxMklDMW1JQzB0SUNJa2UxUkZUVkJmVlU1SlZIMGlJQ0lrZTFWT1NWUmZVMDlWVWtORlgxQkJWRWg5SWdvSlZFVk5VRjlWVGtsVVBTSWlDZ2xiSUMxTUlDSWtlMVZPU1ZSZlRFbE9TMTlRUVZSSWZTSWdYU0I4ZkNCc2JpQXRjeUF0TFNBaUpIdFZUa2xVWDFOUFZWSkRSVjlRUVZSSWZTSWdJaVI3VlU1SlZGOU1TVTVMWDFCQlZFaDlJZ29KYzNsemRHVnRZM1JzSUdSaFpXMXZiaTF5Wld4dllXUUtDWE41YzNSbGJXTjBiQ0JsYm1GaWJHVWdJaVI3VTBWU1ZrbERSVjlPUVUxRmZTNXpaWEoyYVdObElnb0pjM2x6ZEdWdFkzUnNJSEpsYzJWMExXWmhhV3hsWkNBaUpIdFRSVkpXU1VORlgwNUJUVVY5TG5ObGNuWnBZMlVpSUQ0dlpHVjJMMjUxYkd3Z01qNG1NU0I4ZkNCMGNuVmxDZ2xwWmlBaElITjVjM1JsYldOMGJDQnlaWE4wWVhKMElDSWtlMU5GVWxaSlEwVmZUa0ZOUlgwdWMyVnlkbWxqWlNJN0lIUm9aVzRLQ1FsemVYTjBaVzFqZEd3Z2MzUmhkSFZ6SUMwdGJtOHRjR0ZuWlhJZ0xTMW1kV3hzSUNJa2UxTkZVbFpKUTBWZlRrRk5SWDB1YzJWeWRtbGpaU0lnZkh3Z2RISjFaUW9KQ1daaGFXd2dJbFJvWlNCelpYSjJhV05sSUdaaGFXeGxaQ0IwYnlCemRHRnlkQzRpQ2dsbWFRb0pjM2x6ZEdWdFkzUnNJR2x6TFdGamRHbDJaU0F0TFhGMWFXVjBJQ0lrZTFORlVsWkpRMFZmVGtGTlJYMHVjMlZ5ZG1salpTSWdmSHdLQ1FsbVlXbHNJQ0pVYUdVZ2MyVnlkbWxqWlNCa2FXUWdibTkwSUhKbGJXRnBiaUJoWTNScGRtVWdZV1owWlhJZ2MzUmhjblIxY0M0aUNnbGJJQ0lrS0hONWMzUmxiV04wYkNCemFHOTNJQzB0Y0hKdmNHVnlkSGs5VjI5eWEybHVaMFJwY21WamRHOXllU0F0TFhaaGJIVmxJQ0lrZTFORlVsWkpRMFZmVGtGTlJYMHVjMlZ5ZG1salpTSXBJaUE5SUNJa2UxTkRVa2xRVkY5RVNWSjlJaUJkSUh4OENna0pabUZwYkNBaWMzbHpkR1Z0WkNCeVpYQnZjblJsWkNCaGJpQjFibVY0Y0dWamRHVmtJRmR2Y210cGJtZEVhWEpsWTNSdmNua3VJZ29KZG1WeWFXWjVYM05sY25acFkyVmZhR1ZoYkhSb0NnbGxZMmh2SUNKSVExSWdVMlZ5ZG1WeUlIZGhjeUJwYm5OMFlXeHNaV1FnYzNWalkyVnpjMloxYkd4NUxpSUtDV1ZqYUc4Z0lrSjFibVJzWlNCa2FYSmxZM1J2Y25rNklDUjdVME5TU1ZCVVgwUkpVbjBpQ2dsbFkyaHZJQ0pUZVhOMFpXMWtJSFZ1YVhRNklDUjdWVTVKVkY5VFQxVlNRMFZmVUVGVVNIMGlDZ2xsWTJodklDSlVjbUZ1YzNCdmNuUTZJQ1I3VkZKQlRsTlFUMUpVZlNJS0NXVmphRzhnSWxCdmNuUTZJQ1I3VUU5U1ZIMGlDbjBLQ25WdWFXNXpkR0ZzYkY5elpYSjJhV05sS0NrZ2V3b0piRzlqWVd3Z1puSmhaMjFsYm5RS0NXeHZZMkZzSUc5M2JtVmtQU0ptWVd4elpTSUtDWFpoYkdsa1lYUmxYM05sWTNWeVpWOWthWEpsWTNSdmNua0tDWFpoYkdsa1lYUmxYM0p2YjNSZlptbHNaU0IwY25WbElDSkpibk4wWVd4c1pYSWlJQ0lrZTFORFVrbFFWRjlRUVZSSWZTSUtDV2xtSUZzZ0xXVWdJaVI3VlU1SlZGOVRUMVZTUTBWZlVFRlVTSDBpSUYwN0lIUm9aVzRLQ1FsMllXeHBaR0YwWlY5eWIyOTBYMlpwYkdVZ1ptRnNjMlVnSWtkbGJtVnlZWFJsWkNCemVYTjBaVzFrSUhWdWFYUWlJQ0lrZTFWT1NWUmZVMDlWVWtORlgxQkJWRWg5SWdvSlpta0tDWFpoYkdsa1lYUmxYM1Z1YVhSZmJHbHVhd29KWm5KaFoyMWxiblE5SWlRb2JHOWhaR1ZrWDJaeVlXZHRaVzUwWDNCaGRHZ3BJZ29KZG1Gc2FXUmhkR1ZmYkc5aFpHVmtYMlp5WVdkdFpXNTBJQ0lrZTJaeVlXZHRaVzUwZlNJS0NWc2dMVXdnSWlSN1ZVNUpWRjlNU1U1TFgxQkJWRWg5SWlCZElDWW1JRzkzYm1Wa1BTSjBjblZsSWdvSmFXWWdXeUFpSkh0bWNtRm5iV1Z1ZEgwaUlEMGdJaVI3VlU1SlZGOVRUMVZTUTBWZlVFRlVTSDBpSUYwZ2ZId2dXeUFpSkh0bWNtRm5iV1Z1ZEgwaUlEMGdJaVI3VlU1SlZGOU1TVTVMWDFCQlZFaDlJaUJkT3lCMGFHVnVDZ2tKYjNkdVpXUTlJblJ5ZFdVaUNnbG1hUW9KYVdZZ1d5QWlKSHR2ZDI1bFpIMGlJRDBnSW1aaGJITmxJaUJkT3lCMGFHVnVDZ2tKWldOb2J5QWlTRU5TSUZObGNuWmxjaUJwY3lCdWIzUWdiR2x1YTJWa0lHWnliMjBnZEdocGN5QmthWEpsWTNSdmNua3VJRTV2ZEdocGJtY2dkMkZ6SUhKbGJXOTJaV1F1SWdvSkNYSmxkSFZ5YmdvSlpta0tDWE41YzNSbGJXTjBiQ0JrYVhOaFlteGxJQzB0Ym05M0lDSWtlMU5GVWxaSlEwVmZUa0ZOUlgwdWMyVnlkbWxqWlNJS0NXbG1JRnNnTFV3Z0lpUjdWVTVKVkY5TVNVNUxYMUJCVkVoOUlpQmRPeUIwYUdWdUNna0pXeUFpSkNoeVpXRmtiR2x1YXlBdExTQWlKSHRWVGtsVVgweEpUa3RmVUVGVVNIMGlLU0lnUFNBaUpIdFZUa2xVWDFOUFZWSkRSVjlRUVZSSWZTSWdYU0I4ZkFvSkNRbG1ZV2xzSUNKVWFHVWdkVzVwZENCemVXMXNhVzVySUdOb1lXNW5aV1FnWkhWeWFXNW5JSFZ1YVc1emRHRnNiQzRpQ2drSmNtMGdMV1lnTFMwZ0lpUjdWVTVKVkY5TVNVNUxYMUJCVkVoOUlnb0pabWtLQ1hONWMzUmxiV04wYkNCa1lXVnRiMjR0Y21Wc2IyRmtDZ2x6ZVhOMFpXMWpkR3dnY21WelpYUXRabUZwYkdWa0lDSWtlMU5GVWxaSlEwVmZUa0ZOUlgwdWMyVnlkbWxqWlNJZ1BpOWtaWFl2Ym5Wc2JDQXlQaVl4SUh4OElIUnlkV1VLQ1dWamFHOGdJa2hEVWlCVFpYSjJaWElnZDJGeklIVnVhVzV6ZEdGc2JHVmtMaUlLQ1dWamFHOGdJbEoxYm5ScGJXVWdabWxzWlhNZ2QyVnlaU0J3Y21WelpYSjJaV1FnYVc0NklDUjdVME5TU1ZCVVgwUkpVbjBpQ24wS0NtMWhhVzRvS1NCN0NnbDBjbUZ3SUdOc1pXRnVkWEFnUlZoSlZBb0pjR0Z5YzJWZllYSm5jeUFpSkVBaUNnbHlaWEYxYVhKbFgyVnVkbWx5YjI1dFpXNTBDZ2xoWTNGMWFYSmxYMmx1YzNSaGJHeGZiRzlqYXdvSmFXWWdXeUFpSkh0QlExUkpUMDU5SWlBOUlDSjFibWx1YzNSaGJHd2lJRjA3SUhSb1pXNEtDUWwxYm1sdWMzUmhiR3hmYzJWeWRtbGpaUW9KWld4elpRb0pDWFpoYkdsa1lYUmxYMkoxYm1Sc1pRb0pDV2x1YzNSaGJHeGZjMlZ5ZG1salpRb0pabWtLZlFvS2FXWWdXMXNnSWlSN1FrRlRTRjlUVDFWU1EwVmJNRjE5SWlBOVBTQWlKREFpSUYxZE95QjBhR1Z1Q2dsdFlXbHVJQ0lrUUNJS1pta0snIHwKICAgICAgICBiYXNlNjQgLWQgPiAiJHRtcCIgfHwgZXhpdCAxCgogICAgcHJpbnRmICclcyAgJXNcbicgJ2Q4ZmVhMDIyMzgwMjA4MjY5NTQ4N2U3ZGYwZGVlY2Y2NWQzYzcwMzdjNTQ5ZTIxMjI4NWY1ZTY4ZjUxNTQ5MGInICIkdG1wIiB8CiAgICAgICAgc2hhMjU2c3VtIC0tcXVpZXQgLWMgLSB8fCBleGl0IDEKCiAgICBiYXNoIC1uICIkdG1wIiB8fCBleGl0IDEKICAgIGNobW9kIDc1NSAiJHRtcCIgfHwgZXhpdCAxCiAgICBtdiAtZlQgIiR0bXAiICIkSU5TVEFMTF9TQ1JJUFQiIHx8IGV4aXQgMQopCgpkZXNjYXJnYXJfYXJjaGl2b3MoKSB7CiAgICBjbGVhcgogICAgbGluZWFfc2VwYXJhZG9yYQogICAgZWNobyAtZSAiJHtNQUdFTlRBfSR7TkVHUklUQX0gICAgICAgICAgICAgICAgICAgIPCfk6UgREVTQ0FSR0EgREUgQVJDSElWT1MgT0ZJQ0lBTEVTJHtOQ30iCiAgICBsaW5lYV9zZXBhcmFkb3JhCiAgICBlY2hvICIiCgogICAgIyBVUkxzIG9maWNpYWxlcwogICAgVVJMX0lOU1RBTEw9Imh0dHBzOi8vcmF3LmdpdGh1YnVzZXJjb250ZW50LmNvbS9aeXBoZXJ4Tm92YS9TQ1JJUFRNT0QtTEFDQVNJVEEvbWFzdGVyL2luc3RhbGwuc2giCiAgICBjYXNlICIkKHVuYW1lIC1tKSIgaW4KICAgICAgICB4ODZfNjR8YW1kNjQpCiAgICAgICAgICAgIFVSTF9CSU5BUklPPSJodHRwczovL3Jhdy5naXRodWJ1c2VyY29udGVudC5jb20vWnlwaGVyeE5vdmEvU0NSSVBUTU9ELUxBQ0FTSVRBL21hc3Rlci9oY3Itc2VydmVyIgogICAgICAgICAgICA7OwogICAgICAgIGFhcmNoNjR8YXJtNjQpCiAgICAgICAgICAgIFVSTF9CSU5BUklPPSJodHRwczovL3Jhdy5naXRodWJ1c2VyY29udGVudC5jb20vWnlwaGVyeE5vdmEvU0NSSVBUTU9ELUxBQ0FTSVRBL21hc3Rlci9oY3Itc2VydmVyLWFybTY0IgogICAgICAgICAgICA7OwogICAgICAgICopCiAgICAgICAgICAgIGVjaG8gLWUgIiR7Uk9KT31BcnF1aXRlY3R1cmEgbm8gY29tcGF0aWJsZS4ke05DfSIKICAgICAgICAgICAgcmV0dXJuIDEKICAgICAgICAgICAgOzsKICAgIGVzYWMKCiAgICAjIENyZWFyIGRpcmVjdG9yaW8gc2kgbm8gZXhpc3RlCiAgICBta2RpciAtcCAiJEhDUl9ESVIiCgogICAgbG9jYWwgZGVzY2FyZ2Fkb19hbGdvPWZhbHNlCiAgICBsb2NhbCBmYWxsb3M9ZmFsc2UKCiAgICAjIOKUgOKUgCBGdW5jacOzbiBhdXhpbGlhciBwYXJhIGRlc2NhcmdhciBjYWRhIGFyY2hpdm8g4pSA4pSACiAgICBkZXNjYXJnYXJfYXJjaGl2bygpIHsKICAgICAgICBsb2NhbCBub21icmU9IiQxIgogICAgICAgIGxvY2FsIHVybD0iJDIiCiAgICAgICAgbG9jYWwgZGVzdGlubz0iJDMiCiAgICAgICAgbG9jYWwgZWplY3V0YWJsZT0iJDQiCgogICAgICAgIGVjaG8gLWUgIiR7Q1lBTn3ilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZAke05DfSIKICAgICAgICBlY2hvIC1lICIke0JMQU5DT33wn5OEIEFyY2hpdm86ICR7Q1lBTn0kbm9tYnJlJHtOQ30iCiAgICAKCiAgICAgICAgIyBWZXJpZmljYXIgc2kgeWEgZXhpc3RlCiAgICAgICAgaWYgW1sgLWYgIiRkZXN0aW5vIiBdXTsgdGhlbgogICAgICAgICAgICBsb2NhbCB0YW1hbm89JChzdGF0IC1jJXMgIiRkZXN0aW5vIiAyPi9kZXYvbnVsbCB8fCBlY2hvIDApCiAgICAgICAgICAgIGVjaG8gLWUgIiR7QU1BUklMTE994pqg77iPIFlhIGV4aXN0ZSAoJHt0YW1hbm99IGJ5dGVzKSR7TkN9IgogICAgICAgICAgICBlY2hvIC1uZSAiJHtBTUFSSUxMT33Cv1NvYnJlc2NyaWJpciBjb24gdmVyc2nDs24gb2ZpY2lhbD8gKHMvTik6ICR7TkN9IgogICAgICAgICAgICByZWFkIHNvYnJlc2NyaWJpcgogICAgICAgICAgICBpZiBbWyAhICIkc29icmVzY3JpYmlyIiA9fiBeW1NzXSQgXV07IHRoZW4KICAgICAgICAgICAgICAgIGVjaG8gLWUgIiR7QU1BUklMTE994o+t77iPIFNhbHRhZG8gKHNlIG1hbnRpZW5lIHZlcnNpw7NuIGFjdHVhbCkke05DfSIKICAgICAgICAgICAgICAgIHJldHVybiAwCiAgICAgICAgICAgIGZpCiAgICAgICAgZmkKCiAgICAgICAgIyBEZXNjYXJnYXIKICAgICAgICBlY2hvIC1lICIke0FNQVJJTExPfeKsh++4jyBEZXNjYXJnYW5kby4uLiR7TkN9IgogICAgICAgIGlmIHdnZXQgLXEgLS1zaG93LXByb2dyZXNzIC0tdGltZW91dD0zMCAtLXRyaWVzPTIgLU8gIiRkZXN0aW5vIiAiJHVybCIgMj4mMTsgdGhlbgogICAgICAgICAgICAKICAgICAgICAgICAgIyBWZXJpZmljYXIgcXVlIHNlIGRlc2NhcmfDsyBhbGdvCiAgICAgICAgICAgIGlmIFtbIC1zICIkZGVzdGlubyIgXV07IHRoZW4KICAgICAgICAgICAgICAgIGxvY2FsIHRhbWFub19udWV2bz0kKHN0YXQgLWMlcyAiJGRlc3Rpbm8iKQogICAgICAgICAgICAgICAgZWNobyAtZSAiJHtWRVJERX3inIUgRGVzY2FyZ2FkbyBjb3JyZWN0YW1lbnRlICgke3RhbWFub19udWV2b30gYnl0ZXMpJHtOQ30iCiAgICAgICAgICAgICAgICAKICAgICAgICAgICAgICAgICMgQXBsaWNhciBwZXJtaXNvcwogICAgICAgICAgICAgICAgY2hvd24gcm9vdDpyb290ICIkZGVzdGlubyIKICAgICAgICAgICAgICAgIGlmIFtbICIkZWplY3V0YWJsZSIgPT0gInRydWUiIF1dOyB0aGVuCiAgICAgICAgICAgICAgICAgICAgY2htb2QgK3ggIiRkZXN0aW5vIgogICAgICAgICAgICAgICAgICAgIGVjaG8gLWUgIiR7VkVSREV98J+UkSBQZXJtaXNvcyBkZSBlamVjdWNpw7NuIGFwbGljYWRvcyR7TkN9IgogICAgICAgICAgICAgICAgZmkKICAgICAgICAgICAgICAgIAogICAgICAgICAgICAgICAgZGVzY2FyZ2Fkb19hbGdvPXRydWUKICAgICAgICAgICAgICAgIHJldHVybiAwCiAgICAgICAgICAgIGVsc2UKICAgICAgICAgICAgICAgIGVjaG8gLWUgIiR7Uk9KT33inYwgQXJjaGl2byBkZXNjYXJnYWRvIGVzdMOhIHZhY8OtbyAocHJvYmFibGVtZW50ZSBVUkwgbm8gdsOhbGlkYSkke05DfSIKICAgICAgICAgICAgICAgIHJtIC1mICIkZGVzdGlubyIKICAgICAgICAgICAgICAgIGZhbGxvcz10cnVlCiAgICAgICAgICAgICAgICByZXR1cm4gMQogICAgICAgICAgICBmaQogICAgICAgIGVsc2UKICAgICAgICAgICAgZWNobyAtZSAiJHtST0pPfeKdjCBGYWxsw7MgbGEgZGVzY2FyZ2EgKGVycm9yIGRlIHJlZCBvIFVSTCkke05DfSIKICAgICAgICAgICAgZmFsbG9zPXRydWUKICAgICAgICAgICAgcmV0dXJuIDEKICAgICAgICBmaQogICAgfQoKICAgICMg4pSA4pSAIERlc2NhcmdhciBpbnN0YWxsLnNoIOKUgOKUgAogICAgaWYgISBjYXNpdGFfaGNyX2xvY2FsX2luc3RhbGxlcjsgdGhlbgogICAgICAgIGVjaG8gIkVSUk9SOiBJbnN0YWxhZG9yIGF1eGlsaWFyIEhDUiBpbmNvcnJlY3RvLiIKICAgICAgICByZXR1cm4gMQogICAgZmkKICAgIGVjaG8gIiIKCiAgICAjIOKUgOKUgCBEZXNjYXJnYXIgaGNyLXNlcnZlciAoYmluYXJpbykg4pSA4pSACiAgICBjYXNlICIkKHVuYW1lIC1tKSIgaW4KICAgICAgICBhYXJjaDY0fGFybTY0KQogICAgICAgICAgICBpZiAhICgKICAgICAgICAgICAgICAgIHNvdXJjZSAvZXRjL1ZQUy1NWC9wcm90b2NvbG9zL2FybTY0LWFzc2V0cy5zaCAmJgogICAgICAgICAgICAgICAgY2FzaXRhX2FybTY0X2Fzc2V0IGhjci1zZXJ2ZXIgIiRCSU5BUklPIgogICAgICAgICAgICApOyB0aGVuCiAgICAgICAgICAgICAgICBlY2hvICJFUlJPUjogTW90b3IgSENSIEFSTTY0IG5vIGRpc3BvbmlibGUgbyBpbmNvcnJlY3RvLiIKICAgICAgICAgICAgICAgIHJldHVybiAxCiAgICAgICAgICAgIGZpCiAgICAgICAgICAgIGRlc2NhcmdhZG9fYWxnbz10cnVlCiAgICAgICAgICAgIDs7CiAgICAgICAgKikKICAgICAgICAgICAgZGVzY2FyZ2FyX2FyY2hpdm8gIkJpbmFyaW8gSENSIFNlcnZlciIgIiRVUkxfQklOQVJJTyIgIiRCSU5BUklPIiAidHJ1ZSIKICAgICAgICAgICAgOzsKICAgIGVzYWMKICAgIGVjaG8gIiIKCiAgICAjIOKUgOKUgCBWZXJpZmljYXIgYmluYXJpbyBkZXNjYXJnYWRvIOKUgOKUgAogICAgaWYgW1sgLWYgIiRCSU5BUklPIiAmJiAteCAiJEJJTkFSSU8iIF1dOyB0aGVuCiAgICAgICAgZWNobyAtZSAiJHtDWUFOffCflI0gVmVyaWZpY2FuZG8gYmluYXJpby4uLiR7TkN9IgogICAgICAgIGlmICIkQklOQVJJTyIgLXZlcnNpb24gJj4vZGV2L251bGw7IHRoZW4KICAgICAgICAgICAgZWNobyAtZSAiJHtWRVJERX3inIUgQmluYXJpbyB2w6FsaWRvOiAkKCIkQklOQVJJTyIgLXZlcnNpb24gMj4mMSkke05DfSIKICAgICAgICBlbHNlCiAgICAgICAgICAgIGVjaG8gLWUgIiR7QU1BUklMTE994pqg77iPIEVsIGJpbmFyaW8gbm8gcmVzcG9uZGnDsyBhIC12ZXJzaW9uIChwb2Ryw61hIHNlciBhcnF1aXRlY3R1cmEgaW5jb3JyZWN0YSkke05DfSIKICAgICAgICAgICAgZWNobyAtZSAiJHtBTUFSSUxMT30gICBBcnF1aXRlY3R1cmEgZGUgdHUgc2lzdGVtYTogJCh1bmFtZSAtbSkke05DfSIKICAgICAgICBmaQogICAgZmkKCiAgICAjIOKUgOKUgCBQZXJtaXNvcyBmaW5hbGVzIGFsIGRpcmVjdG9yaW8g4pSA4pSACiAgICBjaG93biByb290OnJvb3QgIiRIQ1JfRElSIiAtUgogICAgY2htb2QgNzAwICIkSENSX0RJUiIKICAgIFtbIC1mICIkTExBVkUiIF1dICYmIGNobW9kIDYwMCAiJExMQVZFIiAyPi9kZXYvbnVsbAoKICAgIGVjaG8gIiIKICAgIGxpbmVhX3NlcGFyYWRvcmEKICAgIGlmIFtbICIkZmFsbG9zIiA9PSAidHJ1ZSIgXV07IHRoZW4KICAgICAgICBlY2hvIC1lICIke1JPSk994pqg77iPIEFsZ3VuYXMgZGVzY2FyZ2FzIGZhbGxhcm9uLiBSZXZpc2EgdHUgY29uZXhpw7NuIG8gbGFzIFVSTHMuJHtOQ30iCiAgICBlbGlmIFtbICIkZGVzY2FyZ2Fkb19hbGdvIiA9PSAidHJ1ZSIgXV07IHRoZW4KICAgICAgICBlY2hvIC1lICIke1ZFUkRFfeKchSBEZXNjYXJnYSBjb21wbGV0YWRhLiR7TkN9IgogICAgZWxzZQogICAgICAgIGVjaG8gLWUgIiR7QU1BUklMTE994oS577iPIE5vIHNlIGRlc2NhcmfDsyBuYWRhIG51ZXZvIChhcmNoaXZvcyB5YSBleGlzdGVudGVzIGNvbnNlcnZhZG9zKS4ke05DfSIKICAgIGZpCiAgICBsaW5lYV9zZXBhcmFkb3JhCgp9CgpjYXJnYXJfY29uZmlnX2FjdHVhbCgpIHsKICAgICMgRGV0ZWN0YXIgY29uZmlndXJhY2nDs24gYWN0dWFsIGRlbCBzZXJ2aWNpbwogICAgaWYgc3lzdGVtY3RsIGlzLWFjdGl2ZSAtLXF1aWV0ICIkU0VSVklDSU8iIDI+L2Rldi9udWxsOyB0aGVuCiAgICAgICAgRVNUQURPX1NFUlY9IiR7Rk9ORE9fVkVSREV9JHtCTEFOQ099IEFDVElWTyDinIUgJHtOQ30iCiAgICAgICAgRUpFQ1VUQU5ET1NFPSJTSSIKICAgIGVsc2UKICAgICAgICBFU1RBRE9fU0VSVj0iJHtGT05ET19ST0pPfSR7QkxBTkNPfSBERVRFTklETyDinYwgJHtOQ30iCiAgICAgICAgRUpFQ1VUQU5ET1NFPSJOTyIKICAgIGZpCgogICAgIyBFeHRyYWVyIHB1ZXJ0byB5IHRyYW5zcG9ydGUgZGVsIGNvbWFuZG8gRXhlY1N0YXJ0CiAgICBpZiBzeXN0ZW1jdGwgaXMtZW5hYmxlZCAtLXF1aWV0ICIkU0VSVklDSU8iIDI+L2Rldi9udWxsOyB0aGVuCiAgICAgICAgbG9jYWwgY21kCiAgICAgICAgY21kPSQoc3lzdGVtY3RsIHNob3cgLXAgRXhlY1N0YXJ0IC0tdmFsdWUgIiRTRVJWSUNJTyIgMj4vZGV2L251bGwgfCBzZWQgJ3MvLipcW1xdIC8vJykKICAgICAgICBQVUVSVE9fQUNUPSQoZWNobyAiJGNtZCIgfCBncmVwIC1vUCAnKD88PS0tbGlzdGVuIDopXGQrJykKICAgICAgICBUUkFOU1BPUlRFX0FDVD0kKGVjaG8gIiRjbWQiIHwgZ3JlcCAtb1AgJyg/PD0tLXRyYW5zcG9ydCApXHcrJykKICAgICAgICBIQUJJTElUQURPPSIke1ZFUkRFfVNJJHtOQ30iCiAgICBlbHNlCiAgICAgICAgUFVFUlRPX0FDVD0iLS0iCiAgICAgICAgVFJBTlNQT1JURV9BQ1Q9Ii0tIgogICAgICAgIEhBQklMSVRBRE89IiR7Uk9KT31OTyR7TkN9IgogICAgZmkKCiAgICBbWyAteiAiJFBVRVJUT19BQ1QiIF1dICYmIFBVRVJUT19BQ1Q9IiRQVUVSVE9fREVGIgogICAgW1sgLXogIiRUUkFOU1BPUlRFX0FDVCIgXV0gJiYgVFJBTlNQT1JURV9BQ1Q9IiRUUkFOU1BPUlRFX0RFRiIKCiAgICAjIERldGVjdGFyIFRMUwogICAgaWYgW1sgLWYgIiRDRVJUIiAmJiAtZiAiJExMQVZFIiBdXTsgdGhlbgogICAgICAgIFRMU19ESVNQPSIke1ZFUkRFfURJU1BPTklCTEUke05DfSIKICAgIGVsc2UKICAgICAgICBUTFNfRElTUD0iJHtST0pPfUZBTFRBTiR7TkN9IgogICAgZmkKCiAgICAjIElQIHDDumJsaWNhCiAgICBJUF9QVUI9JChjdXJsIC1zIGlmY29uZmlnLm1lIDI+L2Rldi9udWxsIHx8IGVjaG8gIkRlc2Nvbm9jaWRhIikKfQoKbGluZWFfc2VwYXJhZG9yYSgpIHsKICAgIGVjaG8gLWUgIiR7QU1BUklMTE994pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQJHtOQ30iCn0KCnBhdXNhKCkgewogICAgZWNobyAiIgogICAgcmVhZCAtcCAiUHJlc2lvbmEgRW50ZXIgcGFyYSBjb250aW51YXIuLi4iCn0KCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CiMgRlVOQ0lPTkVTIFBSSU5DSVBBTEVTIERFTCBNRU7DmgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQoKIyDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAKIyAxLiBJbnN0YWxhciBIQ1IgU2VydmVyCiMg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSACmluc3RhbGFyX2hjcigpIHsKZGVzY2FyZ2FyX2FyY2hpdm9zCiAgICBjbGVhcgogICAgbGluZWFfc2VwYXJhZG9yYQogICAgZWNobyAtZSAiJHtNQUdFTlRBfSR7TkVHUklUQX0gICAgICAgICAgICAgICAgICAgIPCfk6YgSU5TVEFMQUNJw5NOIEhDUiBTRVJWRVIke05DfSIKICAgIGxpbmVhX3NlcGFyYWRvcmEKICAgIGVjaG8gIiIKCiAgICAjIFZlcmlmaWNhciBhcmNoaXZvcyBuZWNlc2FyaW9zCiAgICBpZiBbWyAhIC1mICIkSU5TVEFMTF9TQ1JJUFQiIF1dOyB0aGVuCiAgICAgICAgZWNobyAtZSAiJHtST0pPfeKdjCBObyBzZSBlbmN1ZW50cmE6ICRJTlNUQUxMX1NDUklQVCR7TkN9IgogICAgICAgIGVjaG8gLWUgIiR7QU1BUklMTE99Q29sb2NhIGluc3RhbGwuc2ggZW46ICRIQ1JfRElSJHtOQ30iCiAgICAgICAgcGF1c2E7IHJldHVybgogICAgZmkKICAgIGlmIFtbICEgLWYgIiRCSU5BUklPIiBdXTsgdGhlbgogICAgICAgIGVjaG8gLWUgIiR7Uk9KT33inYwgTm8gc2UgZW5jdWVudHJhIGVsIGJpbmFyaW86ICRCSU5BUklPJHtOQ30iCiAgICAgICAgcGF1c2E7IHJldHVybgogICAgZmkKCiAgICAjIFZlcmlmaWNhciBiaW5hcmlvCiAgICBpZiAhICIkQklOQVJJTyIgLXZlcnNpb24gJj4vZGV2L251bGw7IHRoZW4KICAgICAgICBlY2hvIC1lICIke1JPSk994p2MIEVsIGJpbmFyaW8gbm8gZXMgdsOhbGlkbyBvIG5vIHNvcG9ydGEgLXZlcnNpb24ke05DfSIKICAgICAgICBwYXVzYTsgcmV0dXJuCiAgICBmaQoKICAgIGVjaG8gLWUgIiR7Q1lBTn1CaW5hcmlvIGRldGVjdGFkbzogJHtCTEFOQ099JCgiJEJJTkFSSU8iIC12ZXJzaW9uIDI+JjEpJHtOQ30iCiAgICBlY2hvICIiCgogICAgIyBFbGVnaXIgcHVlcnRvCiAgICBlY2hvIC1uZSAiJHtBTUFSSUxMT31QdWVydG8gZGUgZXNjdWNoYSBbJHtQVUVSVE9fREVGfV06ICR7TkN9IgogICAgcmVhZCBwdWVydG9fdXNyCiAgICBQVUVSVE89IiR7cHVlcnRvX3VzcjotJFBVRVJUT19ERUZ9IgogICAgaWYgISBbWyAiJFBVRVJUTyIgPX4gXlswLTldKyQgXV0gfHwgKCggUFVFUlRPIDwgMSB8fCBQVUVSVE8gPiA2NTUzNSApKTsgdGhlbgogICAgICAgIGVjaG8gLWUgIiR7Uk9KT33inYwgUHVlcnRvIGludsOhbGlkbyR7TkN9IjsgcGF1c2E7IHJldHVybgogICAgZmkKCiAgICAjIEVsZWdpciB0cmFuc3BvcnRlCiAgICBlY2hvICIiCiAgICBlY2hvIC1lICIke0NZQU59TW9kb3MgZGUgdHJhbnNwb3J0ZToke05DfSIKICAgIGVjaG8gIiAgMSkgYXV0byAgIOKGkiBBY2VwdGEgVExTIHkgcGxhbm8gZW4gZWwgbWlzbW8gcHVlcnRvIChyZWNvbWVuZGFkbykiCiAgICBlY2hvICIgIDIpIHRscyAgICDihpIgU29sbyBjb25leGlvbmVzIFRMUy9TU0wiCiAgICBlY2hvICIgIDMpIHBsYWluICDihpIgU29sbyBjb25leGlvbmVzIHNpbiBjaWZyYXIiCiAgICBlY2hvICIiCiAgICBlY2hvIC1uZSAiJHtBTUFSSUxMT31FbGlnZSBtb2RvIFsxXTogJHtOQ30iCiAgICByZWFkIG1vZG9fdXNyCiAgICBjYXNlICIke21vZG9fdXNyOi0xfSIgaW4KICAgICAgICAxKSBUUkFOU1BPUlRFPSJhdXRvIiA7OwogICAgICAgIDIpIFRSQU5TUE9SVEU9InRscyIgOzsKICAgICAgICAzKSBUUkFOU1BPUlRFPSJwbGFpbiIgOzsKICAgICAgICAqKSBlY2hvIC1lICIke1JPSk994p2MIE9wY2nDs24gaW52w6FsaWRhJHtOQ30iOyBwYXVzYTsgcmV0dXJuIDs7CiAgICBlc2FjCgogICAgIyBWZXJpZmljYXIgVExTIHNpIGVzIG5lY2VzYXJpbwogICAgaWYgW1sgIiRUUkFOU1BPUlRFIiA9PSAiYXV0byIgfHwgIiRUUkFOU1BPUlRFIiA9PSAidGxzIiBdXTsgdGhlbgogICAgICAgIGlmIFtbICEgLWYgIiRDRVJUIiB8fCAhIC1mICIkTExBVkUiIF1dOyB0aGVuCiAgICAgICAgICAgIGVjaG8gIiIKICAgICAgICAgICAgZWNobyAtZSAiJHtBTUFSSUxMT33imqDvuI8gRmFsdGFuIGNlcnRpZmljYWRvcyBUTFMuIMK/R2VuZXJhciBhdXRvZmlybWFkb3M/IChzL04pOiAke05DfVxjIgogICAgICAgICAgICByZWFkIGdlbl90bHMKICAgICAgICAgICAgaWYgW1sgIiRnZW5fdGxzIiA9fiBeW1NzXSQgXV07IHRoZW4KICAgICAgICAgICAgICAgIGdlbmVyYXJfY2VydGlmaWNhZG9zCiAgICAgICAgICAgIGVsc2UKICAgICAgICAgICAgICAgIGVjaG8gLWUgIiR7Uk9KT33inYwgQ2VydGlmaWNhZG9zIHJlcXVlcmlkb3MgcGFyYSBtb2RvICRUUkFOU1BPUlRFJHtOQ30iCiAgICAgICAgICAgICAgICBwYXVzYTsgcmV0dXJuCiAgICAgICAgICAgIGZpCiAgICAgICAgZmkKICAgIGZpCgogICAgIyBBcGxpY2FyIHBlcm1pc29zIGNvcnJlY3RvcwogICAgY2hvd24gcm9vdDpyb290ICIkSENSX0RJUiIgLVIKICAgIGNobW9kIDcwMCAiJEhDUl9ESVIiCiAgICBjaG1vZCAreCAiJElOU1RBTExfU0NSSVBUIiAiJEJJTkFSSU8iCiAgICBbWyAtZiAiJExMQVZFIiBdXSAmJiBjaG1vZCA2MDAgIiRMTEFWRSIKCiAgICAjIEVqZWN1dGFyIGluc3RhbGFjacOzbiBvZmljaWFsCiAgICBlY2hvICIiCiAgICBsaW5lYV9zZXBhcmFkb3JhCiAgICBlY2hvIC1lICIke1ZFUkRFffCfmoAgRWplY3V0YW5kbyBpbnN0YWxhZG9yIG9maWNpYWwuLi4ke05DfSIKICAgIGVjaG8gLWUgIiR7Q1lBTn1QdWVydG86ICRQVUVSVE8gfCBNb2RvOiAkVFJBTlNQT1JURSR7TkN9IgogICAgbGluZWFfc2VwYXJhZG9yYQogICAgZWNobyAiIgoKICAgIGNkICIkSENSX0RJUiIKICAgIGlmIGNhc2l0YV9oY3JfdmVyaWZ5X2luc3RhbGxlciAmJiAiJElOU1RBTExfU0NSSVBUIiAtLXBvcnQgIiRQVUVSVE8iIC0tdHJhbnNwb3J0ICIkVFJBTlNQT1JURSI7IHRoZW4KICAgICAgICBlY2hvICIiCiAgICAgICAgZWNobyAtZSAiJHtGT05ET19WRVJERX0ke0JMQU5DT33inIUgSU5TVEFMQUNJw5NOIENPTVBMRVRBREEgQ09SUkVDVEFNRU5URSR7TkN9IgogICAgICAgIGFicmlyX3B1ZXJ0b19maXJld2FsbCAiJFBVRVJUTyIKICAgICAgICBtb3N0cmFyX2RhdG9zX2NvbmV4aW9uCiAgICBlbHNlCiAgICAgICAgZWNobyAiIgogICAgICAgIGVjaG8gLWUgIiR7Rk9ORE9fUk9KT30ke0JMQU5DT33inYwgTEEgSU5TVEFMQUNJw5NOIEZBTEzDkyR7TkN9IgogICAgICAgIGVjaG8gLWUgIiR7QU1BUklMTE99UmV2aXNhIGxvcyBlcnJvcmVzIGFycmliYSR7TkN9IgogICAgZmkKCiAgICBwYXVzYQp9CgojIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgAojIDIuIFZlciBlc3RhZG8gZGV0YWxsYWRvCiMg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSACnZlcl9lc3RhZG8oKSB7CiAgICBjbGVhcgogICAgbGluZWFfc2VwYXJhZG9yYQogICAgZWNobyAtZSAiJHtNQUdFTlRBfSR7TkVHUklUQX0gICAgICAgICAgICAgICAgICAgIPCfk4ogRVNUQURPIERFTCBTRVJWSUNJTyR7TkN9IgogICAgbGluZWFfc2VwYXJhZG9yYQogICAgZWNobyAiIgoKICAgIGNhcmdhcl9jb25maWdfYWN0dWFsCgogICAgZWNobyAtZSAiJHtCTEFOQ099ICBFc3RhZG86ICAgICAgICAkRVNUQURPX1NFUlYiCiAgICBlY2hvIC1lICIke0JMQU5DT30gIEhhYmlsaXRhZG86ICAgICRIQUJJTElUQURPIgogICAgZWNobyAtZSAiJHtCTEFOQ099ICBQdWVydG86ICAgICAgICAke0NZQU59JFBVRVJUT19BQ1Qke05DfSIKICAgIGVjaG8gLWUgIiR7QkxBTkNPfSAgVHJhbnNwb3J0ZTogICAgJHtDWUFOfSRUUkFOU1BPUlRFX0FDVCR7TkN9IgogICAgZWNobyAtZSAiJHtCTEFOQ099ICBDZXJ0aWZpY2Fkb3M6ICAkVExTX0RJU1AiCiAgICBlY2hvIC1lICIke0JMQU5DT30gIElQIFDDumJsaWNhOiAgICAke0NZQU59JElQX1BVQiR7TkN9IgogICAgZWNobyAiIgoKICAgIGlmIFtbICIkRUpFQ1VUQU5ET1NFIiA9PSAiU0kiIF1dOyB0aGVuCiAgICAgICAgZWNobyAtZSAiJHtDWUFOfeKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkCR7TkN9IgogICAgICAgIGVjaG8gLWUgIiR7QU1BUklMTE99ICDwn5OLIMOabHRpbW9zIGxvZ3M6JHtOQ30iCiAgICAgICAgZWNobyAtZSAiJHtDWUFOfeKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkCR7TkN9IgogICAgICAgIGpvdXJuYWxjdGwgLXUgIiRTRVJWSUNJTyIgLW4gMTUgLS1uby1wYWdlciAyPi9kZXYvbnVsbAogICAgICAgIGVjaG8gIiIKICAgICAgICBlY2hvIC1lICIke0NZQU594pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQJHtOQ30iCiAgICAgICAgZWNobyAtZSAiJHtBTUFSSUxMT30gIPCflIwgUHVlcnRvcyBlbiBlc2N1Y2hhOiR7TkN9IgogICAgICAgIHNzIC10bG5wIHwgZ3JlcCAtRSAiaGNyfDokUFVFUlRPX0FDVCIgMj4vZGV2L251bGwgfHwgZWNobyAiICAobmluZ3VubykiCiAgICBmaQoKICAgIHBhdXNhCn0KCiMg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSACiMgMy4gVmVyIGxvZ3MgZW4gdml2bwojIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgAp2ZXJfbG9ncygpIHsKICAgIGNsZWFyCiAgICBlY2hvIC1lICIke0FNQVJJTExPffCfk5wgTG9ncyBlbiB2aXZvIGRlIEhDUiBTZXJ2ZXIgKEN0cmwrQyBwYXJhIHNhbGlyKSR7TkN9IgogICAgZWNobyAtZSAiJHtDWUFOfeKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkCR7TkN9IgogICAgam91cm5hbGN0bCAtdSAiJFNFUlZJQ0lPIiAtZgp9CgojIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgAojIDQuIFJlaW5pY2lhciBzZXJ2aWNpbwojIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgApyZWluaWNpYXIoKSB7CiAgICBlY2hvIC1uZSAiJHtBTUFSSUxMT33wn5SEIFJlaW5pY2lhbmRvIEhDUiBTZXJ2ZXIuLi4gJHtOQ30iCiAgICBzeXN0ZW1jdGwgcmVzdGFydCAiJFNFUlZJQ0lPIiAyPi9kZXYvbnVsbAogICAgc2xlZXAgMgogICAgaWYgc3lzdGVtY3RsIGlzLWFjdGl2ZSAtLXF1aWV0ICIkU0VSVklDSU8iOyB0aGVuCiAgICAgICAgZWNobyAtZSAiJHtWRVJERX3inIUgT0ske05DfSIKICAgIGVsc2UKICAgICAgICBlY2hvIC1lICIke1JPSk994p2MIEZhbGzDsyR7TkN9IgogICAgZmkKICAgIHBhdXNhCn0KCiMg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSACiMgNS4gSW5pY2lhciAvIERldGVuZXIKIyDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAKdG9nZ2xlX3NlcnZpY2lvKCkgewogICAgY2FyZ2FyX2NvbmZpZ19hY3R1YWwKICAgIGlmIFtbICIkRUpFQ1VUQU5ET1NFIiA9PSAiU0kiIF1dOyB0aGVuCiAgICAgICAgZWNobyAtbmUgIiR7QU1BUklMTE994o+5IERldGVuaWVuZG8uLi4gJHtOQ30iCiAgICAgICAgc3lzdGVtY3RsIHN0b3AgIiRTRVJWSUNJTyIgMj4vZGV2L251bGwKICAgICAgICBlY2hvIC1lICIke1JPSk99REVURU5JRE8ke05DfSIKICAgIGVsc2UKICAgICAgICBlY2hvIC1uZSAiJHtWRVJERX3ilrYgSW5pY2lhbmRvLi4uICR7TkN9IgogICAgICAgIHN5c3RlbWN0bCBzdGFydCAiJFNFUlZJQ0lPIiAyPi9kZXYvbnVsbAogICAgICAgIHNsZWVwIDEKICAgICAgICBpZiBzeXN0ZW1jdGwgaXMtYWN0aXZlIC0tcXVpZXQgIiRTRVJWSUNJTyI7IHRoZW4KICAgICAgICAgICAgZWNobyAtZSAiJHtWRVJERX1FTiBFSkVDVUNJw5NOJHtOQ30iCiAgICAgICAgZWxzZQogICAgICAgICAgICBlY2hvIC1lICIke1JPSk99RVJST1Ike05DfSIKICAgICAgICBmaQogICAgZmkKICAgIHBhdXNhCn0KCiMg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSACiMgNi4gQ2FtYmlhciBwdWVydG8KIyDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAKY2FtYmlhcl9wdWVydG8oKSB7CiAgICBjbGVhcgogICAgY2FyZ2FyX2NvbmZpZ19hY3R1YWwKICAgIGVjaG8gLWUgIiR7QU1BUklMTE99UHVlcnRvIGFjdHVhbDogJHtDWUFOfSRQVUVSVE9fQUNUJHtOQ30iCiAgICBlY2hvIC1uZSAiJHtBTUFSSUxMT31OdWV2byBwdWVydG86ICR7TkN9IgogICAgcmVhZCBudWV2b19wdWVydG8KCiAgICBpZiAhIFtbICIkbnVldm9fcHVlcnRvIiA9fiBeWzAtOV0rJCBdXSB8fCAoKCBudWV2b19wdWVydG8gPCAxIHx8IG51ZXZvX3B1ZXJ0byA+IDY1NTM1ICkpOyB0aGVuCiAgICAgICAgZWNobyAtZSAiJHtST0pPfeKdjCBQdWVydG8gaW52w6FsaWRvJHtOQ30iCiAgICAgICAgcGF1c2E7IHJldHVybgogICAgZmkKCiAgICBjZCAiJEhDUl9ESVIiCiAgICBpZiBjYXNpdGFfaGNyX3ZlcmlmeV9pbnN0YWxsZXIgJiYgIiRJTlNUQUxMX1NDUklQVCIgLS1wb3J0ICIkbnVldm9fcHVlcnRvIiAtLXRyYW5zcG9ydCAiJFRSQU5TUE9SVEVfQUNUIjsgdGhlbgogICAgICAgIGVjaG8gLWUgIiR7VkVSREV94pyFIFB1ZXJ0byBjYW1iaWFkbyBhICRudWV2b19wdWVydG8ke05DfSIKICAgICAgICBhYnJpcl9wdWVydG9fZmlyZXdhbGwgIiRudWV2b19wdWVydG8iCiAgICBlbHNlCiAgICAgICAgZWNobyAtZSAiJHtST0pPfeKdjCBGYWxsw7MgZWwgY2FtYmlvJHtOQ30iCiAgICBmaQogICAgcGF1c2EKfQoKIyDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAKIyA3LiBDYW1iaWFyIG1vZG8gZGUgdHJhbnNwb3J0ZQojIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgApjYW1iaWFyX3RyYW5zcG9ydGUoKSB7CiAgICBjbGVhcgogICAgY2FyZ2FyX2NvbmZpZ19hY3R1YWwKICAgIGVjaG8gLWUgIiR7QU1BUklMTE99TW9kbyBhY3R1YWw6ICR7Q1lBTn0kVFJBTlNQT1JURV9BQ1Qke05DfSIKICAgIGVjaG8gIiIKICAgIGVjaG8gIiAgMSkgYXV0byAgIOKGkiBUTFMgKyBwbGFubyAocmVjb21lbmRhZG8pIgogICAgZWNobyAiICAyKSB0bHMgICAg4oaSIFNvbG8gVExTIgogICAgZWNobyAiICAzKSBwbGFpbiAg4oaSIFNvbG8gcGxhbm8iCiAgICBlY2hvICIiCiAgICBlY2hvIC1uZSAiJHtBTUFSSUxMT31FbGlnZSBudWV2byBtb2RvOiAke05DfSIKICAgIHJlYWQgbW9kbwoKICAgIGNhc2UgIiRtb2RvIiBpbgogICAgICAgIDEpIG51ZXZvPSJhdXRvIiA7OwogICAgICAgIDIpIG51ZXZvPSJ0bHMiIDs7CiAgICAgICAgMykgbnVldm89InBsYWluIiA7OwogICAgICAgICopIGVjaG8gLWUgIiR7Uk9KT33inYwgSW52w6FsaWRvJHtOQ30iOyBwYXVzYTsgcmV0dXJuIDs7CiAgICBlc2FjCgogICAgaWYgW1sgIiRudWV2byIgPT0gImF1dG8iIHx8ICIkbnVldm8iID09ICJ0bHMiIF1dICYmIFtbICEgLWYgIiRDRVJUIiB8fCAhIC1mICIkTExBVkUiIF1dOyB0aGVuCiAgICAgICAgZWNobyAtZSAiJHtBTUFSSUxMT33imqDvuI8gRmFsdGFuIGNlcnRpZmljYWRvcy4gwr9HZW5lcmFyPyAocy9OKTogJHtOQ31cYyIKICAgICAgICByZWFkIHIKICAgICAgICBbWyAiJHIiID1+IF5bU3NdJCBdXSAmJiBnZW5lcmFyX2NlcnRpZmljYWRvcyB8fCB7IHBhdXNhOyByZXR1cm47IH0KICAgIGZpCgogICAgY2QgIiRIQ1JfRElSIgogICAgaWYgY2FzaXRhX2hjcl92ZXJpZnlfaW5zdGFsbGVyICYmICIkSU5TVEFMTF9TQ1JJUFQiIC0tcG9ydCAiJFBVRVJUT19BQ1QiIC0tdHJhbnNwb3J0ICIkbnVldm8iOyB0aGVuCiAgICAgICAgZWNobyAtZSAiJHtWRVJERX3inIUgTW9kbyBjYW1iaWFkbyBhOiAkbnVldm8ke05DfSIKICAgIGVsc2UKICAgICAgICBlY2hvIC1lICIke1JPSk994p2MIEZhbGzDsyR7TkN9IgogICAgZmkKICAgIHBhdXNhCn0KCiMg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSACiMgOC4gR2VuZXJhciBjZXJ0aWZpY2Fkb3MgVExTCiMg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSACmdlbmVyYXJfY2VydGlmaWNhZG9zKCkgewogICAgZWNobyAiIgogICAgZWNobyAtZSAiJHtBTUFSSUxMT33wn5SQIEdlbmVyYW5kbyBjZXJ0aWZpY2Fkb3MgVExTIGF1dG9maXJtYWRvcy4uLiR7TkN9IgogICAgCiAgICBvcGVuc3NsIHJlcSAteDUwOSAtbmV3a2V5IHJzYToyMDQ4IC1ub2RlcyBcCiAgICAgICAgLWtleW91dCAiJExMQVZFIiAtb3V0ICIkQ0VSVCIgXAogICAgICAgIC1kYXlzIDM2NTAgLXN1YmogIi9DPU1YL1NUPVNpbmFsb2EvTD1DdWxpYWNhbi9PPUhDUlNlcnZlci9DTj1oY3IubG9jYWwiICY+L2Rldi9udWxsCiAgICAKICAgIGNob3duIHJvb3Q6cm9vdCAiJENFUlQiICIkTExBVkUiCiAgICBjaG1vZCA2MDAgIiRMTEFWRSIKICAgIGNobW9kIDY0NCAiJENFUlQiCiAgICAKICAgIGVjaG8gLWUgIiR7VkVSREV94pyFIENlcnRpZmljYWRvcyBnZW5lcmFkb3M6JHtOQ30iCiAgICBlY2hvIC1lICIgICAkQ0VSVCIKICAgIGVjaG8gLWUgIiAgICRMTEFWRSIKICAgIHNsZWVwIDEKfQoKIyDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAKIyA5LiBBYnJpciBwdWVydG9zIGVuIGZpcmV3YWxsCiMg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSACmFicmlyX3B1ZXJ0b19maXJld2FsbCgpIHsKICAgIGxvY2FsIHB1ZXJ0bz0iJHsxOi0kUFVFUlRPX0FDVH0iCiAgICBlY2hvICIiCiAgICBlY2hvIC1lICIke0FNQVJJTExPffCflKUgQWJyaWVuZG8gcHVlcnRvICRwdWVydG8gZW4gZmlyZXdhbGwuLi4ke05DfSIKICAgIAogICAgaWYgY29tbWFuZCAtdiB1ZncgJj4vZGV2L251bGw7IHRoZW4KICAgICAgICB1ZncgYWxsb3cgIiRwdWVydG8vdGNwIiBjb21tZW50ICJIQ1IgU2VydmVyIiAmPi9kZXYvbnVsbAogICAgICAgIHVmdyByZWxvYWQgJj4vZGV2L251bGwKICAgICAgICBlY2hvIC1lICIke1ZFUkRFfeKchSBVRlc6IFB1ZXJ0byAkcHVlcnRvIGFiaWVydG8ke05DfSIKICAgIGZpCiAgICAKICAgICMgaXB0YWJsZXMgcG9yIHNpIGFjYXNvCiAgICBpcHRhYmxlcyAtQyBJTlBVVCAtcCB0Y3AgLS1kcG9ydCAiJHB1ZXJ0byIgLWogQUNDRVBUIDI+L2Rldi9udWxsIHx8IFwKICAgIGlwdGFibGVzIC1BIElOUFVUIC1wIHRjcCAtLWRwb3J0ICIkcHVlcnRvIiAtaiBBQ0NFUFQgMj4vZGV2L251bGwKICAgIAogICAgZWNobyAtZSAiJHtBTUFSSUxMT33imqDvuI8gUmVjdWVyZGEgYWJyaXIgZWwgcHVlcnRvICRwdWVydG8gVENQIHRhbWJpw6luIGVuIGVsIHBhbmVsIGRlIHR1IHByb3ZlZWRvciAoT3JhY2xlLCBBV1MsIGV0Yy4pJHtOQ30iCn0KCm1lbnVfZmlyZXdhbGwoKSB7CiAgICBjYXJnYXJfY29uZmlnX2FjdHVhbAogICAgYWJyaXJfcHVlcnRvX2ZpcmV3YWxsICIkUFVFUlRPX0FDVCIKICAgIHBhdXNhCn0KCiMg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSACiMgMTAuIE1vc3RyYXIgZGF0b3MgcGFyYSBIVFRQIEN1c3RvbQojIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgAptb3N0cmFyX2RhdG9zX2NvbmV4aW9uKCkgewogICAgY2FyZ2FyX2NvbmZpZ19hY3R1YWwKICAgIGNsZWFyCiAgICBtc2cgLXRpdAogICAgbGluZWFfc2VwYXJhZG9yYQogICAgZWNobyAtZSAiJHtNQUdFTlRBfSR7TkVHUklUQX0gICAgICAgICAgICAgICAgICAgIPCfk7EgREFUT1MgUEFSQSBIVFRQIENVU1RPTSR7TkN9IgogICAgbGluZWFfc2VwYXJhZG9yYQogICAgZWNobyAiIgogICAgZWNobyAtZSAiJHtCTEFOQ099ICBJUCBQw7pibGljYTogICAgJHtDWUFOfSRJUF9QVUIke05DfSIKICAgIGVjaG8gLWUgIiR7QkxBTkNPfSAgUHVlcnRvIEhDUjogICAgJHtDWUFOfSRQVUVSVE9fQUNUJHtOQ30iCiAgICBlY2hvIC1lICIke0JMQU5DT30gIFRyYW5zcG9ydGU6ICAgICR7Q1lBTn0kVFJBTlNQT1JURV9BQ1Qke05DfSIKICAgIGVjaG8gIiIKICAgIGVjaG8gLWUgIiR7QU1BUklMTE994pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQJHtOQ30iCiAgICBlY2hvIC1lICIke0NZQU59ICDwn5SnIFNTSCBTZXR0aW5nczoke05DfSIKICAgIGVjaG8gLWUgIiAgICAgSG9zdDogICAgICAgICRJUF9QVUIiCiAgICBlY2hvIC1lICIgICAgIFB1ZXJ0byBTU0g6ICAyMiIKICAgIGVjaG8gLWUgIiAgICAgVXN1YXJpbzogICAgIHJvb3QgKG8gdHUgdXN1YXJpbykiCiAgICBlY2hvICIiCiAgICBlY2hvIC1lICIke0NZQU59ICDwn5SEIFByb3h5IFNldHRpbmdzOiR7TkN9IgogICAgZWNobyAtZSAiICAgICBQcm94eSBUeXBlOiAgSFRUUCIKICAgIGVjaG8gLWUgIiAgICAgUHJveHkgSG9zdDogICRJUF9QVUIiCiAgICBlY2hvIC1lICIgICAgIFByb3h5IFBvcnQ6ICAkUFVFUlRPX0FDVCIKICAgIGVjaG8gLWUgIiAgICAgUHJveHkgQXV0aDogIOKdjCBERVNBQ1RJVkFETyIKICAgIGVjaG8gIiIKICAgIGVjaG8gLWUgIiR7Q1lBTn0gIOKame+4jyBUcmFuc3BvcnRlIEhDUjoke05DfSIKICAgIGVjaG8gLWUgIiAgICAgQWN0aXZhcjogICAgIOKchSBTSSIKICAgIGVjaG8gLWUgIiAgICAgUHVlcnRvIEhDUjogICRQVUVSVE9fQUNUIgogICAgZWNobyAiIgogICAgZWNobyAtZSAiJHtDWUFOfSAg8J+TiyBQYXlsb2FkOiR7TkN9IgogICAgZWNobyAtZSAiICAgICAke0JMQU5DT31DT05ORUNUIFtob3N0X3BvcnRdIEhUVFAvMS4xW2NybGZdSG9zdDogW2hvc3RfcG9ydF1bY3JsZl1bY3JsZl0ke05DfSIKICAgIGVjaG8gIiIKICAgIGVjaG8gLWUgIiR7QU1BUklMTE994pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQJHtOQ30iCiAgICBlY2hvIC1lICIke1JPSk99ICDimqDvuI8gQWJyZSBlbCBwdWVydG8gJFBVRVJUT19BQ1QgVENQIGVuIGVsIHBhbmVsIGRlIHR1IHByb3ZlZWRvciBjbG91ZCR7TkN9IgogICAgcGF1c2EKfQoKIyDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAKIyAxMS4gRGVzaW5zdGFsYXIKIyDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAKZGVzaW5zdGFsYXIoKSB7CiAgICBjbGVhcgogICAgZWNobyAtZSAiJHtST0pPfSR7TkVHUklUQX3imqDvuI8gQURWRVJURU5DSUE6IEVzdG8gZGV0ZW5kcsOhIHkgZWxpbWluYXLDoSBlbCBzZXJ2aWNpbyBIQ1IgU2VydmVyJHtOQ30iCiAgICBlY2hvICIiCiAgICBlY2hvIC1uZSAiJHtBTUFSSUxMT33Cv0NvbmZpcm1hciBkZXNpbnN0YWxhY2nDs24/IChzL04pOiAke05DfSIKICAgIHJlYWQgcmVzcAogICAgCiAgICBpZiBbWyAiJHJlc3AiID1+IF5bU3NdJCBdXTsgdGhlbgogICAgICAgIGNkICIkSENSX0RJUiIKICAgICAgICBpZiBbWyAtZiAiJElOU1RBTExfU0NSSVBUIiBdXTsgdGhlbgogICAgICAgICAgICBjYXNpdGFfaGNyX3ZlcmlmeV9pbnN0YWxsZXIgfHwgewogICAgICAgICAgICAgICAgZWNobyAiRVJST1I6IEludGVncmlkYWQgZGVsIGluc3RhbGFkb3IgSENSIGluY29ycmVjdGEuIgogICAgICAgICAgICAgICAgcmV0dXJuIDEKICAgICAgICAgICAgfQogICAgICAgICAgICAiJElOU1RBTExfU0NSSVBUIiAtLXVuaW5zdGFsbAogICAgICAgIGVsc2UKICAgICAgICAgICAgc3lzdGVtY3RsIGRpc2FibGUgLS1ub3cgIiRTRVJWSUNJTyIgMj4vZGV2L251bGwKICAgICAgICAgICAgcm0gLWYgIi9ldGMvc3lzdGVtZC9zeXN0ZW0vJHtTRVJWSUNJT30uc2VydmljZSIKICAgICAgICAgICAgc3lzdGVtY3RsIGRhZW1vbi1yZWxvYWQKICAgICAgICBmaQogICAgICAgIGVjaG8gLWUgIiR7VkVSREV94pyFIERlc2luc3RhbGFkbyR7TkN9IgogICAgZWxzZQogICAgICAgIGVjaG8gLWUgIiR7QU1BUklMTE99Q2FuY2VsYWRvJHtOQ30iCiAgICBmaQogICAgcGF1c2EKfQoKIyDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAKIyAwLiBTYWxpcgojIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgApzYWxpcigpIHsKICAgIGNsZWFyCiAgICBlY2hvIC1lICIke1ZFUkRFffCfkYsgwqFIYXN0YSBsdWVnbyEke05DfSIKICAgIGV4aXQgMAp9Cgp2ZXJpZmljYXJfY3JzZXJ2ZXIoKSB7CiAgICBsb2NhbCBTRVJWSUNJTz0iaGNyLXNlcnZlciIKICAgIGxvY2FsIFBVRVJUTz0iIgogICAgbG9jYWwgRVNUQURPPSIiCiAgICBsb2NhbCBQVUVSVE9fQUJJRVJUTz1mYWxzZQoKICAgICMg4pSA4pSAIFBhc28gMTogVmVyaWZpY2FyIGVzdGFkbyBkZWwgc2VydmljaW8g4pSA4pSACiAgICBpZiBzeXN0ZW1jdGwgaXMtYWN0aXZlIC0tcXVpZXQgIiRTRVJWSUNJTyIgMj4vZGV2L251bGw7IHRoZW4KICAgICAgICBFU1RBRE89IiR7VkVSREV94pyFIEFDVElWTyR7TkN9IgogICAgZWxzZQogICAgICAgIEVTVEFETz0iJHtST0pPfeKdjCBERVRFTklETyR7TkN9IgogICAgICAgIGVjaG8gLWUgIvCfk6YgU2VydmljaW86ICRFU1RBRE8iCiAgICAgICAgcmV0dXJuIDEKICAgIGZpCgogICAgIyDilIDilIAgUGFzbyAyOiBEZXRlY3RhciBwdWVydG8gYXV0b23DoXRpY2FtZW50ZSDilIDilIAKICAgICMgTcOpdG9kbyBBOiBFeHRyYWVyIGRlbCBjb21hbmRvIEV4ZWNTdGFydCBkZSBzeXN0ZW1kCiAgICBQVUVSVE89JChzeXN0ZW1jdGwgc2hvdyAtcCBFeGVjU3RhcnQgLS12YWx1ZSAiJFNFUlZJQ0lPIiAyPi9kZXYvbnVsbCB8IFwKICAgICAgICAgICAgIGdyZXAgLW9QICcoPzw9LS1saXN0ZW4gOilcZCsnIHwgaGVhZCAtMSkKCiAgICAjIE3DqXRvZG8gQjogU2kgZmFsbGEsIGJ1c2NhciBlbiBzcyBwb3Igbm9tYnJlIGRlbCBwcm9jZXNvCiAgICBpZiBbWyAteiAiJFBVRVJUTyIgXV07IHRoZW4KICAgICAgICBQVUVSVE89JChzcyAtdGxucCAyPi9kZXYvbnVsbCB8IGdyZXAgIiRTRVJWSUNJTyIgfCBncmVwIC1vUCAnOlxLXGQrJyB8IGhlYWQgLTEpCiAgICBmaQoKICAgICMgTcOpdG9kbyBDOiDDmmx0aW1vIHJlY3Vyc28sIGJ1c2NhciBwdWVydG9zIGVzY3VjaGFuZG8geSBmaWx0cmFyCiAgICBpZiBbWyAteiAiJFBVRVJUTyIgXV07IHRoZW4KICAgICAgICBQVUVSVE89JChzcyAtdGxucCAyPi9kZXYvbnVsbCB8IGdyZXAgLWkgImNyLSIgfCBncmVwIC1vUCAnOlxLXGQrJyB8IGhlYWQgLTEpCiAgICBmaQoKICAgICMg4pSA4pSAIFBhc28gMzogVmVyaWZpY2FyIHNpIGVsIHB1ZXJ0byBlc3TDoSBhYmllcnRvL2VzY3VjaGFuZG8g4pSA4pSACiAgICBpZiBbWyAtbiAiJFBVRVJUTyIgXV07IHRoZW4KICAgICAgICBpZiBzcyAtdGxucCAyPi9kZXYvbnVsbCB8IGdyZXAgLXEgIjoke1BVRVJUT30gIjsgdGhlbgogICAgICAgICAgICBQVUVSVE9fQUJJRVJUTz10cnVlCiAgICAgICAgZmkKICAgIGZpCgogICAgIyDilIDilIAgUGFzbyA0OiBNb3N0cmFyIHJlc3VsdGFkb3Mg4pSA4pSACiAgICBlY2hvIC1lICLwn5OmIFNlcnZpY2lvOiAkRVNUQURPIgogICAgCiAgICBpZiBbWyAtbiAiJFBVRVJUTyIgXV07IHRoZW4KICAgICAgICBpZiAkUFVFUlRPX0FCSUVSVE87IHRoZW4KICAgICAgICAgICAgZWNobyAtZSAi8J+UjCBQdWVydG86ICAgJHtDWUFOfSRQVUVSVE8ke05DfSAke1ZFUkRFfeKchSBBQklFUlRPIFkgRVNDVUNIQU5ETyR7TkN9IgogICAgICAgICAgICAKICAgICAgICAgICAgIyBQcnVlYmEgZGUgY29uZXhpw7NuIGxvY2FsIGFkaWNpb25hbAogICAgICAgICAgICBpZiB0aW1lb3V0IDIgYmFzaCAtYyAiZWNobyA+IC9kZXYvdGNwLzEyNy4wLjAuMS8ke1BVRVJUT30iIDI+L2Rldi9udWxsOyB0aGVuCiAgICAgICAgICAgICAgICBlY2hvIC1lICLwn5SXIFBydWViYTogICAke1ZFUkRFfeKchSBDT05FWEnDk04gTE9DQUwgT0ske05DfSIKICAgICAgICAgICAgZmkKICAgICAgICBlbHNlCiAgICAgICAgICAgIGVjaG8gLWUgIvCflIwgUHVlcnRvOiAgICR7Q1lBTn0kUFVFUlRPJHtOQ30gJHtST0pPfeKdjCBDT05GSUdVUkFETyBQRVJPIE5PIEVTQ1VDSEFORE8ke05DfSIKICAgICAgICBmaQogICAgZWxzZQogICAgICAgIGVjaG8gLWUgIvCflIwgUHVlcnRvOiAgICR7QU1BUklMTE994pqg77iPIE5PIERFVEVDVEFETyR7TkN9IgogICAgICAgIGVjaG8gLWUgIiR7QU1BUklMTE99ICAgRWwgc2VydmljaW8gY29ycmUgcGVybyBubyBzZSBwdWRvIGlkZW50aWZpY2FyIGVsIHB1ZXJ0byR7TkN9IgogICAgZmkKCiAgICAjIEPDs2RpZ28gZGUgcmV0b3JubzogMCA9IHRvZG8gYmllbiwgMSA9IGZhbGxvCiAgICBpZiBbWyAiJEVTVEFETyIgPT0gKiJBQ1RJVk8iKiBdXSAmJiAkUFVFUlRPX0FCSUVSVE87IHRoZW4KICAgICAgICByZXR1cm4gMAogICAgZWxzZQogICAgICAgIHJldHVybiAxCiAgICBmaQp9CgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQojIE1FTsOaIFBSSU5DSVBBTAojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQptb3N0cmFyX21lbnUoKSB7CiAgICBjYXJnYXJfY29uZmlnX2FjdHVhbAogICAgY2xlYXIKICAgIyBtc2cgLXRpdAogICAgI2VjaG8gIiIKdmVyc2lvbj0kKGNhdCAvZXRjL3ZlcnNpbl9zY3JpcHQpCiAgICBsaW5lYV9zZXBhcmFkb3JhCiAgICBlY2hvIC1lICIke01BR0VOVEF9JHtORUdSSVRBfSAgICAgICAgICAg4pWU4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWXJHtOQ30iCiAgICBlY2hvIC1lICIke01BR0VOVEF9JHtORUdSSVRBfSAgICAgICAgICAg4pWRICAgICBIQ1IgU0VSVkVSIMK3IExBQ0FTSVRBTVggViR7dmVyc2lvbn0gICAgICAgIOKVkSR7TkN9IgogICAgZWNobyAtZSAiJHtNQUdFTlRBfSR7TkVHUklUQX0gICAgICAgICAgIOKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVnSR7TkN9IgogICAgbGluZWFfc2VwYXJhZG9yYQogICAgZWNobyAtZSAiICAke0JMQU5DT31Fc3RhZG86JHtOQ30gJEVTVEFET19TRVJWICAgICR7QkxBTkNPfVB1ZXJ0bzoke05DfSAke0NZQU59JFBVRVJUT19BQ1Qke05DfSAgICAke0JMQU5DT31Nb2RvOiR7TkN9ICR7Q1lBTn0kVFJBTlNQT1JURV9BQ1Qke05DfSIKICAgIGVjaG8gLWUgIiAgJHtCTEFOQ099SVA6JHtOQ30gJHtDWUFOfSRJUF9QVUIke05DfSAgICAke0JMQU5DT31UTFM6JHtOQ30gJFRMU19ESVNQIgogICMgIHZlcmlmaWNhcl9jcnNlcnZlcgogICAgZWNobyAtZSAiJHtBTUFSSUxMT33ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgSU5TVEFMQUNJw5NOIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCR7TkN9IgogICAgZWNobyAtZSAiICAke0NZQU59WzFdJHtOQ30g8J+TpiAke1ZFUkRFfUluc3RhbGFyIC8gUmUtaW5zdGFsYXIgSENSIFNlcnZlciIKICAgIGVjaG8gLWUgIiR7QU1BUklMTE994pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAIEdFU1RJw5NOIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCR7TkN9IgogICAgZWNobyAtZSAiICAke0NZQU59WzJdJHtOQ30g8J+TiiAke0JMQU5DT31WZXIgZXN0YWRvIGRldGFsbGFkbyIKICAgIGVjaG8gLWUgIiAgJHtDWUFOfVszXSR7TkN9IPCfk5wgJHtCTEFOQ099VmVyIGxvZ3MgZW4gdml2byIKICAgIGVjaG8gLWUgIiAgJHtDWUFOfVs0XSR7TkN9IPCflIQgJHtBTUFSSUxMT31SZWluaWNpYXIgc2VydmljaW8iCiAgICBlY2hvIC1lICIgICR7Q1lBTn1bNV0ke05DfSDij6/vuI8gJHtCTEFOQ099SW5pY2lhciAvIERldGVuZXIgJEVTVEFET19TRVJWJHtOQ30iCiAgICBlY2hvIC1lICIke0FNQVJJTExPfeKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCBDT05GSUdVUkFDScOTTiDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAke05DfSIKICAgIGVjaG8gLWUgIiAgJHtDWUFOfVs2XSR7TkN9IPCflIwgJHtBTUFSSUxMT31DYW1iaWFyIHB1ZXJ0byIKICAgIGVjaG8gLWUgIiAgJHtDWUFOfVs3XSR7TkN9IPCflJAgJHtCTEFOQ099Q2FtYmlhciBtb2RvIGRlIHRyYW5zcG9ydGUiCiAgICBlY2hvIC1lICIgICR7Q1lBTn1bOF0ke05DfSDwn5OcICR7QkxBTkNPfUdlbmVyYXIgY2VydGlmaWNhZG9zIFRMUyIKICAgIGVjaG8gLWUgIiAgJHtDWUFOfVs5XSR7TkN9IPCflKUgJHtCTEFOQ099QWJyaXIgcHVlcnRvcyBlbiBmaXJld2FsbCIKICAgIGVjaG8gLWUgIiR7QU1BUklMTE994pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAIFVUSUxJREFERVMg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAJHtOQ30iCiAgICBlY2hvIC1lICIgICR7Q1lBTn1bMTBdJHtOQ30g8J+TsSR7QkxBTkNPfU1vc3RyYXIgZGF0b3MgcGFyYSBIVFRQIEN1c3RvbSIKICAgIGVjaG8gLWUgIiAgJHtDWUFOfVsxMV0ke05DfSDwn5eR77iPICR7Uk9KT31EZXNpbnN0YWxhciBjb21wbGV0YW1lbnRlIgogICAgCiAgICBlY2hvIC1lICIke0FNQVJJTExPfeKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCR7TkN9IgogICAgZWNobyAtZSAiICAke0NZQU59WzBdJHtOQ30g8J+aqiAke0JMQU5DT31WT0xWRVIgfCBTQUxJUiIKICAgIGxpbmVhX3NlcGFyYWRvcmEKICAgIGVjaG8gLW5lICIke0FNQVJJTExPfVNlbGVjY2lvbmEgdW5hIG9wY2nDs246ICR7TkN9Igp9CgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQojIEJVQ0xFIFBSSU5DSVBBTAojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQptYWluKCkgewogICAgdmVyaWZpY2FyX3Jvb3QKCiAgICAjIENyZWFyIGRpcmVjdG9yaW8gc2kgbm8gZXhpc3RlCiAgICBta2RpciAtcCAiJEhDUl9ESVIiCgogICAgd2hpbGUgdHJ1ZTsgZG8KICAgICAgICBtb3N0cmFyX21lbnUKICAgICAgICByZWFkIG9wY2lvbgoKICAgICAgICBjYXNlICIkb3BjaW9uIiBpbgogICAgICAgICAgICAxKSAgaW5zdGFsYXJfaGNyIDs7CiAgICAgICAgICAgIDIpICB2ZXJfZXN0YWRvIDs7CiAgICAgICAgICAgIDMpICB2ZXJfbG9ncyA7OwogICAgICAgICAgICA0KSAgcmVpbmljaWFyIDs7CiAgICAgICAgICAgIDUpICB0b2dnbGVfc2VydmljaW8gOzsKICAgICAgICAgICAgNikgIGNhbWJpYXJfcHVlcnRvIDs7CiAgICAgICAgICAgIDcpICBjYW1iaWFyX3RyYW5zcG9ydGUgOzsKICAgICAgICAgICAgOCkgIGdlbmVyYXJfY2VydGlmaWNhZG9zOyBwYXVzYSA7OwogICAgICAgICAgICA5KSAgbWVudV9maXJld2FsbCA7OwogICAgICAgICAgICAxMCkgbW9zdHJhcl9kYXRvc19jb25leGlvbiA7OwogICAgICAgICAgICAxMSkgZGVzaW5zdGFsYXIgOzsKICAgICAgICAgICAgMCkgIHJldHVybiAwOzsKICAgICAgICAgICAgMDApIHNhbGlyIDs7CiAgICAgICAgICAgICopICBlY2hvIC1lICIke1JPSk994p2MIE9wY2nDs24gaW52w6FsaWRhJHtOQ30iOyBzbGVlcCAxIDs7CiAgICAgICAgZXNhYwogICAgZG9uZQp9CgojIEVqZWN1dGFyCm1haW4K' | base64 -d > "$t/HCR.sh" || exit 1
    printf '%s  %s\n' '8bb044878ca220789366e9134491e9b5dc931e145b7dc4ce1b57c51acf5f01cf' "$t/HCR.sh" | sha256sum --quiet -c - || exit 1
    bash -n "$t/HCR.sh" || exit 1

    printf '%s' 'IyEvYmluL2Jhc2gKI0BsYWNhc2l0YW14CiMgQkhUVFAgTUFOQUdFUiAyLjAKIyBJbnN0YWxhZG9yIHkgYWRtaW5pc3RyYWRvciBkZSBCSFRUUAojIERlYmlhbiAxMCsgLyBVYnVudHUgMjArCiMgQU1ENjQgLyBBUk02NAojCgpzZXQgLW8gcGlwZWZhaWwKCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CiMgQ09ORklHVVJBQ0lPTgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQoKVkVSU0lPTj0iMi4wIgoKUkVQTz0iaHR0cHM6Ly9naXRodWIuY29tL2xhY2FzaXRhbXgvQ29yZVNTSC5naXQiCkJSQU5DSD0ibWFpbiIKClNPVVJDRT0iL29wdC9Db3JlU1NIIgpCSU5BUlk9Ii91c3IvbG9jYWwvYmluL2JodHRwLXNlcnZlciIKTUFOQUdFUj0iL3Vzci9sb2NhbC9iaW4vYmh0dHAtbWFuYWdlciIKCkNPTkZJRz0iL2V0Yy9kZWZhdWx0L2JodHRwLXNlcnZlciIKU0VSVklDRT0iL2V0Yy9zeXN0ZW1kL3N5c3RlbS9iaHR0cC1zZXJ2ZXIuc2VydmljZSIKCkdPX1ZFUlNJT049IjEuMjUuNCIKCkRFRkFVTFRfTElTVEVOPSIwLjAuMC4wOjgwODEiCkRFRkFVTFRfVEFSR0VUPSIxMjcuMC4wLjE6MjIiCgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQojIENPTE9SRVMKIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KClJFRD0nXDAzM1sxOzMxbScKR1JFRU49J1wwMzNbMTszMm0nCllFTExPVz0nXDAzM1sxOzMzbScKQkxVRT0nXDAzM1sxOzM0bScKQ1lBTj0nXDAzM1sxOzM2bScKV0hJVEU9J1wwMzNbMTszN20nClJFU0VUPSdcMDMzWzBtJwptc2d4ICgpIHsKCiAgdjIyPSQoY2F0IC9ldGMvdmVyc2luX3NjcmlwdCkKdmVzYW9TQ1Q9IlwwMzNbMTszN21WZXJzaW9uIFwwMzNbMTszMm0kdjIyXDAzM1sxOzMxbV0iIApCUkFOPSdcMDMzWzE7MzdtJyAmJiBST0pPPSdcZVs5MW0nICYmIFZFUk1FTEhPPSdcZVs5MW0nICYmIFZFUkRFPSdcZVs5Mm0nICYmIEFNQVJFTE89J1xlWzkzbScKQVpVTD0nXGVbOTRtJyAmJiBNQUdFTlRBPSdcZVs5NW0nICYmIE1BRz0nXDAzM1sxOzk2bScgJiZORUdSSVRPPSdcZVsxbScgJiYgU0VNQ09SPSdcZVswbScKIGNhc2UgJDEgaW4KICAtbmUpY29yPSIke1ZFUk1FTEhPfSR7TkVHUklUT30iICYmIGVjaG8gLW5lICIke2Nvcn0kezJ9JHtTRU1DT1J9Ijs7CiAgICAtbmF6dSkgY29yPSIke1JPSk99JHtORUdSSVRPfSIgJiYgZWNobyAtbmUgIiR7Y29yfSR7Mn0ke1NFTUNPUn0iOzsKICAgIC1udmVyZCljb3I9IiR7VkVSREV9JHtORUdSSVRPfSIgJiYgZWNobyAtbmUgIiR7Y29yfSR7Mn0ke1NFTUNPUn0iOzsKICAgIC1uYW1hKSBjb3I9IiR7QU1BUkVMT30ke05FR1JJVE99IiAmJiBlY2hvIC1uZSAiJHtjb3J9JHsyfSR7U0VNQ09SfSI7OwogIC1hbWEpY29yPSIke0FNQVJFTE99JHtORUdSSVRPfSIgJiYgZWNobyAtZSAiJHtjb3J9JHsyfSR7U0VNQ09SfSI7OwogICItdmVybSJ8Ii12ZXJtMiIpY29yPSIke0FNQVJFTE99JHtORUdSSVRPfSR7VkVSTUVMSE99IiAmJiBlY2hvIC1lICIke2Nvcn0kezJ9JHtTRU1DT1J9Ijs7CiAgCiAgLWF6dSljb3I9IiR7QlJBTn0ke05FR1JJVE99IiAmJiBlY2hvIC1lICIke2Nvcn0kezJ9JHtTRU1DT1J9Ijs7CiAgLXZlcmQpY29yPSIke1ZFUkRFfSR7TkVHUklUT30iICYmIGVjaG8gLWUgIiR7Y29yfSR7Mn0ke1NFTUNPUn0iOzsKICAtYnJhKWNvcj0iJHtCUkFOfSIgJiYgZWNobyAtbmUgIiR7Y29yfSR7Mn0ke1NFTUNPUn0iOzsKICAtdGl0KWVjaG8gLWUgIlxlWzkxbeKJquKUgeKUgeKUgOKUgeKUgeKUgOKUgeKUgOKUgeKUgOKUgeKUgOKUgeKUgOKUgeKUgeKUgOKUgeKUgeKUgOKUgeKUgOKUgeKUgOKXiOKUgOKUgeKUgeKUgOKUgeKUgOKUgeKUgOKUgeKUgOKUgeKUgeKUgOKUgeKUgOKUgeKUgeKUgOKUgeKUgOKUgeKUgeKUgOKUgeKJqyBcZVswbVxuICBcZVsyOzk3bVxlWzM7OTNt4p2v4p2v4p2v4p2v4p2v4p2vIOqcseG0hMqAyarhtKnhtJsg4bSN4bSP4bSFIMqf4bSA4bSE4bSA6pyxyarhtJvhtIDhtI14IOKdruKdruKdruKdruKdruKdrlwwMzNbMG0gXDAzM1sxOzMxbVtcMDMzWzE7MzJtJHZlc2FvU0NUXG5cZVs5MW3iiarilIHilIHilIDilIHilIDilIHilIHilIHilIDilIHilIDilIHilIDilIHilIDilIHilIDilIHilIHilIDilIHilIDilIHilIDil4jilIDilIHilIDilIHilIDilIHilIDilIHilIDilIHilIHilIHilIDilIHilIDilIHilIDilIHilIHilIHilIDilIHilIDilIHiiasgICBcZVswbSIgJiYgZWNobyAtZSAiJHtTRU1DT1J9JHtjb3J9JHtTRU1DT1J9Ijs7CiAgIi1iYXIyInwiLWJhciIpY29yPSIke1ZFUk1FTEhPfeKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlOKAlCIgJiYgZWNobyAtZSAiJHtTRU1DT1J9JHtjb3J9JHtTRU1DT1J9Ijs7CiBlc2FjCn0KIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KIyBGVU5DSU9ORVMgVklTVUFMRVMKIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KCm1zZygpIHsKICAgIGVjaG8gLWUgIiR7Q1lBTn1bQkhUVFBdJHtSRVNFVH0gJCoiCn0KCm9rKCkgewogICAgZWNobyAtZSAiJHtHUkVFTn1bT0tdJHtSRVNFVH0gJCoiCn0KCndhcm4oKSB7CiAgICBlY2hvIC1lICIke1lFTExPV31bQVZJU09dJHtSRVNFVH0gJCoiCn0KCmVycigpIHsKICAgIGVjaG8gLWUgIiR7UkVEfVtFUlJPUl0ke1JFU0VUfSAkKiIgPiYyCn0KCnBhdXNlKCkgewogICAgZWNobwogICAgcmVhZCAtcnAgIlByZXNpb25hIEVOVEVSIHBhcmEgY29udGludWFyLi4uIgp9Cgptb3N0cmFyX3B1ZXJ0bygpIHsKCiAgICBsb2NhbCBsaXN0ZW49IiIKICAgIGxvY2FsIHB1ZXJ0bz0iIgogICAgbG9jYWwgZXN0YWRvPSJERVRFTklETyIKCiAgICBpZiBbWyAtZiAiJENPTkZJRyIgXV07IHRoZW4KICAgICAgICBsaXN0ZW49JChhd2sgLUY9ICcKICAgICAgICAgICAgJDEgPT0gIkJIVFRQX0xJU1RFTiIgewogICAgICAgICAgICAgICAgZ3N1YigvIi8sICIiLCAkMikKICAgICAgICAgICAgICAgIHByaW50ICQyCiAgICAgICAgICAgICAgICBleGl0CiAgICAgICAgICAgIH0KICAgICAgICAnICIkQ09ORklHIikKICAgIGZpCgogICAgW1sgLXogIiRsaXN0ZW4iIF1dICYmIGxpc3Rlbj0iMC4wLjAuMDo4MDgxIgoKICAgIHB1ZXJ0bz0iJHtsaXN0ZW4jIyo6fSIKCiAgICBpZiBzeXN0ZW1jdGwgaXMtYWN0aXZlIC0tcXVpZXQgYmh0dHAtc2VydmVyOyB0aGVuCgogICAgICAgIGlmIHNzIC1IIC1sbnQgInNwb3J0ID0gOiRwdWVydG8iIDI+L2Rldi9udWxsIHwgZ3JlcCAtcSAuOyB0aGVuCiAgICAgICAgICAgIGVzdGFkbz0iRU4gRVNDVUNIQSIKICAgICAgICBlbHNlCiAgICAgICAgICAgIGVzdGFkbz0iQUNUSVZPLCBTSU4gRVNDVUNIQSIKICAgICAgICBmaQoKICAgIGZpCgogICAgZWNobyAtZSAiCSAgJHtHUkVFTn0gUFVFUlRPIENPTkZJR1VSQURPOiAke1lFTExPV30ke3B1ZXJ0b30ke1JFU0VUfSIKICAgIGVjaG8gLWUgIgkgICR7R1JFRU59IERJUkVDQ0lPTjogJHtZRUxMT1d9JHtsaXN0ZW59JHtSRVNFVH0iCiAgICBtc2d4IC1iYXIgCn0KaGVhZGVyKCkgewppZiBzeXN0ZW1jdGwgaXMtYWN0aXZlIC0tcXVpZXQgYmh0dHAtc2VydmVyOyB0aGVuCiAgICAgICAgd2FzX2FjPSJcZVsxOzkybVtPTl0iCiAgICBlbHNlCiAgICB3YXNfYWM9IlxlWzE7OTFtW09GRl0iCiAgICBmaQogICAgY2xlYXIKICAgIG1zZ3ggLXRpdAogICAgbXNneCAtYW1hICIJICAgQURNSU5JU1RSQURPUiBCSFRUUCAke3dhc19hY30iCiAgICBtb3N0cmFyX3B1ZXJ0bwp9CgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQojIFBFUk1JU09TCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CgpjaGVja19yb290KCkgewogICAgaWYgW1sgIiRFVUlEIiAtbmUgMCBdXTsgdGhlbgogICAgICAgIGVyciAiRGViZXMgZWplY3V0YXIgZXN0ZSBhZG1pbmlzdHJhZG9yIGNvbW8gcm9vdC4iCiAgICAgICAgZXhpdCAxCiAgICBmaQp9CgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQojIERFVEVDVEFSIEFSUVVJVEVDVFVSQQojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQoKZGV0ZWN0X2FyY2goKSB7CiAgICBjYXNlICIkKHVuYW1lIC1tKSIgaW4KICAgICAgICB4ODZfNjR8YW1kNjQpCiAgICAgICAgICAgIEFSQ0g9ImFtZDY0IgogICAgICAgICAgICA7OwogICAgICAgIGFhcmNoNjR8YXJtNjQpCiAgICAgICAgICAgIEFSQ0g9ImFybTY0IgogICAgICAgICAgICA7OwogICAgICAgICopCiAgICAgICAgICAgIGVyciAiQXJxdWl0ZWN0dXJhIG5vIGNvbXBhdGlibGU6ICQodW5hbWUgLW0pIgogICAgICAgICAgICByZXR1cm4gMQogICAgICAgICAgICA7OwogICAgZXNhYwoKICAgIG9rICJBcnF1aXRlY3R1cmEgZGV0ZWN0YWRhOiAkQVJDSCIKfQoKIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KIyBERVBFTkRFTkNJQVMKIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KCmluc3RhbGxfZGVwZW5kZW5jaWVzKCkgewogICAgbXNnICJJbnN0YWxhbmRvIGRlcGVuZGVuY2lhcy4uLiIKCiAgICBleHBvcnQgREVCSUFOX0ZST05URU5EPW5vbmludGVyYWN0aXZlCgogICAgYXB0LWdldCB1cGRhdGUgfHwgcmV0dXJuIDEKCiAgICBhcHQtZ2V0IGluc3RhbGwgLXkgXAogICAgICAgIGdpdCBcCiAgICAgICAgY3VybCBcCiAgICAgICAgY2EtY2VydGlmaWNhdGVzIFwKICAgICAgICB0YXIgXAogICAgICAgIGd6aXAgXAogICAgICAgIHB5dGhvbjMgXAogICAgICAgIGNvcmV1dGlscyBcCiAgICAgICAgYnVpbGQtZXNzZW50aWFsIFwKICAgICAgICBwcm9jcHMgXAogICAgICAgIGlwcm91dGUyIFwKICAgICAgICBuYW5vIFwKICAgICAgICB8fCByZXR1cm4gMQoKICAgIG9rICJEZXBlbmRlbmNpYXMgaW5zdGFsYWRhcy4iCn0KCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CiMgVkVSSUZJQ0FSIFZFUlNJT04gREUgR08KIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KCnZlcnNpb25fb2soKSB7CiAgICBjb21tYW5kIC12IGdvID4vZGV2L251bGwgMj4mMSB8fCByZXR1cm4gMQoKICAgIGxvY2FsIGN1cnJlbnQKICAgIGN1cnJlbnQ9IiQoZ28gdmVyc2lvbiB8IGF3ayAne3ByaW50ICQzfScgfCBzZWQgJ3MvXmdvLy8nKSIKCiAgICBbWyAtbiAiJGN1cnJlbnQiIF1dIHx8IHJldHVybiAxCgogICAgW1sgIiQocHJpbnRmICclc1xuJyAiJEdPX1ZFUlNJT04iICIkY3VycmVudCIgfCBzb3J0IC1WIHwgaGVhZCAtbjEpIiA9PSAiJEdPX1ZFUlNJT04iIF1dCn0KCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CiMgSU5TVEFMQVIgR08gMS4yNS40CiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CgppbnN0YWxsX2dvKCkgewogICAgaWYgdmVyc2lvbl9vazsgdGhlbgogICAgICAgIG9rICJHbyBpbnN0YWxhZG86ICQoZ28gdmVyc2lvbikiCiAgICAgICAgcmV0dXJuIDAKICAgIGZpCgogICAgbXNnICJJbnN0YWxhbmRvIEdvICR7R09fVkVSU0lPTn0uLi4iCgogICAgbG9jYWwgZmlsZW5hbWUKICAgIGxvY2FsIHVybAogICAgbG9jYWwgc2hhCiAgICBsb2NhbCB0bXAKCiAgICBmaWxlbmFtZT0iZ28ke0dPX1ZFUlNJT059LmxpbnV4LSR7QVJDSH0udGFyLmd6IgogICAgdXJsPSJodHRwczovL2dvLmRldi9kbC8ke2ZpbGVuYW1lfSIKCiAgICB0bXA9IiQobWt0ZW1wIC1kKSIgfHwgcmV0dXJuIDEKCiAgICBtc2cgIkNvbnN1bHRhbmRvIGNoZWNrc3VtIG9maWNpYWwuLi4iCgogICAgc2hhPSIkKAogICAgICAgIGN1cmwgLWZzU0wgaHR0cHM6Ly9nby5kZXYvZGwvP21vZGU9anNvblwmaW5jbHVkZT1hbGwgfAogICAgICAgIHB5dGhvbjMgLWMgJwppbXBvcnQganNvbixzeXMKdmVyc2lvbj1zeXMuYXJndlsxXQpmaWxlbmFtZT1zeXMuYXJndlsyXQpkYXRhPWpzb24ubG9hZChzeXMuc3RkaW4pCmZvciByZWxlYXNlIGluIGRhdGE6CiAgICBpZiByZWxlYXNlLmdldCgidmVyc2lvbiIpID09ICJnbyIrdmVyc2lvbjoKICAgICAgICBmb3IgZiBpbiByZWxlYXNlLmdldCgiZmlsZXMiLFtdKToKICAgICAgICAgICAgaWYgZi5nZXQoImZpbGVuYW1lIikgPT0gZmlsZW5hbWUgYW5kIGYuZ2V0KCJraW5kIikgPT0gImFyY2hpdmUiOgogICAgICAgICAgICAgICAgcHJpbnQoZi5nZXQoInNoYTI1NiIsIiIpKQogICAgICAgICAgICAgICAgc3lzLmV4aXQoMCkKc3lzLmV4aXQoMSkKJyAiJEdPX1ZFUlNJT04iICIkZmlsZW5hbWUiCiAgICApIgoKICAgIGlmIFtbIC16ICIkc2hhIiBdXTsgdGhlbgogICAgICAgIGVyciAiTm8gc2UgcHVkbyBvYnRlbmVyIGVsIGNoZWNrc3VtIG9maWNpYWwuIgogICAgICAgIHJtIC1yZiAiJHRtcCIKICAgICAgICByZXR1cm4gMQogICAgZmkKCiAgICBtc2cgIkRlc2NhcmdhbmRvIEdvLi4uIgoKICAgIGlmICEgY3VybCAtZkwgLS1yZXRyeSAzICIkdXJsIiAtbyAiJHRtcC8kZmlsZW5hbWUiOyB0aGVuCiAgICAgICAgZXJyICJObyBzZSBwdWRvIGRlc2NhcmdhciBHby4iCiAgICAgICAgcm0gLXJmICIkdG1wIgogICAgICAgIHJldHVybiAxCiAgICBmaQoKICAgIGVjaG8gIiRzaGEgICR0bXAvJGZpbGVuYW1lIiB8IHNoYTI1NnN1bSAtYyAtIHx8IHsKICAgICAgICBlcnIgIkVsIGNoZWNrc3VtIG5vIGNvaW5jaWRlLiIKICAgICAgICBybSAtcmYgIiR0bXAiCiAgICAgICAgcmV0dXJuIDEKICAgIH0KCiAgICBpZiBbWyAtZCAvdXNyL2xvY2FsL2dvIF1dOyB0aGVuCiAgICAgICAgbXYgL3Vzci9sb2NhbC9nbyAiL3Vzci9sb2NhbC9nby5iYWNrdXAuJChkYXRlICslcykiIHx8IHsKICAgICAgICAgICAgcm0gLXJmICIkdG1wIgogICAgICAgICAgICByZXR1cm4gMQogICAgICAgIH0KICAgIGZpCgogICAgaWYgISB0YXIgLUMgL3Vzci9sb2NhbCAteHpmICIkdG1wLyRmaWxlbmFtZSI7IHRoZW4KICAgICAgICBlcnIgIk5vIHNlIHB1ZG8gZXh0cmFlciBHby4iCiAgICAgICAgcm0gLXJmICIkdG1wIgogICAgICAgIHJldHVybiAxCiAgICBmaQoKICAgIG1rZGlyIC1wIC9ldGMvcHJvZmlsZS5kCgogICAgY2F0ID4gL2V0Yy9wcm9maWxlLmQvZ28uc2ggPDwnRU9GJwpleHBvcnQgUEFUSD0vdXNyL2xvY2FsL2dvL2JpbjokUEFUSApFT0YKCiAgICBleHBvcnQgUEFUSD0iL3Vzci9sb2NhbC9nby9iaW46JFBBVEgiCgogICAgcm0gLXJmICIkdG1wIgoKICAgIGlmICEgdmVyc2lvbl9vazsgdGhlbgogICAgICAgIGVyciAiTGEgaW5zdGFsYWNpw7NuIGRlIEdvIG5vIHB1ZG8gdmVyaWZpY2Fyc2UuIgogICAgICAgIHJldHVybiAxCiAgICBmaQoKICAgIG9rICJHbyBpbnN0YWxhZG8gY29ycmVjdGFtZW50ZTogJChnbyB2ZXJzaW9uKSIKfQoKIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KIyBQUkVQQVJBUiBSRVBPU0lUT1JJTwojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQoKcHJlcGFyZV9yZXBvc2l0b3J5KCkgewogICAgbXNnICJQcmVwYXJhbmRvIHJlcG9zaXRvcmlvLi4uIgoKICAgIGlmIFtbICEgLWQgIiRTT1VSQ0UvLmdpdCIgXV07IHRoZW4KCiAgICAgICAgaWYgW1sgLWUgIiRTT1VSQ0UiIF1dOyB0aGVuCiAgICAgICAgICAgIGVyciAiJFNPVVJDRSBleGlzdGUsIHBlcm8gbm8gZXMgdW4gcmVwb3NpdG9yaW8gR2l0LiIKICAgICAgICAgICAgcmV0dXJuIDEKICAgICAgICBmaQoKICAgICAgICBta2RpciAtcCAiJChkaXJuYW1lICIkU09VUkNFIikiCgogICAgICAgIGdpdCBjbG9uZSBcCiAgICAgICAgICAgIC0tYnJhbmNoICIkQlJBTkNIIiBcCiAgICAgICAgICAgIC0tc2luZ2xlLWJyYW5jaCBcCiAgICAgICAgICAgICIkUkVQTyIgIiRTT1VSQ0UiIHx8IHJldHVybiAxCgogICAgZWxzZQoKICAgICAgICBnaXQgLUMgIiRTT1VSQ0UiIGZldGNoIG9yaWdpbiAiJEJSQU5DSCIgfHwgcmV0dXJuIDEKCiAgICAgICAgZ2l0IC1DICIkU09VUkNFIiBwdWxsIC0tZmYtb25seSBvcmlnaW4gIiRCUkFOQ0giIHx8IHJldHVybiAxCgogICAgZmkKCiAgICBvayAiUmVwb3NpdG9yaW8gcHJlcGFyYWRvLiIKfQoKIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KIyBHRU5FUkFSIEVKRUNVVEFCTEUgU1RBTkRBTE9ORQojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQoKY3JlYXRlX3N0YW5kYWxvbmUoKSB7CiAgICBsb2NhbCBmaWxlPSIkU09VUkNFL2NtZC9iaHR0cC1zdGFuZGFsb25lL21haW4uZ28iCgogICAgaWYgW1sgLWYgIiRmaWxlIiBdXTsgdGhlbgogICAgICAgIG9rICJFbCBlamVjdXRhYmxlIHN0YW5kYWxvbmUgeWEgZXhpc3RlLiIKICAgICAgICByZXR1cm4gMAogICAgZmkKCiAgICBtc2cgIkdlbmVyYW5kbyBjbWQvYmh0dHAtc3RhbmRhbG9uZS9tYWluLmdvLi4uIgoKICAgIG1rZGlyIC1wICIkKGRpcm5hbWUgIiRmaWxlIikiCgogICAgY2F0ID4gIiRmaWxlIiA8PCdFT0YnCnBhY2thZ2UgbWFpbgoKaW1wb3J0ICgKICAgICJmbGFnIgogICAgImxvZyIKICAgICJuZXQiCiAgICAib3MiCiAgICAib3Mvc2lnbmFsIgogICAgInN5c2NhbGwiCiAgICAidGltZSIKCiAgICAic2hlbGwyL2ludGVybmFsL2JodHRwIgopCgpmdW5jIG1haW4oKSB7CiAgICBsaXN0ZW4gOj0gZmxhZy5TdHJpbmcoImxpc3RlbiIsICI6ODA4MSIsICJEaXJlY2Npb24gZGUgZXNjdWNoYSIpCiAgICB0YXJnZXQgOj0gZmxhZy5TdHJpbmcoInRhcmdldCIsICIxMjcuMC4wLjE6MjIiLCAiRGVzdGlubyBTU0giKQogICAgc2Vzc2lvblRpbWVvdXQgOj0gZmxhZy5EdXJhdGlvbigic2Vzc2lvbi10aW1lb3V0IiwgMip0aW1lLk1pbnV0ZSwgIlRpZW1wbyBkZSBzZXNpb24iKQogICAgZGlhbFRpbWVvdXQgOj0gZmxhZy5EdXJhdGlvbigiZGlhbC10aW1lb3V0IiwgMTAqdGltZS5TZWNvbmQsICJUaWVtcG8gZGUgY29uZXhpb24iKQogICAgbWF4VjJMYW5lcyA6PSBmbGFnLkludCgibWF4LXYyLWxhbmVzIiwgMTI4LCAiTWF4aW1vIGRlIGNhbmFsZXMgVjIiKQogICAgbWF4Q29ubmVjdGlvbnMgOj0gZmxhZy5JbnQoIm1heC1jb25uZWN0aW9ucyIsIDEwMjQsICJNYXhpbW8gZGUgY29uZXhpb25lcyIpCiAgICBtYXhTZXNzaW9ucyA6PSBmbGFnLkludCgibWF4LXNlc3Npb25zIiwgMTAyNCwgIk1heGltbyBkZSBzZXNpb25lcyIpCiAgICBsb2dDb25uZWN0aW9ucyA6PSBmbGFnLkJvb2woImxvZy1jb25uZWN0aW9ucyIsIGZhbHNlLCAiUmVnaXN0cmFyIGNvbmV4aW9uZXMiKQoKICAgIGZsYWcuUGFyc2UoKQoKICAgIGxvZ2dlciA6PSBsb2cuTmV3KG9zLlN0ZG91dCwgIltCSFRUUF0gIiwgbG9nLkxzdGRGbGFncykKCiAgICBsaXN0ZW5lciwgZXJyIDo9IG5ldC5MaXN0ZW4oInRjcCIsICpsaXN0ZW4pCiAgICBpZiBlcnIgIT0gbmlsIHsKICAgICAgICBsb2dnZXIuRmF0YWxmKCJObyBzZSBwdWRvIGFicmlyIGVsIHB1ZXJ0bzogJXYiLCBlcnIpCiAgICB9CgogICAgY29uZmlnIDo9IGJodHRwLkNvbmZpZ3sKICAgICAgICBUYXJnZXRBZGRyZXNzOiAqdGFyZ2V0LAogICAgICAgIFNlc3Npb25UaW1lb3V0OiAqc2Vzc2lvblRpbWVvdXQsCiAgICAgICAgRGlhbFRpbWVvdXQ6ICpkaWFsVGltZW91dCwKICAgICAgICBNYXhWMkxhbmVzOiAqbWF4VjJMYW5lcywKICAgICAgICBMb2dnZXI6IGxvZ2dlciwKICAgICAgICBNYXhDb25uZWN0aW9uczogKm1heENvbm5lY3Rpb25zLAogICAgICAgIE1heFNlc3Npb25zOiAqbWF4U2Vzc2lvbnMsCiAgICAgICAgTG9nQ29ubmVjdGlvbnM6ICpsb2dDb25uZWN0aW9ucywKICAgIH0KCiAgICBzZXJ2ZXIgOj0gYmh0dHAuTmV3U2VydmVyKGNvbmZpZykKCiAgICBsb2dnZXIuUHJpbnRmKCJCSFRUUCBlc2N1Y2hhbmRvIGVuICVzIiwgbGlzdGVuZXIuQWRkcigpKQogICAgbG9nZ2VyLlByaW50ZigiRGVzdGlubyBjb25maWd1cmFkbzogJXMiLCAqdGFyZ2V0KQoKICAgIGdvIGZ1bmMoKSB7CiAgICAgICAgaWYgZXJyIDo9IHNlcnZlci5TZXJ2ZShsaXN0ZW5lcik7IGVyciAhPSBuaWwgewogICAgICAgICAgICBsb2dnZXIuUHJpbnRmKCJTZXJ2aWRvciBmaW5hbGl6YWRvOiAldiIsIGVycikKICAgICAgICB9CiAgICB9KCkKCiAgICBzaWduYWxzIDo9IG1ha2UoY2hhbiBvcy5TaWduYWwsIDEpCgogICAgc2lnbmFsLk5vdGlmeSgKICAgICAgICBzaWduYWxzLAogICAgICAgIHN5c2NhbGwuU0lHSU5ULAogICAgICAgIHN5c2NhbGwuU0lHVEVSTSwKICAgICkKCiAgICA8LXNpZ25hbHMKCiAgICBsb2dnZXIuUHJpbnRsbigiQ2VycmFuZG8gc2Vydmlkb3IuLi4iKQoKICAgIHNlcnZlci5DbG9zZSgpCiAgICBsaXN0ZW5lci5DbG9zZSgpCiAgICBzZXJ2ZXIuV2FpdCgpCgogICAgbG9nZ2VyLlByaW50bG4oIlNlcnZpZG9yIGRldGVuaWRvLiIpCn0KRU9GCgogICAgb2sgIkFyY2hpdm8gc3RhbmRhbG9uZSBnZW5lcmFkby4iCn0KCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CiMgQ09NUElMQVIgQkhUVFAKIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KCmJ1aWxkX3NlcnZlcigpIHsKICAgIGxvY2FsIGFzc2V0IGNoZWNrc3VtIHRtcAoKICAgIGNhc2UgIiRBUkNIIiBpbgogICAgICAgIGFtZDY0KQogICAgICAgICAgICBhc3NldD0iYmh0dHAtc2VydmVyIgogICAgICAgICAgICBjaGVja3N1bT0iYjJlZjlkZjlmNGRkNjY3MmU1NmQyODk2NTExZTdiYzY3MjMwMzNmYzdjYjRhNTRmNDg1NjYwYTZmOTcxNDQ5ZSIKICAgICAgICAgICAgOzsKICAgICAgICBhcm02NCkKICAgICAgICAgICAgYXNzZXQ9ImJodHRwLXNlcnZlci1hcm02NCIKICAgICAgICAgICAgY2hlY2tzdW09IjQ5OWM0NzdiNDJjOGVkMmFkNWU5MDQxNjIwZTQwNjYzMzAyNjRlOWY4MDY0NDhjZjgxMzRmYzZjMzkxMTA2YzMiCiAgICAgICAgICAgIDs7CiAgICAgICAgKikKICAgICAgICAgICAgZXJyICJBcnF1aXRlY3R1cmEgbm8gY29tcGF0aWJsZS4iCiAgICAgICAgICAgIHJldHVybiAxCiAgICAgICAgICAgIDs7CiAgICBlc2FjCgogICAgaWYgW1sgIiRBUkNIIiA9PSBhcm02NCBdXTsgdGhlbgogICAgICAgIGlmICEgKAogICAgICAgICAgICBzb3VyY2UgL2V0Yy9WUFMtTVgvcHJvdG9jb2xvcy9hcm02NC1hc3NldHMuc2ggJiYKICAgICAgICAgICAgY2FzaXRhX2FybTY0X2Fzc2V0IGJodHRwLXNlcnZlciAiJEJJTkFSWSIKICAgICAgICApOyB0aGVuCiAgICAgICAgICAgIGVyciAiTW90b3IgQkhUVFAgQVJNNjQgbm8gZGlzcG9uaWJsZSBvIGluY29ycmVjdG8uIgogICAgICAgICAgICByZXR1cm4gMQogICAgICAgIGZpCgogICAgICAgIG9rICJCSFRUUCBpbnN0YWxhZG8gY29ycmVjdGFtZW50ZS4iCiAgICAgICAgcmV0dXJuIDAKICAgIGZpCgogICAgbXNnICJEZXNjYXJnYW5kbyBCSFRUUCBwYXJhICRBUkNILi4uIgoKICAgIG1rZGlyIC1wICIkU09VUkNFIiB8fCByZXR1cm4gMQogICAgdG1wPSQobWt0ZW1wICIke0JJTkFSWX0uWFhYWFhYIikgfHwgcmV0dXJuIDEKCiAgICBpZiAhIHdnZXQgLXEgLS10aW1lb3V0PTMwIC0tdHJpZXM9MyBcCiAgICAgICAgImh0dHBzOi8vcmF3LmdpdGh1YnVzZXJjb250ZW50LmNvbS9aeXBoZXJ4Tm92YS9TQ1JJUFRNT0QtTEFDQVNJVEEvbWFzdGVyL0JIVFRQLyRhc3NldCIgXAogICAgICAgIC1PICIkdG1wIjsgdGhlbgogICAgICAgIHJtIC1mICIkdG1wIgogICAgICAgIGVyciAiRXJyb3IgZGVzY2FyZ2FuZG8gQkhUVFAuIgogICAgICAgIHJldHVybiAxCiAgICBmaQoKICAgIGlmICEgcHJpbnRmICclcyAgJXNcbicgIiRjaGVja3N1bSIgIiR0bXAiIHwgc2hhMjU2c3VtIC1jIC07IHRoZW4KICAgICAgICBybSAtZiAiJHRtcCIKICAgICAgICBlcnIgIkVycm9yIGRlIGludGVncmlkYWQgZGVsIG1vdG9yLiIKICAgICAgICByZXR1cm4gMQogICAgZmkKCiAgICBjaG1vZCA3NTUgIiR0bXAiIHx8IHsKICAgICAgICBybSAtZiAiJHRtcCIKICAgICAgICByZXR1cm4gMQogICAgfQoKICAgIG12IC1mICIkdG1wIiAiJEJJTkFSWSIgfHwgewogICAgICAgIHJtIC1mICIkdG1wIgogICAgICAgIHJldHVybiAxCiAgICB9CgogICAgb2sgIkJIVFRQIGluc3RhbGFkbyBjb3JyZWN0YW1lbnRlLiIKfQoKIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KIyBDUkVBUiBDT05GSUdVUkFDSU9OCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CgpjcmVhdGVfY29uZmlnKCkgewogICAgbWtkaXIgLXAgL2V0Yy9kZWZhdWx0CgogICAgaWYgW1sgISAtZiAiJENPTkZJRyIgXV07IHRoZW4KCiAgICAgICAgY2F0ID4gIiRDT05GSUciIDw8RU9GCkJIVFRQX0xJU1RFTj0iJHtERUZBVUxUX0xJU1RFTn0iCkJIVFRQX1RBUkdFVD0iJHtERUZBVUxUX1RBUkdFVH0iCkJIVFRQX1NFU1NJT05fVElNRU9VVD0iMm0iCkJIVFRQX0RJQUxfVElNRU9VVD0iMTBzIgpCSFRUUF9NQVhfVjJfTEFORVM9IjEyOCIKQkhUVFBfTUFYX0NPTk5FQ1RJT05TPSIxMDI0IgpCSFRUUF9NQVhfU0VTU0lPTlM9IjEwMjQiCkJIVFRQX0xPR19DT05ORUNUSU9OUz0idHJ1ZSIKRU9GCgogICAgICAgIGNobW9kIDYwMCAiJENPTkZJRyIKICAgIGZpCgogICAgb2sgIkNvbmZpZ3VyYWNpw7NuIGRpc3BvbmlibGUuIgp9CgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQojIFNFTEVDQ0lPTkFSIFBVRVJUTwojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQoKc2VsZWN0X3BvcnQoKSB7CiAgICBsb2NhbCBjdXJyZW50X2xpc3RlbgogICAgbG9jYWwgY3VycmVudF9ob3N0CiAgICBsb2NhbCBjdXJyZW50X3BvcnQKICAgIGxvY2FsIG5ld19wb3J0CiAgICBsb2NhbCBuZXdfbGlzdGVuCgogICAgY3VycmVudF9saXN0ZW49IiRERUZBVUxUX0xJU1RFTiIKCiAgICBpZiBbWyAtZiAiJENPTkZJRyIgXV07IHRoZW4KICAgICAgICBjdXJyZW50X2xpc3Rlbj0iJCgKICAgICAgICAgICAgc2VkIC1uICdzL15CSFRUUF9MSVNURU49Ilx7MCwxXH1cKFteIl0qXCkiXHswLDFcfSQvXDEvcCcgIiRDT05GSUciIHwKICAgICAgICAgICAgdGFpbCAtbjEKICAgICAgICApIgogICAgZmkKCiAgICBbWyAtbiAiJGN1cnJlbnRfbGlzdGVuIiBdXSB8fCBjdXJyZW50X2xpc3Rlbj0iJERFRkFVTFRfTElTVEVOIgoKICAgIGlmIFtbICIkY3VycmVudF9saXN0ZW4iID09ICo6KiBdXTsgdGhlbgogICAgICAgIGN1cnJlbnRfaG9zdD0iJHtjdXJyZW50X2xpc3RlbiU6Kn0iCiAgICAgICAgY3VycmVudF9wb3J0PSIke2N1cnJlbnRfbGlzdGVuIyMqOn0iCiAgICBlbHNlCiAgICAgICAgY3VycmVudF9ob3N0PSIwLjAuMC4wIgogICAgICAgIGN1cnJlbnRfcG9ydD0iODA4MSIKICAgIGZpCgogICAgZWNobwogICAgbXNnICJDb25maWd1cmFjacOzbiBkZWwgcHVlcnRvIEJIVFRQIgogICAgZWNobyAtZSAiJHtXSElURX1EaXJlY2Npw7NuIGFjdHVhbDogJHtjdXJyZW50X2hvc3R9OiR7Y3VycmVudF9wb3J0fSR7UkVTRVR9IgogICAgZWNobwoKICAgIHJlYWQgLXJwICJJbnRyb2R1Y2UgZWwgcHVlcnRvIEJIVFRQIFske2N1cnJlbnRfcG9ydH1dOiAiIG5ld19wb3J0CgogICAgbmV3X3BvcnQ9IiR7bmV3X3BvcnQ6LSRjdXJyZW50X3BvcnR9IgoKICAgIGlmIFtbICEgIiRuZXdfcG9ydCIgPX4gXlswLTldKyQgXV07IHRoZW4KICAgICAgICBlcnIgIkVsIHB1ZXJ0byBkZWJlIGNvbnRlbmVyIHNvbGFtZW50ZSBuw7ptZXJvcy4iCiAgICAgICAgcmV0dXJuIDEKICAgIGZpCgogICAgaWYgKCggbmV3X3BvcnQgPCAxIHx8IG5ld19wb3J0ID4gNjU1MzUgKSk7IHRoZW4KICAgICAgICBlcnIgIkVsIHB1ZXJ0byBkZWJlIGVzdGFyIGVudHJlIDEgeSA2NTUzNS4iCiAgICAgICAgcmV0dXJuIDEKICAgIGZpCgogICAgaWYgc3MgLUggLWx0biAic3BvcnQgPSA6JG5ld19wb3J0IiAyPi9kZXYvbnVsbCB8IGdyZXAgLXEgLjsgdGhlbgoKICAgICAgICAjIFNlIHBlcm1pdGUgY29uc2VydmFyIGVsIHB1ZXJ0byBzaSBwZXJ0ZW5lY2UgYWwKICAgICAgICAjIHNlcnZpY2lvIEJIVFRQIHF1ZSB5YSBlc3TDoSBhY3Rpdm8uCgogICAgICAgIGlmICEgewogICAgICAgICAgICBbWyAiJG5ld19wb3J0IiA9PSAiJGN1cnJlbnRfcG9ydCIgXV0gJiYKICAgICAgICAgICAgc3lzdGVtY3RsIGlzLWFjdGl2ZSAtLXF1aWV0IGJodHRwLXNlcnZlcgogICAgICAgIH07IHRoZW4KICAgICAgICAgICAgZXJyICJFbCBwdWVydG8gJG5ld19wb3J0IHlhIGVzdMOhIG9jdXBhZG8uIgogICAgICAgICAgICByZXR1cm4gMQogICAgICAgIGZpCiAgICBmaQoKICAgIG5ld19saXN0ZW49IiR7Y3VycmVudF9ob3N0fToke25ld19wb3J0fSIKCiAgICB0b3VjaCAiJENPTkZJRyIKICAgIGNobW9kIDYwMCAiJENPTkZJRyIKCiAgICBpZiBncmVwIC1xICdeQkhUVFBfTElTVEVOPScgIiRDT05GSUciOyB0aGVuCgogICAgICAgIHNlZCAtaSBcCiAgICAgICAgICAgICJzfF5CSFRUUF9MSVNURU49Lip8QkhUVFBfTElTVEVOPVwiJHtuZXdfbGlzdGVufVwifCIgXAogICAgICAgICAgICAiJENPTkZJRyIKCiAgICBlbHNlCgogICAgICAgIGVjaG8gIkJIVFRQX0xJU1RFTj1cIiR7bmV3X2xpc3Rlbn1cIiIgPj4gIiRDT05GSUciCgogICAgZmkKCiAgICBvayAiUHVlcnRvIGNvbmZpZ3VyYWRvOiAkbmV3X2xpc3RlbiIKCiAgICByZXR1cm4gMAp9CgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQojIENBTUJJQVIgUFVFUlRPCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CgpjaGFuZ2VfcG9ydCgpIHsKICAgIGxvY2FsIHdhc19hY3RpdmU9MAoKICAgIGlmIHN5c3RlbWN0bCBpcy1hY3RpdmUgLS1xdWlldCBiaHR0cC1zZXJ2ZXI7IHRoZW4KICAgICAgICB3YXNfYWN0aXZlPTEKICAgIGZpCgogICAgY3JlYXRlX2NvbmZpZwoKICAgIGlmICEgc2VsZWN0X3BvcnQ7IHRoZW4KICAgICAgICByZXR1cm4gMQogICAgZmkKCiAgICBpZiAoKCB3YXNfYWN0aXZlID09IDEgKSk7IHRoZW4KCiAgICAgICAgbXNnICJSZWluaWNpYW5kbyBCSFRUUCBwYXJhIGFwbGljYXIgZWwgbnVldm8gcHVlcnRvLi4uIgoKICAgICAgICBzeXN0ZW1jdGwgcmVzdGFydCBiaHR0cC1zZXJ2ZXIgfHwgcmV0dXJuIDEKCiAgICAgICAgb2sgIlB1ZXJ0byBhY3R1YWxpemFkbyB5IHNlcnZpY2lvIHJlaW5pY2lhZG8uIgoKICAgIGVsc2UKCiAgICAgICAgb2sgIlB1ZXJ0byBndWFyZGFkby4gU2UgYXBsaWNhcsOhIGFsIGluaWNpYXIgQkhUVFAuIgoKICAgIGZpCn0KCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CiMgQ1JFQVIgU0VSVklDSU8gU1lTVEVNRAojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQoKY3JlYXRlX3NlcnZpY2UoKSB7CiAgICBtc2cgIkNvbmZpZ3VyYW5kbyBzZXJ2aWNpbyBTeXN0ZW1kLi4uIgoKICAgIGNhdCA+ICIkU0VSVklDRSIgPDwnRU9GJwpbVW5pdF0KRGVzY3JpcHRpb249QkhUVFAgU3RhbmRhbG9uZSBTZXJ2ZXIKQWZ0ZXI9bmV0d29yay1vbmxpbmUudGFyZ2V0CldhbnRzPW5ldHdvcmstb25saW5lLnRhcmdldAoKW1NlcnZpY2VdClR5cGU9c2ltcGxlClVzZXI9cm9vdApXb3JraW5nRGlyZWN0b3J5PS9vcHQvQ29yZVNTSApFbnZpcm9ubWVudEZpbGU9L2V0Yy9kZWZhdWx0L2JodHRwLXNlcnZlcgpFeGVjU3RhcnQ9L3Vzci9sb2NhbC9iaW4vYmh0dHAtc2VydmVyIC1saXN0ZW4gJHtCSFRUUF9MSVNURU59IC10YXJnZXQgJHtCSFRUUF9UQVJHRVR9IC1zZXNzaW9uLXRpbWVvdXQgJHtCSFRUUF9TRVNTSU9OX1RJTUVPVVR9IC1kaWFsLXRpbWVvdXQgJHtCSFRUUF9ESUFMX1RJTUVPVVR9IC1tYXgtdjItbGFuZXMgJHtCSFRUUF9NQVhfVjJfTEFORVN9IC1tYXgtY29ubmVjdGlvbnMgJHtCSFRUUF9NQVhfQ09OTkVDVElPTlN9IC1tYXgtc2Vzc2lvbnMgJHtCSFRUUF9NQVhfU0VTU0lPTlN9IC1sb2ctY29ubmVjdGlvbnM9JHtCSFRUUF9MT0dfQ09OTkVDVElPTlN9ClJlc3RhcnQ9YWx3YXlzClJlc3RhcnRTZWM9MwpMaW1pdE5PRklMRT02NTUzNQoKTm9OZXdQcml2aWxlZ2VzPXRydWUKUHJpdmF0ZVRtcD10cnVlClByb3RlY3RTeXN0ZW09ZnVsbAoKW0luc3RhbGxdCldhbnRlZEJ5PW11bHRpLXVzZXIudGFyZ2V0CkVPRgoKICAgIHN5c3RlbWN0bCBkYWVtb24tcmVsb2FkIHx8IHJldHVybiAxCgogICAgc3lzdGVtY3RsIGVuYWJsZSBiaHR0cC1zZXJ2ZXIgfHwgcmV0dXJuIDEKCiAgICBvayAiU2VydmljaW8gU3lzdGVtZCBjb25maWd1cmFkby4iCn0KCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CiMgSU5TVEFMQVIgLyBBQ1RVQUxJWkFSCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CgppbnN0YWxsX3NlcnZlcigpIHsKICAgIGxvY2FsIHdhc19hY3RpdmU9MAoKICAgIGlmIHN5c3RlbWN0bCBpcy1hY3RpdmUgLS1xdWlldCBiaHR0cC1zZXJ2ZXI7IHRoZW4KICAgICAgICB3YXNfYWN0aXZlPTEKICAgIGZpCgogICAgaGVhZGVyCgogICAgbXNnICJJbmljaWFuZG8gaW5zdGFsYWNpw7NuIC8gYWN0dWFsaXphY2nDs24uLi4iCgogICAgZGV0ZWN0X2FyY2ggfHwgcmV0dXJuIDEKCiAgICBpbnN0YWxsX2RlcGVuZGVuY2llcyB8fCByZXR1cm4gMQoKCgoKICAgIGJ1aWxkX3NlcnZlciB8fCByZXR1cm4gMQoKICAgIGNyZWF0ZV9jb25maWcgfHwgcmV0dXJuIDEKCiAgICBlY2hvCiAgICBpbmZvX3BsYWNlaG9sZGVyPSJTZWxlY2Npb25hIGVsIHB1ZXJ0byBxdWUgdXRpbGl6YXLDoSBCSFRUUC4iCiAgICBtc2cgIiRpbmZvX3BsYWNlaG9sZGVyIgoKICAgIHNlbGVjdF9wb3J0IHx8IHJldHVybiAxCgogICAgY3JlYXRlX3NlcnZpY2UgfHwgcmV0dXJuIDEKCiAgICBpZiAoKCB3YXNfYWN0aXZlID09IDEgKSk7IHRoZW4KCiAgICAgICAgcmVhZCAtcnAgIkJIVFRQIGVzdGFiYSBhY3Rpdm8uIMK/UmVpbmljaWFyIGFob3JhPyBbUy9uXTogIiBhbnN3ZXIKCiAgICAgICAgaWYgW1sgIiRhbnN3ZXIiID1+IF4oW3NTXXxbc1NdW2lJXXwpJCBdXTsgdGhlbgogICAgICAgICAgICBzeXN0ZW1jdGwgcmVzdGFydCBiaHR0cC1zZXJ2ZXIgfHwgcmV0dXJuIDEKICAgICAgICBmaQoKICAgIGVsc2UKCiAgICAgICAgc3lzdGVtY3RsIHN0YXJ0IGJodHRwLXNlcnZlciB8fCByZXR1cm4gMQoKICAgIGZpCgogICAgZWNobwogICAgb2sgIkluc3RhbGFjacOzbiAvIGFjdHVhbGl6YWNpw7NuIGZpbmFsaXphZGEuIgoKICAgIHN5c3RlbWN0bCAtLW5vLXBhZ2VyIC0tZnVsbCBzdGF0dXMgYmh0dHAtc2VydmVyCgogICAgcGF1c2UKfQoKIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KIyBFU1RBRE8KIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KCnNlcnZlcl9zdGF0dXMoKSB7CiAgICBoZWFkZXIKCiAgICBlY2hvIC1lICIke0NZQU59RVNUQURPIERFTCBTRVJWSURPUiBCSFRUUCR7UkVTRVR9IgogICAgZWNobwoKICAgIGlmIHN5c3RlbWN0bCBzdGF0dXMgYmh0dHAtc2VydmVyIC0tbm8tcGFnZXI7IHRoZW4KICAgICAgICA6CiAgICBlbHNlCiAgICAgICAgd2FybiAiTm8gc2UgcHVkbyBjb25zdWx0YXIgZWwgc2VydmljaW8gbyBubyBlc3TDoSBpbnN0YWxhZG8uIgogICAgZmkKCiAgICBlY2hvCiAgICBlY2hvICJDb25maWd1cmFjacOzbjoiCgogICAgaWYgW1sgLWYgIiRDT05GSUciIF1dOyB0aGVuCiAgICAgICAgY2F0ICIkQ09ORklHIgogICAgZWxzZQogICAgICAgIHdhcm4gIk5vIGV4aXN0ZSBhcmNoaXZvIGRlIGNvbmZpZ3VyYWNpw7NuLiIKICAgIGZpCgogICAgcGF1c2UKfQoKIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KIyBJTklDSUFSCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CgpzdGFydF9zZXJ2ZXIoKSB7CiAgICBzeXN0ZW1jdGwgc3RhcnQgYmh0dHAtc2VydmVyCgogICAgaWYgc3lzdGVtY3RsIGlzLWFjdGl2ZSAtLXF1aWV0IGJodHRwLXNlcnZlcjsgdGhlbgogICAgICAgIG9rICJCSFRUUCBpbmljaWFkby4iCiAgICBlbHNlCiAgICAgICAgZXJyICJObyBzZSBwdWRvIGluaWNpYXIgQkhUVFAuIgogICAgICAgIGpvdXJuYWxjdGwgLXUgYmh0dHAtc2VydmVyIC1uIDMwIC0tbm8tcGFnZXIKICAgIGZpCgogICAgcGF1c2UKfQoKIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KIyBERVRFTkVSCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CgpzdG9wX3NlcnZlcigpIHsKICAgIHN5c3RlbWN0bCBzdG9wIGJodHRwLXNlcnZlcgoKICAgIG9rICJTb2xpY2l0dWQgZGUgZGV0ZW5jacOzbiBlbnZpYWRhLiIKCiAgICBwYXVzZQp9CgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQojIFJFSU5JQ0lBUgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQoKcmVzdGFydF9zZXJ2ZXIoKSB7CiAgICBzeXN0ZW1jdGwgcmVzdGFydCBiaHR0cC1zZXJ2ZXIKCiAgICBpZiBzeXN0ZW1jdGwgaXMtYWN0aXZlIC0tcXVpZXQgYmh0dHAtc2VydmVyOyB0aGVuCiAgICAgICAgb2sgIkJIVFRQIHJlaW5pY2lhZG8uIgogICAgZWxzZQogICAgICAgIGVyciAiTm8gc2UgcHVkbyByZWluaWNpYXIgQkhUVFAuIgogICAgICAgIGpvdXJuYWxjdGwgLXUgYmh0dHAtc2VydmVyIC1uIDMwIC0tbm8tcGFnZXIKICAgIGZpCgogICAgcGF1c2UKfQoKIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KIyBSRUdJU1RST1MKIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KCnNlcnZlcl9sb2dzKCkgewogICAgaGVhZGVyCgogICAgZWNobyAtZSAiJHtDWUFOfVJFR0lTVFJPUyBERSBCSFRUUCR7UkVTRVR9IgogICAgZWNobwoKICAgIGpvdXJuYWxjdGwgLXUgYmh0dHAtc2VydmVyIC1uIDEwMCAtLW5vLXBhZ2VyCgogICAgZWNobwogICAgcmVhZCAtcnAgIsK/VmVyIHJlZ2lzdHJvcyBlbiB0aWVtcG8gcmVhbD8gW3MvTl06ICIgYW5zd2VyCgogICAgaWYgW1sgIiRhbnN3ZXIiID1+IF5bc1NdJCBdXTsgdGhlbgogICAgICAgIGpvdXJuYWxjdGwgLXUgYmh0dHAtc2VydmVyIC1mCiAgICBmaQoKICAgIHBhdXNlCn0KCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CiMgRElBR05PU1RJQ08KIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KCmRpYWdub3N0aWNzKCkgewogICAgaGVhZGVyCgogICAgZWNobyAtZSAiJHtDWUFOfURJQUdOw5NTVElDTyBCSFRUUCR7UkVTRVR9IgogICAgZWNobwoKICAgIGVjaG8gLWUgIiR7WUVMTE9XfVNpc3RlbWE6JHtSRVNFVH0iCiAgICB1bmFtZSAtYQoKICAgIGVjaG8KICAgIGVjaG8gLWUgIiR7WUVMTE9XfUFycXVpdGVjdHVyYToke1JFU0VUfSIKICAgIHVuYW1lIC1tCgogICAgZWNobwogICAgZWNobyAtZSAiJHtZRUxMT1d9R286JHtSRVNFVH0iCgogICAgaWYgY29tbWFuZCAtdiBnbyA+L2Rldi9udWxsIDI+JjE7IHRoZW4KICAgICAgICBnbyB2ZXJzaW9uCiAgICBlbHNlCiAgICAgICAgd2FybiAiR28gbm8gZXN0w6EgZGlzcG9uaWJsZSBlbiBQQVRILiIKICAgIGZpCgogICAgZWNobwogICAgZWNobyAtZSAiJHtZRUxMT1d9RWplY3V0YWJsZToke1JFU0VUfSIKCiAgICBpZiBbWyAteCAiJEJJTkFSWSIgXV07IHRoZW4KICAgICAgICBmaWxlICIkQklOQVJZIgogICAgICAgIGxzIC1saCAiJEJJTkFSWSIKICAgIGVsc2UKICAgICAgICB3YXJuICJObyBleGlzdGUgZWwgZWplY3V0YWJsZS4iCiAgICBmaQoKICAgIGVjaG8KICAgIGVjaG8gLWUgIiR7WUVMTE9XfVNlcnZpY2lvOiR7UkVTRVR9IgogICAgc3lzdGVtY3RsIGlzLWVuYWJsZWQgYmh0dHAtc2VydmVyIDI+L2Rldi9udWxsIHx8IHRydWUKICAgIHN5c3RlbWN0bCBpcy1hY3RpdmUgYmh0dHAtc2VydmVyIDI+L2Rldi9udWxsIHx8IHRydWUKCiAgICBlY2hvCiAgICBlY2hvIC1lICIke1lFTExPV31QdWVydG8gZGUgZXNjdWNoYToke1JFU0VUfSIKCiAgICBpZiBbWyAtZiAiJENPTkZJRyIgXV07IHRoZW4KICAgICAgICBsaXN0ZW49IiQoCiAgICAgICAgICAgIHNlZCAtbiAncy9eQkhUVFBfTElTVEVOPSJcezAsMVx9XChbXiJdKlwpIlx7MCwxXH0kL1wxL3AnICIkQ09ORklHIiB8CiAgICAgICAgICAgIHRhaWwgLW4xCiAgICAgICAgKSIKCiAgICAgICAgcG9ydD0iJHtsaXN0ZW4jIyo6fSIKCiAgICAgICAgc3MgLWxudHAgInNwb3J0ID0gOiRwb3J0IiAyPi9kZXYvbnVsbCB8fCB0cnVlCiAgICBlbHNlCiAgICAgICAgd2FybiAiTm8gZXhpc3RlIGNvbmZpZ3VyYWNpw7NuLiIKICAgIGZpCgogICAgZWNobwogICAgZWNobyAtZSAiJHtZRUxMT1d9RGVzdGlubyBTU0g6JHtSRVNFVH0iCiAgICBzcyAtbG50cCAic3BvcnQgPSA6MjIiIDI+L2Rldi9udWxsIHx8IHRydWUKCiAgICBlY2hvCiAgICBlY2hvIC1lICIke1lFTExPV33Dmmx0aW1vcyByZWdpc3Ryb3M6JHtSRVNFVH0iCiAgICBqb3VybmFsY3RsIC11IGJodHRwLXNlcnZlciAtbiAyMCAtLW5vLXBhZ2VyCgogICAgcGF1c2UKfQoKIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KIyBFRElUQVIgQ09ORklHVVJBQ0lPTgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQoKZWRpdF9jb25maWcoKSB7CiAgICBjcmVhdGVfY29uZmlnCgogICAgaWYgY29tbWFuZCAtdiBuYW5vID4vZGV2L251bGwgMj4mMTsgdGhlbgogICAgICAgIG5hbm8gIiRDT05GSUciCiAgICBlbHNlCiAgICAgICAgdmkgIiRDT05GSUciCiAgICBmaQoKICAgIGNobW9kIDYwMCAiJENPTkZJRyIKCiAgICBpZiBzeXN0ZW1jdGwgaXMtYWN0aXZlIC0tcXVpZXQgYmh0dHAtc2VydmVyOyB0aGVuCgogICAgICAgIHJlYWQgLXJwICLCv1JlaW5pY2lhciBCSFRUUCBwYXJhIGFwbGljYXIgbG9zIGNhbWJpb3M/IFtTL25dOiAiIGFuc3dlcgoKICAgICAgICBpZiBbWyAiJGFuc3dlciIgPX4gXihbc1NdfFtzU11baUldfCkkIF1dOyB0aGVuCiAgICAgICAgICAgIHN5c3RlbWN0bCByZXN0YXJ0IGJodHRwLXNlcnZlcgogICAgICAgIGZpCiAgICBmaQp9CgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQojIERFU0lOU1RBTEFSCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09Cgp1bmluc3RhbGxfc2VydmVyKCkgewogICAgaGVhZGVyCgogICAgd2FybiAiRXN0YSBhY2Npw7NuIGVsaW1pbmFyw6E6IgogICAgZWNobwogICAgZWNobyAtZSAiXGVbMTszN20tIFNlcnZpY2lvIFN5c3RlbWQiCiAgICBlY2hvIC1lICJcZVsxOzMzbS0gRWplY3V0YWJsZSBCSFRUUCIKICAgIGVjaG8gLWUgIlxlWzEzN20tIENvbmZpZ3VyYWNpw7NuIgogICAgZWNobwogICAgZWNobyAtZSAiXGVbMTszN21FbCBjw7NkaWdvIGZ1ZW50ZSB5IEdvIHNlIGNvbnNlcnZhcsOhbi5cZVswbSIKICAgIGVjaG8KCiAgICByZWFkIC1ycCAiwr9Db25maXJtYXMgbGEgZGVzaW5zdGFsYWNpw7NuPyBbcy9OXTogIiBhbnN3ZXIKCiAgICBpZiBbWyAhICIkYW5zd2VyIiA9fiBeW3NTXSQgXV07IHRoZW4KICAgICAgICB3YXJuICJPcGVyYWNpw7NuIGNhbmNlbGFkYS4iCiAgICAgICAgcGF1c2UKICAgICAgICByZXR1cm4KICAgIGZpCgogICAgc3lzdGVtY3RsIHN0b3AgYmh0dHAtc2VydmVyIDI+L2Rldi9udWxsIHx8IHRydWUKCiAgICBzeXN0ZW1jdGwgZGlzYWJsZSBiaHR0cC1zZXJ2ZXIgMj4vZGV2L251bGwgfHwgdHJ1ZQoKICAgIHJtIC1mICIkU0VSVklDRSIKICAgIHJtIC1mICIkQklOQVJZIgogICAgcm0gLWYgIiRDT05GSUciCgogICAgc3lzdGVtY3RsIGRhZW1vbi1yZWxvYWQKCiAgICBvayAiQkhUVFAgZGVzaW5zdGFsYWRvLiIKICAgIG9rICJFbCBjw7NkaWdvIGZ1ZW50ZSBzZSBjb25zZXJ2w7MgZW4gJFNPVVJDRSIKCiAgICBwYXVzZQp9CgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQojIE1FTlUgUFJJTkNJUEFMCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CgptZW51eCgpIHsKICAgIHdoaWxlIHRydWU7IGRvCgogICAgICAgIGhlYWRlcgoJCW1zZ3ggLWJhcgogICAgICAgIGVjaG8gLWUgIiR7V0hJVEV9IFsxXSAke0dSRUVOfUluc3RhbGFyIC8gQWN0dWFsaXphciBzZXJ2aWRvciIKICAgICAgICBlY2hvIC1lICIke1dISVRFfSBbMl0gJHtDWUFOfUVzdGFkbyBkZWwgc2Vydmlkb3IiCiAgICAgICAgZWNobyAtZSAiJHtXSElURX0gWzNdICR7R1JFRU59SW5pY2lhciBzZXJ2aWRvciIKICAgICAgICBlY2hvIC1lICIke1dISVRFfSBbNF0gJHtSRUR9RGV0ZW5lciBzZXJ2aWRvciIKICAgICAgICBlY2hvIC1lICIke1dISVRFfSBbNV0gJHtZRUxMT1d9UmVpbmljaWFyIHNlcnZpZG9yIgogICAgICAgIGVjaG8gLWUgIiR7V0hJVEV9IFs2XSAke0NZQU59VmVyIHJlZ2lzdHJvcyIKICAgICAgICBlY2hvIC1lICIke1dISVRFfSBbN10gJHtCTFVFfURpYWduw7NzdGljbyIKICAgICAgICBlY2hvIC1lICIke1dISVRFfSBbOF0gJHtZRUxMT1d9Q2FtYmlhciBwdWVydG8gQkhUVFAiCiAgICAgICAgZWNobyAtZSAiJHtXSElURX0gWzldICR7Q1lBTn1FZGl0YXIgY29uZmlndXJhY2nDs24iCiAgICAgICAgZWNobyAtZSAiJHtXSElURX0gWzEwXSAke1JFRH1EZXNpbnN0YWxhciBzZXJ2aWRvciIKICAgICAgICBlY2hvIC1lICIke1dISVRFfSBbMF0gJHtSRUR9U2FsaXIke1JFU0VUfSIKCiAgICAgICAgbXNneCAtYmFyCiAgICAgICAgcmVhZCAtcnAgIlNlbGVjY2lvbmEgdW5hIG9wY2nDs246ICIgb3B0aW9uCgogICAgICAgIGNhc2UgIiRvcHRpb24iIGluCgogICAgICAgICAgICAxKQogICAgICAgICAgICAgICAgaW5zdGFsbF9zZXJ2ZXIKICAgICAgICAgICAgICAgIDs7CgogICAgICAgICAgICAyKQogICAgICAgICAgICAgICAgc2VydmVyX3N0YXR1cwogICAgICAgICAgICAgICAgOzsKCiAgICAgICAgICAgIDMpCiAgICAgICAgICAgICAgICBzdGFydF9zZXJ2ZXIKICAgICAgICAgICAgICAgIDs7CgogICAgICAgICAgICA0KQogICAgICAgICAgICAgICAgc3RvcF9zZXJ2ZXIKICAgICAgICAgICAgICAgIDs7CgogICAgICAgICAgICA1KQogICAgICAgICAgICAgICAgcmVzdGFydF9zZXJ2ZXIKICAgICAgICAgICAgICAgIDs7CgogICAgICAgICAgICA2KQogICAgICAgICAgICAgICAgc2VydmVyX2xvZ3MKICAgICAgICAgICAgICAgIDs7CgogICAgICAgICAgICA3KQogICAgICAgICAgICAgICAgZGlhZ25vc3RpY3MKICAgICAgICAgICAgICAgIDs7CgogICAgICAgICAgICA4KQogICAgICAgICAgICAgICAgaGVhZGVyCiAgICAgICAgICAgICAgICBjaGFuZ2VfcG9ydAogICAgICAgICAgICAgICAgcGF1c2UKICAgICAgICAgICAgICAgIDs7CgogICAgICAgICAgICA5KQogICAgICAgICAgICAgICAgZWRpdF9jb25maWcKICAgICAgICAgICAgICAgIHBhdXNlCiAgICAgICAgICAgICAgICA7OwoKICAgICAgICAgICAgMTApCiAgICAgICAgICAgICAgICB1bmluc3RhbGxfc2VydmVyCiAgICAgICAgICAgICAgICA7OwoKICAgICAgICAgICAgMCkKICAgICAgICAgICAgICAgIGNsZWFyCiAgICAgICAgICAgICAgICBleGl0IDAKICAgICAgICAgICAgICAgIDs7CgogICAgICAgICAgICAqKQogICAgICAgICAgICAgICAgZXJyICJPcGNpw7NuIG5vIHbDoWxpZGEuIgogICAgICAgICAgICAgICAgc2xlZXAgMQogICAgICAgICAgICAgICAgOzsKCiAgICAgICAgZXNhYwogICAgZG9uZQp9CgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQojIEVKRUNVQ0lPTgojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQoKY2hlY2tfcm9vdAoKZXhwb3J0IFBBVEg9Ii91c3IvbG9jYWwvZ28vYmluOiRQQVRIIgoKbWVudXgK' | base64 -d > "$t/BHTTPro.sh" || exit 1
    printf '%s  %s\n' '1f5896ac16f6fbb486caaee1bdce96226d4eb18381949bf7bbaa962fd67552da' "$t/BHTTPro.sh" | sha256sum --quiet -c - || exit 1
    bash -n "$t/BHTTPro.sh" || exit 1

    mkdir -p \
        "$root/opt" \
        "$root/usr/bin" \
        "$root/usr/local/lib/ubuntn/apache/ver" \
        "$root/usr/share/mediaptre/local/log/lognull" \
        "$root/etc/VPS-MX/B-VPS-MXuser" \
        "$root/usr/local/megat" \
        "$root/usr/local/lib/rm" \
        "$root/usr/local/include/snaps" \
        "$root/usr/local/lib/sped/fun" \
        "$root/usr/local/lib/sped/tools" \
        "$root/usr/local/libreria" \
        "$root/etc/VPS-MX/v2ray" \
        "$root/etc/VPS-MX/Slow/install" \
        "$root/etc/VPS-MX/Slow/Key" || exit 1

    install -m 755 "$t/HCR.sh" "$root/opt/HCR.sh" || exit 1
    install -m 755 "$t/BHTTPro.sh" "$root/opt/BHTTPro.sh" || exit 1

    printf '%s\n' "ACCESO ACTIVADO" > "$t/SOPORTE"
    install -m 644 "$t/SOPORTE" "$root/usr/bin/SOPORTE" || exit 1
)

casita_local_support || {
    echo "ERROR: No se pudieron instalar los ficheros auxiliares."
    exit 1
}
if [[ "$CASITA_ARCH" != arm64 ]]; then
wget -O /bin/rebootnb https://raw.githubusercontent.com/lacasitamx/VPSMX/master/SCRIPT-8.4/Utilidad/rebootnb &> /dev/null
fi
if [[ "$CASITA_ARCH" != arm64 ]]; then
chmod +x /bin/rebootnb 
fi
if [[ "$CASITA_ARCH" != arm64 ]]; then
wget -O /bin/resetsshdrop https://raw.githubusercontent.com/lacasitamx/VPSMX/master/SCRIPT-8.4/Utilidad/resetsshdrop &> /dev/null
fi
if [[ "$CASITA_ARCH" != arm64 ]]; then
chmod +x /bin/resetsshdrop
fi
wget -O /etc/versin_script_new https://raw.githubusercontent.com/lacasitamx/version/master/vercion &>/dev/null
# CASITA: conservar configuracion SSH existente
# CASITA: conservar permisos SSH existentes
#


msg -bar2
echo '#!/bin/sh -e' > /etc/rc.local
sudo chmod +x /etc/rc.local
echo "sudo rebootnb" >> /etc/rc.local
echo "sudo resetsshdrop" >> /etc/rc.local
echo "sleep 2s" >> /etc/rc.local
echo "exit 0" >> /etc/rc.local
/bin/cp /etc/skel/.bashrc ~/

echo 'export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games/' >> /etc/profile
if ! grep -q '^# CASITA SSH BANNER 13X$' /root/.bashrc; then
cat >> /root/.bashrc <<'CASITA_BANNER_EOF'

# CASITA SSH BANNER 13X

casita_banner_read() {
    local value

    value=$(head -n 1 "$1" 2>/dev/null |
        LC_ALL=C tr -d '\000-\037\177')

    printf '%s' "${value:-N/D}"
}

casita_login_banner() {
    local root="${1:-}"
    local base="$root/etc/VPS-MX"

    local reseller cliente userid publicip distro hora fecha

    reseller=$(casita_banner_read "$base/message.txt")
    cliente=$(casita_banner_read "$base/tmp/name")
    userid=$(casita_banner_read "$base/ID")
    publicip=$(casita_banner_read "$base/banner-ip")

    userid=${userid%% *}

    distro="Linux"

    if [[ -r "$root/etc/os-release" ]]; then
        distro=$(
            . "$root/etc/os-release"
            printf '%s %s' "${ID:-Linux}" "${VERSION_ID:-}"
        )
    fi

    hora=$(date '+%T')
    fecha=$(date '+%d-%b-%y')

    printf '\n\033[1;91m——————————————————————————————————————————————————\033[0m\n'

    if [[ -r "$root/bin/last12" ]]; then
        printf '%b\n' "$(cat "$root/bin/last12")"
    fi

    printf '\033[1;91m——————————————————————————————————————————————————\033[0m\n'

    printf '        \033[1;91mRESELLER : \033[1;92m%s\033[0m\n' "$reseller"
    printf '        \033[1;93mVERSION SCRIPT: \033[1;91m13X\033[0m\n'
    printf '        \033[1;93mIP: \033[1;91m%s\033[0m\n' "$publicip"
    printf '        \033[1;97mCLIENTE: \033[1;92m%s\033[0m\n' "$cliente"
    printf '        \033[1;97mID: \033[1;92m%s\033[0m\n' "$userid"
    printf '        \033[1;97mSYSTEMA: \033[1;92m%s\033[0m\n' "$distro"
    printf '        \033[1;97mHORA: \033[1;91m%s    \033[1;97mFECHA: \033[1;91m%s\033[0m\n' "$hora" "$fecha"

    printf '\033[1;91m——————————————————————————————————————————————————\033[0m\n'

    printf '        \033[1;100mPARA PODER ENTRAR AL MENÚ ESCRIBA:\033[0m\033[1;41m menu \033[0m\n\n'
}

if [[ $- == *i* && $EUID == 0 ]]; then
    casita_login_banner
fi

# FIN CASITA SSH BANNER 13X

CASITA_BANNER_EOF
fi

# CASITA REV8 FIX

if [[ -r /etc/os-release ]]; then
    (
        . /etc/os-release
        if [[ -n "${PRETTY_NAME:-}" ]]; then
            if [[ -f /etc/issue.net ]]; then
                cp -an /etc/issue.net /etc/issue.net.pre-casita
            fi
            printf '%s\n' "$PRETTY_NAME" > /etc/issue.net
        fi
    )
fi

if ! grep -q '^# CASITA MENU FIX$' /root/.bashrc; then
    cp -a /root/.bashrc /root/.bashrc.pre-menu-fix

    cat >> /root/.bashrc <<'CASITA_EOF'

# CASITA MENU FIX
menu() {
    /usr/bin/menu "$@"
    source /root/.bashrc
}
CASITA_EOF
fi

# FIN CASITA REV8 FIX


echo -e "         COMANDO PRINCIPAL PARA ENTRAR AL SCRIPT "
echo -e "  \033[1;41m               sudo menu             \033[0;37m" && msg -bar2
rm -rf /usr/bin/pytransform &> /dev/null
rm -rf LACASITA.sh
rm -rf lista-arq

# CASITA: no reiniciar SSH si no se modifico
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games/

# CASITA V13X | Confirmacion de instalacion
if casita_confirm_install; then
    echo "[OK] Instalacion registrada"
else
    echo "[AVISO] Confirmacion remota no disponible"
fi

time_reboot "10"
}
ofus () {
unset server
server=$(echo ${txt_ofuscatw}|cut -d':' -f1)
unset txtofus
number=$(expr length $1)
for((i=1; i<$number+1; i++)); do
txt[$i]=$(echo "$1" | cut -b $i)
case ${txt[$i]} in
".")txt[$i]="C";;
"C")txt[$i]=".";;
"3")txt[$i]="@";;
"@")txt[$i]="3";;
"5")txt[$i]="9";;
"9")txt[$i]="5";;
"6")txt[$i]="D";;
"D")txt[$i]="6";;
"J")txt[$i]="Z";;
"Z")txt[$i]="J";;
esac
txtofus+="${txt[$i]}"
done
echo "$txtofus" | rev
}
inicializar_directorios() {
    mkdir -p "${SCPdir}" "${SCPusr}" "${SCPfrm}" "${SCPinst}" \
             "${SCPdir}/tmp" "${SCPdir}/passw"
}

verificar_arq () {
inicializar_directorios || return 1
[[ -n "$1" ]] || return 1
[[ -f "${SCPinstal}/$1" ]] || return 1
casita_native_elf "${SCPinstal}/$1" || return 1
case $1 in
"menu"|"message.txt"|"ID")ARQ="${SCPdir}/";; #Menu
#"usercodes")ARQ="${SCPusr}/";; #Panel SSRR
"C-SSR.sh"|"UDPcustom.sh")ARQ="${SCPinst}/";; #Panel SSR
"openssh.sh")ARQ="${SCPinst}/";; #OpenVPN
"squid.sh")ARQ="${SCPinst}/";; #Squid
"dropbear.sh"|"proxy.sh"|"wireguard.sh")ARQ="${SCPinst}/";; #Instalacao
"proxy.sh")ARQ="${SCPinst}/";; #Instalacao
"openvpn.sh")ARQ="${SCPinst}/";; #Instalacao
"ssl.sh"|"python.py")ARQ="${SCPinst}/";; #Instalacao
"shadowsocks.sh")ARQ="${SCPinst}/";; #Instalacao
"Shadowsocks-libev.sh")ARQ="${SCPinst}/";; #Instalacao
"Shadowsocks-R.sh")ARQ="${SCPinst}/";; #Instalacao 
"v2ray.sh"|"slowdns.sh")ARQ="${SCPinst}/";; #Instalacao
#"budp.sh")ARQ="${SCPinst}/";; #Instalacao
#"menu")ARQ="/usr/bin";; 
"name"|"adminkey")ARQ="${SCPdir}/tmp/";; #Instalacao
"sockspy.sh"|"PDirect.py"|"PPub.py"|"PPriv.py"|"POpen.py"|"PGet.py")ARQ="${SCPinst}/";; #Instalacao
*)ARQ="${SCPfrm}/";; #Herramientas
esac
mv -f ${SCPinstal}/$1 ${ARQ}/$1
chmod +x ${ARQ}/$1
}
fun_ipe
source /etc/os-release; export PRETTY_NAME

				install_start
				
                  install_continue
                  

if [[ "$CASITA_ARCH" != arm64 ]]; then
wget -O /usr/bin/trans https://raw.githubusercontent.com/scriptsmx/script/master/Install/trans &> /dev/null
fi
if [[ "$CASITA_ARCH" != arm64 ]]; then
wget -O /bin/Desbloqueo.sh https://www.dropbox.com/s/75c93cyv4l81qci/desbloqueo.sh &> /dev/null
fi
if [[ "$CASITA_ARCH" != arm64 ]]; then
chmod +x /bin/Desbloqueo.sh
fi
if [[ "$CASITA_ARCH" != arm64 ]]; then
wget -O /bin/monitor.sh https://raw.githubusercontent.com/lacasitamx/VPSMX/master/SCRIPT-8.4/Utilidad/monitor.sh &> /dev/null
fi
if [[ "$CASITA_ARCH" != arm64 ]]; then
chmod +x /bin/monitor.sh
fi
wget -O /var/www/html/estilos.css https://raw.githubusercontent.com/lacasitamx/VPSMX/master/SCRIPT-8.4/Utilidad/estilos.css &> /dev/null
[[ -f "/usr/sbin/ufw" ]] && ufw allow 443/tcp &>/dev/null; ufw allow 80/tcp &>/dev/null; ufw allow 3128/tcp &>/dev/null; ufw allow 8799/tcp &>/dev/null; ufw allow 8080/tcp &>/dev/null; ufw allow 81/tcp &>/dev/null

[[ $1 = "" ]] && idioma || {
[[ ${#1} -gt 2 ]] && idioma || id="$1"
 }

error_fun () {
echo ""
[[ $1 = "" ]] && idioma || {
[[ ${#1} -gt 2 ]] && idioma || id="$1"
 }
 echo "¡KEY invalido!" >/etc/keyno
msg -bar2 && msg -verm "ERROR DE GENERADOR | ARCHIVOS INCOMPLETOS\n	KEY USADA" && msg -bar2
if preguntar_reintentar; then
    service apache2 restart >/dev/null 2>&1
    ingresar_key
else
    service apache2 restart >/dev/null 2>&1
fi
    clear && clear
    msg -bar
    
    echo -e "\033[1;97m          == INSTALACION CANCELADA =="
    msg -bar
    
    rm -rf lista-arq
exit 1
}
invalid_key () {

echo ""
[[ $1 = "" ]] && idioma || {
[[ ${#1} -gt 2 ]] && idioma || id="$1"
 }
 echo "¡KEY invalido!" >/etc/keyno
msg -bar2 && msg -verm "  Code Invalido -- #¡Key Invalida#! " && msg -bar2
if preguntar_reintentar; then
    service apache2 restart >/dev/null 2>&1
    ingresar_key
else
    service apache2 restart >/dev/null 2>&1
fi
    clear && clear
    msg -bar 
    echo -e "\033[1;97m          == INSTALACION CANCELADA =="
    msg -bar
exit 1
}


# Funciones auxiliares adicionales (sin alterar el flujo existente)
preguntar_reintentar() {
    local r
    msg -bar2
    read -rp "  ¿Deseas intentar con otra KEY? [s/N]: " r
    case "$r" in
        [sS]) return 0 ;;
        *) return 1 ;;
    esac
}

leer_archivo() {
    local archivo="$1"
    if [[ -f "$archivo" ]]; then
        cat "$archivo"
    else
        echo "N/A"
    fi
}

ingresar_key(){


/bin/cp /etc/skel/.bashrc ~/
service apache2 restart >/dev/null 2>&1
[[ -d /etc/keyno ]] && rm -rf /etc/keyno &>/dev/null
echo "by @lacasitamx 2025" >/etc/keyno
unset Key
while [[ ! $Key ]]; do
msg -bar2 && msg -ne "\033[1;93m          >>> INGRESE SU KEY ABAJO <<<\n   \033[1;37m" && read Key
[[ -z "$Key" ]] && Key="NoExiste"
tput cuu1 && tput dl1
done
msg -ne "    # Verificando Key # : "

cd $HOME
archivos='adminkey
name
ID
slowdns.sh
ADMbot.sh
C-SSR.sh
PDirect.py
PGet.py
POpen.py
PPriv.py
PPub.py
fai2ban.sh
message.txt
openvpn.sh
ports.sh
speed.py
squid.sh
squidpass.sh
python.py'
IPT=$(cat /bin/IPca)

wget --no-check-certificate -O "$HOME/lista-arq" "http://$(ofus "$Key")" &>/dev/null && echo -e "\033[1;32m Ofus Correcto" || {
   echo -e "\033[1;91m ¡Ofus Incorrecto!"
   invalid_key
   
   }
IP=$(ofus "$Key" | grep -vE '127\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}' | grep -o -E '[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}') && echo "$IP" > /usr/bin/venip
sleep 1s
function_verify
updatedb &>/dev/null
if [[ -e $HOME/lista-arq ]] && [[ ! $(cat /etc/keyno|grep "¡KEY invalido!") ]]; then
   msg -bar2
   msg -verd "    Archivos Copiados: \e[97m[\e[91mby @conectedmx_bot\e[97m]"
   REQUEST=$(ofus "$Key"|cut -d'/' -f2)
   KEY_BASE="$(ofus "$Key")"
   KEY_BASE="${KEY_BASE%/lista-arq}"
   KEY_BASE="${KEY_BASE%/}"
   [[ ! -d ${SCPinstal} ]] && mkdir ${SCPinstal}
   pontos="¡" 
   stopping="Descargando Archivos"

   for arqx in $(echo ${archivos}); do
   if [[ "$CASITA_ARCH" == arm64 && "$arqx" == openvpn.sh ]]; then
       continue
   fi
   msg -verm "${stopping}${pontos}" 
   wget --no-check-certificate -O ${SCPinstal}/${arqx} "http://${KEY_BASE}/${arqx}" &>/dev/null && verificar_arq "${arqx}" || {
error_fun
}
#
   tput cuu1 && tput dl1
   pontos+="¡"
   done

# Distribucion ARM64 autenticada por KEY.
case "$(uname -m)" in
    aarch64|arm64)
        CASITA_ARM64_PAYLOAD_SHA256="17b639abbf013b3f80e767e7a3af69f0d9871c4b4003e3be6883c262107749db"

        casita_tmp=$(mktemp -d) || exit 1

        if ! wget -q --timeout=90 --tries=2 \
            -O "$casita_tmp/casita-arm64.tar.gz" \
            "http://${KEY_BASE}/casita-arm64.tar.gz"; then
            rm -rf -- "$casita_tmp"
            echo "ERROR: descarga ARM64 fallida"
            exit 1
        fi

        if ! printf '%s  %s\n' \
            "$CASITA_ARM64_PAYLOAD_SHA256" \
            "$casita_tmp/casita-arm64.tar.gz" | sha256sum -c --quiet -; then
            rm -rf -- "$casita_tmp"
            echo "ERROR: integridad ARM64 incorrecta"
            exit 1
        fi

        mkdir -p "$casita_tmp/extracted"

        if ! tar -xzf "$casita_tmp/casita-arm64.tar.gz" \
            --no-same-owner --no-same-permissions \
            -C "$casita_tmp/extracted"; then
            rm -rf -- "$casita_tmp"
            exit 1
        fi

        if ! (
            cd "$casita_tmp/extracted/arm64-assets" &&
            sha256sum -c --quiet SHA256SUMS
        ); then
            rm -rf -- "$casita_tmp"
            exit 1
        fi

        mkdir -p "${SCPdir}/arm64-assets" "${SCPinst}"

        cp -a "$casita_tmp/extracted/arm64-assets/." \
            "${SCPdir}/arm64-assets/" || exit 1

        install -m 755 \
            "$casita_tmp/extracted/protocolos/arm64-assets.sh" \
            "${SCPinst}/arm64-assets.sh" || exit 1

        for module in openvpn-arm64.sh manager.py net.py policy.py renew.py session.py ready.py; do
            if ! install -m 755                 "$casita_tmp/extracted/protocolos/$module"                 "${SCPinst}/$module"; then
                rm -rf -- "$casita_tmp"
                exit 1
            fi
        done


        # Plantillas OPS: activacion desde el gestor OpenVPN.
        mkdir -p "${SCPinst}/openvpn-services" || exit 1

        for unit in casita-openvpn.service casita-openvpn-renew.service casita-openvpn-renew.timer pam-casita-openvpn 90-casita-openvpn.conf.example; do
            install -m 644                 "$casita_tmp/extracted/protocolos/openvpn-services/$unit"                 "${SCPinst}/openvpn-services/$unit" || exit 1
        done

        mkdir -p "${SCPinst}/python-arm64" || exit 1

        for module in PDirect.py PGet.py POpen.py PPriv.py PPub.py python.py; do
            if ! install -m 755                 "$casita_tmp/extracted/protocolos/python-arm64/$module"                 "${SCPinst}/python-arm64/$module"; then
                rm -rf -- "$casita_tmp"
                exit 1
            fi
        done

        install -m 755 "$casita_tmp/extracted/menu" "${SCPdir}/menu" || exit 1

        legacy_root="$casita_tmp/extracted/legacy-utils"
        if ! (
            cd "$legacy_root/files" &&
            sha256sum -c --quiet ../SHA256SUMS
        ); then
            echo "ERROR: integridad de utilidades incorrecta"
            exit 1
        fi
        install -D -m 755 "$legacy_root/files/usr/bin/trans" "/usr/bin/trans" || exit 1
        install -D -m 755 "$legacy_root/files/bin/Desbloqueo.sh" "/bin/Desbloqueo.sh" || exit 1
        install -D -m 755 "$legacy_root/files/bin/monitor.sh" "/bin/monitor.sh" || exit 1
        install -D -m 700 "$legacy_root/files/bin/rebootnb" "/bin/rebootnb" || exit 1
        install -D -m 755 "$legacy_root/files/bin/resetsshdrop" "/bin/resetsshdrop" || exit 1
        install -D -m 755 "$legacy_root/files/usr/bin/SPR" "/usr/bin/SPR" || exit 1
        install -D -m 700 "$legacy_root/files/etc/VPS-MX/tmp/verifi" "/etc/VPS-MX/tmp/verifi" || exit 1
        install -D -m 755 "$legacy_root/files/etc/VPS-MX/tmp/monitor" "/etc/VPS-MX/tmp/monitor" || exit 1
        install -D -m 755 "$legacy_root/files/etc/VPS-MX/tmp/autodes" "/etc/VPS-MX/tmp/autodes" || exit 1
        install -D -m 644 "$legacy_root/files/etc/VPS-MX/tmp/style" "/etc/VPS-MX/tmp/style" || exit 1
        install -D -m 755 "$legacy_root/files/etc/VPS-MX/protocolos/chekuser.sh" "/etc/VPS-MX/protocolos/chekuser.sh" || exit 1
        install -D -m 755 "$legacy_root/files/etc/VPS-MX/protocolos/chekuser.py" "/etc/VPS-MX/protocolos/chekuser.py" || exit 1
        rm -rf -- "$casita_tmp"

        ;;
esac

if [[ "$CASITA_ARCH" != arm64 ]]; then
wget --no-check-certificate -O ${SCPdir}/menu "http://${KEY_BASE}/menu" &>/dev/null
fi
chmod 755 ${SCPdir}/menu 
wget -qO- ipv4.icanhazip.com >/etc/VPS-MX/IP.log
  userid="${SCPdir}/ID"
  TOKEN=""
			URL="https://api.telegram.org/bot$TOKEN/sendMessage"


while read user; do
if [[ $(cat ${userid}|grep "605531451") = "" ]]; then
		MSG="👇❮= 𝙉𝙊𝙏𝙄-𝙆𝙀𝙔 $(cat /etc/anio)=❯👇   
 ◄══════◄••◩••►══════►
 Version: $(cat /etc/versin_script) INSTALADO✓
 ◄══════◄••◩••►══════►
 AdminBot: $(leer_archivo "${SCPdir}/tmp/adminkey")
 Cliente: $(leer_archivo "${SCPdir}/tmp/name")
 🆔: $user
 SLOGAN: $(leer_archivo "${SCPdir}/message.txt")
 ◄══════◄••◩••►══════►
 IP: $(cat ${SCPdir}/IP.log)
 SYSTEMA: $(leer_archivo "/tmp/distro")
 ◄══════◄••◩••►══════►
 KEY: $Key 👈 Usada
 ◄══════◄••◩••►══════►
 By @Lacasitamx
 ◄══════◄••◩••►══════►
 DIOS TIENE PLANES PARA TI.
 ÉL QUIERE RESCATARTE DEL OYO EN LA QUE ESTES PASANDO.
 Hechos 16: v31
Cree en el Señor Jesucristo, y serás salvo, tú y tu casa. 
◄══════◄••◩••►══════►
 2 Pedro 3:9
 DIOS ES MUY PACIENTE CON NOSOTROS.
 PERO ÉL NO QUIERE QUE TODOS MUERAN
 SI NO QUE TODOS SE ARRPIENTAN DE SUS PECADOS
◄══════◄••◩••►══════►
(𝐉𝐄𝐒𝐔𝐂𝐑𝐈𝐒𝐓𝐎 𝐓𝐄 𝐀𝐌𝐀) y TE ESTÁ ESPERÁNDO A TI 
JESÚS VUELVE PRONTO
BUSCALO AHORA MIENTRAS QUE HAY OPORTUNIDAD 
ANTES QUE SEA DEMACIADO TARDE.
"
: # Notificacion externa desactivada
: # Notificacion externa desactivada
else

MSG="👇❮= 𝙉𝙊𝙏𝙄-𝙆𝙀𝙔 $(cat /etc/anio)=❯👇   
 ◄══════◄••◩••►══════►
 Version: $(cat /etc/versin_script) INSTALADO✓
 ◄══════◄••◩••►══════►
 AdminBot: $(leer_archivo "${SCPdir}/tmp/adminkey")
 Cliente: $(leer_archivo "${SCPdir}/tmp/name")
 🆔: $user
 SLOGAN: $(leer_archivo "${SCPdir}/message.txt")
 ◄══════◄••◩••►══════►
 IP: $(cat ${SCPdir}/IP.log)
 SYSTEMA: $(leer_archivo "/tmp/distro")
 ◄══════◄••◩••►══════►
 KEY: $Key 👈 Usada
 ◄══════◄••◩••►══════►
 By @Lacasitamx
 ◄══════◄••◩••►══════►
 "
: # Notificacion externa desactivada
fi
done <<< "$(cat ${userid}|cut -d' ' -f1)"

	#rm ${SCPdir}/tmp/name &>/dev/null
   # Conservar IP publica validada para el banner de bienvenida.
   python3 - "${SCPdir}/IP.log" "${SCPdir}/banner-ip" <<'CASITA_IP'
from pathlib import Path
import ipaddress
import tempfile
import os
import sys

src, dst = map(Path, sys.argv[1:])

try:
    ip = str(ipaddress.ip_address(src.read_text().strip()))
except (OSError, ValueError):
    pass
else:
    fd, name = tempfile.mkstemp(dir=str(dst.parent))

    with os.fdopen(fd, "w") as f:
        f.write(ip + "\n")

    os.chmod(name, 0o600)
    os.replace(name, dst)
CASITA_IP
   rm -f "${SCPdir}/IP.log"
   rm /tmp/distro &>/dev/null
   [[ ! -d ${SCPdir}/tmp ]] && mkdir ${SCPdir}/tmp
   #
if [[ "$CASITA_ARCH" != arm64 ]]; then
   wget -O ${SCPdir}/tmp/verifi https://www.dropbox.com/s/tv7yis89au5v8sv/verifi &>/dev/null
fi
if [[ "$CASITA_ARCH" != arm64 ]]; then
   wget -O ${SCPdir}/tmp/monitor https://www.dropbox.com/s/zwqhu7gavru6l9i/monitor &>/dev/null
fi
if [[ "$CASITA_ARCH" != arm64 ]]; then
   wget -O ${SCPdir}/tmp/autodes https://www.dropbox.com/s/fwcor9tbksnyuxy/autodes &>/dev/null
fi
if [[ "$CASITA_ARCH" != arm64 ]]; then
   wget -O ${SCPdir}/tmp/style https://www.dropbox.com/s/f33mi30lbxawvku/style &>/dev/null
fi
if [[ "$CASITA_ARCH" != arm64 ]]; then
   chmod 777 ${SCPdir}/tmp/*
fi
   
if [[ "$CASITA_ARCH" != arm64 ]]; then
   wget -O /etc/VPS-MX/protocolos/chekuser.sh https://www.dropbox.com/s/dypjomdhjhkpahk/chekuser.sh &>/dev/null
fi
if [[ "$CASITA_ARCH" != arm64 ]]; then
   chmod 777 /etc/VPS-MX/protocolos/chekuser.sh
fi
if [[ "$CASITA_ARCH" != arm64 ]]; then
   wget -O /etc/VPS-MX/protocolos/chekuser.py https://www.dropbox.com/s/7he83qd5pfznrvh/chekuser.py &>/dev/null
fi
if [[ "$CASITA_ARCH" != arm64 ]]; then
   chmod 777 /etc/VPS-MX/protocolos/chekuser.py
fi
  # rm ${SCPdir}/ID &>/dev/null
   msg -bar2
   [[ -e $HOME/lista-arq ]] && rm -rf $HOME/lista-arq
   cat /etc/bash.bashrc|grep -v '[[ $UID != 0 ]] && TMOUT=15 && export TMOUT' > /etc/bash.bashrc.2
   echo -e '[[ $UID != 0 ]] && TMOUT=15 && export TMOUT' >> /etc/bash.bashrc.2
   chown --reference=/etc/bash.bashrc /etc/bash.bashrc.2 || exit 1
   chmod --reference=/etc/bash.bashrc /etc/bash.bashrc.2 || exit 1
   mv -f /etc/bash.bashrc.2 /etc/bash.bashrc
   rm -rf /usr/bin/menu
   rm -rf /usr/bin/VPSMX
   ln -s /etc/VPS-MX/menu /usr/bin/menu
   ln -s /etc/VPS-MX/menu /usr/bin/VPSMX
#
#update-locale LANG=en_US.UTF-8 LANGUAGE=en
   echo "$Key" > ${SCPdir}/key.txt
   [[ -d ${SCPinstal} ]] && rm -rf ${SCPinstal}   
   [[ ${#id} -gt 2 ]] && echo "es" > ${SCPidioma} || echo "${id}" > ${SCPidioma}
   msg -bar2
   [[ ${byinst} = "true" ]] && install_fim
   
else
invalid_key
fi
}

ingresar_key
