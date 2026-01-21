#!/bin/bash

export KUBECONFIG=/etc/kubernetes/admin.conf
DATE=`date +"%d%m%Y"`
echo "[DEBUG] KUBECONFIG: $KUBECONFIG"
#PASS=`cat /root/kubernetes-mysql/password`
DEST_PATH=/nfs/homelab/backup/postgres

echo "[INFO] Starting backup for PostgreSQL at $DATE"

NS=postgres

POD=`kubectl get pod -n $NS -o jsonpath='{.items[0].metadata.name}'`
echo "[DEBUG] POD: $POD"

#DATABASES=`kubectl exec -i -n $NS $POD -- /usr/bin/mysql -u root --password=${PASS} -e "SHOW DATABASES;" | grep -v "+-" | grep -v Database | grep -v information_schema | grep -v performance_schema | grep -v Warning | awk '{print $1}'`
DATABASES=`kubectl exec -i -n $NS $POD -- psql -U postgres -l -t -A | grep -v BPOSTGRES_DB | grep -v template | grep -v CTc | cut -d '|' -f 1`
if [ $? -eq 0 ]
then
    echo -e "[DEBUG] DATABASES:\n$DATABASES"
else
    echo "[ERROR] Cannot get PostgreSQL databases!"
    exit 1
fi

RC=0
for DB_NAME in $DATABASES
do
    #DB_NAME=`echo $DB | cut -d '|' -f 1`
    echo "[INFO] Executing backup for $DB_NAME"
    kubectl exec -it -n $NS $POD -- pg_dump $DB_NAME -U postgres > $DEST_PATH/postgres_${DB_NAME}_backup_${DATE}.sql
    if [ $? -ne 0 ]
    then
        echo "[ERROR] Cannot execute $DB_NAME database backup!"
        RC=1
    fi
done

echo "[INFO] Backup finished"
echo "[INFO] Purging old backups"
#Purge old backups
find $DEST_PATH/*.sql -mtime +7 -exec rm {} \;
echo "[INFO] End of script"
echo ""

exit $RC
