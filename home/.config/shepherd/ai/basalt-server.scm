(use-modules ((shepherd support) #:select (mkdir-p)))

(define basalt-server-service
  (let* ((home (getenv "HOME"))
         (config-dir (or (getenv "XDG_CONFIG_HOME") (string-append home "/.config")))
         (config-file (string-append config-dir "/basalt/basalt_config.json"))
         (exec-path (string-append home "/.nix-profile/bin/basalt"))
         (log-dir (string-append home "/.local/share"))
         (log-file (string-append log-dir "/basalt-server.log")))
    (service
      '(basalt-server)
      #:start
      (lambda ()
        (unless (file-exists? config-file)
          (error "Basalt config not found" config-file))
        (mkdir-p log-dir)
        ((make-forkexec-constructor
           (list exec-path "serve" "--config" config-file)
           #:log-file log-file)))
      #:stop (make-kill-destructor)
      #:respawn? #f)))
