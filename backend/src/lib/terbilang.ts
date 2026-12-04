// Helper konversi angka nominal Rupiah menjadi kata-kata (Terbilang)
export function angkaKeTerbilang(angka: number): string {
  const bilangan = [
    '',
    'Satu',
    'Dua',
    'Tiga',
    'Empat',
    'Lima',
    'Enam',
    'Tujuh',
    'Delapan',
    'Sembilan',
    'Sepuluh',
    'Sebelas',
  ];

  const n = Math.floor(Math.abs(angka));

  if (n < 12) {
    return bilangan[n];
  } else if (n < 20) {
    return angkaKeTerbilang(n - 10) + ' Belas';
  } else if (n < 100) {
    return (
      angkaKeTerbilang(Math.floor(n / 10)) +
      ' Puluh ' +
      angkaKeTerbilang(n % 10)
    ).trim();
  } else if (n < 200) {
    return ('Seratus ' + angkaKeTerbilang(n - 100)).trim();
  } else if (n < 1000) {
    return (
      angkaKeTerbilang(Math.floor(n / 100)) +
      ' Ratus ' +
      angkaKeTerbilang(n % 100)
    ).trim();
  } else if (n < 2000) {
    return ('Seribu ' + angkaKeTerbilang(n - 1000)).trim();
  } else if (n < 1000000) {
    return (
      angkaKeTerbilang(Math.floor(n / 1000)) +
      ' Ribu ' +
      angkaKeTerbilang(n % 1000)
    ).trim();
  } else if (n < 1000000000) {
    return (
      angkaKeTerbilang(Math.floor(n / 1000000)) +
      ' Juta ' +
      angkaKeTerbilang(n % 1000000)
    ).trim();
  } else if (n < 1000000000000) {
    return (
      angkaKeTerbilang(Math.floor(n / 1000000000)) +
      ' Miliar ' +
      angkaKeTerbilang(n % 1000000000)
    ).trim();
  }

  return String(n);
}

export function formatRupiahTerbilang(angka: number): string {
  const kata = angkaKeTerbilang(angka);
  return `${kata} Rupiah`.replace(/\s+/g, ' ').trim();
}
