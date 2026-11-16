import type { MetadataRoute } from "next";

export default function robots(): MetadataRoute.Robots {
  const publicPaths = ["/", "/privasi", "/syarat-ketentuan"];
  const privatePaths = ["/admin", "/api/"];

  return {
    rules: [
      {
        userAgent: "Googlebot",
        allow: publicPaths,
        disallow: privatePaths,
      },
      {
        userAgent: "*",
        allow: publicPaths,
        disallow: privatePaths,
      },
    ],
    sitemap: "https://barfin-admin.vercel.app/sitemap.xml",
  };
}
