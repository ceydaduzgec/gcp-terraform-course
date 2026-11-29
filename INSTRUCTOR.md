# Eğitmen Rehberi

Demo repo klasörlerinde, ayrı bir `demo` branch'inde yapılır. Her partta önce **çalıştırılacak komutlar**, sonra **anlatılacak noktalar** var.

> 💡 Her klasörün kendi state'i var. Part 1–3'te bir sonraki klasöre geçerken `terraform.tfstate` dosyasını da taşıyoruz (`mv ../N/terraform.tfstate .`).
> Taşımazsan Terraform mevcut kaynakları tanımaz ve hepsini yeniden yaratmaya çalışır.
> Part 3'te state bucket'a taşınıyor. Sonrasında her klasörde `terraform init -backend-config="bucket=terraform-453318-tfstate"` yeterli.

---

## Dersten önce (bir kez)

```bash
cd ~/Desktop/GITHUB/gcp-terraform-course
git switch main && git pull
git switch -c demo

# Part 0 ve 1'deki proje ID'sini doldur, demo branch'inde commit et
sed -i.bak "s/YOUR_PROJECT_ID/terraform-453318/" 0/main.tf 1/main.tf && rm 0/main.tf.bak 1/main.tf.bak
grep project 0/main.tf 1/main.tf
git commit -am "demo: set project id"

# Kontroller
gcloud config set project terraform-453318
gcloud billing projects describe terraform-453318 --format="value(billingEnabled)"   # True
gcloud auth application-default print-access-token > /dev/null && echo ADC_OK
gcloud services enable compute.googleapis.com storage.googleapis.com
```

---

## Kurulum (15 dk)

```bash
cd ~/Desktop/GITHUB/gcp-terraform-course
export PROJECT_ID=terraform-453318
export TF_VAR_project_id=$PROJECT_ID
echo $PROJECT_ID $TF_VAR_project_id

# İsteğe bağlı: provider her klasörde tekrar indirilmesin
export TF_PLUGIN_CACHE_DIR=~/.terraform.d/plugin-cache && mkdir -p $TF_PLUGIN_CACHE_DIR
```

**Anlat**
- Kök README'deki **Set up your project** adımlarını öğrencilerle birlikte yapın.
- `gcloud auth login` gcloud CLI'ın kendisi içindir, `application-default login` ise Terraform için.
- Yeni terminal açarsanız `export` satırlarını tekrar çalıştırmanız gerekir. Derste en sık karşılaşılan sorun bu.
- Her öğrencinin kendi projesi olmalı. Kaynak adları sabit olduğu için aynı projede çakışırlar.

---

## Part 0 – Başlangıç (15 dk)

```bash
cd 0
cat main.tf
terraform init
terraform plan
terraform apply          # yes
ls                       # terraform.tfstate oluştu
```

Console: **Compute Engine → VM instances** → `terraform-instance`

**Anlat**
- Bu kod Getting Started rehberinin bittiği yer.
- `provider` nereye bağlanacağımızı, `resource` neyi oluşturacağımızı söyler.
- `init` provider'ı indirir (`.terraform/` klasörü), `plan` ne olacağını gösterir, `apply` uygular.
- Plan'daki `+` işareti ve `Plan: 2 to add` satırı.
- **Soru:** VM'in network'ten sonra oluşacağını Terraform nereden biliyor? → `network = google_compute_network.vpc_network.id` referansından. Buna *implicit dependency* denir.
- `terraform.tfstate` dosyası oluştu. Ne işe yaradığını Part 1'de göreceğiz.

---

## Part 1 – Output, değişiklik, state (20 dk)

```bash
cd ../1
mv ../0/terraform.tfstate .
diff ../0/main.tf main.tf        # neler değişti: label + output
terraform init
terraform plan                   # ~ update in-place
terraform apply                  # yes
terraform output
terraform output instance_ip
terraform state list
terraform state show google_compute_instance.vm_instance
```

