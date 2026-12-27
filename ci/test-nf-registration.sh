#!/usr/bin/env bash
set -euo pipefail

check_registration() {
  local namespace=$1 domain=$2
  shift 2

  local services=(free5gc-free5gc-{amf,ausf,bsf,chf,nef,nssf,pcf,scp,smf,udm,udr}-service nrf-nnrf)
  helm template free5gc charts/free5gc --namespace "$namespace" "$@" |
    awk '$1 == "registerIPv4:" { print $2 }' |
    LC_ALL=C sort |
    diff -u <(printf "%s.$namespace.svc.$domain\n" "${services[@]}") -
}

check_registration lab cluster.local
check_registration edge example.internal \
  --set global.clusterDomain=example.internal --set global.userPlaneArchitecture=single
