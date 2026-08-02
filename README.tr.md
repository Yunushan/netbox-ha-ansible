<h1 align="center">NetBox HA Ansible Deployment Kit</h1>

<p align="center">
  <strong>Patroni PostgreSQL, Redis Sentinel, aktif/aktif NetBox uygulama düğümleri, Nginx, Apache, Caddy, HAProxy-only, Traefik, Envoy, harici web yönetimi, VIP failover, platform keşfi, yedekleme, tanılama ve güçlendirilmiş varsayılanlarla NetBox için kurumsal tarzda, üç düğümlü tam HA otomasyonu.</strong>
</p>

<p align="center">
  <img alt="license 0BSD" src="https://img.shields.io/badge/license-0BSD-8bd450" />
  <img alt="ansible core" src="https://img.shields.io/badge/ansible-core%202.15%2B-ee6d4a" />
  <img alt="netbox" src="https://img.shields.io/badge/netbox-4.x%20adjustable-009bd8" />
  <img alt="postgresql" src="https://img.shields.io/badge/postgresql-14%2B%20adjustable-336791" />
  <img alt="redis" src="https://img.shields.io/badge/redis-4%2B%20adjustable-d82c20" />
  <img alt="python" src="https://img.shields.io/badge/python-3.12%20default-3776ab" />
  <img alt="linux" src="https://img.shields.io/badge/linux-Ubuntu%20%7C%20Debian%20%7C%20RHEL%20%7C%20Alma%20%7C%20Rocky%20%7C%20Oracle%20%7C%20Gentoo%20%7C%20Mint%20%7C%20Fedora%20%7C%20CentOS%20%7C%20openSUSE%20%7C%20Arch%20%7C%20Manjaro-2aa876" />
  <img alt="bsd" src="https://img.shields.io/badge/bsd-FreeBSD%20%7C%20OpenBSD%20%7C%20NetBSD-7a4dd8" />
  <img alt="web" src="https://img.shields.io/badge/web-Nginx%20%7C%20Apache%20%7C%20Caddy%20%7C%20HAProxy%20%7C%20Traefik%20%7C%20Envoy%20%7C%20external-7157c8" />
</p>

<p align="center">
  <a href="#hızlı-başlangıç">Hızlı Başlangıç</a> •
  <a href="#bu-proje-neyi-çözer">Bu proje neyi çözer</a> •
  <a href="#ha-topolojisi">HA Topolojisi</a> •
  <a href="#desteklenen-platformlar">Desteklenen Platformlar</a> •
  <a href="#özelleştirme-modeli">Özelleştirme</a> •
  <a href="#sanallaştırma-ve-hipervizör-algılama">Sanallaştırma Algılama</a> •
  <a href="docs/RUNBOOK.md">Runbook</a> •
  <a href="docs/VARIABLES.md">Değişkenler</a> •
  <a href="docs/BACKUP.md">Yedekleme</a> •
  <a href="docs/SECURITY.md">Güçlendirme</a>
</p>

---

## README Dilleri

İngilizce README kanonik kaynaktır. Çeviri PR'ları kabul edilir; değişken adlarını ve komutları değiştirmeden koruyun.

| Dil | Durum |
|---|---|
| [English](README.md) | Canonical |
| [Türkçe](README.tr.md) | %100 tamamlandı |

---

## Bu proje neyi çözer

Bu depo, tek bir işletim sistemi ailesini, tek bir web sunucusunu veya tek bir sürüm politikasını zorunlu kılmadan **üç düğümlü, yüksek erişilebilirlikli bir NetBox kümesi** dağıtmak için GitHub'a hazır bir Ansible projesidir.

Şunları sağlar:

