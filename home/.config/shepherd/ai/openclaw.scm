(use-modules
  (ice-9 rdelim)
  (srfi srfi-1))

(define openclaw-service
  (let* ((home (getenv "HOME"))
         (bin-dir (string-append home "/.npm-packages/bin"))
         (prefix "OPENCLAW_GATEWAY_TOKEN="))
    (service
      '(openclaw)
      #:start
      (lambda ()
        (let ((token
                (call-with-input-file (string-append home "/.env")
                  (lambda (port)
                    (let loop ((line (read-line port)) (value #f))
                      (if (eof-object? line)
                        value
                        (loop (read-line port)
                          (let ((line (string-trim-both line)))
                            (if (string-prefix? prefix line)
                              (substring line (string-length prefix))
                              value)))))))))
          (unless (and token (not (string-null? token)))
            (error "OPENCLAW_GATEWAY_TOKEN is missing from ~/.env"))
          (unless (zero? (status:exit-val
                           (system* "python3"
                             (string-append home "/.openclaw/scripts/apply_env_setting.py"))))
            (error "Failed to apply ~/.env to ~/.openclaw/openclaw.json"))
          ((make-forkexec-constructor
            (list (string-append bin-dir "/openclaw") "gateway" "run")
            #:environment-variables
            (cons* (string-append prefix token)
              (string-append "PATH=" bin-dir ":" (or (getenv "PATH") ""))
              (remove
                (lambda (variable)
                  (or (string-prefix? prefix variable)
                      (string-prefix? "PATH=" variable)))
                (default-environment-variables)))
            #:log-file (string-append home "/.local/share/openclaw.log")))))
      #:stop (make-kill-destructor)
      #:respawn? #t)))
