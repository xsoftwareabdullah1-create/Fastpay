package main

import (
	"encoding/json"
	"log"
	"net/http"
	"os"
)

func main() {
	port := os.Getenv("PORT")
	if port == "" { port = "8090" }
	http.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		_ = json.NewEncoder(w).Encode(map[string]string{"status": "ok", "service": "fastpay-internal-go"})
	})
	http.HandleFunc("/internal/demo/status", func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodGet { http.Error(w, "method not allowed", http.StatusMethodNotAllowed); return }
		w.Header().Set("Content-Type", "application/json")
		_ = json.NewEncoder(w).Encode(map[string]any{"mode": "demo", "queueEnabled": false, "paymentExecutionEnabled": false})
	})
	log.Printf("FastPay internal demo service listening on :%s", port)
	log.Fatal(http.ListenAndServe(":"+port, nil))
}
