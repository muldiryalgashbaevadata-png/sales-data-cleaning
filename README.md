# Sotuv ma’lumotlarini tozalash (Data Cleaning)

## Maqsad
Iflos (messy) sotuv ma’lumotlarini tahlilga tayyor holatga keltirish.

## Ma’lumotlar
`messy_sales_data.csv`: 1500 qator, 11 ustun. Ma’lumotlar sun’iy yaratilgan (synthetic), real odamlarga tegishli emas.

## Muammolar
1. Dublikat qatorlar
2. Bo‘sh qiymatlar (`""`, `N/A`, `-`, `null`)
3. Katta-kichik harflar aralash
4. Ortiqcha bo‘shliqlar
5. Har xil sana formatlari
6. Sonlar matn ko‘rinishida (`$25`, `25 USD`, `ikki`)
7. Bitta shahar har xil yozilgan
8. Manfiy miqdorlar
9. Haddan tashqari katta qiymatlar (outlier)
10. Noto‘g‘ri email va telefon formatlari

## Vositalar
SQL (SQLite) va Python (pandas). Ikkala usul bir xil natija beradi.

## Fayllar
- `messy_sales_data.csv`: asl ma’lumot
- `clean.sql`: SQL bilan tozalash
- `clean.py`: Python bilan tozalash
- `clean_sales_data.csv`: tozalangan natija

## Ishga tushirish
```bash
pip install pandas
python clean.py
```
SQL uchun: CSV faylni SQLite’ga `raw_sales` jadvali qilib import qiling va `clean.sql` ni ishga tushiring.

## Qabul qilingan qarorlar
- Manfiy miqdor ishora xatosi deb olinib, musbatga aylantirildi.
- 100 dan katta miqdor outlier deb hisoblanib, bo‘sh qoldirildi.
- Tuzatib bo‘lmaydigan email va telefonlar bo‘sh qoldirildi.
- Boshqa bo‘sh qiymatlar taxminan to‘ldirilmadi.

## Natijalar
1500 qatordan 80 ta dublikat o‘chirildi, 1420 qator qoldi.

| Ustun | Bo‘sh qiymatlar |
|---|---|
| email | 151 |
| phone | 71 |
| payment | 71 |
| city | 56 |
| quantity | 41 |
| price_usd | 28 |

## Tahlil
- Umumiy tushum: ~1,11 mln USD
- Eng ko'p tushum keltirgan mahsulot: Noutbuk (39%)
- Yetakchi shahar: Samarqand

![Grafiklar](charts.png)
