package app.fastpay;

import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;

public final class ApiServer {
    private ApiServer() {}

    public static void main(String[] args) throws IOException {
        int port = Integer.parseInt(System.getenv().getOrDefault("PORT", "8080"));
        HttpServer server = HttpServer.create(new InetSocketAddress(port), 0);
        server.createContext("/health", exchange -> {
            if (handleOptions(exchange)) return;
            respond(exchange, 200, """
                {"status":"ok","service":"fastpay-demo-api"}
                """);
        });
        server.createContext("/api/v1/demo/profile", exchange -> {
            if (handleOptions(exchange)) return;
            if (!"GET".equals(exchange.getRequestMethod())) {
                respond(exchange, 405, """
                    {"error":"method_not_allowed"}
                    """);
                return;
            }
            respond(exchange, 200, """
                {"mode":"demo","name":"Demo User","handle":"demo@fastpay.test","financialAccountsConnected":false}
                """);
        });
        server.createContext("/api/v1/demo/activity", exchange -> {
            if (handleOptions(exchange)) return;
            if (!"GET".equals(exchange.getRequestMethod())) {
                respond(exchange, 405, """
                    {"error":"method_not_allowed"}
                    """);
                return;
            }
            respond(exchange, 200, """
                {"mode":"demo","items":[{"id":"FP-1042","title":"Coffee House","amount":180,"direction":"out","status":"Completed"},{"id":"FP-1041","title":"Monthly allowance","amount":1200,"direction":"in","status":"Completed"}]}
                """);
        });
        server.createContext("/api/v1/demo/transfer", exchange -> {
            if (handleOptions(exchange)) return;
            if (!"POST".equals(exchange.getRequestMethod())) {
                respond(exchange, 405, """
                    {"error":"method_not_allowed"}
                    """);
                return;
            }
            // The request body is deliberately ignored: this endpoint never moves money.
            respond(exchange, 200, """
                {"mode":"simulation","processed":false,"message":"Demo only. No money was moved."}
                """);
        });
        server.start();
        System.out.println("FastPay demo API listening on " + port);
    }

    private static boolean handleOptions(HttpExchange exchange) throws IOException {
        if (!"OPTIONS".equals(exchange.getRequestMethod())) return false;
        exchange.getResponseHeaders().set("Access-Control-Allow-Origin", "*");
        exchange.getResponseHeaders().set("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
        exchange.getResponseHeaders().set("Access-Control-Allow-Headers", "Content-Type");
        exchange.sendResponseHeaders(204, -1);
        exchange.close();
        return true;
    }

    private static void respond(HttpExchange exchange, int status, String body) throws IOException {
        byte[] bytes = body.getBytes(StandardCharsets.UTF_8);
        exchange.getResponseHeaders().set("Content-Type", "application/json; charset=utf-8");
        exchange.getResponseHeaders().set("Cache-Control", "no-store");
        exchange.getResponseHeaders().set("Access-Control-Allow-Origin", "*");
        exchange.sendResponseHeaders(status, bytes.length);
        try (var output = exchange.getResponseBody()) {
            output.write(bytes);
        }
    }
}
