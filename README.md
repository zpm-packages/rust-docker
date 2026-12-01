<p align="center"><a href="https://laravel.com" target="_blank"><img src="https://raw.githubusercontent.com/laravel/art/master/logo-lockup/5%20SVG/2%20CMYK/1%20Full%20Color/laravel-logolockup-cmyk-red.svg" width="400" alt="Laravel Logo"></a></p>

## Run locally with Docker

From the Rust application directory, with Docker Compose 2.24 or later, run:

```sh
./docker/dev up -d --wait
```

Open <http://localhost:8000>. The default stack builds the application and frontend assets, starts PostgreSQL, runs the migrations, and starts the queue worker and scheduler. Docker downloads the dependencies on the first run. Rerun the command after editing Rust code or changing service settings.

The launcher reads `.env`. You can copy `.env.example` if you do not have one yet, then select the local services you need:

| Setting | Local service |
| --- | --- |
| `DB_CONNECTION=postgres`, `mysql`, or `mariadb` | PostgreSQL, MySQL, or MariaDB. `sqlite` uses a file in the storage volume. |
| `CACHE_STORE=redis`, `SESSION_DRIVER=redis`, or `QUEUE_CONNECTION=redis` | Valkey, using the Redis protocol |
| `BROADCAST_CONNECTION=reverb` | Reverb at `localhost:8080` |
| `FILESYSTEM_DISK=s3` | RustFS, with the configured `AWS_BUCKET` created at startup |
| `QUEUE_CONNECTION=sqs` | ElasticMQ, with the configured `SQS_QUEUE` created at startup |
| `MAIL_MAILER=ses` | Local SES and a mail inbox at <http://localhost:8005>. `MAIL_MAILER=log` writes messages to the app log. |
| `SEARCH_ENGINE=meilisearch` or `typesense` | Meilisearch or Typesense |
| `OTEL_EXPORTER_OTLP_TRACES_ENDPOINT=http://jaeger:4318/v1/traces` | Jaeger, with a trace UI at <http://localhost:16686> |
| `INERTIA_SSR=true` | Inertia’s Node SSR server |
| `DOCKER_VITE=true` | Vite at `localhost:5173`, with hot reload for frontend edits and Inertia SSR when enabled |

The launcher enables the required Cargo features for the Docker build and gives Laravel the container URLs for local services. To use a remote service, set its endpoint in `.env`. For services registered in custom Rust configuration sections, add the corresponding service and connection to your Compose configuration.

To use another app port, set `LARAVEL_DOCKER_PORT=8001` and `APP_URL=http://localhost:8001` in `.env`. Set `DOCKER_VITE_PORT` to change Vite’s port. A generated `APP_KEY` and local database data live in volumes and survive `./docker/dev down`.

```sh
./docker/dev config --services
./docker/dev logs -f app worker
./docker/dev run --rm app migrate:status
./docker/dev down
```

## About Laravel

Laravel for Rust is a full-stack web framework built for ambitious applications. We believe building software should be a productive, rewarding experience from day one. Laravel gives you everything you need out of the box by handling the foundational pieces of modern web development, such as:

- [Simple, fast routing engine](https://laravel.com/rust/docs/routing).
- Modern frontends in React or Vue with [Inertia](https://laravel.com/rust/docs/inertia).
- Expressive [request validation](https://laravel.com/rust/docs/validation).
- Multiple back-ends for [session](https://laravel.com/rust/docs/session) and [cache](https://laravel.com/rust/docs/cache) storage.
- Expressive, intuitive [database ORM](https://laravel.com/rust/docs/models).
- Database agnostic [schema migrations](https://laravel.com/rust/docs/migrations).
- [Robust background job processing](https://laravel.com/rust/docs/queues).
- [Concurrent task management](https://laravel.com/rust/docs/tasks).
- [Durable, fault-tolerant workflows](https://laravel.com/rust/docs/workflows).
- [Real-time event broadcasting](https://laravel.com/rust/docs/broadcasting).

Laravel is accessible, powerful, and provides tools required for large, robust applications.

## Learning Laravel

Laravel for Rust has extensive and thorough [documentation](https://laravel.com/rust/docs), making it a breeze to get started with the framework. If you're new to Laravel for Rust, start with the [installation guide](https://laravel.com/rust/docs/installation).

## Code of Conduct

In order to ensure that the Laravel community is welcoming to all, please review and abide by the [Code of Conduct](https://laravel.com/docs/contributions#code-of-conduct).

## Security Vulnerabilities

If you discover a security vulnerability within Laravel, please send an e-mail to Taylor Otwell via [taylor@laravel.com](mailto:taylor@laravel.com). All security vulnerabilities will be promptly addressed.

## License

Laravel for Rust is open-sourced software licensed under the [MIT license](https://opensource.org/licenses/MIT).
