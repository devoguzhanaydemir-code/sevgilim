// "Kaldığın yerden" kutusu: oyunun kaydını (aynı köken, localStorage) okur.
// Flutter shared_preferences web'de anahtarı "flutter." önekiyle,
// değeri JSON olarak kodlanmış bir dize olarak saklar.
(function () {
  var KAYIT = "flutter.sahil_kasabasi_kayit";
  var kutu = document.querySelector("[data-devam]");
  if (!kutu) return;

  function oku() {
    try {
      var ham = localStorage.getItem(KAYIT);
      if (!ham) return null;
      var deger = JSON.parse(ham);
      return typeof deger === "string" ? JSON.parse(deger) : deger;
    } catch (e) {
      return null;
    }
  }

  var kayit = oku();
  if (!kayit) return; // varsayılan "henüz başlamadın" içeriği kalır

  // Eşik oyun tarafından kayda yazılır (GameState.toJson -> xpToNext);
  // seviye tablosu burada tekrar edilmez.
  var sv = kayit.level || 1;
  var xp = kayit.xp || 0;
  var esik = kayit.xpToNext || 1;

  kutu.querySelector("[data-sv]").textContent = sv;
  kutu.querySelector("[data-xp]").textContent = xp + " / " + esik + " XP";
  kutu.querySelector("[data-bar]").style.width = Math.round((xp / esik) * 100) + "%";
  kutu.querySelector("[data-para]").textContent = kayit.coins || 0;
  kutu.querySelector("[data-yildiz]").textContent = kayit.stars || 0;
  kutu.querySelector("[data-baslik]").textContent = "Kaldığın yerden devam et";
  kutu.querySelector("[data-buton]").textContent = "Devam et";
})();
