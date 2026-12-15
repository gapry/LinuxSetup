(define node-exporter-service
  (service
    '(node-exporter-service)
    #:start
    (make-forkexec-constructor
      (list (string-append (getenv "HOME") "/.nix-profile/bin/node_exporter")
            "--web.listen-address=127.0.0.1:9100"))
    #:stop (make-kill-destructor)
    #:respawn? #t))
