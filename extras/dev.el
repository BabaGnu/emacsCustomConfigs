;;; -*- lexical-binding: t; -*-
;;; Emacs Bedrock
;;;
;;; Extra config: Development tools

;;; Usage: Append or require this file from init.el for some software
;;; development-focused packages.
;;;
;;; It is **STRONGLY** recommended that you use the base.el config if you want to
;;; use Eglot. Lots of completion things will work better.
;;;
;;; This will try to use tree-sitter modes for many languages. Please run
;;;
;;;   M-x treesit-install-language-grammar
;;;
;;; Before trying to use a treesit mode.

;;; Contents:
;;;
;;;  - Built-in config for developers
;;;  - Version Control
;;;  - Common file types
;;;  - Eglot, the built-in LSP client for Emacs
;;;  - Templating

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Built-in config for developers
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package emacs
  :hook
  ;; Auto parenthesis matching
  ((prog-mode . electric-pair-mode)))

(use-package treesit-auto
  :ensure t
  :custom
  (treesit-auto-install 'prompt)
  :config
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode))

(use-package project
  :custom
  (when (>= emacs-major-version 30)
    (project-mode-line t)))         ; show project name in modeline

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Version Control
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Magit: best Git client to ever exist
(use-package magit
  :ensure t
  :bind (("C-x g" . magit-status)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Common file types
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package markdown-mode
  :ensure t
  :hook ((markdown-mode . visual-line-mode)))

(use-package yaml-mode
  :ensure t)

(use-package json-mode
  :ensure t)

;; Emacs ships with a lot of popular programming language modes. If it's not
;; built in, you're almost certain to find a mode for the language you're
;; looking for with a quick Internet search.

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Eglot, the built-in LSP client for Emacs
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Templating
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package tempel
  :ensure t
  ;; By default, tempel looks at the file "templates" in
  ;; user-emacs-directory, but you can customize that with the
  ;; tempel-path variable:
  ;; :custom
  ;; (tempel-path (concat user-emacs-directory "custom_template_file"))
  :bind (("M-*" . tempel-insert)
         ("M-+" . tempel-complete)
         :map tempel-map
         ("C-c RET" . tempel-done)
         ("C-<down>" . tempel-next)
         ("C-<up>" . tempel-previous)
         ("M-<down>" . tempel-next)
         ("M-<up>" . tempel-previous))
  :init
  ;; Make a function that adds the tempel expansion function to the
  ;; list of completion-at-point-functions (capf).
  (defun tempel-setup-capf ()
    (add-hook 'completion-at-point-functions #'tempel-expand -1 'local))
  ;; Put tempel-expand on the list whenever you start programming or
  ;; writing prose.
  (add-hook 'prog-mode-hook 'tempel-setup-capf)
  (add-hook 'text-mode-hook 'tempel-setup-capf))

;;;; Rust setup (Supercharged)

;; Common Rust keybindings for both rust-mode and rust-ts-mode
(defun my/rust-setup-keys ()
  (local-set-key (kbd "C-c C-f") #'eglot-format)
  (local-set-key (kbd "C-c C-c") #'compile) ;; Run cargo build/check via compile
  (local-set-key (kbd "C-c C-t") #'compile) ;; Placeholder for test, usually customized
  ;; LSP navigation (Eglot defaults are M-. for def, M-? for ref)
  (local-set-key (kbd "C-c r") #'eglot-rename)
  (local-set-key (kbd "C-c a") #'eglot-code-actions)
  (local-set-key (kbd "C-c h") #'eldoc)
  ;; Debugging (Dape)
  (local-set-key (kbd "C-c d") #'dape)
  ;; Symbol navigation
  (local-set-key (kbd "C-c s") #'consult-eglot-symbols))

;; 1. Use rust-ts-mode (modern, built-in)
;;    treesit-auto already handles the remapping, but we configure hooks here.
(use-package rust-ts-mode
  :mode "\\.rs\\'"
  :init
  ;; Add cargo bin to path so rust-analyzer is found
  (add-to-list 'exec-path (expand-file-name "~/.cargo/bin"))
  :config
  ;; Enable Eglot automatically
  (add-hook 'rust-ts-mode-hook #'eglot-ensure)
  ;; Load keybindings
  (add-hook 'rust-ts-mode-hook #'my/rust-setup-keys))

;; Ensure inlay hints and other LSP features are set up once Eglot is managed
(add-hook 'eglot-managed-mode-hook
          (lambda ()
            (when (derived-mode-p 'rust-ts-mode 'rust-mode)
              (eglot-inlay-hints-mode 1))))

;; 2. Cargo Integration (run cargo commands)
(use-package cargo
  :ensure t
  :hook (rust-ts-mode . cargo-minor-mode)
  :config
  (setq cargo-process--command-flags "--color=always"))

;; 3. (Removed problematic crates package to prevent startup errors)

;; 4. Modern Debugging with Dape (Debug Adapter Protocol for Emacs)
;;    A lighter, modern alternative to dap-mode.
(use-package dape
  :ensure t
  :config
  ;; Global config for dape windows/repl
  (setq dape-buffer-window-arrangement 'right)
  ;; Coderelldb configuration (standard for Rust)
  (add-to-list 'dape-configs
               `(codelldb
                 modes (rust-ts-mode rust-mode)
                 ensure dape-ensure-command
                 command "codelldb"
                 :args ["--port" :autoport]
                 :request "launch"
                 :program (lambda () (file-name-concat
                                      (project-root (project-current))
                                      "target/debug/"
                                      (project-name (project-current))))
                 :cwd ".")))

;; 5. Eglot Booster (High Performance)
;;    Speeds up eglot by using the 'emacs-lsp-booster' wrapper.
(use-package eglot-booster
  :vc (:url "https://github.com/jdtsmith/eglot-booster")
  :after eglot
  :config (eglot-booster-mode 1))

;; Global Eglot Configuration
(use-package eglot
  :ensure t
  :config
  (setq eglot-send-changes-idle-time 0.1)
  (setq eglot-extend-to-xref t)           ; finding definitions covers other files
  (setq eglot-autoshutdown t)             ; shutdown server when last buffer killed

  ;; Add rust-analyzer to eglot programs explicitly if not found
  (add-to-list 'eglot-server-programs
               `((rust-ts-mode rust-mode toml-ts-mode toml-mode) . ("rust-analyzer" :initializationOptions (:check (:command "clippy")))))

  (setq eglot-workspace-configuration
        '((:rust-analyzer . ( :checkOnSave (:command "clippy")
                              :cargo (:allFeatures t)
                              :procMacro (:enable t)
                              :diagnostics (:experimental (:enable t))))))

  ;; Format on save for all eglot buffers (safer than mode hooks)
  (add-hook 'eglot-managed-mode-hook
            (lambda ()
              (add-hook 'before-save-hook #'eglot-format-buffer nil t))))

;; Consult integration for Eglot
(use-package consult-eglot
  :ensure t
  :after (consult eglot))

;; Define helper functions for Eglot (previously missing)
(defun my/eglot-format () (interactive) (eglot-format))
(defun my/eglot-find-declaration () (interactive) (xref-find-definitions-other-window)) ;; Fallback or specific
(defun my/eglot-find-references () (interactive) (consult-xref (xref-find-references (thing-at-point 'symbol))))
(defun my/eglot-rename () (interactive) (eglot-rename (thing-at-point 'symbol)))
(defun my/eglot-help-at-point () (interactive) (eldoc))
(defun my/eglot-code-actions () (interactive) (eglot-code-actions))
(defun my/eglot-find-implementation-or-xref () (interactive) (eglot-find-implementation))
(defun my/eglot-find-definition () (interactive) (xref-find-definitions))

;; Diagnostics navigation
(defun my/diagnostics-next () (interactive) (flymake-goto-next-error))
(defun my/diagnostics-prev () (interactive) (flymake-goto-prev-error))

(defun my/eglot-find-implementation ()
  "Find implementation(s) using Eglot."
  (interactive)
  (eglot--find-definitions 'implementation))



;;;; C / C++ setup

;; Use built-in CC Mode plus Eglot for LSP features. Prefer `clangd` when available.
(use-package cc-mode
  :ensure nil
  :mode ("\\.c\\'" . c-mode)
  :defer t
  :hook ((c-mode . eglot-ensure)
         (c++-mode . eglot-ensure))
  :config
  ;; Prefer treesit c/c++ if available (Emacs 29+ with treesit grammars).
  ;; Check for the specific language grammars to avoid noisy warnings.
  (when (and (fboundp 'treesit-available-p) (treesit-available-p))
    (when (and (fboundp 'treesit-language-available-p)
               (treesit-language-available-p 'c))
      (add-to-list 'major-mode-remap-alist '(c-mode . c-ts-mode)))
    (when (and (fboundp 'treesit-language-available-p)
               (treesit-language-available-p 'cpp))
      (add-to-list 'major-mode-remap-alist '(c++-mode . cpp-ts-mode)))))

;; Add clangd server if present
(unless (assoc 'c-mode eglot-server-programs)
  (let ((clangd (executable-find "clangd")))
    (when clangd
      (add-to-list 'eglot-server-programs `(c-mode . (,clangd))))))
(unless (assoc 'c++-mode eglot-server-programs)
  (let ((clangd (executable-find "clangd")))
    (when clangd
      (add-to-list 'eglot-server-programs `(c++-mode . (,clangd))))))

;; Helper to format C/C++ buffers on save when server supports it
(defun my/c-c++-format-on-save-if-server ()
  "Format buffer with Eglot if the server supports formatting."
  (when (and (bound-and-true-p eglot--managed-mode)
             (eglot--server-capable :documentFormattingProvider))
    (eglot-format)))

(add-hook 'c-mode-hook (lambda () (add-hook 'before-save-hook #'my/c-c++-format-on-save-if-server nil 'local)))
(add-hook 'c++-mode-hook (lambda () (add-hook 'before-save-hook #'my/c-c++-format-on-save-if-server nil 'local)))

;; Keybindings for C/C++ mode (local keys similar to rust-mode)
(defun my/c-c++-setup-keys ()
  (local-set-key (kbd "C-c C-f") #'my/eglot-format)
  (local-set-key (kbd "C-c C-j") #'xref-find-definitions)
  (local-set-key (kbd "C-c C-d") #'my/eglot-find-declaration)
  (local-set-key (kbd "C-c C-r") #'my/eglot-find-references)
  (local-set-key (kbd "C-c C-n") #'my/eglot-rename)
  (local-set-key (kbd "C-c C-k") #'my/eglot-help-at-point)
  (local-set-key (kbd "C-c C-a") #'my/eglot-code-actions)
  (local-set-key (kbd "C-c C-i") #'my/eglot-find-implementation-or-xref))

(defun my/c-c++-setup-extra-keys ()
  (local-set-key (kbd "M-.") #'my/eglot-find-definition)
  (local-set-key (kbd "M-?") #'my/eglot-find-references)
  (local-set-key (kbd "C-c C-e") #'my/diagnostics-next)
  (local-set-key (kbd "C-c C-E") #'my/diagnostics-prev))

(add-hook 'c-mode-hook #'my/c-c++-setup-extra-keys)
(add-hook 'c++-mode-hook #'my/c-c++-setup-extra-keys)

(add-hook 'c-mode-hook #'my/c-c++-setup-keys)
(add-hook 'c++-mode-hook #'my/c-c++-setup-keys)
