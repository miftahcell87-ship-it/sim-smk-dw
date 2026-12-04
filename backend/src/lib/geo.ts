// Haversine formula untuk menghitung jarak antara 2 koordinat (dalam satuan meter)
export function calculateDistanceInMeters(
  lat1: number,
  lon1: number,
  lat2: number,
  lon2: number
): number {
  const R = 6371e3; // Radius bumi dalam meter
  const phi1 = (lat1 * Math.PI) / 180;
  const phi2 = (lat2 * Math.PI) / 180;
  const deltaPhi = ((lat2 - lat1) * Math.PI) / 180;
  const deltaLambda = ((lon2 - lon1) * Math.PI) / 180;

  const a =
    Math.sin(deltaPhi / 2) * Math.sin(deltaPhi / 2) +
    Math.cos(phi1) * Math.cos(phi2) * Math.sin(deltaLambda / 2) * Math.sin(deltaLambda / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));

  return Math.round(R * c);
}

// Cek apakah waktu saat ini melebihi jam batas masuk (format HH:mm)
export function isLate(targetTimeStr: string = '07:15', now: Date = new Date()): boolean {
  const [hours, minutes] = targetTimeStr.split(':').map(Number);
  const target = new Date(now);
  target.setHours(hours, minutes, 0, 0);

  return now.getTime() > target.getTime();
}

// Cek apakah waktu saat ini sudah boleh pulang (format HH:mm)
export function isEligibleToLeave(targetTimeStr: string = '15:30', now: Date = new Date()): boolean {
  const [hours, minutes] = targetTimeStr.split(':').map(Number);
  const target = new Date(now);
  target.setHours(hours, minutes, 0, 0);

  return now.getTime() >= target.getTime();
}