- HAProxy ve kayan VIP arkasında **aktif/aktif NetBox uygulama düğümleri**.
- Patroni ve etcd destekli dağıtık yapılandırma deposu ile **PostgreSQL HA**.
- Redis replikasyonu ve Sentinel ile **Redis HA**; NetBox, Sentinel farkındalığıyla yapılandırılır.
- Gunicorn erişimi için **Nginx, Apache, Caddy, HAProxy-only, Traefik, Envoy veya harici web yönetimi**.
- NetBox, Python, PostgreSQL, Redis ve paket adları için **ayarlanabilir sürümler**.
- Ana bilgisayar başına JSON raporlarıyla **Proxmox VE / VMware ESXi / VMware guest / genel VM / bare-metal algılama**.
- TLS, servis sandboxing, başlıklar, firewall, SELinux/AppArmor notları ve gizli bilgi yönetimi için **güçlendirme kancaları**.
- Ansible tarafından kurulan **yedekleme, geri yükleme, tanılama ve sağlık kontrolü betikleri**.
- Greenfield dağıtımlar, yükseltmeler, düğüm değiştirme, failover testleri ve destek paketleri için **inventory ve runbook'lar**.

> Bu, kendi yönettiğiniz NetBox için açık kaynaklı bir otomasyon kitidir. NetBox Enterprise değildir ve NetBox Labs ile ilişkili değildir. Üretim kullanımından önce staging ortamında gözden geçirip test edin.

---

## HA Topolojisi

Varsayılan mod, kompakt üç düğümlü topolojidir. Her düğüm NetBox uygulamasını, PostgreSQL/Patroni'yi, Redis/Sentinel'i, HAProxy'yi ve seçilen web sunucusunu çalıştırabilir. Rolleri inventory gruplarıyla da ayırabilirsiniz.

```text
                         kullanıcılar / API istemcileri
                                │
                                ▼
                      ┌───────────────────────┐
                      │ Floating VIP / DNS    │
                      │ 10.10.10.10 / netbox  │
                      └──────────┬────────────┘
                                 │
                   keepalived / CARP / external LB
                                 │
             ┌───────────────────┼───────────────────┐
             ▼                   ▼                   ▼
      ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
      │ nb-ha-1     │     │ nb-ha-2     │     │ nb-ha-3     │
      │ HAProxy     │     │ HAProxy     │     │ HAProxy     │
      │ Web proxy   │     │ Web proxy   │     │ Web proxy   │
      │ Gunicorn    │     │ Gunicorn    │     │ Gunicorn    │
      │ NetBox RQ   │     │ NetBox RQ   │     │ NetBox RQ   │
      │ Patroni/PG  │◄───►│ Patroni/PG  │◄───►│ Patroni/PG  │
      │ Redis/Sent. │◄───►│ Redis/Sent. │◄───►│ Redis/Sent. │
      │ etcd        │◄───►│ etcd        │◄───►│ etcd        │
      └─────────────┘     └─────────────┘     └─────────────┘
```

Varsayılan veri yolu:

```text
HTTPS :443  → HAProxy frontend → Web proxy :8080 → Gunicorn :8001 → NetBox
DB    :6432 → local HAProxy     → Patroni primary PostgreSQL :5432
Redis        NetBox Sentinel config → Redis Sentinel :26379 → active Redis master :6379
```

### Dağıtım modları

| Mod | Değişken | Ne zaman kullanılır |
|---|---|---|
| Kompakt tam HA | `netbox_topology_mode: compact_3_node` | Üç eşdeğer düğüm; en basit HA tasarımı. |
| Ayrılmış roller | inventory groups | Uygulama, DB, Redis ve LB katmanlarını ayırmak için. |
| Harici PostgreSQL | `netbox_postgres_mode: external` | Zaten yönetilen PostgreSQL/Patroni işletiyorsanız. |
| Harici Redis | `netbox_redis_mode: external` | Zaten Redis/Sentinel işletiyorsanız. |
| Harici load balancer | `netbox_lb_mode: external` | VIP'nin sahibi F5, AVI, NLB, HAProxy çifti veya cloud LB ise. |

### Web engine modları

