nomeDoJogo=""$(basename "$PWD")""
pastaBase="$(dirname $0)"  ## pasta atual do script
localSalvamentoPadrao="$pastaBase/Backups/$nomeDoJogo"
localConfig="$pastaBase/Config/"
arquivoConfig="$localConfig/$nomeDoJogo.conf"
data=$(date +%d_%m); 


# if [[ "$nomeDoJogo" == "system32" ]]; then
#     echo "o jogo deve ser aberto pelo launcher da steam, 
#     nao foi possivel realizar o backup" >> ""$pastaBase/logs.log""
#     exit 1
# fi


if [ ! -f "$arquivoConfig" ]; then
    echo "arquivo de configuração para $nomeDoJogo não encontrado, criando um novo..." >> ""$pastaBase/logs.log"" 
    mkdir -p "$localConfig"
    touch "$arquivoConfig" 
    echo "arquivo de configuração criado em: $arquivoConfig" >> ""$pastaBase/logs.log""
    echo -e 'quantidadeMaximaPorDia=3
            \npastaDoSave=""    ## Path para o save do jogo
            \ntamanhoMaximo=""  ## em Megabytes (opcional)
            \nsalvamenoPersonalizado="" ' > "$arquivoConfig"
fi

. "$arquivoConfig" ## le arquivo de config e puxa as variaveis 

echo $pastaDoSave

if [[ "$pastaDoSave" == "" ||  ! -d "$pastaDoSave" ]]; then
    echo "pasta de salvamento não configurada, não encontrada ou não é um diretório 
    por favor confira a pasta de salvamento no arquivo de configuração:" >> "$pastaBase/logs.log" 
    exit 1
fi

nomeArquivo="save $(date "+%d_%m %H-%M")"

if [ ! -d "$localSalvamentoPadrao" ]; then
    mkdir -p "$localSalvamentoPadrao" 
    echo "pasta local criada para $nomeDoJogo" >> "$pastaBase/logs.log"
fi

rm -rf "$localSalvamentoPadrao/$nomeArquivo" ## se houver um backup feito no mesmo minuto sera sobrescrito
cp -r "$pastaDoSave" "$localSalvamentoPadrao/$nomeArquivo" ## copia do save

if (( $(find "$localSalvamentoPadrao" -name "save $data*" | wc -l) > $quantidadeMaximaPorDia )); then
    echo "ja existem $quantidadeMaximaPorDia backups hoje, mais antigo apagado." >> "$pastaBase/logs.log"
    rm -rf "$(find "$localSalvamentoPadrao" -name "save $data*" | sort | head -n 1)" >> "$pastaBase/logs.log"
fi

if [ "$tamanhoMaximo" != "" ]  && (( $(du -sm "$localSalvamentoPadrao" | cut -f1) > $tamanhoMaximo )); then
    echo "pasta de save ja supera $tamanhoMaximo MB, save mais antigo apagado." >> "$pastaBase/logs.log"
    rm -rf "$localSalvamentoPadrao/$(ls -1tr "$localSalvamentoPadrao" | head -n 1)"
fi


read -p "Pressione ENTER para fechar..."

# $0 local atual deste arquivo

# save="$HOME\AppData\Roaming\Balatro\1";
