;;; -*- lexical-binding: t; -*-
;;; Emacs Bedrock  -*- lexical-binding: t; -*-
;;;
;;; Extra config: Vim emulation

;;; Usage: Append or require this file from init.el for bindings in Emacs.

;;; Contents:
;;;
;;;  - Core Packages

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Core Packages
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Evil: vi emulation
(use-package evil
  :ensure t
  :init
  (setq evil-respect-visual-line-mode t)
  (setq evil-undo-system 'undo-redo)
  (setq evil-want-keybinding nil) ; Required by evil-collection
  (setq evil-disable-insert-state-bindings t)
  :config
  (evil-mode)

  ;; If you use Magit, start editing in insert state
  (add-hook 'git-commit-setup-hook 'evil-insert-state)

  ;; Configuring initial major mode for some modes
  (evil-set-initial-state 'eat-mode 'emacs)
  (evil-set-initial-state 'vterm-mode 'emacs)

  ;; Use <leader> for frequent commands
  (evil-set-leader 'normal (kbd "SPC"))
  (evil-define-key 'normal 'global (kbd "<leader>ff") 'find-file)
  (evil-define-key 'normal 'global (kbd "<leader>bb") 'consult-buffer)
  (evil-define-key 'normal 'global (kbd "<leader>pp") 'projectile-command-map)
  (evil-define-key 'normal 'global (kbd "<leader>ss") 'consult-line)
  (evil-define-key 'normal 'global (kbd "<leader>si") 'consult-imenu)
  (evil-define-key 'normal 'global (kbd "<leader>sr") 'consult-ripgrep)
  
  ;; Navigation
  (evil-define-key 'normal 'global "gd" 'xref-find-definitions)
  (evil-define-key 'normal 'global "gr" 'xref-find-references)
  (evil-define-key 'normal 'global "gi" 'eglot-find-implementation)
  (evil-define-key 'normal 'global "K"  'eldoc))

;; Evil Collection: Better keybindings for various modes
(use-package evil-collection
  :ensure t
  :after evil
  :config
  (evil-collection-init))

;; Evil Surround: Change/delete/add surrounding pairs (cs", ds", ys")
(use-package evil-surround
  :ensure t
  :config
  (global-evil-surround-mode 1))

;; Evil Commentary: comment out lines with "gcc" or "gc"
(use-package evil-commentary
  :ensure t
  :config
  (evil-commentary-mode))

;; Evil-avy: Use avy with evil motions
(use-package evil-avy
  :ensure t
  :after (evil avy))

