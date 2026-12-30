#! /usr/bin/env /bin/bash

#######################
# Create a cluster template on Jetstream2 using a custom image, but in the same manner as the cluster templates provided by Jetstream2
# For more information see:
# openstack coe cluster template list
# openstack coe cluster template show <cluster-template-name>
#######################

source ./create_cluster_template.env

# See https://docs.openstack.org/magnum/latest/user/#labels for a list of available labels
# NOTE: Not every label is applicable to Cluster API (CAPI), the "driver" behind Jetstream2's Magnum service
# 
# Search the bash manual for "Associative array" to learn more about this syntax
declare -A LABELS
LABELS=(
[capi_helm_chart_version]=$CAPI_HELM_CHART_VERSION
[keystone_auth_enabled]=false
[kube_dashboard_enabled]=false
[monitoring_enabled]=false
[octavia_provider]=octavia
[boot_volume_size]=$BOOT_VOLUME_SIZE
)

function format_labels() {
  # Format as LABEL1=value1,LABEL2=value2,...,LABELN=valuen,
  FORMATTED=$(
    for LABEL in ${!LABELS[*]}; do
      echo -n "$LABEL=${LABELS[$LABEL]},"
    done
  )
  # Strip the final trailing comma
  echo ${FORMATTED%","}
}

openstack coe cluster template create \
        --coe kubernetes \
        --server-type vm \
        --image $IMAGE \
        --flavor m3.quad \
        --master-flavor m3.quad \
        --external-network public \
        --fixed-network auto_allocated_network \
        --network-driver calico \
        --dns-nameserver 8.8.8.8,8.8.4.4 \
        --labels $(format_labels) \
        --floating-ip-enabled \
        --master-lb-enabled \
        --visible \
        $TEMPLATE_NAME
