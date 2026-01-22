;;; -*- lexical-binding: t; -*-
;;;
;;; Org-mode Premium Configuration
;;;
;;; Enhancements for structure, aesthetics, and productivity.
;;; -------------------------------------------------------------------

;; -------------------------------------------------------------------
;; 1. Core Variables & Paths
;; -------------------------------------------------------------------
(setq org-directory "~/Documents/org/")

;; Ensure directories exist
(make-directory org-directory t)
(make-directory (expand-file-name "journal" org-directory) t)
(make-directory (expand-file-name "roam" org-directory) t)

;; Define main files
(setq org-inbox-file (expand-file-name "inbox.org" org-directory))
(setq org-work-file (expand-file-name "work.org" org-directory))

;; Scan for all org files recursively for agenda
(when (file-directory-p org-directory)
  (setq org-agenda-files (directory-files-recursively org-directory "\\.org$")))

;; Roam paths
(setq org-roam-directory (file-truename (expand-file-name "roam" org-directory)))

;; -------------------------------------------------------------------
;; 2. Org Core Configuration
;; -------------------------------------------------------------------
(use-package org
  :ensure t
  :defer t
  :hook ((org-mode . visual-line-mode)
         (org-mode . flyspell-mode)
         (org-mode . org-indent-mode)
         (org-mode . variable-pitch-mode))
  :bind (("C-c l s" . org-store-link)
         ("C-c l i" . org-insert-link-global)
         ("C-c a"   . org-agenda)
         ("C-c c"   . org-capture)
         ("C-c j"   . my/org-capture-journal))
  :custom
  ;; Editing & behavior
  (org-auto-align-tags t)
  (org-tags-column 0)
  (org-catch-invisible-edits 'show-and-error)
  (org-special-ctrl-a/e t)
  (org-insert-heading-respect-content t)
  (org-cycle-separator-lines 1)
  (org-use-sub-superscripts '{}) ;; Only {sub} and ^{super}
  (org-fold-catch-invisible-edits 'smart)

  ;; Appearance
  (org-hide-emphasis-markers t)
  (org-pretty-entities t)
  (org-ellipsis " ▾")
  (org-startup-indented t)
  (org-startup-folded t)
  (org-fontify-whole-heading-line t)
  (org-fontify-done-headline t)
  (org-fontify-quote-and-verse-blocks t)

  ;; TODOs & Tags
  (org-todo-keywords
   '((sequence "TODO(t)" "STARTED(s!)" "WAITING(w@/!)" "|" "DONE(d!)" "CANCELED(c@)")
     (sequence "PROJECT(P)" "PENDING(p)" "REVIEW(r)" "|" "ARCHIVED(a@)")
     (sequence "BUG(B)" "|" "FIXED(F!)")))
  (org-todo-keyword-faces
   '(("STARTED" . (:foreground "orange" :weight bold))
     ("WAITING" . (:foreground "red" :weight bold))
     ("PROJECT" . (:foreground "deep sky blue" :weight bold))))
  (org-log-done 'time)
  (org-log-into-drawer t)

  ;; Tags Alist
  (org-tag-alist '((:startgroup)
                   ("home" . ?h) ("work" . ?w) ("school" . ?s)
                   (:endgroup)
                   (:newline)
                   (:startgroup)
                   ("one-shot" . ?o) ("project" . ?j) ("tiny" . ?t)
                   (:endgroup)
                   ("meta") ("review") ("reading")))

  ;; Refile
  (org-refile-targets '((nil :maxlevel . 3)
                        (org-agenda-files :maxlevel . 3)
                        ("archive.org" :maxlevel . 1)))
  (org-outline-path-complete-in-steps nil)
  (org-refile-use-outline-path 'file)
  (org-refile-allow-creating-parent-nodes 'confirm)
  (org-refile-use-cache t)

  :config
  ;; Citation and Export
  (require 'oc-csl)
  (add-to-list 'org-export-backends 'md)
  (setf (cdr (assoc 'file org-link-frame-setup)) 'find-file)
  (setq org-export-with-smart-quotes t)

  ;; Habits & Modules
  (add-to-list 'org-modules 'org-habit)
  (setq org-habit-graph-column 50
        org-habit-preceding-days 14
        org-habit-following-days 7)

  ;; Clocking Persistence
  (setq org-clock-persist 'history
        org-clock-in-resume t
        org-clock-into-drawer t)
  (org-clock-persistence-insinuate))

;; -------------------------------------------------------------------
;; 3. Modern Aesthetics & Polish
;; -------------------------------------------------------------------
(use-package org-modern
  :ensure t
  :after org
  :hook ((org-mode . org-modern-mode)
         (org-agenda-finalize . org-modern-agenda))
  :custom
  (org-modern-star '("◉" "○" "✸" "✿" "✤" "✜" "◆" "▶"))
  (org-modern-table-vertical 1)
  (org-modern-table-horizontal 0.2)
  (org-modern-list '((?+ . "•") (?- . "–") (?* . "•")))
  (org-modern-todo t)
  (org-modern-priority t)
  (org-modern-tag t)
  (org-modern-block-name t)
  (org-modern-keyword t)
  (org-modern-checkbox '((?X . "☑") (? . "☐") (?- . "❍")))
  :config
  (global-org-modern-mode))

(use-package org-appear
  :ensure t
  :after org
  :hook (org-mode . org-appear-mode)
  :custom
  (org-appear-autoemphasis t)
  (org-appear-autolinks t)
  (org-appear-autosubmarkers t))

;; -------------------------------------------------------------------
;; 4. Fonts and Faces (Premium Look)
;; -------------------------------------------------------------------
(defun my/org-font-setup ()
  "Configure fonts for Org mode to use distinct variable and fixed pitch."
  ;; 1. Fixed Pitch (for code, tables, etc.)
  (set-face-attribute 'fixed-pitch nil :family "FiraCode Nerd Font" :height 1.0)
  ;; 2. Variable Pitch (for body text) - Try Inter/Roboto/Sans
  (condition-case nil
      (set-face-attribute 'variable-pitch nil :family "Inter" :height 1.1)
    (error (set-face-attribute 'variable-pitch nil :family "Sans Serif" :height 1.1)))

  ;; 3. Apply fixed-pitch to specific Org elements
  (set-face-attribute 'org-block nil :inherit 'fixed-pitch)
  (set-face-attribute 'org-code nil :inherit '(shadow fixed-pitch))
  (set-face-attribute 'org-table nil :inherit 'fixed-pitch)
  (set-face-attribute 'org-verbatim nil :inherit '(shadow fixed-pitch))
  (set-face-attribute 'org-special-keyword nil :inherit '(font-lock-comment-face fixed-pitch))
  (set-face-attribute 'org-meta-line nil :inherit '(font-lock-comment-face fixed-pitch))
  (set-face-attribute 'org-checkbox nil :inherit 'fixed-pitch :foreground "Pink")
  (set-face-attribute 'org-done nil :inherit 'fixed-pitch :foreground "PaleGreen" :weight 'bold)
  (set-face-attribute 'org-todo nil :inherit 'fixed-pitch :foreground "Pink" :weight 'bold)

  ;; 4. Headlines (Variable Pitch and Larger)
  (let* ((base-height (face-attribute 'default :height))
         (scale 1.1))
    (set-face-attribute 'org-level-1 nil :inherit 'variable-pitch :weight 'bold :height (* 1.1 scale) :foreground "#c2c2b0")
    (set-face-attribute 'org-level-2 nil :inherit 'variable-pitch :weight 'semi-bold :height (* 1.1 scale) :foreground "#c2c2b0")
    (set-face-attribute 'org-level-3 nil :inherit 'variable-pitch :weight 'semi-bold :height (* 1.1 scale) :foreground "#b0a2e7")
    (set-face-attribute 'org-level-4 nil :inherit 'variable-pitch :weight 'semi-bold :height (* 1.05 scale))
    (set-face-attribute 'org-document-title nil :inherit 'variable-pitch :weight 'bold :height (* 1.6 scale) :underline nil))

  ;; 5. Ensure the body uses variable-pitch-mode
  (add-hook 'org-mode-hook 'variable-pitch-mode))

(with-eval-after-load 'org
  (my/org-font-setup))

;; -------------------------------------------------------------------
;; 5. Capture & Journaling
;; -------------------------------------------------------------------
(setq org-capture-templates
      '(("t" "Todo" entry (file+olp "inbox.org" "Tasks")
         "* TODO %?\nSCHEDULED: %t\n:PROPERTIES:\n:CAPTURED: %U\n:END:\n%i\n%a")

        ("j" "Journal" entry (file+datetree "journal.org")
         "* %(format-time-string \"%H:%M\") %?"
         :immediate-finish nil
         :jump-to-captured t)

        ("p" "Work: Project Idea" entry (file+headline "work.org" "Projects")
         "* PROJECT %?\n:PROPERTIES:\n:PRIORITY: B\n:END:\n%U\n%i\n%a")
        ("m" "Work: Meeting Note" entry (file+olp "work.org" "Meetings" "Newest")
         "** %^{Meeting Title}\n:PROPERTIES:\n:SCHEDULED: %t\n:END:\n\n*** Attendees:\n\n*** Notes:\n%i\n%?")))

(defun my/org-capture-journal ()
  "Quickly capture a journal entry."
  (interactive)
  (org-capture nil "j"))

(add-hook 'org-capture-after-finalize-hook #'org-save-all-org-buffers)

;; Traditional Journaling (as requested in original file)
(use-package org-journal
  :ensure t
  :after org
  :custom
  (org-journal-dir (expand-file-name "journal/" org-directory))
  (org-journal-file-type 'daily)
  (org-journal-file-format "%Y/%m/%d.org")
  (org-journal-time-prefix "* ")
  (org-journal-time-format "%H:%M"))

;; -------------------------------------------------------------------
;; 6. Super Agenda (Advanced Views)
;; -------------------------------------------------------------------
(use-package org-super-agenda
  :ensure t
  :after org
  :config
  (setq org-super-agenda-groups
        '((:name "Today" :time-grid t :scheduled today :order 0)
          (:name "Overdue" :deadline past :order 1)
          (:name "Due Soon" :deadline future :order 2)
          (:name "Active Actions" :todo ("STARTED" "DOING") :order 3)
          (:name "Backlog" :todo "TODO" :order 4)
          (:name "Waiting" :todo "WAITING" :order 5)
          (:name "Projects" :tag "project" :order 6)
          (:name "Low Priority" :priority "C" :order 7)))
  (org-super-agenda-mode 1))

;; -------------------------------------------------------------------
;; 7. Knowledge Management (Org Roam)
;; -------------------------------------------------------------------
(use-package org-roam
  :ensure t
  :after org
  :custom
  (org-roam-directory org-roam-directory)
  (org-roam-completion-everywhere t)
  :bind (("C-c n f" . org-roam-node-find)
         ("C-c n i" . org-roam-node-insert)
         ("C-c n l" . org-roam-buffer-toggle)
         ("C-c n g" . org-roam-graph)
         ("C-c n c" . org-roam-capture)
         ("C-c n d" . org-roam-dailies-map))
  :config
  (org-roam-db-autosync-mode)
  (setq org-roam-capture-templates
        '(("d" "default" plain "%?" :target
           (file+head "%<%Y%m%d%H%M%S>-${slug}.org" "#+title: ${title}\n")
           :unnarrowed t))))

;; -------------------------------------------------------------------
;; 8. Final Polishing
;; -------------------------------------------------------------------
(defun my/org-mode-visual-polish ()
  "Enable some visual enhancements after org is loaded."
  (setq-local line-spacing 0.2)
  (setq-local fill-column 100))

(add-hook 'org-mode-hook #'my/org-mode-visual-polish)

(provide 'extras-org)
