;;; Emacs Bedrock
;;;
;;; Extra config: Base enhancements

;;; Usage: Append or require this file from init.el to enable various UI/UX
;;; enhancements.
;;;
;;; The consult package in particular has a vast number of functions that you
;;; can use as replacements to what Emacs provides by default. Please see the
;;; consult documentation for more information and help:
;;;
;;;     https://github.com/minad/consult
;;;
;;; In particular, many users may find `consult-line' to be more useful to them
;;; than isearch, so binding this to `C-s' might make sense. This is left to the
;;; user to configure, however, as isearch and consult-line are not equivalent.

;;; Contents:
;;;
;;;  - Motion aids
;;;  - Power-ups: Embark and Consult
;;;  - Minibuffer and completion
;;;  - Misc. editing enhancements

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Motion aids
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package avy
  :ensure t
  :demand t
  :bind (("C-:" . avy-goto-char-timer)
	 :map isearch-mode-map
         ("C-:" . avy-isearch)
         ))

(use-package dumb-jump
  :ensure t
  :custom
  (dumb-jump-prefer-searcher 'rg)
  (xref-show-definitions-function #'consult-xref)
  :config
  (add-hook 'xref-backend-functions #'dumb-jump-xref-activate))

(setq set-mark-command-repeat-pop t)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Power-ups: Embark and Consult
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Consult: Misc. enhanced commands
(use-package consult
  :ensure t
  :bind (
         ;; Drop-in replacements
         ("C-x b" . consult-buffer)     ; orig. switch-to-buffer
         ("M-y"   . consult-yank-pop)   ; orig. yank-pop
         ;; Searching
         ("M-s r" . consult-ripgrep)
         ("M-s l" . consult-line)       ; Alternative: rebind C-s to use
         ;; ("M-s s" . consult-line)       ; consult-line instead of isearch, bind
         ("M-s L" . consult-line-multi) ; isearch to M-s s
         ("M-g o" . consult-outline)
	 ("M-g d" . consult-flymake)
	 ("M-g c" . consult-compile-error)
	 ("M-g i" . consult-imenu)
	 ("M-g I" . consult-imenu-multi)
	 ("M-g g" . consult-goto-line)
         ;; Isearch integration
         :map isearch-mode-map
         ("M-e" . consult-isearch-history)   ; orig. isearch-edit-string
         ("M-s e" . consult-isearch-history) ; orig. isearch-edit-string
         ("M-s l" . consult-line)            ; needed by consult-line to detect isearch
         ("M-s L" . consult-line-multi)      ; needed by consult-line to detect isearch
         )
  :config
  ;; Narrowing lets you restrict results to certain groups of candidates
  (setq consult-narrow-key "<"))

(use-package embark-consult
  :ensure t)

;; Embark: supercharged context-dependent menu; kinda like a
;; super-charged right-click.
(use-package embark
  :ensure t
  :demand t
  :after (avy embark-consult)
  :bind (
	 ("C-." . embark-act)
	 ("M-." . embark-dwim))        ; bind this to an easy key to hit
  :init
  ;; Add the option to run embark when using avy
  (defun bedrock/avy-action-embark (pt)
    (unwind-protect
        (save-excursion
          (goto-char pt)
          (embark-act))
      (select-window
       (cdr (ring-ref avy-ring 0))))
    t)

  ;; After invoking avy-goto-char-timer, hit "." to run embark at the next
  ;; candidate you select
  (setf (alist-get ?. avy-dispatch-alist) 'bedrock/avy-action-embark))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Minibuffer and completion
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Vertico: better vertical completion for minibuffer commands
(use-package vertico
  :ensure t
  :init
  ;; You'll want to make sure that e.g. fido-mode isn't enabled
  (vertico-mode))

(use-package vertico-directory
  :ensure nil
  :after vertico
  :bind (:map vertico-map
              ("M-DEL" . vertico-directory-delete-word)))

;; Marginalia: annotations for minibuffer
(use-package marginalia
  :ensure t
  :config
  (marginalia-mode))

;; Corfu: Popup completion-at-point
(use-package corfu
  :ensure t
  :custom
  ;; (corfu-auto t)
  (corfu-cycle t)
  :init
  (global-corfu-mode)
  :bind
  (:map corfu-map
        ("SPC" . corfu-insert-separator)
        ("C-n" . corfu-next)
        ("C-p" . corfu-previous)
        ("<tab>" . corfu-next)
        ("<backtab>" . corfu-previous))
  )

;; Part of corfu
(use-package corfu-popupinfo
  :after corfu
  :ensure nil
  :hook (corfu-mode . corfu-popupinfo-mode)
  :custom
  (corfu-popupinfo-delay '(0.25 . 0.1))
  (corfu-popupinfo-hide nil)
  :config
  (corfu-popupinfo-mode))

;; Make corfu popup come up in terminal overlay
(use-package corfu-terminal
  :if (not (display-graphic-p))
  :ensure t
  :config
  (corfu-terminal-mode))

;; Fancy completion-at-point functions; there's too much in the cape package to
;; configure here; dive in when you're comfortable!
(use-package cape
  :ensure t
  :init
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)
  (add-to-list 'completion-at-point-functions #'cape-file))

;; Pretty icons for corfu
(use-package kind-icon
  :if (display-graphic-p)
  :ensure t
  :after corfu
  :config
  (add-to-list 'corfu-margin-formatters #'kind-icon-margin-formatter))

(use-package eshell
  :ensure nil
  :init
  (defun bedrock/setup-eshell ()
    ;; Something funny is going on with how Eshell sets up its keymaps; this is
    ;; a work-around to make C-r bound in the keymap
    (keymap-set eshell-mode-map "C-r" 'consult-history))
  :hook ((eshell-mode . bedrock/setup-eshell))
  :config
  (dolist (dir '("/run/current-system/sw/bin" "/run/wrappers/bin"))
    (when (file-directory-p dir)
      (add-to-list 'exec-path dir)
      (unless (string-match-p (regexp-quote dir) (or (getenv "PATH") ""))
        (setenv "PATH" (concat dir ":" (getenv "PATH"))))))
  (with-no-warnings
    (when (boundp 'eshell-path-env)
      (setq eshell-path-env (getenv "PATH"))))
  (require 'em-term)
  (dolist (cmd '("sudo" "sudoedit" "nixos-rebuild" "nix" "ssh" "passwd"))
    (add-to-list 'eshell-visual-commands cmd))
  )

;; Eat: Emulate A Terminal
(use-package eat
  :ensure t
  :custom
  (eat-term-name "xterm")
  :config
  (eat-eshell-mode)                     ; use Eat to handle term codes in program output
 (eat-eshell-visual-command-mode))     ; commands like less will be handled by Eat

;; Orderless: powerful completion style
(use-package orderless
  :ensure t
  :config
  (setq completion-styles '(orderless)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Misc. editing enhancements
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Modify search results en masse
(use-package wgrep
  :ensure t
  :config
  (setq wgrep-auto-save-buffer t))

(use-package puni
  :ensure t
  :defer t
  :init
  (add-hook 'term-mode-hook #'puni-disable-puni-mode)
  :bind (
         ("C-c e s" . puni-slurp-forward)
         ("C-c e b" . puni-barf-forward)
         ("C-c e S" . puni-slurp-backward)
         ("C-c e B" . puni-barf-backward)
         ("C-c e e" . puni-expand-region)
         ("C-c e (" . puni-wrap-round)
	 ("C-c e )" . puni-wrap-round)
         ("C-c e [" . puni-wrap-square)
	 ("C-c e ]" . puni-wrap-square)
         ("C-c e {" . puni-wrap-curly)
         ("C-c e }" . puni-wrap-curly)
         ("C-c e <" . puni-wrap-angle)
         ("C-c e >" . puni-wrap-angle)
         ("C-c e r" . puni-raise)
         ("C-c e q" . puni-squeeze)
         ("C-c e c" . puni-convolute)
         ("C-c e x" . puni-split)
         ("C-c e t" . puni-transpose)
         ("C-c e d" . puni-splice)))

(use-package expreg
  :ensure t
  :bind (("C-=" . expreg-expand)
         ("C--" . expreg-contract)))

(use-package treesit-auto
  :ensure t
  :custom
  (treesit-auto-install nil)
  :config
  (setq treesit-auto-langs (delq 'clojure treesit-auto-langs))
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode))

(use-package multiple-cursors
  :ensure t
  :bind (("C-S-c C-S-c" . mc/edit-lines)
         ("C->"         . mc/mark-next-like-this)
         ("C-<"         . mc/mark-previous-like-this)
         ("C-c C-<"     . mc/mark-all-like-this)))

(use-package ws-butler
  :ensure t
  :config
  (ws-butler-global-mode))

(use-package whitespace
  :ensure nil
  :hook ((prog-mode . whitespace-mode)
         (text-mode . whitespace-mode)
         (conf-mode . whitespace-mode))
  :init
  (setq-default fill-column 80)
  (setq-default whitespace-style '(face
                                   tabs
                                   trailing
                                   space-before-tab
                                   empty
                                   space-mark
                                   tab-mark
                                   spaces
                                   lines-tail))
  (setq-default whitespace-display-mappings
                '((space-mark   ?\     [?·]     [?.])
                  (tab-mark     ?\t    [?→ ?\t] [?\\ ?\t])))

  :config
  (require 'color)
  (defun my/update-whitespace-faces ()
    (condition-case err
        (let* ((raw-bg (face-background 'default nil t))
               (bg-color (if (and raw-bg (color-defined-p raw-bg))
                             raw-bg
                           "#292d3e"))
               (is-dark (eq (frame-parameter nil 'background-mode) 'dark))
               (ws-color (condition-case nil
                             (if is-dark
                                 (color-lighten-name bg-color 50)
                               (color-darken-name bg-color 50))
                           (error bg-color))))
          (custom-set-faces
           `(whitespace-space     ((t (:foreground ,ws-color))))
           `(whitespace-tab       ((t (:foreground ,ws-color))))
           '(whitespace-trailing         ((t (:inherit error :underline nil))))
           '(whitespace-space-before-tab ((t (:inherit warning))))
           '(whitespace-empty            ((t (:inherit warning :underline t))))))
      (error (message "my/update-whitespace-faces ignored: %S" err))))

  (advice-add 'load-theme :after (lambda (&rest _) (my/update-whitespace-faces)))
  (advice-add 'enable-theme :after (lambda (&rest _) (my/update-whitespace-faces)))
  (add-hook 'after-make-frame-functions (lambda (_) (my/update-whitespace-faces)))
  (my/update-whitespace-faces))

;; Kill ring and clipboard behavior
(setq save-interprogram-paste-before-kill t)
(setq kill-do-not-save-duplicates t)

;; Regex builder
(setq reb-re-syntax 'string)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Environment
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package envrc
  :hook (after-init . envrc-global-mode))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Posframe
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; https://www.reddit.com/r/emacs/comments/1pwur1u/childframe_graphical_bug_content_not_rendered/
;; (use-package vertico-posframe
;;   :if (display-graphic-p)
;;   :ensure t
;;   :config
;;   (vertico-posframe-mode 1))

;; (use-package which-key-posframe
;;   :if (display-graphic-p)
;;   :ensure t
;;   :config
;;   (which-key-posframe-mode 1))

;; (use-package transient-posframe
;;   :if (display-graphic-p)
;;   :ensure t
;;   :config
;;   (transient-posframe-mode 1))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   TRAMP (Remote Editing Performance)
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun memoize-remote (key cache orig-fn &rest args)
  "Memoize a value if the key is a remote path."
  (if (and key (file-remote-p key))
      (if-let ((current (assoc key (symbol-value cache))))
          (cdr current)
        (let ((current (apply orig-fn args)))
          (set cache (cons (cons key current) (symbol-value cache)))
          current))
    (apply orig-fn args)))

(use-package tramp
  :ensure nil
  :config
  ;; Network and performance optimizations
  (setq remote-file-name-inhibit-locks t
        tramp-use-scp-direct-remote-copying t
        remote-file-name-inhibit-auto-save-visited t)

  (setq tramp-copy-size-limit (* 1024 1024)
        tramp-verbose 2)

  (add-to-list 'tramp-remote-path 'tramp-own-remote-path)
  (add-to-list 'tramp-remote-path "/run/wrappers/bin")

  ;; Async processes for LSP and Magit
  (connection-local-set-profile-variables
   'remote-direct-async-process
   '((tramp-direct-async-process . t)))

  (connection-local-set-profiles
   '(:application tramp :protocol "scp")
   'remote-direct-async-process)

  (connection-local-set-profiles
   '(:application tramp)
   'remote-eat-shell-profile)

  ;; Fixes for Magit and SSH compilation
  (with-eval-after-load 'compile
    (remove-hook 'compilation-mode-hook #'tramp-compile-disable-ssh-controlmaster-options))

  (defun memoize-remote (key cache orig-fn &rest args)
    "Memoize a value if the key is a remote path."
    (if (and key (file-remote-p key))
        (if-let ((current (assoc key (symbol-value cache))))
            (cdr current)
          (let ((current (apply orig-fn args)))
            (set cache (cons (cons key current) (symbol-value cache)))
            current))
      (apply orig-fn args)))

  (defvar project-current-cache nil)
  (defun memoize-project-current (orig &optional prompt directory)
    (memoize-remote (or directory project-current-directory-override default-directory)
                    'project-current-cache orig prompt directory))
  (advice-add 'project-current :around #'memoize-project-current)

  (defvar vc-git-root-cache nil)
  (defun memoize-vc-git-root (orig file)
    (let ((value (memoize-remote (file-name-directory file) 'vc-git-root-cache orig file)))
      (when (null (cdr (car vc-git-root-cache)))
        (setq vc-git-root-cache (cdr vc-git-root-cache)))
      value))
  (advice-add 'vc-git-root :around #'memoize-vc-git-root)

  (setq vc-ignore-dir-regexp
        (format "\\(%s\\)\\|\\(%s\\)"
                vc-ignore-dir-regexp
                tramp-file-name-regexp))

  (connection-local-set-profile-variables
   'remote-dired-profile
   '((dired-check-symlinks . nil)))
  (connection-local-set-profiles
   '(:application tramp)
   'remote-dired-profile)
  )

(use-package tramp-hlo
    :ensure t
    :config
    (tramp-hlo-setup)
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Terminal
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Enable Kitty Keyboard Protocol for advanced terminal keybindings
(use-package kkp
  :ensure t
  :hook (tty-setup . global-kkp-mode)
  :config
  ;; (setq kkp-alt-modifier 'alt)
  )

(use-package nerd-icons-dired
  :hook
  (dired-mode . nerd-icons-dired-mode))

(use-package diredfl
  :hook (dired-mode . diredfl-mode))

(setq dired-listing-switches "-alh")
(setq dired-kill-when-opening-new-dired-buffer t)
