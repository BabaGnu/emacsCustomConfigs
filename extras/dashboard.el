;;; -*- lexical-binding: t; -*-
;;; Simple startup dashboard
;;;
;;; Provides a lightweight startup screen showing recent files, bookmarks,
;;; projects and agenda. Uses the `dashboard` package from MELPA.

(use-package dashboard
  :ensure t
  :init
  (setq dashboard-startup-banner 'official
        dashboard-center-content t
        dashboard-items '((recents  . 10)
                          (bookmarks . 5)
                          (projects . 5)
                          (agenda . 5)))
  :config
  (dashboard-setup-startup-hook)

  ;; Ensure recent files and bookmarks are populated
  (recentf-mode 1)
  (when (fboundp 'projectile-mode)
    (projectile-mode 1))

  ;; Key binding to refresh/open the dashboard
  (global-set-key (kbd "C-x d") #'dashboard-refresh-buffer))

(provide 'extras-dashboard)
