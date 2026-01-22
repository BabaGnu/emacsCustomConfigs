;;; -*- lexical-binding: t; -*-

(use-package pdf-tools
  :init
  ;; This ensures pdf-view-mode is activated automatically when a PDF file is opened.
  (add-to-list 'auto-mode-alist '("\\.pdf\\'" . pdf-view-mode))

  :config
  ;; Starts the server that handles PDF rendering in the background.
  (when-let ((epdfinfo (executable-find "epdfinfo")))
    (setq pdf-info-epdfinfo-program epdfinfo)
    (pdf-tools-install))

  ;; Configuration for better visual experience
  (setq pdf-view-display-size 'fit-page) ; Default to fitting the whole page
  (setq pdf-view-resize-window-to-fit nil) ; Don't resize the Emacs frame when opening a PDF

  ;; Set up key bindings for easier navigation
  (define-key pdf-view-mode-map (kbd "r") 'pdf-view-revert-buffer) ; Revert/Reload PDF
  (define-key pdf-view-mode-map (kbd "j") 'pdf-view-next-page)    ; Next page
  (define-key pdf-view-mode-map (kbd "k") 'pdf-view-previous-page) ; Previous page
  (define-key pdf-view-mode-map (kbd "n") 'pdf-view-next-page-or-next-file) ; Next page or next file
  (define-key pdf-view-mode-map (kbd "p") 'pdf-view-previous-page-or-previous-file) ; Previous page or previous file
  )

(defvar my-bookmarks nil
  "Store PDF bookmarks.")

(defconst my-default-bookmark ?1
  "Default bookmark name.")

(defun my-save-pdf-position (&optional b)
  "Save current PDF position to bookmark B."
  (interactive)
  (unless b (setq b my-default-bookmark))
  (setf (alist-get b my-bookmarks)
        (pdf-view-bookmark-make-record)))

(defun my-load-pdf-position (&optional b)
  "Jump to PDF position stored in bookmark B."
  (interactive)
  (unless b (setq b my-default-bookmark))
  (pdf-view-bookmark-jump (alist-get b my-bookmarks)))

;; Bind keys in pdf-view-mode
(define-key pdf-view-mode-map (kbd "<C-f1>") 'my-save-pdf-position)
(define-key pdf-view-mode-map (kbd "<C-f2>") 'my-load-pdf-position)
(define-key pdf-view-mode-map (kbd "<C-f3>") (lambda () (interactive) (my-save-pdf-position (read-char "Save to bookmark: "))))
(define-key pdf-view-mode-map (kbd "<C-f4>") (lambda () (interactive) (my-load-pdf-position (read-char "Jump to bookmark: "))))
