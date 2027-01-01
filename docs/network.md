# Network

## Overview of network

### Current VLANs
- LAN 192.168.5.1/24
  - All the network equipment, the Proxmox hosts and the NAS are here
- VLAN 10 Main 192.168.10.1/24
  - Trusted VLAN with access to everything
  - k3s nodes
- VLAN 30 IoT 192.168.30.1/24
  - Cannot access anything but Internet and devices in same VLAN
- VLAN 40 IoT untrusted 192.168.40.1/24
- VLAN 50 Media 192.168.50.1/24
  - Cannot access anything but Internet and UPNP is allowed for certain devices
- VPN 10.0.10.1/24

### Overview of Firewall rules
- DNS everything else but 192.168.5.1 is blocked
  - All DNS calls are redirected here with NAT for VLAN 10, 30 and 50 + VPN
  - Some servers need to do DNS1 acme challenges -> they are allowed to access other DNS servers
  - PfBlocker blocks a lot of dns requests and Ips
- Traffic between VLANS is denied
  - Main VLAN can access everything
  - Also remote VPN
  - Home assistant can access DENON 3400 in Media VLAN
  - Home assistant can access 192.168.10.50 which is the kubernetes ingress
  - Media PC can access SAMBA shares in 192.168.5.11


### Network Diagram
```mermaid
flowchart TD
    wan(WAN 1000/100) --> router(fa:fa-router Netgate SG-3100 <br> 192.168.5.1 <br> router, dns, firewall)
    wireguard(WireGuard VPN <br> 10.0.10.1/24) --> router
    
    subgraph "Network closet"
        router-->switch1(fa:fa-ethernet Main Switch <br> 192.168.5.2)
    end
   
    subgraph "Office"
        switch1-->switch2(Office Switch <br> 192.168.5.5)
        switch2-- PoE -->ap1(fa:fa-wifi Unifi AP FlexHD <br> 192.168.5.6)
        switch2-- vlan 10 -->comp1(fa:fa-computer Main gaming computer <br> 192.168.10.2)
        switch2--> server1(fa:fa-server Intel NUC nuc1 <br> 192.168.5.10 <br> Proxmox host)
    end
    
    subgraph nuc [Intel NUC nuc1]
        vm1(fa:fa-server VM 100 Home Assistant <br> 192.168.30.11 <br> Ubuntu 24.04 LTS)
        vm3(fa:fa-server VM 102 k3s agent <br> 192.168.10.41 <br> Ubuntu 22.04 LTS)
    end
    
    server1-.->nuc
    
    subgraph home_assistant [Home Assistant VM]
        container1(fa:fa-docker Home Assistant)
        container2(fa:fa-docker Mosquitto <br> MQTT broker)
        container3(fa:fa-docker Traefik)
    end

    vm1-. vlan 30 .->home_assistant

    subgraph "Living Room"
        switch1-->switch3("Living Room Switch <br> 192.168.5.4")
        switch3-- vlan 30 -->server2(fa:fa-server Raspberry Pi 3B gateway <br> 192.168.30.10 <br> BLE/Zigbee Gateway)
        switch3-- vlan 30 -->hue1(fa:fa-lightbulb Philips Hue Bridge <br> 192.168.30.2)
        switch3-- vlan 50 -->playstation(fa:fa-gamepad Playstation 5 <br> 192.168.50.3)
        switch3--> server3(fa:fa-server NAS pve2 <br> 192.168.5.11 <br> Proxmox host)
        switch3-- vlan 50 -->av1(fa:fa-radio Denon AVR-X3400H <br> 192.168.50.4 <br> AV Receiver)
        switch3-- vlan 50 -->tv1(fa:fa-tv Samsung Q8D <br> 192.168.50.5)
        switch3-- PoE -->ap2(fa:fa-wifi Unifi AP FlexHD <br> 192.168.5.5)
    end

    subgraph pi [Raspberry Pi gateway]
        container4(fa:fa-docker zigbee2mqtt)
        container5(fa:fa-docker ble2mqtt)
        container6(fa:fa-docker Traefik)
    end

    subgraph nas [NAS pve2]
        vm2(fa:fa-server VM 101 k3s server <br> 192.168.10.40 <br> Ubuntu 22.04 LTS)
        vm5(fa:fa-server VM 105 k3s agent with GPU <br> 192.168.10.61 <br> Ubuntu 24.04 LTS)
        vm6(fa:fa-computer VM 201 Media PC <br> Windows 11)
        file(fa:fa-folder Samba Share)
        file2(fa:fa-folder NFS Share)
    end
    
    server2-.->pi
    server3-.->nas

```

