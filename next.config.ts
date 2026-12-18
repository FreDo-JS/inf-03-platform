import type { NextConfig } from "next";

// CSP aplikacji generuje middleware.ts (nonce zmienia się co żądanie).
// Tutaj zostają nagłówki stałe oraz osobna, celowo luźna polityka dla
// /sandbox.html — dokumentu, w którym uruchamia się kod ucznia.

const STATIC_HEADERS = [
  { key: "Strict-Transport-Security", value: "max-age=63072000; includeSubDomains; preload" },
  { key: "X-Content-Type-Options", value: "nosniff" },
  { key: "X-Frame-Options", value: "DENY" },
  { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
  { key: "Permissions-Policy", value: "camera=(), microphone=(), geolocation=()" },
];

/**
 * Piaskownica dla kodu ucznia.
 *
 * Dokument ładowany jest do <iframe sandbox="allow-scripts allow-forms"> bez
 * allow-same-origin, więc ma origin `null` i nie sięgnie naszych danych.
 * Skrypty ucznia muszą tu działać (to sens podglądu), dlatego 'unsafe-inline'
 * — ale wyłącznie w tym jednym dokumencie, nie w całej aplikacji.
 *
 * connect-src 'none' odcina wysyłanie czegokolwiek w świat z kodu ucznia,
 * frame-ancestors 'self' pozwala osadzić sandbox tylko naszej aplikacji.
 */
const SANDBOX_CSP = [
  "default-src 'none'",
  "script-src 'unsafe-inline' 'unsafe-eval' blob: data:",
  "style-src 'unsafe-inline' data:",
  "img-src data: blob:",
  "font-src data:",
  "media-src data: blob:",
  "connect-src 'none'",
  "form-action 'none'",
  "base-uri 'none'",
  // Ramka zewnętrzna nie ma atrybutu sandbox (ma go dopiero ramka z kodem
  // ucznia w środku), więc origin jest nasz i reguła działa normalnie.
  "frame-ancestors 'self'",
].join("; ");

/**
 * Osobna, wąska CSP wyłącznie dla Web Workerów z silnikami WASM (SQL i PHP).
 * Dzięki temu główna aplikacja w middleware.ts NIE potrzebuje 'wasm-unsafe-eval',
 * a sam worker może pobrać tylko lokalne pliki .wasm z /vendor/ z naszego origin.
 */
const WASM_WORKER_CSP = [
  "default-src 'none'",
  "script-src 'self' 'wasm-unsafe-eval'",
  "connect-src 'self'",
].join("; ");

const nextConfig: NextConfig = {
  outputFileTracingRoot: process.cwd(),
  // Tryb standalone pakuje serwer razem z potrzebnymi zależnościami — tego
  // chce obraz dockerowy na VPS (Dockerfile ustawia BUILD_STANDALONE=1).
  // Na Vercelu zmiennej nie ma, więc tamto wdrożenie zachowuje się jak dotąd.
  ...(process.env.BUILD_STANDALONE === "1" ? { output: "standalone" as const } : {}),
  poweredByHeader: false,
  reactStrictMode: true,
  async headers() {
    return [
      {
        // Wszystko poza piaskownicą. X-Frame-Options blokuje ramkę z sandbox
        // bez allow-same-origin (origin null), więc /sandbox.html tego nagłówka
        // dostać nie może — o osadzaniu decyduje tam frame-ancestors w CSP.
        source: "/((?!sandbox\\.html$).*)",
        headers: STATIC_HEADERS,
      },
      {
        source: "/sandbox.html",
        headers: [
          { key: "Content-Security-Policy", value: SANDBOX_CSP },
          { key: "Strict-Transport-Security", value: "max-age=63072000; includeSubDomains; preload" },
          { key: "Referrer-Policy", value: "no-referrer" },
          { key: "X-Content-Type-Options", value: "nosniff" },
          { key: "Cache-Control", value: "no-store" },
        ],
      },
      {
        source: "/vendor/sql-worker.js",
        headers: [
          { key: "Content-Security-Policy", value: WASM_WORKER_CSP },
          { key: "X-Content-Type-Options", value: "nosniff" },
        ],
      },
      {
        source: "/vendor/php-worker.js",
        headers: [
          { key: "Content-Security-Policy", value: WASM_WORKER_CSP },
          { key: "X-Content-Type-Options", value: "nosniff" },
        ],
      },
    ];
  },
};

export default nextConfig;
