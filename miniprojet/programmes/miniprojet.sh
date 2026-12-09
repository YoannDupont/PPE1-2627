if [ $# -ne 1 ]
then
    echo "Le script attend un argument : le fichier d'URL."
    exit 1
fi


FICHIER=$1

lineno=1  # le numéro de ligne du fichier URL

echo -e "<html>
<head>
    <meta charset=\"UTF-8\">
</head>
<body>"

echo -e "<table>
    <tr><th>numéro</th><th>URL</th><th>code HTTP</th><th>encodage</th><th>nombre mots</th></tr>"

while read -r URL;
do
    # on récupère les données nécessaires en une seule requête :
    #   - code HTTP et (après traitement) l'encodage avec l'option -w
    #   - le HTML de la page avec -o
    data=$(curl -s -L -i -w "%{http_code}\n%{content_type}" -o ./.data.tmp ${URL})

    # on a mis avec -w les informations sur plusieurs lignes, on récupère
    # la bonne ligne dans le tout pour avoir la bonne information.
    http_code=$(echo "$data" | head -1)
    content_type=$(echo "$data" | tail -1)

    # l'encodage est avec d'autres informations, on cible l'encodage qui nous
    # intéressent avec grep -o (pour avoir uniquement la partie reconnue) et -P
    # pour avoir les expressions régulières de perl.
    encoding=$(echo $content_type | grep -P -o "charset=\S+" | cut -d"=" -f2)

    if [ -z "${encoding}" ]
    then
        encoding="N/A" # petit raccourci qu'on peut utiliser à la place du if : encoding=${encoding:-"N/A"}
    fi

    # on utilise lynx sur le fichier local pour récupérer le texte de la page
    nb_mots=$(cat ./.data.tmp | lynx -dump -nolist -stdin | wc -w)

    echo -e "<tr><td>${lineno}</td><td>${URL}</td><td>${http_code}</td><td>${encoding}</td><td>${nb_mots}</td></tr>"

    lineno=$(expr $lineno + 1)
done < "$FICHIER"

echo -e "</table>
</body>
</html>"

rm ./.data.tmp
