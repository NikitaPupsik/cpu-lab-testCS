# Random-number collection with MQTT and MySQL

The classroom VM generates an integer from 1 to 100 every 120 seconds and
publishes it to classroom/random with a UTC measurement timestamp. The student
VM runs Mosquitto, a shell collector, and MySQL in Docker Compose. The collector
inserts the timestamp and value into random_measurements. MySQL stores the rows
in a named volume.

## Student VM setup

Use an Ubuntu VM with Docker Compose, OpenSSL, and SSH. The classroom VM must
be able to reach the student VM on TCP 1884. From the project directory, create
a private .env file:

    read -r -p 'Student VM IPv4 address: ' VM_IP
    (umask 077; printf 'MQTT_IP=%s\nMQTT_PORT=1884\nPUBLISHER_PASSWORD=%s\nCOLLECTOR_PASSWORD=%s\nMYSQL_PASSWORD=%s\nMYSQL_ROOT_PASSWORD=%s\n' \
      "$VM_IP" "$(openssl rand -hex 24)" "$(openssl rand -hex 24)" \
      "$(openssl rand -hex 24)" "$(openssl rand -hex 24)" > .env)
    sudo docker compose up -d --build --wait
    sudo docker compose ps

Keep the original .env when reusing the database volume.

## Classroom publisher

Copy publisher/publish.sh to your assigned directory under ~/test/ on the
classroom VM. In that directory create publisher.env with BROKER_HOST set to
the student VM address and BROKER_PORT set to 1884. Create a file named
mosquitto_pub with two lines: -u publisher and -P followed by the value of
PUBLISHER_PASSWORD from the student VM. Run chmod 600 mosquitto_pub.

    nohup sh ./publish.sh > publish.log 2>&1 < /dev/null &
    echo "$!" > publisher.pid
    tail -n 10 publish.log

The first message is immediate. Later messages arrive about two minutes apart.

## Verification

On the student VM, query MySQL:

    sudo docker compose exec -T mysql sh -c 'MYSQL_PWD="$MYSQL_PASSWORD" exec mysql -u "$MYSQL_USER" "$MYSQL_DATABASE"' < mysql/report.sql

Run sudo docker compose restart, wait for the services to come back, and run
the query again. The same rows should still appear. If publishing fails,
check the broker IP, port, MQTT password, and topic. Check the collector logs
if messages arrive but rows are missing.

The submission evidence includes container status, classroom publication logs,
a received MQTT message, and database reports before and after restart.
