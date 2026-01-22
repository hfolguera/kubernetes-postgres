# kubernetes-postgres

Repository to deploy a PostgreSQL database on Kubernetes cluster

# Generate the root password
```
kubectl create secret generic postgres-pass --from-literal=password=<PASSWORD> -n postgres
```

# Databases
Once the PostgreSQL instance is deployed, databases and users must have to be created manually.
Execute the following commands to connect to the PostgreSQL instance:
```
POD=`kubectl get pod -n postgres -o jsonpath='{.items[0].metadata.name}'`
kubectl exec -i ${POD} -n postgres -- psql -U postgres
```

Execute the following commands to create a database:
```
CREATE USER username PASSWORD <PASSWORD>;
CREATE DATABASE database OWNER=username;
```

# Restore
To restore a PostgreSQL database, run the following command:
```
POD=`kubectl get pod -n postgres -o jsonpath='{.items[0].metadata.name}'`
kubectl exec -i ${POD} -n postgres -- psql -U postgres <DB_NAME> < /nfs/homelab/backup/postgres/<DUMPFILE>
```
