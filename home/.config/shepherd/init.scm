(use-modules (shepherd service))

(define config-dir (string-append (getenv "HOME") "/.config/shepherd/"))

(load (string-append config-dir "cloudflared.scm"))
(load (string-append config-dir "redis.scm"))
(load (string-append config-dir "glances.scm"))
(load (string-append config-dir "mysql.scm"))
(load (string-append config-dir "postgresql.scm"))
(load (string-append config-dir "litellm.scm"))
(load (string-append config-dir "litellm_anthropic.scm"))
(load (string-append config-dir "litellm_openai.scm"))
(load (string-append config-dir "openclaw.scm"))
(load (string-append config-dir "comfyui.scm"))
(load (string-append config-dir "llama-server.scm"))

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
        comfyui-service))

(register-services services-list)

(define daemon-list '(dns glances))

(start-in-the-background daemon-list)
