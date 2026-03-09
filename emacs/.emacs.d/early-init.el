;;; early-init.el --- -*- lexical-binding: t; -*-

;; Disable UI chrome early
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)

;; Reduce startup noise
(setq inhibit-startup-screen t
      package-enable-at-startup nil)

;; Faster startup GC, restored after init
(setq gc-cons-threshold most-positive-fixnum)

(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 50 1000 1000))))
