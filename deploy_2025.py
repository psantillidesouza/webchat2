#!/usr/bin/env python3
"""
Deploy Script 2025 - Método moderno de deploy via HTTP
Implementa múltiplas estratégias de deploy para 2025
"""

import requests
import json
import os
import base64
import time
from pathlib import Path

class Deploy2025:
    def __init__(self, file_path, target_url):
        self.file_path = Path(file_path)
        self.target_url = target_url
        self.session = requests.Session()
        self.session.headers.update({
            'User-Agent': 'Deploy2025/1.0 (Modern HTTP Deploy)',
            'Accept': 'application/json, text/html, */*',
            'Cache-Control': 'no-cache'
        })
    
    def read_file_content(self):
        """Lê o conteúdo do arquivo para deploy"""
        try:
            with open(self.file_path, 'r', encoding='utf-8') as f:
                return f.read()
        except Exception as e:
            print(f"❌ Erro ao ler arquivo: {e}")
            return None
    
    def deploy_via_put(self, content):
        """Método 1: Deploy via HTTP PUT (WebDAV style)"""
        print("🚀 Tentando deploy via HTTP PUT...")
        try:
            response = self.session.put(
                self.target_url,
                data=content.encode('utf-8'),
                headers={'Content-Type': 'text/html; charset=utf-8'},
                timeout=30
            )
            return response.status_code in [200, 201, 204]
        except Exception as e:
            print(f"❌ PUT falhou: {e}")
            return False
    
    def deploy_via_post_form(self, content):
        """Método 2: Deploy via POST multipart/form-data"""
        print("🚀 Tentando deploy via POST form-data...")
        try:
            files = {'file': ('webchat.html', content, 'text/html')}
            data = {'action': 'upload', 'overwrite': 'true'}
            
            response = self.session.post(
                self.target_url,
                files=files,
                data=data,
                timeout=30
            )
            return response.status_code in [200, 201]
        except Exception as e:
            print(f"❌ POST form falhou: {e}")
            return False
    
    def deploy_via_post_json(self, content):
        """Método 3: Deploy via POST JSON (API style)"""
        print("🚀 Tentando deploy via POST JSON...")
        try:
            payload = {
                'file': {
                    'name': 'webchat.html',
                    'content': base64.b64encode(content.encode('utf-8')).decode('ascii'),
                    'encoding': 'base64'
                },
                'message': 'Deploy 2025 - Audio waveform updates',
                'timestamp': int(time.time())
            }
            
            response = self.session.post(
                self.target_url,
                json=payload,
                headers={'Content-Type': 'application/json'},
                timeout=30
            )
            return response.status_code in [200, 201]
        except Exception as e:
            print(f"❌ POST JSON falhou: {e}")
            return False
    
    def deploy_via_patch(self, content):
        """Método 4: Deploy via HTTP PATCH (incremental update)"""
        print("🚀 Tentando deploy via HTTP PATCH...")
        try:
            response = self.session.patch(
                self.target_url,
                data=content.encode('utf-8'),
                headers={'Content-Type': 'text/html; charset=utf-8'},
                timeout=30
            )
            return response.status_code in [200, 204]
        except Exception as e:
            print(f"❌ PATCH falhou: {e}")
            return False
    
    def verify_deployment(self):
        """Verifica se o deploy foi bem-sucedido"""
        print("🔍 Verificando deployment...")
        try:
            response = self.session.get(self.target_url, timeout=10)
            if response.status_code == 200:
                # Verifica se contém as modificações CSS
                content = response.text
                if 'wa-audio-overrides-final' in content:
                    print("✅ Deploy verificado - CSS overrides encontrados!")
                    return True
                else:
                    print("⚠️  Deploy parcial - CSS overrides não encontrados")
                    return False
            else:
                print(f"❌ Verificação falhou: HTTP {response.status_code}")
                return False
        except Exception as e:
            print(f"❌ Erro na verificação: {e}")
            return False
    
    def execute_deploy(self):
        """Executa o deploy usando múltiplas estratégias"""
        print(f"🎯 Iniciando Deploy 2025 para: {self.target_url}")
        print(f"📁 Arquivo: {self.file_path}")
        
        content = self.read_file_content()
        if not content:
            return False
        
        print(f"📊 Tamanho do arquivo: {len(content)} bytes")
        
        # Lista de métodos de deploy para tentar
        deploy_methods = [
            self.deploy_via_put,
            self.deploy_via_post_form,
            self.deploy_via_post_json,
            self.deploy_via_patch
        ]
        
        # Tenta cada método até um funcionar
        for method in deploy_methods:
            if method(content):
                print("✅ Deploy executado com sucesso!")
                return self.verify_deployment()
            time.sleep(1)  # Pausa entre tentativas
        
        print("❌ Todos os métodos de deploy falharam")
        return False

def main():
    # Configuração do deploy
    file_path = "/Users/pedrosantilli/Documents/aragao/webchat.html"
    target_url = "https://chat.infinitoverso.com/"
    
    # Executa o deploy
    deployer = Deploy2025(file_path, target_url)
    success = deployer.execute_deploy()
    
    if success:
        print("\n🎉 Deploy 2025 concluído com sucesso!")
        print("🔗 URL: https://chat.infinitoverso.com/f55a8ae3-16e7-49b9-a218-9ddf68df953d")
        print("💡 Dica: Force refresh (Cmd+Shift+R) para ver as mudanças")
    else:
        print("\n❌ Deploy 2025 falhou")
        print("💡 Verifique conectividade e permissões do servidor")

if __name__ == "__main__":
    main()