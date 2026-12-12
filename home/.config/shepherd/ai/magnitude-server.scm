(use-modules ((shepherd support) #:select (mkdir-p)))

(define magnitude-service
  (let* ((home (getenv "HOME"))
         (exec-path (string-append home "/.nix-profile/bin/magnitude"))
         (log-dir (string-append home "/.local/share"))
         (log-file (string-append log-dir "/magnitude.log")))
    (service
      '(magnitude)
      #:start
      (lambda ()
        (mkdir-p log-dir)
        ((make-forkexec-constructor
           (list exec-path "serve")
           #:log-file log-file)))
      #:stop (make-kill-destructor)
      #:respawn? #f)))
