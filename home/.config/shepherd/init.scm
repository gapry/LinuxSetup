(use-modules (shepherd service))

(define config-dir (string-append (getenv "HOME") "/.config/shepherd/"))

(load (string-append config-dir "network/cloudflared.scm"))
(load (string-append config-dir "database/redis.scm"))
(load (string-append config-dir "monitor/glances.scm"))
(load (string-append config-dir "database/mysql.scm"))
(load (string-append config-dir "database/postgresql.scm"))
(load (string-append config-dir "ai/litellm/litellm.scm"))
(load (string-append config-dir "ai/litellm/litellm_anthropic.scm"))
(load (string-append config-dir "ai/litellm/litellm_openai.scm"))
(load (string-append config-dir "ai/openclaw.scm"))
(load (string-append config-dir "ai/comfyui.scm"))
(load (string-append config-dir "ai/llama-server.scm"))
(load (string-append config-dir "ai/magnitude-server.scm"))
(load (string-append config-dir "ai/strata-server.scm"))
(load (string-append config-dir "ai/basalt-server.scm"))

(define services-list
  (list dns-service 
        redis-service
        glances-service
        mysql-service
        postgresql-service
        litellm-anthropic-service
        litellm-openai-service
        openclaw-service
        llama-server-service
        magnitude-service
        strata-server-service
        basalt-server-service
        comfyui-service))

(register-services services-list)

(define daemon-list '(glances))

(start-in-the-background daemon-list)
