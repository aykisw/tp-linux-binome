#!/bin/bash
# test_web.sh - Tests des serveurs web et du Load Balancer
# À exécuter depuis la machine hôte ou une VM du réseau

WEB1_IP="192.168.56.30"
WEB1_PORT="8080"
WEB2_IP="192.168.56.31"
WEB2_PORT="8081"
LB_IP="192.168.56.40"
LB_PORT="80"

echo "======================================"
echo "  Tests Serveurs Web et Load Balancer"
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

check_http() {
    local description="$1"
    local url="$2"
    local expected_code="${3:-200}"
    local code
    code=$(curl -s -o /dev/null -w "%{http_code}" --connect-timeout 5 "$url" 2>/dev/null)
    if [ "$code" = "$expected_code" ]; then
        echo "✅ PASS : $description (HTTP $code)"
        PASS=$((PASS+1))
    else
        echo "❌ FAIL : $description (attendu: $expected_code, obtenu: $code)"
        FAIL=$((FAIL+1))
    fi
}

check_content() {
    local description="$1"
    local url="$2"
    local expected_content="$3"
    local content
    content=$(curl -s --connect-timeout 5 "$url" 2>/dev/null)
    if echo "$content" | grep -q "$expected_content"; then
        echo "✅ PASS : $description"
        PASS=$((PASS+1))
    else
        echo "❌ FAIL : $description (contenu '$expected_content' non trouvé)"
        FAIL=$((FAIL+1))
    fi
}

# Test 1 : Connectivité
echo "--- Test 1 : Connectivité réseau ---"
ping -c 2 -W 2 "$WEB1_IP" > /dev/null 2>&1
check "Ping vers $WEB1_IP (vm-web1)" $?

ping -c 2 -W 2 "$WEB2_IP" > /dev/null 2>&1
check "Ping vers $WEB2_IP (vm-web2)" $?

ping -c 2 -W 2 "$LB_IP" > /dev/null 2>&1
check "Ping vers $LB_IP (vm-lb)" $?

# Test 2 : Serveur Web 1 (Apache)
echo ""
echo "--- Test 2 : Serveur Web 1 - Apache ($WEB1_IP:$WEB1_PORT) ---"
check_http "HTTP 200 sur web1" "http://$WEB1_IP:$WEB1_PORT"
check_content "Page contient 'Serveur Web 1'" "http://$WEB1_IP:$WEB1_PORT" "Serveur Web 1"
check_content "Page contient 'Apache'" "http://$WEB1_IP:$WEB1_PORT" "Apache"

# Vérifier l'en-tête Server
server_header=$(curl -s -I --connect-timeout 5 "http://$WEB1_IP:$WEB1_PORT" 2>/dev/null | grep -i "Server:" | tr -d '\r')
echo "  En-tête Server : $server_header"

# Test 3 : Serveur Web 2 (Nginx)
echo ""
echo "--- Test 3 : Serveur Web 2 - Nginx ($WEB2_IP:$WEB2_PORT) ---"
check_http "HTTP 200 sur web2" "http://$WEB2_IP:$WEB2_PORT"
check_content "Page contient 'Serveur Web 2'" "http://$WEB2_IP:$WEB2_PORT" "Serveur Web 2"
check_content "Page contient 'Nginx'" "http://$WEB2_IP:$WEB2_PORT" "Nginx"

server_header=$(curl -s -I --connect-timeout 5 "http://$WEB2_IP:$WEB2_PORT" 2>/dev/null | grep -i "Server:" | tr -d '\r')
echo "  En-tête Server : $server_header"

# Test 4 : Load Balancer
echo ""
echo "--- Test 4 : Load Balancer ($LB_IP:$LB_PORT) ---"
check_http "HTTP 200 sur Load Balancer" "http://$LB_IP:$LB_PORT"

# Test 5 : Répartition round-robin
echo ""
echo "--- Test 5 : Répartition Round-Robin (10 requêtes) ---"
count_s1=0
count_s2=0
count_other=0

for i in $(seq 1 10); do
    result=$(curl -s --connect-timeout 5 "http://$LB_IP:$LB_PORT" 2>/dev/null | grep -o 'Serveur Web [0-9]*')
    echo "  Requête $i : $result"
    case "$result" in
        "Serveur Web 1") count_s1=$((count_s1+1)) ;;
        "Serveur Web 2") count_s2=$((count_s2+1)) ;;
        *) count_other=$((count_other+1)) ;;
    esac
done

echo ""
echo "  Répartition : Serveur 1 = $count_s1 | Serveur 2 = $count_s2 | Inconnu = $count_other"

if [ "$count_s1" -gt 0 ] && [ "$count_s2" -gt 0 ]; then
    echo "✅ PASS : Round-robin fonctionne (les deux serveurs ont reçu des requêtes)"
    PASS=$((PASS+1))
else
    echo "❌ FAIL : Round-robin ne fonctionne pas (un serveur ne reçoit aucune requête)"
    FAIL=$((FAIL+1))
fi

# Résumé
echo ""
echo "======================================"
echo "  Résultats : $PASS PASS | $FAIL FAIL"
echo "======================================"
[ "$FAIL" -eq 0 ] && echo "🎉 Tous les tests web sont réussis !" || echo "⚠️  $FAIL test(s) ont échoué."
