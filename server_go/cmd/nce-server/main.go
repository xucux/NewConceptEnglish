// nce-server：新概念英语 App 的自托管后端（资源分发 + 账号 + 学习数据同步）。
// 单二进制 + bbolt 内嵌数据库，支持 Docker 部署。
package main

import (
	"context"
	"errors"
	"flag"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"path/filepath"
	"syscall"
	"time"

	"nce/server/internal/api"
	"nce/server/internal/store"
)

func envOr(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}

func main() {
	addr := flag.String("addr", envOr("NCE_ADDR", ":8080"), "监听地址，如 :8080 或 127.0.0.1:8080")
	dataDir := flag.String("data", envOr("NCE_DATA_DIR", "./data"), "数据目录（内嵌数据库 nce.db 所在目录）")
	distDir := flag.String("dist", envOr("NCE_DIST_DIR", "../tools/dist"), "资源目录（含 manifest.json / packs / models）")
	flag.Parse()

	logger := slog.New(slog.NewTextHandler(os.Stdout, &slog.HandlerOptions{Level: slog.LevelInfo}))

	if err := os.MkdirAll(*dataDir, 0o755); err != nil {
		logger.Error("create data dir failed", "dir", *dataDir, "err", err)
		os.Exit(1)
	}
	dbPath := filepath.Join(*dataDir, "nce.db")
	st, err := store.Open(dbPath)
	if err != nil {
		logger.Error("open database failed", "path", dbPath, "err", err)
		os.Exit(1)
	}
	defer st.Close()

	handler := api.NewHandler(api.Config{Store: st, DistDir: *distDir, Logger: logger})
	srv := &http.Server{
		Addr:              *addr,
		Handler:           handler,
		ReadHeaderTimeout: 10 * time.Second,
		ReadTimeout:       60 * time.Second,
		WriteTimeout:      0, // 资源包下载可能较慢，不设写超时
		IdleTimeout:       120 * time.Second,
	}

	go func() {
		logger.Info("nce-server started",
			"addr", *addr,
			"db", dbPath,
			"dist", *distDir,
			"health", "http://127.0.0.1"+normalizePort(*addr)+"/health",
			"version", api.ServiceVersion,
		)
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			logger.Error("listen failed", "err", err)
			os.Exit(1)
		}
	}()

	stop := make(chan os.Signal, 1)
	signal.Notify(stop, syscall.SIGINT, syscall.SIGTERM)
	<-stop
	logger.Info("shutting down")
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	_ = srv.Shutdown(ctx)
}

func normalizePort(addr string) string {
	if len(addr) > 0 && addr[0] == ':' {
		return addr
	}
	return addr
}
