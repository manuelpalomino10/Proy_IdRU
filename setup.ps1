# ============================================================
# setup.ps1 - UniRed NextCloud
# Ejecutar UNA SOLA VEZ después de: docker compose up -d
# TEL139 - Ingeniería de Redes Unificadas | PUCP
# ============================================================

Write-Host "Esperando 60 segundos para que Nextcloud inicialice..." -ForegroundColor Yellow
Start-Sleep -Seconds 60

# ------------------------------------------------------------
# 1. DOMINIOS DE CONFIANZA
# ------------------------------------------------------------
Write-Host "`n[1/6] Configurando dominios de confianza..." -ForegroundColor Cyan
docker compose exec nextcloud php occ config:system:set trusted_domains 0 --value="localhost"
docker compose exec nextcloud php occ config:system:set trusted_domains 1 --value="127.0.0.1"
docker compose exec nextcloud php occ config:system:set trusted_domains 2 --value="nextcloud"
docker compose exec nextcloud php occ config:system:set trusted_domains 3 --value="nextcloud:80"

# ------------------------------------------------------------
# 2. CONFIGURACION GENERAL DEL SISTEMA
# ------------------------------------------------------------
Write-Host "`n[2/6] Configurando sistema..." -ForegroundColor Cyan
docker compose exec nextcloud php occ config:system:set allow_local_remote_servers --value=true --type=boolean
docker compose exec nextcloud php occ config:system:set overwrite.cli.url --value="http://nextcloud:80"

# ------------------------------------------------------------
# 3. INSTALAR APPS
# ------------------------------------------------------------
Write-Host "`n[3/6] Instalando aplicaciones..." -ForegroundColor Cyan
docker compose exec nextcloud php occ app:install richdocuments
docker compose exec nextcloud php occ app:install talk

# Desactivar Built-in CODE Server si fue instalado (evita conflicto con Collabora)
docker compose exec nextcloud php occ app:disable richdocumentscode 2>$null

# ------------------------------------------------------------
# 4. CONFIGURAR COLLABORA (Edicion colaborativa)
# ------------------------------------------------------------
Write-Host "`n[4/6] Configurando Collabora..." -ForegroundColor Cyan
docker compose exec nextcloud php occ config:app:set richdocuments wopi_url --value="http://collabora:9980"
docker compose exec nextcloud php occ config:app:set richdocuments public_wopi_url --value="http://localhost:9980"

# Callback URL: le dice a Collabora como llamar de vuelta a Nextcloud (red interna Docker)
Write-Host "yes" | docker compose exec -T nextcloud php occ config:app:set richdocuments wopi_callback_url --value="http://nextcloud:80"

# Verificar configuracion de Collabora
docker compose exec nextcloud php occ richdocuments:activate-config

# ------------------------------------------------------------
# 5. CONFIGURAR TURN SERVER (Voz y Video en Talk)
# ------------------------------------------------------------
Write-Host "`n[5/6] Configurando servidor TURN para Talk..." -ForegroundColor Cyan
docker compose exec nextcloud php occ config:app:set spreed stun_servers `
  --value='[{"schemes":"stun:","server":"localhost:3478"}]'

docker compose exec nextcloud php occ config:app:set spreed turn_servers `
  --value='[{"schemes":"turn:","server":"localhost:3478","secret":"TurnSecret2026!","protocols":"udp,tcp"}]'

# ------------------------------------------------------------
# 6. LIMPIAR CACHE
# ------------------------------------------------------------
Write-Host "`n[6/6] Limpiando cache..." -ForegroundColor Cyan
docker compose exec nextcloud php occ maintenance:repair
docker compose exec nextcloud php occ cache:flush

# ------------------------------------------------------------
Write-Host "`n✅ Configuracion completada." -ForegroundColor Green
Write-Host "   Accede a Nextcloud en: http://localhost:8080" -ForegroundColor Green
Write-Host "   Usuario: admin | Contrasena: AdminPass2026!" -ForegroundColor Green
