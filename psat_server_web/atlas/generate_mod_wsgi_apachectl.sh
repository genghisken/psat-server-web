#!/bin/bash
# Create a setup script and immediately start the apache instance.  Our URL prefix
# is specified by the --mount-point setting.  We need to specify a PYTHONPATH before
# starting the apache instance. Run this script from THIS directory.
# 
# REQUIREMENTS:
# Write a file in ~/.config/django/django_env_$CONDA_DEFAULT_ENV (e.g. atlas)
# The contents of this file should be as follows:
# export DJANGO_SECRET_KEY=''
# 
# export DJANGO_MYSQL_DBUSER=''
# export DJANGO_MYSQL_DBPASS=''
# export DJANGO_MYSQL_DBNAME=''
# export DJANGO_MYSQL_DBHOST=''
# export DJANGO_MYSQL_DBPORT=''
# 
# export DJANGO_TNS_DAEMON_PORT=''
# export DJANGO_TNS_DAEMON_SERVER=''
# export DJANGO_MPC_DAEMON_PORT=''
# export DJANGO_MPC_DAEMON_SERVER=''
# export DJANGO_NAME_DAEMON_PORT=''
# export DJANGO_NAME_DAEMON_SERVER=''
# 
# export WSGI_PORT=''
# export WSGI_PREFIX=''
#
# export DJANGO_DUSTMAP_LOCATION=''
# export DJANGO_ALADIN_NO_CDS=''
#
# export DJANGO_NAMESERVER_API_URL=''
# export DJANGO_NAMESERVER_TOKEN=''
# export DJANGO_NAMESERVER_MULTIPLIER=10000000
#
# export API_TOKEN_EXPIRY=''

# DJANGO_LASAIR_DESCRIPTIONS='Comma,Separated,Descriptions'
# DJANGO_LASAIR_BASE_URLS='https://baseurl1.com/,https://baseurl2.com/,https://baseurl3.com/'
# DJANGO_LASAIR_TOKENS='aaa','bbb','ccc'

# DJANGO_PANSTARRS_DESCRIPTIONS='Comma,Separated,Descriptions'
# DJANGO_PANSTARRS_BASE_URLS='https://baseurl1.com/,https://baseurl2.com/,https://baseurl3.com/'
# DJANGO_PANSTARRS_TOKENS='aaa','bbb','ccc'


# export DJANGO_DEBUG='True'

if [ -f ~/.config/django/django_env_$CONDA_DEFAULT_ENV ]; then chmod 600 ~/.config/django/django_env_$CONDA_DEFAULT_ENV; source ~/.config/django/django_env_$CONDA_DEFAULT_ENV; fi

export APACHEPATH="/tmp/atlas"

if [ $DJANGO_MYSQL_DBNAME ]
then
    export APACHEPATH=/tmp/$DJANGO_MYSQL_DBNAME
fi

export PORT=8086
if [ $WSGI_PORT ]
then
    export PORT=$WSGI_PORT
fi

export PREFIX=/atlastransients
if [ $WSGI_PREFIX ]
then
    export PREFIX=$WSGI_PREFIX
fi

if [ -f $APACHEPATH/apachectl ]; then
    echo "Stopping Apache if already running"
    $APACHEPATH/apachectl stop
    sleep 1
    # wait a second to make sure the port is released
else
    echo "Creating directory $APACHEPATH"
    mkdir -p APACHEPATH
fi

# 2025-11-14 KWS Added a request & socket timeout of 600 seconds in case we want to request
#                very large batches of objects directly from the webserver.
CMD="mod_wsgi-express setup-server --working-directory atlas --url-alias $PREFIX/static static --url-alias $PREFIX/media media --application-type module atlas.wsgi --server-root $APACHEPATH --port $PORT --mount-point $PREFIX --request-timeout 600 --socket-timeout 600"
echo $CMD
$CMD

export PYTHONPATH=$(pwd)
$APACHEPATH/apachectl start
