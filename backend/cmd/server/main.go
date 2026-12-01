package main

import (
	"context"
	"flag"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/app"
)

func main() {
	addr := flag.String("addr", ":8080", "HTTP listen address")
	dbPath := flag.String("db", "./microerp.db", "SQLite database path")
	seed := flag.Bool("seed", false, "Seed Peruvian micro-commerce demo data")
	flag.Parse()

	jwtSecret := os.Getenv("JWT_SECRET")
	hmacSecret := os.Getenv("LIGO_HMAC_SECRET")

	container, err := app.BuildContainer(*dbPath, jwtSecret, hmacSecret)
	if err != nil {
		log.Fatalf("init container: %v", err)
	}
	defer container.DB.Close()

	if *seed {
		if err := app.SeedDemoData(context.Background(), container); err != nil {
			log.Fatalf("seed demo data: %v", err)
		}
		log.Println("Demo seed verified (titular/1234, cajero1/1234)")
	}

	srv := &http.Server{
		Addr:              *addr,
		Handler:           container.Handler,
		ReadHeaderTimeout: 10 * time.Second,
	}

	go func() {
		log.Printf("Micro-ERP FinTech Go backend listening on %s", *addr)
		if err := srv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			log.Fatalf("server error: %v", err)
		}
	}()

	stop := make(chan os.Signal, 1)
	signal.Notify(stop, syscall.SIGINT, syscall.SIGTERM)
	<-stop

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	_ = srv.Shutdown(ctx)
}
