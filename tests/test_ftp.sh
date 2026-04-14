#!/bin/bash
# test_ftp.sh - Tests du serveur FTP vsftpd
# À exécuter depuis une VM du réseau (ex: vm-bastion)

FTP_SERVER="192.168.56.10"
FTP_USER1="ftpuser1"
FTP_PASS1="ftp123"
FTP_USER2="ftpuser2"
FTP_PASS2="ftp456"

echo "======================================"
echo "  Tests Serveur FTP vsftpd"
echo "  Serveur : $FTP_SERVER"
echo "======================================"
echo ""

PASS=0
FAIL=0

check() {
    local description="$1"
    local result="$2"
    if [ "$result" -eq 0 ]; then
        echo "✅ PASS : $description"
        PASS=$((PASS+1))
    else
        echo "❌ FAIL : $description"
        FAIL=$((FAIL+1))
    fi
}

# Vérifier que le client ftp est installé
if ! command -v ftp &>/dev/null; then
    echo "Installation du client FTP..."
    sudo apt install -y ftp > /dev/null 2>&1
fi

# Test 1 : Connectivité
echo "--- Test 1 : Connectivité ---"
ping -c 2 -W 2 "$FTP_SERVER" > /dev/null 2>&1
check "Ping vers $FTP_SERVER" $?

nc -z -w 3 "$FTP_SERVER" 21 > /dev/null 2>&1
check "Port FTP 21 ouvert sur $FTP_SERVER" $?

# Test 2 : Connexion utilisateur 1
echo ""
echo "--- Test 2 : Connexion ftpuser1 ---"
result=$(ftp -n "$FTP_SERVER" << EOF 2>&1
user $FTP_USER1 $FTP_PASS1
pwd
quit
EOF
)
if echo "$result" | grep -q "230 Login successful"; then
    echo "✅ PASS : Connexion ftpuser1 réussie"
    PASS=$((PASS+1))
else
    echo "❌ FAIL : Connexion ftpuser1 échouée"
    echo "  Sortie : $result"
    FAIL=$((FAIL+1))
fi

# Test 3 : Upload de fichier
echo ""
echo "--- Test 3 : Upload de fichier ---"
echo "Fichier de test FTP - $(date)" > /tmp/ftp_test_upload.txt

result=$(ftp -n "$FTP_SERVER" << EOF 2>&1
user $FTP_USER1 $FTP_PASS1
cd uploads
put /tmp/ftp_test_upload.txt ftp_test_upload.txt
quit
EOF
)
if echo "$result" | grep -q "226\|Transfer complete\|bytes sent"; then
    echo "✅ PASS : Upload réussi"
    PASS=$((PASS+1))
elif echo "$result" | grep -q "230"; then
    echo "⚠️  PARTIAL : Connexion OK mais upload non confirmé"
else
    echo "❌ FAIL : Upload échoué"
    echo "  Sortie : $result"
    FAIL=$((FAIL+1))
fi

# Test 4 : Download de fichier
echo ""
echo "--- Test 4 : Download de fichier ---"
rm -f /tmp/ftp_test_download.txt

result=$(ftp -n "$FTP_SERVER" << EOF 2>&1
user $FTP_USER1 $FTP_PASS1
cd uploads
get ftp_test_upload.txt /tmp/ftp_test_download.txt
quit
EOF
)
if [ -f /tmp/ftp_test_download.txt ]; then
    echo "✅ PASS : Download réussi"
    PASS=$((PASS+1))
else
    echo "❌ FAIL : Download échoué (fichier non créé)"
    FAIL=$((FAIL+1))
fi

# Test 5 : Connexion anonyme refusée
echo ""
echo "--- Test 5 : Refus accès anonyme ---"
result=$(ftp -n "$FTP_SERVER" << EOF 2>&1
user anonymous anonymous@test.com
quit
EOF
)
if echo "$result" | grep -q "530\|denied\|failed"; then
    echo "✅ PASS : Accès anonyme refusé (correct)"
    PASS=$((PASS+1))
elif echo "$result" | grep -q "230"; then
    echo "❌ FAIL : Accès anonyme accepté (INSÉCURITÉ !)"
    FAIL=$((FAIL+1))
else
    echo "✅ PASS : Accès anonyme semble refusé"
    PASS=$((PASS+1))
fi

# Test 6 : Connexion utilisateur 2
echo ""
echo "--- Test 6 : Connexion ftpuser2 ---"
result=$(ftp -n "$FTP_SERVER" << EOF 2>&1
user $FTP_USER2 $FTP_PASS2
pwd
quit
EOF
)
if echo "$result" | grep -q "230 Login successful"; then
    echo "✅ PASS : Connexion ftpuser2 réussie"
    PASS=$((PASS+1))
else
    echo "❌ FAIL : Connexion ftpuser2 échouée"
    FAIL=$((FAIL+1))
fi

# Nettoyage
rm -f /tmp/ftp_test_upload.txt /tmp/ftp_test_download.txt

# Résumé
echo ""
echo "======================================"
echo "  Résultats : $PASS PASS | $FAIL FAIL"
echo "======================================"
[ "$FAIL" -eq 0 ] && echo "🎉 Tous les tests FTP sont réussis !" || echo "⚠️  $FAIL test(s) ont échoué."