| Engine | Değişken | Static/media davranışı |
|---|---|---|
| Nginx | `netbox_web_engine: nginx` | `/static/` ve `/media/` içeriklerini yerelde sunar. |
| Apache | `netbox_web_engine: apache` | `/static/` ve `/media/` içeriklerini yerelde sunar. |
| Caddy | `netbox_web_engine: caddy` | `/static/` ve `/media/` içeriklerini yerelde sunar. |
| HAProxy-only | `netbox_web_engine: haproxy` | Doğrudan Gunicorn'a proxy yapar; erişilebilir `netbox_gunicorn_bind` ve harici static/media yönetimi gerekir. |
| Traefik | `netbox_web_engine: traefik` | Gunicorn'a proxy yapar; harici static/media yönetimi kullanın. |
| Envoy | `netbox_web_engine: envoy` | Gunicorn'a proxy yapar; harici static/media yönetimi kullanın. |
| External | `netbox_web_engine: external` | Ansible düğüm yerelinde web proxy yapılandırmaz. |

---

## Desteklenen Platformlar

Proje, istenen dağıtımlar için işletim sistemi ailesi eşlemeleri ve override kancaları içerir.

| Aile | Dağıtımlar | Paket yöneticisi | Servis yöneticisi | Destek seviyesi |
|---|---|---:|---:|---:|
| Debian | Ubuntu, Debian, Linux Mint | apt | systemd | Tier 1 |
| Red Hat | RHEL, AlmaLinux, Rocky Linux, Oracle Linux, Fedora, CentOS, CentOS Stream | dnf/yum | systemd | Tier 1 |
| SUSE | openSUSE Leap/Tumbleweed | zypper | systemd | Tier 2 |
| Arch | Arch Linux, Manjaro | pacman | systemd | Tier 2 |
| Gentoo | Gentoo | emerge | OpenRC/systemd | Tier 2 |
| BSD | FreeBSD, OpenBSD, NetBSD | pkg/pkg_add/pkgin | rc.d | Tier 3 |

Seviye notları:

- **Tier 1**, birinci sınıf paket değişkenlerine ve systemd şablonlarına sahiptir.
- **Tier 2**, paket değişkenlerine ve servis yöneticisi desteğine sahiptir; ancak depo/paket seçimleriniz override gerektirebilir.
- **Tier 3**, playbook dalları, rc.d şablonları ve CARP notlarını içerir. NetBox upstream dağıtım kalıpları Linux önceliklidir; bu yüzden BSD dikkatlice staging ortamında doğrulanmalıdır.

Tüm paket listeleri `netbox_package_overrides`, `netbox_extra_packages` ve host/group değişkenleriyle override edilebilir.

---

## Hızlı Başlangıç

### 1. Controller bağımlılıklarını kurun

```bash
python3 -m venv .venv
. .venv/bin/activate
pip install --upgrade pip
pip install ansible-core ansible-lint yamllint passlib netaddr
ansible-galaxy collection install -r requirements.yml
```

### 2. Inventory ve vault örneğini kopyalayın

```bash
cp inventory/example/hosts.yml inventory/prod.yml
cp group_vars/vault.example.yml group_vars/vault.yml
./scripts/generate-secrets.sh --write group_vars/vault.yml
```

Hassas herhangi bir şeyi commit etmeden önce gizli bilgileri şifreleyin:

```bash
ansible-vault encrypt group_vars/vault.yml
```

### 3. Inventory dosyasını düzenleyin

Her düğüm adresini, VIP'yi, DNS adını, arayüzü ve erişim kullanıcısını ayarlayın.

```yaml
all:
  vars:
    ansible_user: ansible
    ansible_become: true
  children:
    netbox_cluster:
      hosts:
        nb-ha-1:
          ansible_host: 10.10.10.11
          netbox_node_ip: 10.10.10.11
          netbox_node_priority: 110
        nb-ha-2:
          ansible_host: 10.10.10.12
          netbox_node_ip: 10.10.10.12
          netbox_node_priority: 100
        nb-ha-3:
          ansible_host: 10.10.10.13
          netbox_node_ip: 10.10.10.13
          netbox_node_priority: 90
```

