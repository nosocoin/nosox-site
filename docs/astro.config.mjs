import { defineConfig } from "astro/config";
import starlight from "@astrojs/starlight";

// NosoX documentation site.
// Identity: SIGMA — IBM Plex Sans/Serif/Mono, white background, navy fg,
// violet accent. The Starlight CSS overrides in src/styles/sigma.css map
// our locked design tokens to Starlight's variables.

export default defineConfig({
  // Deploy under /docs/ so the marketing site can live at the root
  // and the docs share the same origin without a redirect hop. When
  // serving from a GitHub project page (e.g. <user>.github.io/nosox-site/)
  // the wrapper script sets ASTRO_BASE="/nosox-site/docs" so all internal
  // links resolve correctly.
  site: process.env.ASTRO_SITE ?? "https://nosox.example.com",
  base: process.env.ASTRO_BASE || "/docs",
  integrations: [
    starlight({
      title: "NosoX",
      tagline: "Privacy money, formalized.",
      logo: {
        src: "./src/assets/sigma.svg",
        replacesTitle: false,
      },
      social: {
        github: "https://github.com/Noso-Project/noso-go",
      },
      customCss: [
        "@fontsource/ibm-plex-sans/400.css",
        "@fontsource/ibm-plex-sans/500.css",
        "@fontsource/ibm-plex-sans/600.css",
        "@fontsource/ibm-plex-serif/400.css",
        "@fontsource/ibm-plex-serif/500.css",
        "@fontsource/ibm-plex-mono/400.css",
        "@fontsource/ibm-plex-mono/500.css",
        "./src/styles/sigma.css",
      ],
      // Make the docs feel like a continuation of the marketing site.
      // The custom sigma.css applies the marketing theme on top of
      // Starlight defaults. The HEAD injection adds a "Back to site"
      // link in the top nav so users always have a path home.
      head: [
        {
          tag: "meta",
          attrs: { name: "theme-color", content: "#635bff" },
        },
      ],
      components: {
        // Keep Starlight defaults but use our SIGMA tokens via CSS.
      },
      sidebar: [
        {
          label: "Get started",
          items: [
            { label: "Introduction", slug: "intro" },
            { label: "Pitch — for colleagues", slug: "pitch" },
            { label: "Launch runbook", slug: "launch" },
            { label: "Forking your own chain", slug: "forking" },
          ],
        },
        {
          label: "Protocol",
          items: [
            { label: "Whitepaper", slug: "whitepaper" },
            { label: "Wire format & validation", slug: "protocol" },
            { label: "Migration from v1", slug: "migration" },
            { label: "Limits & roadmap", slug: "limits" },
          ],
        },
        {
          label: "Mining",
          items: [
            { label: "NosoX on a Pi", slug: "mining" },
          ],
        },
        {
          label: "Wallet & exchanges",
          items: [
            { label: "Keys & Slatepack", slug: "wallet" },
            { label: "Exchange strategy", slug: "exchanges" },
          ],
        },
        {
          label: "Security",
          items: [
            { label: "Trust model", slug: "security" },
            { label: "Honest audit memo", slug: "audit" },
            { label: "Reproducible builds", slug: "reproducible" },
            { label: "Readiness gate", slug: "readiness" },
          ],
        },
        {
          label: "Back",
          items: [
            { label: "← Marketing site", link: "/" },
          ],
        },
      ],
    }),
  ],
});
