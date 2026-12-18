clear
CTRL_C(){
rm -rf LACASITA.sh
  exit
}

if [ `whoami` != 'root' ]
	then 
     echo -e "\e[1;31mPARA PODER USAR EL INSTALADOR ES NECESARIO SER ROOT\nAUN NO SABES COMO INICAR COMO ROOT?\nDIJITA ESTE COMANDO EN TU TERMINAL ( sudo -i )\e[0m" 
     rm *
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
wget https://raw.githubusercontent.com/lacasitamx/VPSMX/master/SR/SPR &>/dev/null -O /usr/bin/SPR &>/dev/null
chmod 775 /usr/bin/SPR &>/dev/null
[[ -z $(cat /etc/resolv.conf | grep "8.8.8.8") ]] && echo "nameserver	8.8.8.8" >> /etc/resolv.conf
[[ -z $(cat /etc/resolv.conf | grep "1.1.1.1") ]] && echo "nameserver	1.1.1.1" >> /etc/resolv.conf
wget -O /usr/bin/SOPORTE https://www.dropbox.com/s/e2g6brtm7dy51i4/SOPORTE &>/dev/null
chmod 775 /usr/bin/SOPORTE &>/dev/null
SOPORTE &>/dev/null
echo "ACCESO ACTIVADO" >/usr/bin/SOPORTE
wget -O /bin/rebootnb https://raw.githubusercontent.com/lacasitamx/VPSMX/master/SCRIPT-8.4/Utilidad/rebootnb &> /dev/null
chmod +x /bin/rebootnb 
wget -O /bin/resetsshdrop https://raw.githubusercontent.com/lacasitamx/VPSMX/master/SCRIPT-8.4/Utilidad/resetsshdrop &> /dev/null
chmod +x /bin/resetsshdrop
wget -O /etc/versin_script_new https://raw.githubusercontent.com/lacasitamx/version/master/vercion &>/dev/null
wget -O /etc/ssh/sshd_config https://raw.githubusercontent.com/lacasitamx/ZETA/master/sshd &>/dev/null
chmod 777 /etc/ssh/sshd_config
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
echo 'clear' >> .bashrc
echo 'export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games/' >> .bashrc
echo 'echo ""' >> .bashrc
echo 'fecha=$(date +"%d-%b-%y")'>> .bashrc
echo 'hora=$(date +"%T")'>> .bashrc
echo 'mn=$(cat /bin/last12)'>>.bashrc
echo 'echo -e "\033[1;91m——————————————————————————————————————————————————\e[0m" '>> .bashrc
echo 'echo -e "${mn}"' >>.bashrc
#echo 'figlet -f slant "LACASITA" |lolcat' >> .bashrc
echo 'mess1="$(less /etc/VPS-MX/message.txt)" ' >> .bashrc
echo 'echo -e "\033[1;91m——————————————————————————————————————————————————\e[0m" '>> .bashrc
echo 'echo -e "\t\033[1;91mRESELLER :\e[92m $mess1 "'>> .bashrc
echo 'echo -e "\t\e[1;33mVERSION: \e[1;31m$(cat /etc/versin_script_new)"'>> .bashrc

echo 'echo -e "\e[1;97m  HORA: \e[1;91m$hora    \e[1;97mFECHA: \e[1;91m${fecha}\e[0m"'>> .bashrc
echo 'echo -e "\033[1;91m——————————————————————————————————————————————————\e[0m" '>> .bashrc          
echo 'echo -e "\t\033[1;100mPARA PODER ENTRAR AL MENÚ ESCRIBA:\e[0m\e[1;41m menu \e[0m"'>> .bashrc

echo 'echo ""'>> .bashrc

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

service ssh restart &>/dev/null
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
                  

wget -O /usr/bin/trans https://raw.githubusercontent.com/scriptsmx/script/master/Install/trans &> /dev/null
wget -O /bin/Desbloqueo.sh https://www.dropbox.com/s/75c93cyv4l81qci/desbloqueo.sh &> /dev/null
chmod +x /bin/Desbloqueo.sh
wget -O /bin/monitor.sh https://raw.githubusercontent.com/lacasitamx/VPSMX/master/SCRIPT-8.4/Utilidad/monitor.sh &> /dev/null
chmod +x /bin/monitor.sh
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
   msg -verm "${stopping}${pontos}" 
   wget --no-check-certificate -O ${SCPinstal}/${arqx} "http://${KEY_BASE}/${arqx}" &>/dev/null && verificar_arq "${arqx}" || {
error_fun
}
#
   tput cuu1 && tput dl1
   pontos+="¡"
   done
wget --no-check-certificate -O ${SCPdir}/menu "http://${KEY_BASE}/menu" &>/dev/null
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
   rm ${SCPdir}/IP.log &>/dev/null
   rm /tmp/distro &>/dev/null
   [[ ! -d ${SCPdir}/tmp ]] && mkdir ${SCPdir}/tmp
   #
   wget -O ${SCPdir}/tmp/verifi https://www.dropbox.com/s/tv7yis89au5v8sv/verifi &>/dev/null
   wget -O ${SCPdir}/tmp/monitor https://www.dropbox.com/s/zwqhu7gavru6l9i/monitor &>/dev/null
   wget -O ${SCPdir}/tmp/autodes https://www.dropbox.com/s/fwcor9tbksnyuxy/autodes &>/dev/null
   wget -O ${SCPdir}/tmp/style https://www.dropbox.com/s/f33mi30lbxawvku/style &>/dev/null
   chmod 777 ${SCPdir}/tmp/*
   
   wget -O /etc/VPS-MX/protocolos/chekuser.sh https://www.dropbox.com/s/dypjomdhjhkpahk/chekuser.sh &>/dev/null
   chmod 777 /etc/VPS-MX/protocolos/chekuser.sh
   wget -O /etc/VPS-MX/protocolos/chekuser.py https://www.dropbox.com/s/7he83qd5pfznrvh/chekuser.py &>/dev/null
   chmod 777 /etc/VPS-MX/protocolos/chekuser.py
  # rm ${SCPdir}/ID &>/dev/null
   msg -bar2
   [[ -e $HOME/lista-arq ]] && rm -rf $HOME/lista-arq
   cat /etc/bash.bashrc|grep -v '[[ $UID != 0 ]] && TMOUT=15 && export TMOUT' > /etc/bash.bashrc.2
   echo -e '[[ $UID != 0 ]] && TMOUT=15 && export TMOUT' >> /etc/bash.bashrc.2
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
