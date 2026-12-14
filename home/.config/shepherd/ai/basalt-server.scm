(use-modules ((shepherd support) #:select (mkdir-p)))

(define (basalt-server-apply-config home config-dir)
  (let ((python (string-append home "/.nix-profile/bin/python3"))
        (script (string-append config-dir "/basalt/apply-config.py")))

    (unless (equal? (status:exit-val (system* python script)) 0)
      (error "Failed to apply Basalt config"))))

(define (basalt-server-start home config-dir)
  (let* ((config-file (string-append config-dir "/basalt/basalt_config.json"))
         (exec-path (string-append home "/.nix-profile/bin/basalt"))
         (log-dir (string-append home "/.local/share"))
         (log-file (string-append log-dir "/basalt-server.log")))

    (unless (file-exists? config-file)
      (error "Basalt config not found" config-file))

    (basalt-server-apply-config home config-dir)

    (mkdir-p log-dir)

    ((make-forkexec-constructor
       (list exec-path "serve" "--config" config-file)
       #:log-file log-file))))

(define basalt-server-service
  (let* ((home (getenv "HOME"))
         (config-home (getenv "XDG_CONFIG_HOME"))
         (config-dir (if (and config-home (not (string-null? config-home)))
                         config-home
                         (string-append home "/.config"))))

    (service
      '(basalt-server)
      #:start (lambda () (basalt-server-start home config-dir))
      #:stop (make-kill-destructor)
      #:respawn? #f)))
