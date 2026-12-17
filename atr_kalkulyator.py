# Atr tannarx kalkulyatori
# Bitta flakon atrning tannarxi va foydasini hisoblaydi.
#
# Ishlatish: dasturni ishga tushiring va savollarga javob bering.
# Javob yozmasdan Enter bosilsa, qavs ichidagi qiymat olinadi.


def sorash(savol, standart, eng_kam=0.0):
    """Foydalanuvchidan son so'raydi. Bo'sh qoldirilsa, standart qiymatni qaytaradi.
    Noto'g'ri yozilsa (harf yoki juda kichik son), qaytadan so'raydi."""
    while True:
        javob = input(f"{savol} [{standart}]: ").strip()
        if javob == "":
            return standart
        try:
            son = float(javob.replace(",", ".").replace(" ", ""))
        except ValueError:
            print("  Faqat son yozing, masalan: 60")
            continue
        if son < eng_kam:
            print(f"  Son kamida {eng_kam:g} bo'lishi kerak.")
            continue
        return son


def som(summa):
    """Sonni chiroyli ko'rinishga keltiradi: 12500 -> '12 500 so'm'"""
    return f"{round(summa):,}".replace(",", " ") + " so'm"


print("=== ATR TANNARX KALKULYATORI ===\n")

# 1. Ma'lumotlarni kiritish
moy_narxi = sorash("1 litr moy narxi ($)", 60)
yol_xarajati = sorash("1 litrga yo'l + bojxona xarajati ($)", 10)
kurs = sorash("Dollar kursi (so'm)", 12800, eng_kam=1)
moy_ulushi = sorash("Atrda moy ulushi (%, sof moy bo'lsa 100)", 100, eng_kam=1)
flakon_hajmi = sorash("Flakon hajmi (ml)", 10, eng_kam=1)
flakon_narxi = sorash("1 ta bo'sh flakon + qopqoq + yorliq (so'm)", 3000)
dokonga_narx = sorash("Do'konga beriladigan narx (so'm)", 50000)

# 2. Hisob-kitob
litr_jami_som = (moy_narxi + yol_xarajati) * kurs   # 1 litr moy so'mda, hamma xarajati bilan
ml_narxi = litr_jami_som / 1000                     # 1 ml moy narxi
flakondagi_moy_ml = flakon_hajmi * moy_ulushi / 100 # flakonga ketadigan moy
moy_tannarxi = flakondagi_moy_ml * ml_narxi
tannarx = moy_tannarxi + flakon_narxi               # 1 flakon tannarxi

foyda = dokonga_narx - tannarx
foyda_foizi = foyda / tannarx * 100 if tannarx else 0
litrdan_flakon = 1000 / flakondagi_moy_ml           # 1 litr moydan nechta flakon chiqadi

# 3. Natija
print("\n=== NATIJA (1 ta flakon) ===")
print(f"Moy tannarxi:        {som(moy_tannarxi)}")
print(f"Flakon va yorliq:    {som(flakon_narxi)}")
print(f"JAMI TANNARX:        {som(tannarx)}")
print(f"Do'konga narx:       {som(dokonga_narx)}")
print(f"FOYDA:               {som(foyda)}  ({foyda_foizi:.0f}%)")

print("\n=== 1 LITR MOYDAN ===")
print(f"Chiqadigan flakon:   {litrdan_flakon:.0f} ta")
print(f"Jami foyda:          {som(foyda * litrdan_flakon)}")

print("\n=== 1 TA STEND (40 ta flakon) ===")
print(f"Stend tannarxi:      {som(tannarx * 40)}")
print(f"Stenddan foyda:      {som(foyda * 40)}")
