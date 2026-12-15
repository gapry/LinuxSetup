(use-modules
  (shepherd service)
  (shepherd support))

(define config-dir (string-append (getenv "HOME") "/.config/shepherd/"))

(load (string-append config-dir "ai/litellm/litellm.scm"))
(load (string-append config-dir "ai/litellm/litellm_anthropic.scm"))
(load (string-append config-dir "ai/litellm/litellm_openai.scm"))
(load (string-append config-dir "ai/openclaw.scm"))
(load (string-append config-dir "ai/comfyui.scm"))
(load (string-append config-dir "ai/llama-server.scm"))
(load (string-append config-dir "ai/magnitude-server.scm"))
(load (string-append config-dir "ai/strata-server.scm"))
(load (string-append config-dir "ai/basalt-server.scm"))

(load (string-append config-dir "database/redis.scm"))
(load (string-append config-dir "database/mysql.scm"))
(load (string-append config-dir "database/postgresql.scm"))

(load (string-append config-dir "network/cloudflared.scm"))

(load (string-append config-dir "monitor/glances.scm"))
(load (string-append config-dir "monitor/node-exporter.scm"))
(load (string-append config-dir "monitor/nvidia-exporter.scm"))
(load (string-append config-dir "monitor/prometheus.scm"))
(load (string-append config-dir "monitor/grafana.scm"))

(define ai-services-list
  (list litellm-anthropic-service
        litellm-openai-service
        openclaw-service
        llama-server-service
        magnitude-server-service
        strata-server-service
        basalt-server-service
        comfyui-service))

(define database-services-list
  (list redis-service
        mysql-service
        postgresql-service))

(define network-services-list
  (list dns-service))

(define monitor-services-list
  (list glances-service
        node-exporter-service
        nvidia-exporter-service
        prometheus-service
        grafana-service))

(define services-list
  (append ai-services-list
          database-services-list
          network-services-list
          monitor-services-list))

(define daemon-list (map service-canonical-name monitor-services-list))

(register-services services-list)

(start-in-the-background daemon-list)
