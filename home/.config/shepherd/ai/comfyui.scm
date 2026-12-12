(use-modules ((shepherd support) #:select (mkdir-p)))

(define comfyui-service
  (let* ((home (getenv "HOME"))
         (data-dir (string-append home "/.local/share/comfyui"))
         (exec-path (string-append home "/.nix-profile/bin/comfyui"))
         (log-file (string-append home "/.local/share/comfyui.log"))
         (url "127.0.0.1")
         (port "8188"))
    (service
      '(comfyui)
      #:requirement '()
      #:start (lambda ()
                (unless (file-exists? data-dir)
                  (mkdir-p data-dir))
                ((make-forkexec-constructor
                   (list exec-path
                         "--base-directory" data-dir
                         "--listen" url
                         "--port" port)
                   #:log-file log-file)))
      #:stop (make-kill-destructor)
      #:respawn? #f)))
