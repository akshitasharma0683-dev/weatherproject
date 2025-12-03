#!/bin/bash

export PORT=${PORT:-8080}

echo "Starting Tomcat on port $PORT"

rm -rf tomcat/webapps/ROOT
mkdir tomcat/webapps/ROOT
cp -r WebContent/* tomcat/webapps/ROOT/

chmod +x tomcat/bin/catalina.sh
tomcat/bin/catalina.sh run
