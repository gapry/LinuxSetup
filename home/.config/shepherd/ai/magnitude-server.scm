(use-modules ((shepherd support) #:select (mkdir-p)))

(define (magnitude-server-apply-config home)
  (let ((script (string-append home "/.magnitude/apply-config.sh")))
    (unless (equal? (status:exit-val (system* "/bin/sh" script)) 0)
      (error "Failed to apply Magnitude config"))))

(define magnitude-server-service
  (let* ((home (getenv "HOME"))
         (exec-path (string-append home "/.nix-profile/bin/magnitude"))
         (log-dir (string-append home "/.local/share"))
         (log-file (string-append log-dir "/magnitude.log")))
    (service
      '(magnitude-server)
      #:start
      (lambda ()
        (magnitude-server-apply-config home)
        (mkdir-p log-dir)
        ((make-forkexec-constructor
           (list exec-path "serve")
           #:log-file log-file)))
      #:stop (make-kill-destructor)
      #:respawn? #f)))
