#!/usr/bin/env bash

#Cores usadas no script
RED=$'\033[38;5;196m'
PURPLE=$'\033[0;35m'
GREEN=$'\033[38;5;46m'
BLUE=$'\033[38;5;51m'
END=$'\033[0m'

#Salvando os parametros do usuario.
ARG1=$1
ARG2=$2

#Variável para salvar a versão do programa.
VERSAO="1.0"

#===========================================
#= Função para mostrar o banner do script. =
#===========================================
__banner__(){
cat << "EOF" 
    __  ____            __           __  __            __
   / / / / /_____ ___  / /  _  __   / / / /_  ______  / /____  _____
  / /_/ / __/ __ `__ \/ /  | |/_/  / /_/ / / / / __ \/ __/ _ \/ ___/
 / __  / /_/ / / / / / /  _>  <   / __  / /_/ / / / / /_/  __/ /
/_/ /_/\__/_/ /_/ /_/_/  /_/|_|  /_/ /_/\__,_/_/ /_/\__/\___/_/

EOF
echo -e	"Uso: ${RED}$0${END} ${BLUE}[URL]${END}"
echo -e	"Exemplo: ${RED}$0${END} ${BLUE}www.site.com${END}"
echo -e	"Versão: ${RED}$VERSAO${END}"
}

#========================================================================
#= Função para verificar  se tudo está correto para o script funcionar. =
#========================================================================
__verificador__(){
#Verificar programa wget
which wget >/dev/null 2>&1
if [ $? -ne "0" ]
then
	echo -e "${RED}ERROR: ${END}Faltando o programa ${RED}wget${END} para funcionar.\n"
	read -p "Deseja fazer a instalação do ${RED} wget ${END}? [y/N]" result
	if [[ "$result" == y || "result" == Y ]]
	then
		sudo apt install wget -y
	else
		exit 1
	fi
fi
#Verifica programa host
which host >/dev/null 2>&1 
if [ $? -ne "0" ]
then
        echo -e "${RED}ERROR: ${END}Faltando o programa ${RED}host${END} para funcionar.\n"
        read -p "Deseja fazer a instalação do ${RED}host${END}? [y/N]" result
        if [[ "$result" == y || "result" == Y ]]
        then 
                sudo apt install host -y 
        else
                exit 1 
        fi
fi

#Verifica a entrada do usuario.
if [ "$ARG1" == "" ]
then
	__banner__
        exit 1
fi
}
#=======================================================
#= Função para limpar os arquivos criados pelo script. =
#=======================================================
__clear__(){
	rm -rf /tmp/$ARG1
}
#Função para chamar a linha separadora.
__linha__(){
	echo -e "${PURPLE}===============================================================================================${END}"
}

#================================================
#= Função de Download da página para análise.   =
#================================================
__download__(){
#Limpeza caso já exista arquivos referente a esta URL
	__clear__
	__linha__
	echo -e "${GREEN}	[+] Resolvendo URLs em: ${END} ${BLUE}$ARG1${END}"
	__linha__
echo
#Criando uma pasta temporaria para não sujar o sistema.
	mkdir /tmp/$ARG1 && cd /tmp/$ARG1
#Baixa o codigo fonte da página e coloca um nome com base na URL escolhida pelo usuario 
	if wget -q -O $ARG1.ip.txt $ARG1 &>/dev/null
	then
		echo -e "	${GREEN}[+] Download completo.${END}"
	else
		echo -e "	${RED}ERROR: Falha no download.${END}"
	fi
}
#echo -e "${RED}[+] Concluido: Salvando os resultados em: $1.ip.txt${END}"
echo
#============================================
#= Filtra os links para separar as URLs     =
#============================================
__findlinks__(){
	#Quebra as linhas do arquivo para melhor filtragem.(Quebra os espaços)
	sed -i "s/ /\n/g" $ARG1.ip.txt
	cat $ARG1.ip.txt | egrep "(href|action)" > links.tmp
	# Capturando o conteudo entre aspas e apostrofos.
    	grep -oh '"[^"]*"' links.tmp > links.tmp2
    	grep -oh "'[^']*'" links.tmp >> links.tmp2
	# Removendo as aspas e apostrofos.
	sed -i 's/"//g' links.tmp2
	sed -i "s/'//g" links.tmp2

        #Captura apenas as linhas que contenham pontos, e remove as semelhantes.
	grep "\." links.tmp2 | sort -u > links
	cp links links2
	sed -i "s/?/\n/g
            s/\/\/\//\n\/\//g" links2

        #Utilizando expressões regulares para procurar os links simples.
	grep -oh "//[^/]*/" links2 > .tmp10
	grep -oh "//[^/]*" links2 >> .tmp10
	grep -oh "ww.*\.br" links2 >> .tmp10
	grep -oh "ww.*\.net" links2 >> .tmp10
	grep -oh "ww.*\.gov" links2 >> .tmp10
	grep -oh "ww.*\.org[^.]" links2 >> .tmp10
	grep -oh "ww.*\.com[^.]" links2 >> .tmp10

    	#Removendo as barras e filtrando as linhas com pontos.
   	sed -i "s/\///g" .tmp10
	grep "\." .tmp10 | sort -u > hosts
}
#=================================================================
#= Resultado final usando o host para resolver IPs com um loop.  =
#=================================================================
__resultado__(){
	__linha__
	echo -e "	Line			IP			ADDRESS"
	__linha__
	#Loop para resolver os ips do arquivo que contem as urls, filtrando somente o que achou IP.
	for ip in $(cat hosts)
	do
		host $ip | grep "has address" > /tmp/$ARG1/hosts.ip
		host=$(cut -d " " -f 1 /tmp/$ARG1/hosts.ip)
		ip=$(cut -d " " -f 4 /tmp/$ARG1/hosts.ip)
		printf "%-10s %-45s %-39s\n" "$line" "$host" "$ip"
		line=$((line+1))
	done 
}

#=================================================
#= Função para o controle de execução do script. =
#=================================================
__main__(){
	__verificador__

	case "$ARG1" in
		"-h"|"--help")
			__banner__
			exit 0
		;;
		*)
		__download__
		__findlinks__
		__resultado__
		__clear__
		;;
	esac
}

#=========================================================
#= Chama a função principal para a execução do programa. =
#=========================================================
__main__
