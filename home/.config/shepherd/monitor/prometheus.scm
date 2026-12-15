(use-modules ((shepherd support) #:select (mkdir-p)))

(define prometheus-service
  (let* ((home (getenv "HOME"))
         (data-dir (string-append home "/.local/share/prometheus"))
         (config (string-append home "/.config/prometheus/prometheus.yml")))
    (service
      '(prometheus-service)
      #:start
      (lambda ()
        (mkdir-p data-dir)
        ((make-forkexec-constructor
           (list (string-append home "/.nix-profile/bin/prometheus")
                 (string-append "--config.file=" config)
                 (string-append "--storage.tsdb.path=" data-dir)
                 "--storage.tsdb.retention.time=15d"
                 "--web.listen-address=127.0.0.1:9090"))))
      #:stop (make-kill-destructor)
      #:respawn? #t)))