### 4. Dağıtım değişkenlerini ayarlayın

`group_vars/all.yml` dosyasını düzenleyin veya ortama özel dosyalar ekleyin.

```yaml
netbox_domain: netbox.example.com
netbox_vip: 10.10.10.10
netbox_web_engine: nginx              # nginx, apache, caddy, haproxy, traefik, envoy veya external
netbox_version: "4.5.9"               # ayarlanabilir
netbox_python_version: "3.12"         # ayarlanabilir veya auto
postgresql_version: "auto"            # auto, dağıtımın kararlı paketini kullanır
redis_version: "auto"                 # auto, dağıtımın kararlı paketini kullanır
netbox_postgres_mode: patroni          # patroni veya external
netbox_redis_mode: sentinel            # sentinel veya external
netbox_lb_mode: haproxy_keepalived     # haproxy_keepalived, haproxy_only, external
```

### 5. Platform ve hipervizör bilgilerini algılayın

```bash
ansible-playbook -i inventory/prod.yml playbooks/detect-platform.yml --ask-vault-pass
```

Raporlar `reports/platform/<host>.json` konumuna yazılır.

### 6. Dağıtın

```bash
ansible-playbook -i inventory/prod.yml playbooks/deploy.yml --ask-vault-pass
```

### 7. Doğrulayın

```bash
ansible-playbook -i inventory/prod.yml playbooks/health.yml --ask-vault-pass
curl -k https://netbox.example.com/api/status/
```

---

## Özelleştirme modeli

Tüm ana bileşenlerin açık değişkenleri ve güvenli varsayılanları vardır.

| Bileşen | Varsayılan | Ayarlanabilir değişkenler |
|---|---|---|
| NetBox | `netbox_version: "4.5.9"` | `netbox_version`, `netbox_download_url`, `netbox_plugins`, `netbox_configuration_extra` |
| Python | `3.12` | `netbox_python_version`, `netbox_python_bin`, `netbox_venv_path` |
| PostgreSQL | distro stable / 14+ | `postgresql_version`, `netbox_postgres_mode`, `postgresql_port`, `postgresql_parameters` |
| Redis | distro stable / 4+ | `redis_version`, `netbox_redis_mode`, `redis_port`, `redis_sentinel_port` |
| Web | Nginx | `netbox_web_engine` (`nginx`, `apache`, `caddy`, `haproxy`, `traefik`, `envoy`, `external`), `netbox_web_listen_port`, `netbox_enable_tls` |
| HAProxy | enabled | `netbox_lb_mode`, `haproxy_*`, `netbox_vip` |
| VIP | keepalived | `netbox_vip_provider`, `netbox_vip_interface`, `keepalived_*` |
| OS paketleri | OS ailesine göre | `netbox_package_overrides`, `netbox_extra_packages` |
| Güvenlik | hardened templates | `netbox_security_headers`, `netbox_systemd_hardening`, TLS değişkenleri |

Tam değişken kataloğu için [docs/VARIABLES.md](docs/VARIABLES.md) dosyasına bakın.

---

## Sanallaştırma ve hipervizör algılama

`platform_detect` rolü şunları toplar ve saklar:

- Ansible sanallaştırma bilgileri.
- Okunabiliyorsa DMI ürün, üretici, kasa ve BIOS verileri.
- Varsa `systemd-detect-virt` sonucu.
- Proxmox VE sinyalleri: `/etc/pve`, `pveversion`, `pve-manager` ve KVM/LXC ipuçları.
- VMware sinyalleri: DMI dizeleri, `vmware-toolbox-cmd`, `open-vm-tools`, ESXi ile ilişkili ürün adları, guest/host ipuçları.
- Sınıflandırma: `proxmox_ve_host`, `proxmox_guest`, `vmware_esxi_host`, `vmware_guest`, `generic_vm`, `container`, `bare_metal` veya `unknown`.

