# Ubuntu 22.04 Üzerinde NS-2.35 ve NAM Çalıştırma Notları

Bu doküman, Ubuntu 22.04 üzerinde NS-2.35 kullanılırken karşılaşılan NAM (Network Animator) problemi için uygulanan çözüm adımlarını açıklamaktadır.

Bu kurulum, VirtualBox üzerinde çalışan Ubuntu sanal makinesinde gerçekleştirilmiştir.

## Test Edilen Sistem

Kurulumun çalıştığı sistem bilgileri aşağıdaki gibidir:

- İşletim sistemi: Ubuntu 22.04.5 LTS (Jammy)
- Ortam: VirtualBox sanal makinesi
- NS-2 sürümü: NS-2.35
- NAM sürümü: 1.15-10-ubuntu14
- Mimari: amd64

Sistemde `ns` ve `nam` komutlarının konumları aşağıdaki şekilde kontrol edilmiştir:

```bash
command -v ns
command -v nam
```

Alınan çıktılar:

```text
/usr/bin/ns
/usr/local/bin/nam
```

## Karşılaşılan Problem

NS-2 kurulumu sonrasında simülasyon dosyaları çalıştırılabilse de NAM aracı düzgün şekilde açılamamıştır.

NAM, NS-2 simülasyonları sonucunda oluşturulan `.nam` dosyalarını görsel olarak incelemek için kullanılmaktadır. Bu nedenle ağ topolojisinin ve paket hareketlerinin izlenebilmesi için NAM aracının çalışması gerekmektedir.

Bu sistemde kullanılan NAM paketinin kurulumu sonrasında çalıştırılabilir dosyanın aşağıdaki konuma yerleştiği görülmüştür:

```text
/usr/local/bin/nam
```

Ancak bu yol terminalin kullandığı PATH değişkeninde bulunmadığında `nam` komutu doğrudan çalıştırılamamaktadır.

## Kullanılan NAM Paketi

Bu sanal makinede aşağıdaki NAM paketi kurulmuştur:

```text
nam_1.15-10-ubuntu14_amd64.deb
```

Kurulu paket bilgisi şu komutla kontrol edilmiştir:

```bash
dpkg -s nam | grep -E "Package|Version|Architecture"
```

Elde edilen bilgiler:

```text
Package: nam
Version: 1.15-10-ubuntu14
Architecture: amd64
```

> Not: Bu repository içinde `.deb` kurulum paketi paylaşılmamaktadır. Üçüncü taraf derlenmiş paketler kullanılmadan önce kaynağı ve güvenilirliği ayrıca kontrol edilmelidir.

## NAM Paketinin Kurulması

İndirilen `.deb` dosyasının bulunduğu klasörde terminal açılarak aşağıdaki komut çalıştırılmıştır:

```bash
sudo dpkg -i nam_1.15-10-ubuntu14_amd64.deb
```

Kurulumdan sonra NAM dosyasının sisteme hangi konuma yüklendiğini kontrol etmek için şu komut kullanılabilir:

```bash
dpkg -L nam | grep /nam
```

Bu sistemde NAM çalıştırılabilir dosyasının konumu şu şekilde belirlenmiştir:

```text
/usr/local/bin/nam
```

## PATH Probleminin Çözülmesi

NAM kurulmuş olmasına rağmen terminalde `nam` komutu çalışmıyorsa, `/usr/local/bin` yolunun PATH değişkenine eklenmesi gerekir.

Geçici olarak PATH değişkenine eklemek için:

```bash
export PATH=$PATH:/usr/local/bin
```

Bu işlem yalnızca açık olan terminal oturumu için geçerlidir. Değişikliğin kalıcı olması için `.bashrc` dosyası açılır:

```bash
nano ~/.bashrc
```

Dosyanın en altına aşağıdaki satır eklenir:

```bash
export PATH=$PATH:/usr/local/bin
```

Dosya kaydedilip kapatıldıktan sonra değişikliklerin uygulanması için şu komut çalıştırılır:

```bash
source ~/.bashrc
```

NAM komutunun artık doğru şekilde tanındığını kontrol etmek için:

```bash
command -v nam
```