### Wi-Fi networks
```mermaid
flowchart TD
    subgraph wifi1 [Main Wi-Fi vlan10]
        main1(Laptops, work and personal <br> DHCP)
        main2(Phones <br> DHCP)
    end

    subgraph wifi2 [IoT Wi-Fi vlan30]
        iot1(Shelly Plug S, office workstation <br> 192.168.30.40)
        iot2(Shelly Plug S, kitchen fridge <br> 192.168.30.41)
        iot3(Home Assistant Glow energy meter <br> 192.168.30.102)
        iot4(Tuya humidifier, bedroom <br> 192.168.30.184)
        iot5(Google Nest Hub, living room <br> DHCP)
        iot6(Roborock Saros S20 <br> DHCP)
        iot7(Netatmo weather station <br> DHCP)
        iot8(Withings Body+ <br> DHCP)
        iot9(LG washing machine <br> DHCP)
        iot10(Mitsubishi heat pump, MELCloud <br> DHCP)
        iot11(Kindle <br> DHCP)
        iot12(Nintendo Switch 2 <br> DHCP)
    end

```

### Home assistant
```mermaid
flowchart TD

    subgraph Local
    ha1(Home Assistant) -- MQTT --> cont2(Mosquitto <br> MQTT Broker)  
    cont2 -- MQTT --> cont1(zigbee2mqtt)
    
    cont1-- Zigbee -->device1(Fridge door sensor)
    cont1-- Zigbee -->device2(Kitchen leak sensor)
    cont1-- Zigbee -->device3(Office motion sensor)
    cont1-- Zigbee -->device4(Balcony light sensor)
    
    cont2 -- MQTT -->cont3(ble2mqtt)
    
    cont3-- BLE -->ruuvi1(Office RuuviTag)
    cont3-- BLE -->ruuvi2(Fridge RuuviTag)
    cont3-- BLE -->ruuvi3(Freezer RuuviTag)
    cont3-- BLE -->ruuvi4(Bathroom RuuviTag)
    cont3-- BLE -->ruuvi5(Storage RuuviTag)
    cont3-- BLE -->ruuviair1(Living room Ruuvi Air)
    cont3-- BLE -->ruuviair2(Bedroom Ruuvi Air)
    
    cont3-- BLE -->miflora1(MiFlora 1)
    cont3-- BLE -->miflora2(MiFlora 2)
    cont3-- BLE -->miflora3(MiFlora 3)

    ha1 -- https --> hue(Philips Hue)
    ha1 -- https --> denon(Denon AVR-X3400H)
    ha1 -- http --> shelly(Shelly plugs)
    ha1 -- ESPHome --> glow(Home Assistant Glow)
    ha1 -- Tuya Local --> humidifier(Bedroom humidifier)
    ha1 -- Cast --> nest(Google Nest Hub)
    end

    subgraph Cluster [k3s cluster]
        oura(Oura exporter)
        alloy(Alloy) --> vm(VictoriaMetrics)
    end

    oura -- MQTT over Traefik --> cont2
    alloy -- scrapes /api/prometheus --> ha1
    
    subgraph Cloud
        Netatmo
        Withings
        Roborock
        Google
        LGSmartThinQ
        MELCloud
        NordPool
        Met.no
    end
    
    ha1 -- https --> Cloud
    
```
