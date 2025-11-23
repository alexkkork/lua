import "./globals.css";
import { ReactNode } from "react";

export const metadata = {
  title: "Premium Hub Builder",
  description: "Generate Roblox UI scripts with a visual configurator."
};

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="en">
      <body className="bg-background text-white min-h-screen antialiased">
        {children}
      </body>
    </html>
  );
}

