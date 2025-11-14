#!/bin/bash

# Deploy via sshpass para chat.infinitoverso.com
# Script de deploy moderno 2025

echo "🚀 Deploy via sshpass - 2025"
echo "📁 Arquivo: webchat.html"
echo "🎯 Destino: chat.infinitoverso.com"

# Configurações
LOCAL_FILE="webchat.html"
REMOTE_HOST="chat.infinitoverso.com"
REMOTE_USER="root"
REMOTE_PATH="/var/www/html/"
BACKUP_PATH="/var/www/html/backup/"

# Verifica se o arquivo local existe
if [ ! -f "$LOCAL_FILE" ]; then
    echo "❌ Erro: Arquivo $LOCAL_FILE não encontrado"
    exit 1
fi

echo "📊 Tamanho do arquivo: $(wc -c < $LOCAL_FILE) bytes"

# Solicita a senha do SSH (será inserida via prompt seguro)
echo "🔐 Digite a senha SSH para $REMOTE_USER@$REMOTE_HOST:"
read -s SSH_PASSWORD

if [ -z "$SSH_PASSWORD" ]; then
    echo "❌ Senha não fornecida"
    exit 1
fi

echo ""
echo "🔄 Iniciando deploy..."

# Função para executar comandos SSH
ssh_exec() {
    sshpass -p "$SSH_PASSWORD" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=10 "$REMOTE_USER@$REMOTE_HOST" "$1"
}

# Função para copiar arquivos via SCP
scp_copy() {
    sshpass -p "$SSH_PASSWORD" scp -o StrictHostKeyChecking=no -o ConnectTimeout=10 "$1" "$REMOTE_USER@$REMOTE_HOST:$2"
}

# 1. Teste de conectividade
echo "🔍 Testando conectividade SSH..."
if ssh_exec "echo 'Conexão SSH OK'"; then
    echo "✅ Conectividade SSH confirmada"
else
    echo "❌ Falha na conectividade SSH"
    exit 1
fi

# 2. Criar diretório de backup
echo "💾 Criando backup..."
ssh_exec "mkdir -p $BACKUP_PATH"

# 3. Backup do arquivo atual (se existir)
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
ssh_exec "if [ -f ${REMOTE_PATH}webchat.html ]; then cp ${REMOTE_PATH}webchat.html ${BACKUP_PATH}webchat_backup_${TIMESTAMP}.html; echo 'Backup criado: webchat_backup_${TIMESTAMP}.html'; else echo 'Nenhum arquivo anterior para backup'; fi"

# 4. Upload do novo arquivo
echo "📤 Fazendo upload do arquivo..."
if scp_copy "$LOCAL_FILE" "$REMOTE_PATH"; then
    echo "✅ Upload concluído com sucesso"
else
    echo "❌ Falha no upload"
    exit 1
fi

# 5. Verificar se o arquivo foi enviado corretamente
echo "🔍 Verificando integridade do arquivo..."
LOCAL_SIZE=$(wc -c < "$LOCAL_FILE")
REMOTE_SIZE=$(ssh_exec "wc -c < ${REMOTE_PATH}webchat.html")

if [ "$LOCAL_SIZE" = "$REMOTE_SIZE" ]; then
    echo "✅ Integridade verificada - Tamanhos coincidem ($LOCAL_SIZE bytes)"
else
    echo "⚠️  Aviso: Tamanhos diferentes - Local: $LOCAL_SIZE, Remoto: $REMOTE_SIZE"
fi

# 6. Verificar se contém as modificações CSS
echo "🎨 Verificando modificações CSS..."
if ssh_exec "grep -q 'wa-audio-overrides-final' ${REMOTE_PATH}webchat.html"; then
    echo "✅ CSS overrides encontrados no arquivo remoto"
else
    echo "⚠️  CSS overrides não encontrados - verificar conteúdo"
fi

# 7. Definir permissões corretas
echo "🔧 Configurando permissões..."
ssh_exec "chmod 644 ${REMOTE_PATH}webchat.html"
ssh_exec "chown www-data:www-data ${REMOTE_PATH}webchat.html 2>/dev/null || echo 'Permissões de usuário mantidas'"

echo ""
echo "🎉 Deploy concluído!"
echo "🔗 URL: https://chat.infinitoverso.com/f55a8ae3-16e7-49b9-a218-9ddf68df953d"
echo "💡 Dica: Force refresh (Cmd+Shift+R) para ver as mudanças"
echo "📋 Backup salvo como: webchat_backup_${TIMESTAMP}.html"