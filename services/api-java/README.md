# FastPay Java Demo API

Requires JDK 17+.

```sh
cd services/api-java
mvn package
java -cp target/classes app.fastpay.ApiServer
```

Routes: `GET /health`, `GET /api/v1/demo/profile`, `GET /api/v1/demo/activity`, and `POST /api/v1/demo/transfer`. The transfer route returns a simulation acknowledgement only; it does not move funds or connect to a payment network. This is a development skeleton, not a production financial API.