Beklenen çıktı:

```text
/usr/local/bin/nam
```

Bu çalışmada `.bashrc` dosyasındaki PATH satırı şu komutla da doğrulanmıştır:

```bash
grep -n "usr/local/bin" ~/.bashrc
```

## NS-2 Kurulumunun Kontrol Edilmesi

NS-2'nin çalıştığını kontrol etmek için terminalde şu komut çalıştırılır:

```bash
ns
```

Kurulum başarılıysa terminalde aşağıdaki gibi bir `%` istemi görülür:

```text
%
```

NS-2 yorumlayıcısından çıkmak için:

```tcl
exit
```

komutu kullanılabilir.

## NAM Aracının Kontrol Edilmesi

NAM aracını test etmek için mevcut bir `.nam` dosyası açılabilir:

```bash
nam example.nam
```

NAM penceresi açılıp ağ topolojisi görüntüleniyorsa araç çalışıyor demektir.

Bu projede oluşturulan simülasyon dosyası çalıştırıldığında NAM çıktısı otomatik olarak oluşturulur ve açılır.

## Bu Repository'deki Simülasyonun Çalıştırılması

Bu repository, 9 düğümlü bir star topolojisi üzerinde farklı trafik türlerini kullanan bir NS-2 simülasyonu içermektedir.

Simülasyon dosyasının bulunduğu klasöre geçmek için:

```bash
cd simulation
```

Simülasyonu çalıştırmak için:

```bash
ns star_topology_9_nodes.tcl
```

Simülasyonda:

- Toplam 9 düğüm bulunmaktadır.
- `n0` merkez düğüm olarak kullanılmıştır.
- Diğer 8 düğüm doğrudan `n0` düğümüne bağlıdır.
- Bağlantılarda `100Mb` bant genişliği ve `2ms` gecikme kullanılmıştır.
- İki TCP/FTP trafiği tanımlanmıştır.
- İki UDP/CBR trafiği tanımlanmıştır.

Simülasyon çalıştırıldığında aşağıdaki dosyalar oluşur:

```text
star_topology.tr
star_topology.nam
```

- `star_topology.tr`: Paket hareketlerini içeren trace dosyasıdır.
- `star_topology.nam`: Simülasyonun NAM üzerinde görsel olarak incelenmesini sağlayan dosyadır.

TCL dosyası, simülasyon tamamlandığında NAM aracını otomatik olarak açacak şekilde hazırlanmıştır.

## Throughput Analizinin Çalıştırılması

Simülasyon tamamlandıktan sonra `n1` düğümünün çıkış throughput değerini analiz etmek için proje ana klasöründe şu komut çalıştırılır:

```bash
python3 analysis/throughput_n1.py
```

Bu Python scripti:

- `simulation/star_topology.tr` dosyasını okur,
- `n1` düğümünden gönderilen paketleri inceler,
- 0.5 saniyelik zaman aralıklarında throughput değerini hesaplar,
- Grafiği ekranda gösterir,
- Oluşturulan grafiği aşağıdaki konuma kaydeder:

```text
assets/throughput_n1.png
```

## Çıktı Dosyaları Hakkında Not

Simülasyon çalıştırıldığında oluşan `.tr` ve `.nam` dosyaları boyut olarak büyük olabilir. Bu nedenle bu dosyalar repository içinde paylaşılmamaktadır.

Repository içinde:

- Simülasyon kodu,
- Throughput analiz kodu,
- Oluşturulan örnek görseller,
- Kurulum ve NAM problemiyle ilgili Türkçe açıklamalar

bulunmaktadır.

## Önemli Not

Bu dokümanda açıklanan NAM çözümü, Ubuntu 22.04.5 LTS çalışan bir VirtualBox sanal makinesinde uygulanmış ve çalıştığı doğrulanmış bir yöntemdir.

NS-2.35 ve NAM eski yazılımlar olduğu için güncel Ubuntu sürümlerinde kurulum sırasında uyumluluk problemleri yaşanabilir. Eski Ubuntu sürümlerine ait paketleri kullanmadan önce sistemin yedeğini veya sanal makine snapshot'ını almak faydalı olabilir.