**Anlat**
- `output` apply'dan sonra bir değeri ekrana basar. Attribute'ları Registry'deki **Attributes Reference** bölümünden buluyoruz.
- `network_interface[0].access_config[0].nat_ip`: ikisi de liste olduğu için `[0]` ile indeks veriyoruz.
- Plan sembollerini tahtaya yaz, ders boyunca bunlara döneceğiz:
  - `+` oluştur, `~` yerinde güncelle, `-/+` sil ve yeniden yarat, `-` sil
- Label eklemek `~` değişiklik: VM kapanmadan güncelleniyor.
- State, Terraform'un hafızası: koddaki her kaynağı GCP'deki gerçek nesneyle eşleştiriyor.
- State dosyası elle düzenlenmez ve silinmez. Kaybolursa Terraform neyi oluşturduğunu unutur (Part 3'e bağlanıyor).
- Ben şimdi `mv` ile state'i bu klasöre taşıdım. Siz aynı klasörde çalıştığınız için buna gerek yok.

---

## Part 2 – Variables (15 dk)

```bash
cd ../2
mv ../1/terraform.tfstate .
diff ../1/main.tf main.tf
echo $TF_VAR_project_id
terraform init
terraform plan                                   # No changes.
terraform plan -var="app_name=demo"              # sadece göster, APPLY ETME
terraform apply                                  # yes (output'lar kaydedilir)
```

**Anlat**
- Değişken vermenin 4 yolu: `TF_VAR_` ortam değişkeni, `terraform.tfvars` dosyası, `-var` parametresi ya da Terraform'un sorması.
- `default` değeri olmayan değişken zorunludur.
- `terraform.tfvars` dosyası `.gitignore`'da, çünkü herkesin proje ID'si farklı.
- **Ana mesaj:** `No changes.` Kodu değiştirdik ama altyapı değişmedi. `"${var.app_name}-network"` yine `terraform-network` sonucunu veriyor. Buna *refactor* denir.
- `-var="app_name=demo"` ile adlar değişince her şeyin yeniden yaratılacağını gösteriyor.

---

## Part 3 – terraform bloğu: provider sürümü + remote state (25 dk)

```bash
cd ../3
mv ../2/terraform.tfstate .
diff ../2/main.tf main.tf        # yeni: terraform { required_providers + backend "gcs" }
gcloud storage buckets create gs://terraform-453318-tfstate --location=us-central1 --uniform-bucket-level-access
gcloud storage buckets update gs://terraform-453318-tfstate --versioning
terraform init -migrate-state -upgrade -backend-config="bucket=terraform-453318-tfstate"    # yes
cat .terraform.lock.hcl
gcloud storage ls gs://terraform-453318-tfstate/terraform/state/
ls -la terraform.tfstate         # 0 byte
rm terraform.tfstate
terraform plan                   # No changes.
```

**Anlat**
- `terraform { }` bloğu GCP'nin değil, **Terraform'un kendi** ayarlarını tutar.
- Sürüm belirtilmezse `init` en yeni provider'ı indirir. Yeni bir major sürüm kodu bozabilir, bu yüzden sürüm sabitlenir.
- `.terraform.lock.hcl` kullanılan sürümü kaydeder ve **git'e commit edilir**. Sürüm değiştirince `init -upgrade` gerekir.
- Part 1'deki soruya dönüş: state laptop'ta durursa kaybolabilir, ekip arkadaşları da aynı altyapı üzerinde çalışamaz. Çözüm ortak bir bucket.
- Bucket'ı neden Terraform ile değil `gcloud` ile oluşturuyoruz? Terraform'un başlayabilmesi için bucket'ın önceden var olması gerekiyor (tavuk-yumurta problemi).
- Versioning açık: eski state sürümleri saklanıyor, yanlışlıkla bozulan state geri alınabilir.
- Backend bloğunda değişken kullanılamıyor. Bucket adını `-backend-config` ile veriyoruz (*partial configuration*). Terraform bunu `.terraform/` içinde hatırlıyor.
- Yerel state'i silmemize rağmen plan çalışıyor, çünkü state artık bucket'tan okunuyor.
- GCS backend aynı anda iki kişinin apply yapmasını engelliyor (*state locking*).

---

## Part 4 – Kendi network'ün ve firewall (25 dk)

```bash
cd ../4
diff ../3/main.tf main.tf
terraform init -backend-config="bucket=terraform-453318-tfstate"
terraform plan                   # network: must be replaced, VM: update in-place
terraform apply                  # yes → HATA (bilerek)
terraform apply -replace=google_compute_instance.vm_instance    # yes
terraform output instance_ip
```

Console: VM'in yanındaki **SSH** butonu → çalışmalı.

**Anlat**
- Bu klasöre state taşımadık: aynı bucket ve aynı prefix kullanıldığı için Terraform kaldığı yerden devam etti.
- Subnet ve CIDR: `10.0.1.0/24` 256 adres demek.
- Firewall kuralı yoksa dışarıdan VM'e hiçbir trafik giremez.
- `0.0.0.0/0` herkes demek. Gerçek hayatta SSH'ı kendi IP'nize kısıtlayın.
- Plan'daki `# forces replacement` satırı: `auto_create_subnetworks` mevcut network'te değiştirilemiyor.
- **Hata:** `network ... is already being used by ... terraform-instance`
  - Terraform önce eski network'ü silmeye çalışıyor, ama VM hâlâ ona bağlı. VM sadece "update in-place" olarak planlandığı için önce taşınmıyor.
  - Hata yarım bir şey bırakmıyor, her şey yerinde duruyor.
- `-replace=<adres>` bir kaynağı silip yeniden yaratmaya zorlar. Terraform sırayı doğru kurar: önce VM silinir, sonra network, sonra her şey yeniden oluşturulur.
- `-replace`, bozulan bir VM'i sıfırdan kurmak için de kullanılır. Adresler `terraform state list` ile bulunur.

---

## ☕ Mola (10 dk)

---

## Part 5 – Web sunucusu (15 dk)

```bash
cd ../5
diff ../4/main.tf main.tf
terraform init -backend-config="bucket=terraform-453318-tfstate"
terraform plan                   # metadata_startup_script → forces replacement
terraform apply                  # yes
curl http://$(terraform output -raw instance_ip)    # ~40 sn bekle, gerekirse tekrar dene
```

Tarayıcıda da IP'yi aç.

**Anlat**
- Startup script VM ilk açıldığında **bir kez** çalışır.
- Heredoc söz dizimi: `<<-SCRIPT ... SCRIPT`
- Script eklemek VM'i yeniden yaratıyor, çünkü script sadece ilk açılışta çalışabiliyor. Public IP de değişiyor.
- Sayfa apply bittikten ~40 saniye sonra açılıyor. Öğrenciler hemen deneyip "çalışmıyor" diyecek, onları önceden uyar.
- Sayfa açılmazsa VM'e SSH ile girip `sudo journalctl -u google-startup-scripts.service` ile script logunu inceleyin.

---

## Part 6 – Data sources (15 dk)

```bash
cd ../6
diff ../5/main.tf main.tf
terraform init -backend-config="bucket=terraform-453318-tfstate"
terraform plan                   # VM'e değişiklik yok, sadece yeni output
terraform apply                  # yes
terraform output image_name
```

**Anlat**
- `resource` oluşturur, `data` sadece mevcut bir şeyi okur.
- Referans `data.` önekiyle verilir: `data.google_compute_image.debian.self_link`
- VM yeniden yaratılmıyor: provider aynı image olduğunu anlıyor.
- Faydası: yeni bir VM her zaman en güncel Debian 12 image'ı ile açılır.
- Diğer örnekler: `google_project`, `google_compute_zones`, mevcut bir network.

---

## Part 7 – Kodu düzenlemek (10 dk)

```bash
cd ../7
ls
cat main.tf
terraform init -backend-config="bucket=terraform-453318-tfstate"
terraform plan                   # No changes.
```

**Anlat**
- Terraform klasördeki **tüm** `.tf` dosyalarını tek bir konfigürasyon olarak okur. Dosya adları sadece insanlar için.
- Blokların sırası da önemli değil. Sırayı referanslardan Terraform kendisi çıkarır.
- Yaygın düzen: `main.tf`, `variables.tf`, `network.tf`, `instances.tf`, `outputs.tf`.
- Yine `No changes.`: kodu dosyalara bölmek altyapıyı değiştirmez.

---

## Part 8 – Modules (25 dk)

```bash
cd ../8
cat instances.tf
terraform init -backend-config="bucket=terraform-453318-tfstate"    # modülleri de indirir
ls .terraform/modules
terraform plan                   # eski VM silinir, template + terraform-instance-001 oluşturulur
terraform apply                  # yes
curl http://$(terraform output -raw instance_ip)    # ~40 sn: "Hello from a Terraform module!"
```

Registry'de birlikte açın: https://registry.terraform.io/modules/terraform-google-modules/vm/google/latest → **Inputs / Outputs** sekmeleri.

**Anlat**
- Modül, başkasının yazdığı tekrar kullanılabilir Terraform kodu. Google'ın resmi modülleri: `terraform-google-modules`.
- Her modül çağrısında `source` ve `version` gerekir. `init` modül kodunu `.terraform/modules/` altına indirir.
- Modülün varsayılanları bize uymuyor (`n1-standard-1`, 100 GB disk, Rocky Linux, otomatik service account). Bu yüzden modülü kullanmadan önce dokümanını okumak gerekir.
- Instance template, VM'in "tarifi". `compute_instance` modülü bu tariften VM üretiyor.
- `nonsensitive()`: modülün output'u sensitive olarak işaretli, ama public IP gizli bir bilgi değil.
- `depends_on`: VM firewall kurallarına referans vermediği için sırayı biz açıkça belirtiyoruz. Sadece referans olmadığında kullanılır.

---

## Ders sonu: temizlik

```bash
# hâlâ 8/ klasöründesin
terraform destroy                # yes
gcloud storage rm -r gs://terraform-453318-tfstate

# Kontrol: hepsi boş dönmeli (sadece "default" network ve default-allow-* kuralları kalır)
gcloud compute instances list
gcloud compute instance-templates list
gcloud compute disks list
gcloud compute networks list
gcloud storage buckets list

# Repoyu temizle
cd ..
find . -name ".terraform" -type d -prune -exec rm -rf {} +
find . -name ".terraform.lock.hcl" -delete
find . -name "terraform.tfstate*" -delete
git switch main
git branch -D demo
git status                       # temiz olmalı
```

**Anlat**
- Öğrenciler sınıftan çıkmadan `terraform destroy` çalıştırsın. VM açık kaldığı sürece ücret yazıyor.
- State bucket'ı elle oluşturduğumuz için elle siliyoruz.

---

## Zaman planı

| Bölüm | Süre |
|---|---|
| Kurulum | 15 dk |
| Part 0 | 15 dk |
| Part 1 | 20 dk |
| Part 2 | 15 dk |
| Part 3 | 25 dk |
| Part 4 | 25 dk |
| Mola | 10 dk |
| Part 5 | 15 dk |
| Part 6 | 15 dk |
| Part 7 | 10 dk |
| Part 8 | 25 dk |
| Temizlik + soru-cevap | 10 dk |
| **Toplam** | **~3 saat 20 dk** |

Süre kısaysa Part 6 ve 7 ödev olarak verilebilir.
