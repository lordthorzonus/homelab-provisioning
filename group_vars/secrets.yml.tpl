# Secret references resolved by scripts/ansible-playbook through `op inject`.
# Item titles containing a slash are referenced by UUID because secret-reference paths split on slashes.

lets_encrypt_user_email: "op://homelab/xtfg3uc54ipgxjbx4c5o64nuea/email"
route53_acme_access_key_id: "op://homelab/xtfg3uc54ipgxjbx4c5o64nuea/username"
route53_acme_secret_access_key: "op://homelab/xtfg3uc54ipgxjbx4c5o64nuea/password"
route53_hosted_zone_id: "op://homelab/xtfg3uc54ipgxjbx4c5o64nuea/hosted_zone_id"

home_assistant_mqtt_username: "op://homelab/dmdjggc7lxxeqrlutllu3zuike/username"
home_assistant_mqtt_password: "op://homelab/dmdjggc7lxxeqrlutllu3zuike/password"
zigbee2mqtt_mqtt_username: "op://homelab/orpmrfuyatr544ptvrs4trw7g4/username"
zigbee2mqtt_mqtt_password: "op://homelab/orpmrfuyatr544ptvrs4trw7g4/password"
oura_exporter_mqtt_username: "op://homelab/oura_exporter_mqtt/username"
oura_exporter_mqtt_password: "op://homelab/oura_exporter_mqtt/password"

mqtt_broker_domain: "op://homelab/5lhcigbelx7gk6uh2hlgjzlypq/mqtt_broker"
home_assistant_domain: "op://homelab/5lhcigbelx7gk6uh2hlgjzlypq/home_assistant"
traefik_home_assistant_domain: "op://homelab/5lhcigbelx7gk6uh2hlgjzlypq/traefik_home_assistant"
traefik_gateway_domain: "op://homelab/5lhcigbelx7gk6uh2hlgjzlypq/traefik_gateway"
zigbee2mqtt_domain: "op://homelab/5lhcigbelx7gk6uh2hlgjzlypq/zigbee2mqtt"

home_latitude: "op://homelab/wr6tkl7pydpnl3wxdcdu5iwa7q/latitude"
home_longitude: "op://homelab/wr6tkl7pydpnl3wxdcdu5iwa7q/longitude"
philips_hue_bridge_ip: "op://homelab/wr6tkl7pydpnl3wxdcdu5iwa7q/philips_hue_bridge_ip"
home_assistant_user_password: "op://homelab/wr6tkl7pydpnl3wxdcdu5iwa7q/user_password_hash"

netatmo_client_id: "op://homelab/woybk5leneflhjbpsq7g3rwgg4/username"
netatmo_client_secret: "op://homelab/woybk5leneflhjbpsq7g3rwgg4/credential"

zigbee2mqtt_network_key: op://homelab/uzu2kvpkivxk4fxez4okoe5rqy/notesPlain
samba_share_user_password: "op://homelab/3wrevyerlmruktch2whzdthyia/password"
borg_backup_passphrase: "op://homelab/dhpackno5fg6qjn4dhtv7h2gmi/password"
borg_backup_healthchecks_url: "op://homelab/qd2xkbj5yzv5dzxfmcxr6fjjdq/website"
k3s_onepassword_operator_token: "op://homelab/p3enn5zvzn4ym3lpxpcpef5isu/credential"
k3s_onepassword_connect_credentials: |-
  op://homelab/ofgjf6zbon3tf44k2hbtdougwi/details

home_assistant_webhooks_base_url: "op://homelab/home-assistant-webhooks/base_url"
home_assistant_grafana_alerts_webhook_id: "op://homelab/home-assistant-webhooks/alerts_webhook_id"
home_assistant_proxmox_webhook_id: "op://homelab/home-assistant-webhooks/proxmox_webhook_id"
home_assistant_monitoring_heartbeat_webhook_id: "op://homelab/home-assistant-webhooks/heartbeat_webhook_id"