Çalıştırma:

```bash
ansible-playbook -i inventory/prod.yml playbooks/detect-platform.yml
```

Örnek rapor:

```json
{
  "provider": "vmware_guest",
  "virtualization_type": "VMware",
  "virtualization_role": "guest",
  "product_name": "VMware Virtual Platform",
  "recommended_inventory_tags": ["vmware", "guest"]
}
```

---

## Depo düzeni

```text
.
├── ansible.cfg
├── group_vars/
│   ├── all.yml
│   └── vault.example.yml
├── inventory/example/hosts.yml
├── playbooks/
│   ├── deploy.yml
│   ├── detect-platform.yml
│   ├── health.yml
│   ├── backup.yml
│   ├── restore.yml
│   ├── upgrade.yml
│   ├── add-node.yml
│   └── remove-node.yml
├── roles/
│   ├── preflight/
│   ├── platform_detect/
│   ├── os_packages/
│   ├── postgres_patroni/
│   ├── redis_sentinel/
│   ├── load_balancer/
│   ├── netbox/
│   ├── web/
│   ├── backup/
│   └── diagnostics/
├── scripts/
├── docs/
├── .github/
├── LICENSE
├── SECURITY.md
└── CONTRIBUTING.md
```

---

## Üretim kontrol listesi

Üretime geçmeden önce şu maddeleri tamamlayın:

- Tüm `192.0.2.0/24` örnek adreslerini ve `example.com` değerlerini değiştirin.
- `group_vars/vault.yml` dosyasını Ansible Vault veya kendi gizli bilgi backend'inizle şifreleyin.
- Gerçek TLS sertifikaları sağlayın veya VIP'yi kurumsal bir TLS terminator'a bağlayın.
- PostgreSQL için depolama performansını ve gecikmesini doğrulayın.
- Yalnızca gerekli portlar için firewall kurallarını doğrulayın.
- Yedeklerin temiz bir test ortamına geri yüklenebildiğini doğrulayın.
- PostgreSQL, Redis, web ve VIP için planlı bir failover testi çalıştırın.
- Medya depolama stratejisini doğrulayın. Gerçek aktif/aktif NetBox için paylaşımlı/S3 uyumlu medya depolaması kullanın veya `/opt/netbox/netbox/media` dizinini güvenli şekilde replike edin.
- Üretimde sürümleri pinleyin ve önce staging üzerinden yükseltin.

---

## Faydalı komutlar

```bash
# Dağıtımdan önce inventory şeklini kontrol et
./scripts/validate-inventory.py inventory/prod.yml

# Her şeyi dağıt
ansible-playbook -i inventory/prod.yml playbooks/deploy.yml --ask-vault-pass

# Sağlık kontrolleri
ansible-playbook -i inventory/prod.yml playbooks/health.yml --ask-vault-pass

# Elle platform keşfi
ansible-playbook -i inventory/prod.yml playbooks/detect-platform.yml

# Şimdi yedekle
ansible-playbook -i inventory/prod.yml playbooks/backup.yml --ask-vault-pass

# group_vars/all.yml düzenlendikten sonra NetBox sürümünü yükselt
ansible-playbook -i inventory/prod.yml playbooks/upgrade.yml --ask-vault-pass
```

---

## Dokümantasyon

- [Mimari](docs/ARCHITECTURE.md)
- [Destek Matrisi](docs/SUPPORT_MATRIX.md)
- [Değişkenler](docs/VARIABLES.md)
- [Runbook](docs/RUNBOOK.md)
- [Yedekleme ve Geri Yükleme](docs/BACKUP.md)
- [Güvenlik ve Güçlendirme](docs/SECURITY.md)
- [Sorun Giderme](docs/TROUBLESHOOTING.md)
- [Referans Bağlantıları](docs/REFERENCE.md)

---

## Lisans

0BSD. Bkz. [LICENSE](LICENSE).
