#!/usr/bin/env python3
"""
Script de restauração via HTTP para webchat.html
Deploy moderno 2025 - Alternativa ao SSH
"""

import requests
import os
import sys
from datetime import datetime

def log_message(message, level="INFO"):
    """Log com timestamp"""
    timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    print(f"[{timestamp}] {level}: {message}")

def test_connectivity():
    """Testa conectividade HTTP com o servidor"""
    log_message("🔍 Testando conectividade HTTP...")
    
    urls_to_test = [
        "https://chat.infinitoverso.com/",
        "http://chat.infinitoverso.com/",
        "https://chat.infinitoverso.com:8080/",
        "http://chat.infinitoverso.com:8080/"
    ]
    
    for url in urls_to_test:
        try:
            response = requests.head(url, timeout=10, allow_redirects=True)
            log_message(f"✅ {url} - Status: {response.status_code}")
            return url
        except Exception as e:
            log_message(f"❌ {url} - Erro: {str(e)}")
    
    return None

def backup_current_file(base_url):
    """Faz backup do arquivo atual"""
    log_message("💾 Fazendo backup do arquivo atual...")
    
    try:
        # Tenta baixar o arquivo atual
        response = requests.get(f"{base_url}/webchat.html", timeout=10)
        if response.status_code == 200:
            backup_filename = f"webchat_backup_{datetime.now().strftime('%Y%m%d_%H%M%S')}.html"
            with open(backup_filename, 'w', encoding='utf-8') as f:
                f.write(response.text)
            log_message(f"✅ Backup salvo como: {backup_filename}")
            return backup_filename
        else:
            log_message(f"⚠️ Não foi possível baixar o arquivo atual (Status: {response.status_code})")
            return None
    except Exception as e:
        log_message(f"❌ Erro ao fazer backup: {str(e)}")
        return None

def try_http_deploy(base_url, file_path):
    """Tenta fazer deploy via HTTP usando diferentes métodos"""
    log_message("🚀 Iniciando deploy via HTTP...")
    
    if not os.path.exists(file_path):
        log_message(f"❌ Arquivo não encontrado: {file_path}")
        return False
    
    # Lê o conteúdo do arquivo
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Métodos HTTP para tentar
    methods = [
        {
            'name': 'PUT direto',
            'method': 'PUT',
            'url': f"{base_url}/webchat.html",
            'data': content,
            'headers': {'Content-Type': 'text/html; charset=utf-8'}
        },
        {
            'name': 'POST form-data',
            'method': 'POST',
            'url': f"{base_url}/upload",
            'files': {'file': ('webchat.html', content, 'text/html')},
            'headers': {}
        },
        {
            'name': 'POST JSON',
            'method': 'POST',
            'url': f"{base_url}/api/upload",
            'json': {'filename': 'webchat.html', 'content': content},
            'headers': {'Content-Type': 'application/json'}
        },
        {
            'name': 'PATCH',
            'method': 'PATCH',
            'url': f"{base_url}/webchat.html",
            'data': content,
            'headers': {'Content-Type': 'text/html; charset=utf-8'}
        }
    ]
    
    for method in methods:
        try:
            log_message(f"🔄 Tentando: {method['name']}")
            
            if method['method'] == 'PUT':
                response = requests.put(method['url'], data=method['data'], 
                                     headers=method['headers'], timeout=30)
            elif method['method'] == 'POST':
                if 'files' in method:
                    response = requests.post(method['url'], files=method['files'], timeout=30)
                elif 'json' in method:
                    response = requests.post(method['url'], json=method['json'], 
                                           headers=method['headers'], timeout=30)
            elif method['method'] == 'PATCH':
                response = requests.patch(method['url'], data=method['data'], 
                                        headers=method['headers'], timeout=30)
            
            log_message(f"📊 Status: {response.status_code}")
            
            if response.status_code in [200, 201, 204]:
                log_message(f"✅ Deploy bem-sucedido via {method['name']}!")
                return True
            else:
                log_message(f"⚠️ {method['name']} falhou - Status: {response.status_code}")
                
        except Exception as e:
            log_message(f"❌ Erro em {method['name']}: {str(e)}")
    
    return False

def verify_deployment(base_url):
    """Verifica se o deploy foi bem-sucedido"""
    log_message("🔍 Verificando deploy...")
    
    try:
        response = requests.get(f"{base_url}/webchat.html", timeout=10)
        if response.status_code == 200:
            content = response.text
            
            # Verifica se contém o CSS específico
            if 'wa-audio-overrides-final' in content:
                log_message("✅ Deploy verificado - CSS encontrado!")
                return True
            else:
                log_message("⚠️ Deploy pode ter falhado - CSS não encontrado")
                return False
        else:
            log_message(f"❌ Erro na verificação - Status: {response.status_code}")
            return False
    except Exception as e:
        log_message(f"❌ Erro na verificação: {str(e)}")
        return False

def main():
    """Função principal"""
    log_message("🔄 Iniciando restauração via HTTP")
    
    # Arquivo local
    local_file = "webchat.html"
    
    # Testa conectividade
    base_url = test_connectivity()
    if not base_url:
        log_message("❌ Nenhuma URL acessível encontrada")
        sys.exit(1)
    
    # Remove protocolo e porta para URL base limpa
    if base_url.endswith('/'):
        base_url = base_url[:-1]
    
    # Faz backup
    backup_current_file(base_url)
    
    # Tenta deploy
    if try_http_deploy(base_url, local_file):
        # Verifica deploy
        if verify_deployment(base_url):
            log_message("🎉 Restauração concluída com sucesso!")
        else:
            log_message("⚠️ Deploy realizado mas verificação falhou")
    else:
        log_message("❌ Falha no deploy HTTP")
        log_message("💡 Sugestão: Verificar conectividade do servidor e permissões")

if __name__ == "__main__":
    main()