# Практические работы по дисциплине
## `Распределенные системы и потоковая обработка данных`

**Группа БСМО-30-24**

Структура проекта:
```bash.
├── 3pr
│   └── deployment.yaml
├── 4pr
│   ├── keyfile
│   ├── mongo-1.yaml
│   ├── mongo-2.yaml
│   └── mongo-backup.yaml
├── 5pr
│   ├── elasticsearch.yaml
│   ├── kibana.yaml
│   ├── logstash.yaml
│   ├── tls.crt
│   └── tls.key
├── 6pr
│   ├── cluster1
│   │   ├── configs
│   │   │   └── filebeat.yml
│   │   ├── filebeat.yaml
│   │   ├── kustomization.yaml
│   │   ├── psql-1-statefulset.yaml
│   │   ├── psql-2-statefulset.yaml
│   │   ├── psql-cron-sync.yaml
│   │   ├── psql-generator-deployment.yaml
│   │   ├── psql-replica-statefulset.yaml
│   │   └── scripts
│   │       ├── generator.sh
│   │       ├── psql-1-init.sh
│   │       ├── psql-2-init.sh
│   │       ├── psql-replica-init.sh
│   │       └── psql-sync.sh
│   ├── cluster2
│   │   ├── configs
│   │   │   └── filebeat.yml
│   │   ├── filebeat.yaml
│   │   ├── kustomization.yaml
│   │   ├── mongo-1.yaml
│   │   ├── mongo-2.yaml
│   │   ├── mongo-add-backups-job.yaml
│   │   ├── mongo-backup.yaml
│   │   ├── mongo-producer.yaml
│   │   ├── scripts
│   │   │   ├── mongo-1-init.js
│   │   │   ├── mongo-2-init.js
│   │   │   ├── mongo-add-backups.sh
│   │   │   ├── mongo-producer.py
│   │   │   └── rs-init.sh
│   │   └── secrets
│   │       └── keyfile
│   └── cluster3
│       ├── configs
│       │   ├── filebeat.yml
│       │   └── logstash.conf
│       ├── elasticsearch.yaml
│       ├── filebeat.yaml
│       ├── keygen.sh
│       ├── kibana.yaml
│       ├── kustomization.yaml
│       ├── logstash.yaml
│       └── secrets
│           ├── kibana-eso-key
│           ├── kibana-reporting-key
│           ├── kibana-security-key
│           ├── kibana-token
│           ├── logstash-api-key
│           ├── tls.crt
│           └── tls.key
├── 8pr
│   ├── cluster1
│   │   ├── configs
│   │   │   └── filebeat.yml
│   │   ├── filebeat.yaml
│   │   ├── kustomization.yaml
│   │   ├── psql-1-statefulset.yaml
│   │   ├── psql-2-statefulset.yaml
│   │   ├── psql-cron-sync.yaml
│   │   ├── psql-generator-deployment.yaml
│   │   ├── psql-replica-statefulset.yaml
│   │   └── scripts
│   │       ├── generator.sh
│   │       ├── psql-1-init.sh
│   │       ├── psql-2-init.sh
│   │       ├── psql-replica-init.sh
│   │       └── psql-sync.sh
│   ├── cluster2
│   │   ├── configs
│   │   │   └── filebeat.yml
│   │   ├── filebeat.yaml
│   │   ├── kustomization.yaml
│   │   ├── mongo-1.yaml
│   │   ├── mongo-2.yaml
│   │   ├── mongo-add-backups-job.yaml
│   │   ├── mongo-backup.yaml
│   │   ├── mongo-producer.yaml
│   │   ├── scripts
│   │   │   ├── mongo-1-init.js
│   │   │   ├── mongo-2-init.js
│   │   │   ├── mongo-add-backups.sh
│   │   │   ├── mongo-producer.py
│   │   │   └── rs-init.sh
│   │   └── secrets
│   │       └── keyfile
│   └── cluster3
│       ├── configs
│       │   ├── filebeat.yml
│       │   └── logstash.conf
│       ├── elasticsearch.yaml
│       ├── filebeat.yaml
│       ├── keygen.sh
│       ├── kibana.yaml
│       ├── kustomization.yaml
│       ├── logstash.yaml
│       └── secrets
│           ├── kibana-eso-key
│           ├── kibana-reporting-key
│           ├── kibana-security-key
│           ├── kibana-token
│           ├── logstash-api-key
│           ├── tls.crt
│           └── tls.key
└── README.md
```
