#!/bin/bash

# Script para testar diferentes portas SSH e fazer deploy
echo "🔄 Testando deploy via SSH em diferentes portas"

# Configurações
REMOTE_HOST="chat.infinitoverso.com"
REMOTE_USER="invictus"
SSH_PASSWORD="ismnf@s1S13fs"
LOCAL_FILE="webchat.html"
REMOTE_PATH="/var/www/html/webchat.html"

# Portas SSH para testar
PORTS=(22 2222 2022 2200 22222)

# Função para testar conectividade SSH
test_ssh_port() {
    local port=$1
    echo "🔍 Testando porta $port..."
    
    # Testa conectividade
    timeout 10 sshpass -p "$SSH_PASSWORD" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 -p "$port" "$REMOTE_USER@$REMOTE_HOST" "echo 'Conectado com sucesso'" 2>/dev/null
    
    if [ $? -eq 0 ]; then
        echo "✅ Porta $port: Conectividade OK"
        return 0
    else
        echo "❌ Porta $port: Falha na conectividade"
        return 1
    fi
}

# Função para fazer deploy
deploy_file() {
    local port=$1
    echo "🚀 Fazendo deploy via porta $port..."
    
    # Verifica se arquivo local existe
    if [ ! -f "$LOCAL_FILE" ]; then
        echo "❌ Arquivo local não encontrado: $LOCAL_FILE"
        return 1
    fi
    
    # Faz backup do arquivo remoto
    echo "💾 Fazendo backup do arquivo remoto..."
    sshpass -p "$SSH_PASSWORD" ssh -o StrictHostKeyChecking=no -p "$port" "$REMOTE_USER@$REMOTE_HOST" "cp $REMOTE_PATH ${REMOTE_PATH}.backup.$(date +%Y%m%d_%H%M%S)" 2>/dev/null
    
    # Faz upload do arquivo
    echo "📤 Enviando arquivo..."
    sshpass -p "$SSH_PASSWORD" scp -o StrictHostKeyChecking=no -P "$port" "$LOCAL_FILE" "$REMOTE_USER@$REMOTE_HOST:$REMOTE_PATH"
    
    if [ $? -eq 0 ]; then
        echo "✅ Upload concluído com sucesso!"
        
        # Verifica se o arquivo foi enviado corretamente
        echo "🔍 Verificando integridade..."
        local local_size=$(wc -c < "$LOCAL_FILE")
        local remote_size=$(sshpass -p "$SSH_PASSWORD" ssh -o StrictHostKeyChecking=no -p "$port" "$REMOTE_USER@$REMOTE_HOST" "wc -c < $REMOTE_PATH" 2>/dev/null)
        
        if [ "$local_size" = "$remote_size" ]; then
            echo "✅ Verificação de integridade OK (Tamanho: $local_size bytes)"
            
            # Verifica se contém o CSS específico
            echo "🔍 Verificando conteúdo específico..."
            local css_check=$(sshpass -p "$SSH_PASSWORD" ssh -o StrictHostKeyChecking=no -p "$port" "$REMOTE_USER@$REMOTE_HOST" "grep -c 'wa-audio-overrides-final' $REMOTE_PATH" 2>/dev/null)
            
            if [ "$css_check" -gt 0 ]; then
                echo "✅ Conteúdo verificado - CSS encontrado!"
                echo "🎉 Deploy concluído com sucesso!"
                return 0
            else
                echo "⚠️ CSS específico não encontrado no arquivo"
                return 1
            fi
        else
            echo "❌ Falha na verificação de integridade"
            echo "   Local: $local_size bytes"
            echo "   Remoto: $remote_size bytes"
            return 1
        fi
    else
        echo "❌ Falha no upload"
        return 1
    fi
}

# Testa cada porta
for port in "${PORTS[@]}"; do
    echo ""
    echo "=== TESTANDO PORTA $port ==="
    
    if test_ssh_port "$port"; then
        echo "🎯 Porta $port funcional - Tentando deploy..."
        if deploy_file "$port"; then
            echo ""
            echo "🎉 SUCESSO! Deploy concluído via porta $port"
            exit 0
        else
            echo "❌ Deploy falhou na porta $port"
        fi
    fi
done

echo ""
echo "❌ Nenhuma porta SSH funcional encontrada"
echo "💡 Sugestões:"
echo "   - Verificar se o servidor SSH está rodando"
echo "   - Confirmar credenciais de acesso"
echo "   - Verificar firewall/iptables"
echo "   - Tentar acesso via painel de controle do servidor"