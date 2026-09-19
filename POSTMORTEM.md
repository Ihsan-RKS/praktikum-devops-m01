# Blameless Postmortem - Insiden Kegagalan Deployment Manual

## Ringkasan Insiden
Proses Instalasi yang dilakukan Ops mengalami kegagalan
beberapa kali hingga akhirnya kode yang diberikan oleh dev 
bisa dijalankan / berhasil

## Kronologi (timeline)
Waktu Serah terima yang dilakukan antara Dev kepada Ops
terjadi selama 4.15 menit

## Dampak (waktu terbuang, jumlah kegagalan)
waktu yang terbuang saat menjalankan setup.sh yang dimana
mengalami kegagalan sebanyak 7 kali dengan waktu yang 
terbuang selama 70 menit

## Akar Masalah pada SISTEM (bukan pada orang)
pada bagian serah-terima artefak antara dev kepada ops
tidak memiliki sistem otomatis untuk memastikan permission
file dan kelengkapan berkas yang dimana salah satu contohnya
adalah requirements.txt

## Tindakan Perbaikan (action items) + penanggung jawab peran
membuat sebuah daftar yang dimana berisi catatan siapa saja
yang memiliki tanggung jawab berdasarkan peran perannya

## Pelajaran yang Diambil
pelajaran yang bisa diambil dari hal hal yang dilakukan ini 
adalah pentingnya melakukan otomasi seperti setup.sh yang 
efektif mengurangi kegagalan jika artefak
diserahkan sudah lengkap dan verifikasi bersama bahwa semua
hal yang dikirim oleh devops sudah lengkap dan meminimalkan
kegagalan di akhirnya
