import { defineCollection } from "astro:content";
import { docsSchema } from "@astrojs/starlight/schema";

// Single docs collection — every .md/.mdx under src/content/docs/ is a
// page. The slug is the file path without extension.
export const collections = {
  docs: defineCollection({ schema: docsSchema() }),
};
