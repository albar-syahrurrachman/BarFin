import type { MetadataRoute } from "next";

const siteUrl = "https://barfin-admin.vercel.app";

export default function sitemap(): MetadataRoute.Sitemap {
  return [
    {
      url: `${siteUrl}/`,
      changeFrequency: "daily",
      priority: 1.0,
    },
    {
      url: `${siteUrl}/privasi`,
      changeFrequency: "monthly",
      priority: 0.8,
    },
    {
      url: `${siteUrl}/syarat-ketentuan`,
      changeFrequency: "monthly",
      priority: 0.8,
    },
  ];
}
