import fs from "node:fs";
import http from "node:http";

const rawHtml = fs.readFileSync(new URL("./index.html", import.meta.url), "utf8");
const endpoint = process.env.AWS_LAMBDA_HTTP_ENDPOINT || "127.0.0.1:8080";
const urlObj = new URL(endpoint.startsWith("http") ? endpoint : `http://${endpoint}`);
const host = urlObj.hostname || "127.0.0.1";
const port = Number(urlObj.port || 8080);

const server = http.createServer((req, res) => {
  const reqUrl = new URL(req.url || "/", `http://${host}:${port}`);

  if (reqUrl.pathname === "/abs" || reqUrl.pathname === "/hello-world") {
    res.writeHead(200, { "Content-Type": "application/json; charset=utf-8" });
    res.end(
      JSON.stringify({
        app: "ABS Web Function",
        owner: "Ayetobi Brun Somasse",
        bucket: "abs-bucket-eu-north-1",
        runtime: process.version,
        path: reqUrl.pathname,
        timestamp: new Date().toISOString(),
      })
    );
    return;
  }

  const name = (reqUrl.searchParams.get("name") || "ABS").replaceAll("<", "&lt;");
  const html = rawHtml.replace("ABS — Ayetobi Brun Somasse", `ABS — Hello, ${name}`);

  res.writeHead(200, { "Content-Type": "text/html; charset=utf-8" });
  res.end(html);
});

server.listen(port, host, () => {
  console.log(`ABS Web Function listening on http://${host}:${port}`);
});