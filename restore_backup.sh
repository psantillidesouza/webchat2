#!/bin/bash

# Script para restaurar backup do webchat.html
# Servidor: chat.infinitoverso.com (porta 8080)

echo "🔄 Restaurando backup do webchat.html"
echo "🎯 Servidor: chat.infinitoverso.com"

# Configurações do servidor
REMOTE_HOST="2804:1254:6000:10:250:56ff:feb1:63ee"
REMOTE_PORT="2222"
REMOTE_USER="invictus"
SSH_PASSWORD="ismnf@s1S13fs"
REMOTE_PATH="/var/www/html/"
BACKUP_PATH="/var/www/html/backup/"

# Função para executar comandos SSH
ssh_exec() {
    sshpass -p "$SSH_PASSWORD" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=10 -p "$REMOTE_PORT" "$REMOTE_USER@[$REMOTE_HOST]" "$1"
}

# Função para copiar arquivos via SCP
scp_copy() {
    sshpass -p "$SSH_PASSWORD" scp -o StrictHostKeyChecking=no -o ConnectTimeout=10 -P "$REMOTE_PORT" "$REMOTE_USER@[$REMOTE_HOST]:$1" "$2"
}

# 1. Teste de conectividade
echo "🔍 Testando conectividade SSH..."
if ssh_exec "echo 'Conexão SSH OK'"; then
    echo "✅ Conectividade SSH confirmada"
else
    echo "❌ Falha na conectividade SSH"
    exit 1
fi

# 2. Listar backups disponíveis
echo "📋 Listando backups disponíveis..."
echo "----------------------------------------"
ssh_exec "ls -la ${BACKUP_PATH}webchat_backup_* 2>/dev/null || echo 'Nenhum backup encontrado'"
echo "----------------------------------------"

# 3. Encontrar o backup mais recente
echo "🔍 Identificando backup mais recente..."
LATEST_BACKUP=$(ssh_exec "ls -t ${BACKUP_PATH}webchat_backup_*.html 2>/dev/null | head -1")

if [ -z "$LATEST_BACKUP" ]; then
    echo "❌ Nenhum backup encontrado para restaurar"
    exit 1
fi

echo "📁 Backup mais recente: $(basename $LATEST_BACKUP)"

# 4. Fazer backup do arquivo atual (antes de restaurar)
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
echo "💾 Fazendo backup do arquivo atual..."
ssh_exec "cp ${REMOTE_PATH}webchat.html ${BACKUP_PATH}webchat_current_${TIMESTAMP}.html"

# 5. Restaurar o backup
echo "🔄 Restaurando backup..."
if ssh_exec "cp $LATEST_BACKUP ${REMOTE_PATH}webchat.html"; then
    echo "✅ Backup restaurado com sucesso"
else
    echo "❌ Falha na restauração"
    exit 1
fi

# 6. Verificar a restauração
echo "🔍 Verificando restauração..."
RESTORED_SIZE=$(ssh_exec "wc -c < ${REMOTE_PATH}webchat.html")
BACKUP_SIZE=$(ssh_exec "wc -c < $LATEST_BACKUP")

if [ "$RESTORED_SIZE" = "$BACKUP_SIZE" ]; then
    echo "✅ Restauração verificada - Tamanhos coincidem ($RESTORED_SIZE bytes)"
else
    echo "⚠️  Aviso: Tamanhos diferentes - Restaurado: $RESTORED_SIZE, Backup: $BACKUP_SIZE"
fi

# 7. Configurar permissões
echo "🔧 Configurando permissões..."
ssh_exec "chmod 644 ${REMOTE_PATH}webchat.html"
ssh_exec "sudo chown www-data:www-data ${REMOTE_PATH}webchat.html 2>/dev/null || echo 'Permissões mantidas'"

# 8. Verificar se o serviço está rodando na porta 8080
echo "🌐 Verificando serviço na porta 8080..."
ssh_exec "sudo netstat -tlnp | grep :8080 || echo 'Porta 8080 não está em uso'"

echo ""
echo "🎉 Restauração concluída!"
echo "🔗 URL: https://chat.infinitoverso.com/"
echo "💡 Dica: Force refresh (Cmd+Shift+R) para ver as mudanças"
echo "📋 Backup atual salvo como: webchat_current_${TIMESTAMP}.html"