(use-modules ((shepherd support) #:select (mkdir-p)))

(define llama-server-service
  (let* ((home (getenv "HOME"))
         (models-dir (string-append home "/.local/share/llama-cpp/models"))
         (exec-path (string-append home "/.nix-profile/bin/llama-server"))
         (log-file (string-append home "/.local/share/llama-server.log"))
         (host "127.0.0.1")
         (port "9931"))

    (define (ensure-directory path)
      (unless (file-exists? path)
        (mkdir-p path)))

    (define (optional-flag flag value)
      (if (and value (not (string-null? value)))
        (list flag value)
        '()))

    (define (build-command)
      (append
        (list exec-path
              "--models-dir" models-dir
              "--host" host
              "--port" port)
        (optional-flag "--models-max" (getenv "LLAMA_ARG_MODELS_MAX"))))

    (define (start-service)
      (ensure-directory models-dir)
      ((make-forkexec-constructor
         (build-command)
         #:log-file log-file)))

    (service
      '(llama-server)
      #:requirement '()
      #:start start-service
      #:stop (make-kill-destructor)
      #:respawn? #f)))
