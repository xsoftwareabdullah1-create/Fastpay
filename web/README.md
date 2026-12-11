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

The app uses synthetic local demo records if the API is offline. Send calls the Java `/api/v1/demo/transfer` endpoint, which only acknowledges a simulation. It does not move money, persist payment instructions, or connect to a payment network. The QR preview does not access a camera or read payment QR codes.
