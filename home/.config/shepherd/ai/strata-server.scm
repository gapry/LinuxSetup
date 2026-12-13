(use-modules ((shepherd support) #:select (mkdir-p)))

(define strata-server-service
  (let* ((home (getenv "HOME"))
         (config-dir (or (getenv "XDG_CONFIG_HOME") (string-append home "/.config")))
         (config-file (string-append config-dir "/strata/server.json"))
         (exec-path (string-append home "/.nix-profile/bin/strata"))
         (log-dir (string-append home "/.local/share"))
         (log-file (string-append log-dir "/strata-server.log")))
    (service
      '(strata-server)
      #:start
      (lambda ()
        (unless (file-exists? config-file)
          (error "Strata model config not found" config-file))
        (mkdir-p log-dir)
        ((make-forkexec-constructor
           (list exec-path "serve" "--config" config-file "--host" "127.0.0.1" "--port" "8085")
           #:log-file log-file)))
      #:stop (make-kill-destructor)
      #:respawn? #f)))
