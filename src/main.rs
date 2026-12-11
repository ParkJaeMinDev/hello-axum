use axum::{Router, routing::get};

#[tokio::main]
async fn main() {
    let app = Router::new()
        .route("/", get(|| async { "Hello, World!" }))
        .route("/health", get(|| async { "ok" }));

    // 기본값은 0.0.0.0:3000 (로컬 테스트용).
    // 서버에서는 systemd가 BIND_ADDR=127.0.0.1:3000 으로 넘겨 Cloudflare 터널로만 노출한다.
    let addr = std::env::var("BIND_ADDR").unwrap_or_else(|_| "0.0.0.0:3000".to_string());
    let listener = tokio::net::TcpListener::bind(&addr).await.unwrap();
    println!("listening on http://{}", listener.local_addr().unwrap());
    axum::serve(listener, app).await.unwrap();
}
