#!/bin/sh
set -e

echo "⏳ Menunggu database PostgreSQL di smksas_postgres:5432..."
while ! nc -z smksas_postgres 5432; do
  sleep 1
done
echo "✅ Database PostgreSQL terhubung dan siap!"

if [ -d "/app/prisma/migrations" ] && [ "$(ls -A /app/prisma/migrations 2>/dev/null)" ]; then
  echo "📦 Menjalankan Prisma Migrate Deploy (aman tanpa data-loss)..."
  npx prisma migrate deploy
else
  echo "📦 Sinkronisasi schema aman via Prisma (tanpa --accept-data-loss)..."
  npx prisma db push --skip-generate
fi

if [ "$RUN_SEED" = "true" ]; then
  echo "🌱 Menjalankan seeding data awal SMK SAS (RUN_SEED=true)..."
  npx tsx prisma/seed.ts || echo "ℹ️ Seeding sudah ada atau telah selesai"
else
  echo "ℹ️ Melewati auto-seed di produksi (atur RUN_SEED=true jika ingin seeding)"
fi

echo "🚀 Menjalankan Backend SIM-SMK SAS Server pada port 3000..."
exec npx next start -p 3000 -H 0.0.0.0
