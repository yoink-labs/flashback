# Third-party notices

Flashback is MIT licensed (Copyright (c) 2026 Yoink Labs (a subsidiary of Undrift)). It uses these permissively licensed components:

| Component | Used in | License | Copyright |
| --- | --- | --- | --- |
| [React](https://github.com/facebook/react), React DOM | web | MIT | Meta Platforms, Inc. and affiliates |
| [React Router](https://github.com/remix-run/react-router) | web | MIT | React Training LLC, Remix Software Inc., Shopify Inc. |
| [mp4-muxer](https://github.com/Vanilagy/mp4-muxer) | web (video clips) | MIT | 2023 Vanilagy |
| [qrcode-generator](https://github.com/kazuhikoarase/qrcode-generator) | web (join QR) | MIT | 2009 Kazuhiko Arase |
| [clerk-js](https://github.com/clerk/javascript) | web (optional sign-in, loaded at runtime) | MIT | 2022 Clerk, Inc. |
| [clerk-ios](https://github.com/clerk/clerk-ios) (ClerkKit 1.7.1) | iOS (optional sign-in) | MIT | 2022 Clerk, Inc. |
| [sentry-cocoa](https://github.com/getsentry/sentry-cocoa) (Sentry 9.36+) | iOS (crash reports, off unless configured) | MIT | 2015 Sentry |
| [jose](https://github.com/panva/jose) | worker (JWT verification and room sessions) | MIT | 2018 Filip Skokan |
| [Wrangler](https://github.com/cloudflare/workers-sdk), `@cloudflare/vitest-plugin` | worker (tooling) | MIT OR Apache-2.0 | Cloudflare, Inc. |
| [Vite](https://github.com/vitejs/vite), [Vitest](https://github.com/vitest-dev/vitest), [TypeScript](https://github.com/microsoft/TypeScript) | tooling | MIT / Apache-2.0 | their authors |

"QR Code" is a registered trademark of DENSO WAVE INCORPORATED. The repository layout, Clerk verification (`validParty`), and Clerk loading pattern follow [Split](https://github.com/yoink-labs/split) (MIT, Undrift LLC).
