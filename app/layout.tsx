
import "./globals.css";
export const metadata = { title: "Amalgorhythm", description: "Music League MVP using YouTube + Apple Music" };
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body>
        <div className="container">
          <header className="header">
            <a href="/">Amalgorhythm</a> · <a href="/setup">Setup</a>
          </header>
          {children}
        </div>
      </body>
    </html>
  );
}
