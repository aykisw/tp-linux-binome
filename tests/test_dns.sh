#!/bin/bash
# test_dns.sh - Tests du serveur DNS BIND9
# À exécuter depuis n'importe quelle VM du réseau

DNS_SERVER="192.168.56.10"

echo "======================================"
echo "  Tests DNS BIND9"
echo "  Serveur DNS : $DNS_SERVER"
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

check_dns() {
    local description="$1"
    local query="$2"
    local expected="$3"
    local result
    result=$(dig @"$DNS_SERVER" "$query" +short 2>/dev/null)
    if echo "$result" | grep -q "$expected"; then
        echo "✅ PASS : $description ($result)"
        PASS=$((PASS+1))
    else
        echo "❌ FAIL : $description (attendu: $expected, obtenu: $result)"
        FAIL=$((FAIL+1))
    fi
}

# Vérifier que dig est installé
if ! command -v dig &>/dev/null; then
    echo "Installation de dnsutils..."
    sudo apt install -y dnsutils > /dev/null 2>&1
fi

# Test 1 : Connectivité réseau
echo "--- Test 1 : Connectivité ---"
ping -c 2 -W 2 "$DNS_SERVER" > /dev/null 2>&1
check "Ping vers $DNS_SERVER" $?

# Test 2 : Port DNS
echo ""
echo "--- Test 2 : Port DNS (53) ---"
nc -z -u -w 3 "$DNS_SERVER" 53 > /dev/null 2>&1
check "Port UDP 53 ouvert sur $DNS_SERVER" $?

# Test 3 : Résolutions directes
echo ""
echo "--- Test 3 : Résolutions directes (Nom → IP) ---"
check_dns "dns.tp.local" "dns.tp.local" "192.168.56.10"
check_dns "bastion.tp.local" "bastion.tp.local" "192.168.56.5"
check_dns "web1.tp.local" "web1.tp.local" "192.168.56.30"
check_dns "web2.tp.local" "web2.tp.local" "192.168.56.31"
check_dns "www.tp.local" "www.tp.local" "192.168.56.40"
check_dns "ftp.tp.local" "ftp.tp.local" "192.168.56.10"

# Test 4 : Enregistrement MX
echo ""
echo "--- Test 4 : Enregistrement MX ---"
check_dns "MX tp.local" "tp.local MX" "mail.tp.local"

# Test 5 : Résolution inverse
echo ""
echo "--- Test 5 : Résolutions inverses (IP → Nom) ---"
check_dns "Inverse 192.168.56.30" "-x 192.168.56.30" "web1.tp.local"
check_dns "Inverse 192.168.56.40" "-x 192.168.56.40" "www.tp.local"

# Test 6 : Forwarder externe
echo ""
echo "--- Test 6 : Forwarder DNS externe ---"
result=$(dig @"$DNS_SERVER" google.com +short 2>/dev/null | head -1)
if [ -n "$result" ]; then
    echo "✅ PASS : Forwarder externe fonctionne (google.com → $result)"
    PASS=$((PASS+1))
else
    echo "❌ FAIL : Forwarder externe ne répond pas"
    FAIL=$((FAIL+1))
fi

# Résumé
echo ""
echo "======================================"
echo "  Résultats : $PASS PASS | $FAIL FAIL"
echo "======================================"
[ "$FAIL" -eq 0 ] && echo "🎉 Tous les tests DNS sont réussis !" || echo "⚠️  $FAIL test(s) ont échoué."
