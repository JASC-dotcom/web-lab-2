# Test suite for HTTP Lab 2 (apolo.olimpo.test)
# Usage:
#   hurl --test --variable site=apolo.olimpo.test weblab-2-apolo.hurl

# 1. Public virtual host root is accessible without authentication
GET http://{{ site }}/
HTTP 200

# 2. Protected directory /privado/ rejects unauthenticated requests (401)
GET http://{{ site }}/privado/
HTTP 401
[Asserts]
header "WWW-Authenticate" contains "Basic"

# 3. Protected directory /privado/ rejects invalid credentials (401)
GET http://{{ site }}/privado/
[BasicAuth]
alumno: wrongpass
HTTP 401

# 4. Protected directory /privado/ allows valid user alumno (200)
GET http://{{ site }}/privado/
[BasicAuth]
alumno: alumno
HTTP 200
[Asserts]
body contains "Contenido privado de Apolo"

# 5. Direct access to .htaccess is denied by Apache global rules (403)
GET http://{{ site }}/privado/.htaccess
HTTP 403

# 6. IP-restricted directory /solo-ip/ denies access from host 192.168.57.1 (403)
GET http://{{ site }}/solo-ip/
HTTP 403

# 7. Domain-restricted directory /solo-dominio/ allows host outside olimpo.test (200)
GET http://{{ site }}/solo-dominio/
HTTP 200
[Asserts]
body contains "Acceso permitido"