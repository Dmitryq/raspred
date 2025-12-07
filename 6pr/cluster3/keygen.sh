RED='\033[0;31m'
Y='\033[0;33m'
NC='\033[0m'

echo -e "${RED}kibana token:${NC}"

kubectl exec -i elastic-stateful-set-0 -c elastic-container -- bash -lc '
ES="https://localhost:9200"
PASS="es_password"
curl -sk \
  --cacert /usr/share/elasticsearch/config/certs/tls.crt \
  -u "elastic:${PASS}" \
  -X DELETE "${ES}/_security/service/elastic/kibana/credential/token/kibana-token" \
  -w "\nHTTP=%{http_code}\n"
'

kib=$(
kubectl exec -i elastic-stateful-set-0 -c elastic-container -- bash -lc '
ES="https://localhost:9200"
PASS="es_password"
curl -sk \
  --cacert /usr/share/elasticsearch/config/certs/tls.crt \
  -u "elastic:${PASS}" \
  -X POST "${ES}/_security/service/elastic/kibana/credential/token/kibana-token"
' | jq -r '.token.value' | tr -d '\r\n'
)

printf '%s' "$kib" > secrets/kibana-token

echo $kib

echo -e "\n${RED}logstash api_key:${NC}"
log=$(kubectl exec -it elastic-stateful-set-0 -- bash -lc '
ES="https://localhost:9200"
PASS="es_password"

curl --fail -k --silent --show-error \
  --cacert /usr/share/elasticsearch/config/certs/tls.crt \
  -u "elastic:${PASS}" \
  -X POST "${ES}/_security/api_key" \
  -H "Content-Type: application/json" \
  -d '"'"'{
    "name": "logstash-writer",
    "role_descriptors": {
      "logstash_writer": {
        "cluster": ["monitor", "manage_index_templates"],
        "index": [
          {
            "names": ["logstash-*"],
            "privileges": ["create_index","create","index","write","view_index_metadata"]
          }
        ]
      }
    }
  }'"'"'
' | jq | grep encoded | awk -F ':' '{print $2}' | sed 's/"//g' | sed 's/ //g')
echo -n $log | tee secrets/logstash-api-key
echo