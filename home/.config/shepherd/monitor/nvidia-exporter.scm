(define nvidia-exporter-service
  (service
    '(nvidia-exporter-service)
    #:start
    (make-forkexec-constructor
      (list (string-append (getenv "HOME") "/.nix-profile/bin/nvidia_gpu_exporter")
            "--web.listen-address=127.0.0.1:9835"))
    #:stop (make-kill-destructor)
    #:respawn? #t))
