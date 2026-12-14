(use-modules
  (ice-9 popen)
  (ice-9 rdelim)
  ((shepherd support) #:select (mkdir-p)))

(define (strata-server-xdg-directory variable default)
  (let ((value (getenv variable)))

    (if (and value (not (string-null? value)))
        value
        (string-append (getenv "HOME") default))))

(define (strata-server-apply-config home config-dir)
  (let* ((python (string-append home "/.nix-profile/bin/python3"))
         (script (string-append config-dir "/strata/apply-config.py"))
         (pipe (open-pipe* OPEN_READ python script))
         (host (read-line pipe))
         (port (read-line pipe))
         (status (close-pipe pipe)))

    (unless (and (equal? (status:exit-val status) 0)
                 (string? host)
                 (string? port))
      (error "Failed to apply Strata config"))

    (list host port)))

(define (strata-server-start home config-dir state-dir)
  (let* ((settings (strata-server-apply-config home config-dir))
         (executable (string-append home "/.nix-profile/bin/strata"))
         (config (string-append state-dir "/strata/server-effective.json"))
         (log-dir (string-append home "/.local/share"))
         (log-file (string-append log-dir "/strata-server.log")))

    (mkdir-p log-dir)

    ((make-forkexec-constructor
       (list executable "serve" "--config" config
             "--host" (car settings) "--port" (cadr settings))
       #:log-file log-file))))

(define strata-server-service
  (let ((home (getenv "HOME"))
        (config-dir (strata-server-xdg-directory "XDG_CONFIG_HOME" "/.config"))
        (state-dir (strata-server-xdg-directory "XDG_STATE_HOME" "/.local/state")))

    (service
      '(strata-server)
      #:start (lambda () (strata-server-start home config-dir state-dir))
      #:stop (make-kill-destructor)
      #:respawn? #f)))
