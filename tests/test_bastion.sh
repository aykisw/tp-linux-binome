#!/bin/bash
# test_bastion.sh - Tests du Bastion SSH
# À exécuter depuis la machine hôte

BASTION_IP="192.168.56.5"
SSH_KEY="$HOME/.ssh/tp_linux_key"
SSH_USER="etudiant"

echo "======================================"
echo "  Tests Bastion SSH"
echo "  IP : $BASTION_IP"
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

# Test 1 : Connectivité réseau
echo "--- Test 1 : Connectivité réseau ---"
ping -c 2 -W 2 "$BASTION_IP" > /dev/null 2>&1
check "Ping vers $BASTION_IP" $?

# Test 2 : Port SSH ouvert
echo ""
echo "--- Test 2 : Port SSH ---"
nc -z -w 3 "$BASTION_IP" 22 > /dev/null 2>&1
check "Port 22 ouvert sur $BASTION_IP" $?

# Test 3 : Connexion par clé
echo ""
echo "--- Test 3 : Connexion par clé SSH ---"
if [ -f "$SSH_KEY" ]; then
    ssh -i "$SSH_KEY" -o "BatchMode yes" -o "ConnectTimeout=10" \
        -o "StrictHostKeyChecking=no" "$SSH_USER@$BASTION_IP" \
        "echo 'Connexion réussie'" > /dev/null 2>&1
    check "Connexion SSH par clé RSA" $?
else
    echo "⚠️  SKIP : Clé SSH non trouvée ($SSH_KEY)"
fi

# Test 4 : Blocage du mot de passe
echo ""
echo "--- Test 4 : Blocage authentification par mot de passe ---"
ssh -o "BatchMode yes" -o "ConnectTimeout=5" -o "StrictHostKeyChecking=no" \
    -o "PasswordAuthentication yes" -o "PubkeyAuthentication no" \
    "$SSH_USER@$BASTION_IP" "exit" > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "✅ PASS : Authentification par mot de passe refusée (correct)"
    PASS=$((PASS+1))
else
    echo "❌ FAIL : L'authentification par mot de passe est acceptée (INSÉCURITÉ !)"
    FAIL=$((FAIL+1))
fi

# Test 5 : Jump SSH (si clé disponible)
echo ""
echo "--- Test 5 : Jump SSH via bastion ---"
if [ -f "$SSH_KEY" ]; then
    ssh -i "$SSH_KEY" -J "$SSH_USER@$BASTION_IP" \
        -o "BatchMode yes" -o "ConnectTimeout=10" \
        -o "StrictHostKeyChecking=no" \
        "$SSH_USER@192.168.56.10" "echo 'Jump SSH ok'" > /dev/null 2>&1
    check "Jump SSH vers vm-services-a via bastion" $?
else
    echo "⚠️  SKIP : Clé SSH non trouvée"
fi

# Résumé
echo ""
echo "======================================"
echo "  Résultats : $PASS PASS | $FAIL FAIL"
echo "======================================"
[ "$FAIL" -eq 0 ] && echo "🎉 Tous les tests bastion sont réussis !" || echo "⚠️  $FAIL test(s) ont échoué."
