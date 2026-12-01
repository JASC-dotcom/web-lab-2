#
# Enable required Apache modules
#

a2enmod auth_basic authz_host

#
# Copy Apache configuration files including:
#
# - apache2.conf
# - apolo.olimpo.test.conf
# - atenea.olimpo.test.conf
#

cp -v /vagrant/files/mercurio.olimpo.test/apache2.conf /etc/apache2/
cp -v /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.conf /etc/apache2/sites-available/
cp -v /vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.conf /etc/apache2/sites-available/

#
# Create the Basic Auth password file outside the DocumentRoot
#

htpasswd -cbB /etc/apache2/.htpasswd-apolo alumno alumno
chown root:www-data /etc/apache2/.htpasswd-apolo
chmod 640 /etc/apache2/.htpasswd-apolo

#
# Enable the virtual hosts
#

a2ensite apolo.olimpo.test.conf atenea.olimpo.test.conf

#
# Test configuration and restart the service
#

apache2ctl configtest
systemctl restart apache2