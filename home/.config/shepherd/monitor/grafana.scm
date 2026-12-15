(use-modules ((shepherd support) #:select (mkdir-p)))

(define grafana-service
  (let* ((home (getenv "HOME"))
         (data-dir (string-append home "/.local/share/grafana"))
         (log-dir (string-append home "/.local/state/grafana/log"))
         (config (string-append home "/.config/grafana/grafana.ini")))
    (service
      '(grafana-service)
      #:start
      (lambda ()
        (mkdir-p data-dir)
        (mkdir-p log-dir)
        ((make-forkexec-constructor
           (list (string-append home "/.nix-profile/bin/grafana")
                 "server"
                 "--homepath" (string-append home "/.nix-profile/share/grafana")
                 "--config" config))))
      #:stop (make-kill-destructor)
      #:respawn? #t)))
