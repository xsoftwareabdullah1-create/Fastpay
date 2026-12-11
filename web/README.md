# FastPay Web

A TypeScript + JavaScript browser client for the FastPay demo experience.

## Run locally

Terminal 1 — Java demo API (JDK 17+):
```sh
cd services/api-java
javac -d out src/main/java/app/fastpay/ApiServer.java
java -cp out app.fastpay.ApiServer
```

Terminal 2 — web app (Node 22+):
```sh
cd web
npm install
npm run dev
```

The web client calls the Java API at `http://localhost:8080` by default. For another API host, set `VITE_API_BASE_URL` in a local `.env` file (for example, `VITE_API_BASE_URL=https://api.example.test`).

The app uses synthetic local demo records if the API is offline. The Send flow includes amount entry, recipient selection, a review step, a simulation receipt, and an in-memory Activity entry. Send calls the Java `/api/v1/demo/transfer` endpoint, which only acknowledges a simulation (`processed: false`). It does not move money, persist payment instructions, or connect to a payment network. The QR preview displays a non-payable sample code and does not access a camera or read payment QR codes. Demo activity added during a browser session is temporary and is lost when the page reloads.
