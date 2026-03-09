;;; init.el --- -*- lexical-binding: t; -*-

;; Startup optimizations for speed
(setq gc-cons-threshold (* 100 1024 1024))  ; Increase GC threshold during init
(add-hook 'emacs-startup-hook (lambda () (setq gc-cons-threshold (* 2 1024 1024))))  ; Reset after startup

(setq inhibit-startup-screen t)

;;; Platform-specific adjustments
(defconst is-windows (eq system-type 'windows-nt))
(defconst is-mac (eq system-type 'darwin))
(defconst is-linux (eq system-type 'gnu/linux))

;; Adjust paths for custom-file (Windows uses backslashes)
(setq custom-file (locate-user-emacs-file "custom.el"))
(when (file-exists-p custom-file)
  (load custom-file))

;; Shell adjustments (for async-shell-command, magit, etc.)
(when is-windows
  (setq shell-file-name "cmd.exe")  ; Or "powershell.exe" if preferred
  (setq explicit-shell-file-name shell-file-name)
  (setq shell-command-switch "/c"))  ; Use Windows cmd syntax

;; Font and UI tweaks (optional, for consistency)
(set-face-attribute 'default nil
                    :font (cond
                           (is-mac "Monaco-13")
                           (is-windows "Consolas-11")
                           (is-linux "JetBrainsMono Nerd Font-12")))  ; Adjust sizes/fonts to taste

;; Disable features that might not work well on Windows/Mac (optional)
(when (or is-windows is-mac)
  (setq use-dialog-box nil)  ; Avoid slow GUI dialogs
  (visible-bell 1))  ; Use visual bell instead of audible

(require 'package)

(setq package-archives
      '(("gnu"   . "https://elpa.gnu.org/packages/")
        ("melpa" . "https://melpa.org/packages/")))

(package-initialize)

(unless package-archive-contents
  (package-refresh-contents))

;; Make use-package install missing packages automatically
(require 'use-package)
(setq use-package-always-ensure t)

;; Tree-sitter grammar sources
(setq treesit-language-source-alist
      '((python       . ("https://github.com/tree-sitter/tree-sitter-python"))
        (typescript   . ("https://github.com/tree-sitter/tree-sitter-typescript" "master" "typescript/src"))
        (tsx          . ("https://github.com/tree-sitter/tree-sitter-typescript" "master" "tsx/src"))
        (javascript   . ("https://github.com/tree-sitter/tree-sitter-javascript"))
        (go           . ("https://github.com/tree-sitter/tree-sitter-go"))
        (rust         . ("https://github.com/tree-sitter/tree-sitter-rust"))
        (json         . ("https://github.com/tree-sitter/tree-sitter-json"))
        (yaml         . ("https://github.com/ikatyang/tree-sitter-yaml"))))

;; Tree-sitter: Install grammars programmatically if missing
;; (This compiles them on-demand; requires build tools like gcc)
(dolist (lang treesit-language-source-alist)
  (unless (treesit-language-available-p (car lang))
    (treesit-install-language-grammar (car lang))))

;; Eglot: Platform-specific LSP server paths (add more as needed)
;; (with-eval-after-load 'eglot
;;   (add-to-list 'eglot-server-programs
;;                ;; Example: Python LSP (pylsp) - adjust paths
;;                `(python-ts-mode . ,(cond
;;                                     (is-linux '("pylsp"))
;;                                     (is-mac '("/opt/homebrew/bin/pylsp"))  ; Homebrew path
;;                                     (is-windows '("C:/Python/Scripts/pylsp.exe")))))  ; Adjust to your install
;;   ;; Add similar for other languages, e.g., typescript-ts-mode with "typescript-language-server"
;;   )


;; Prefer tree-sitter modes when available
(setq major-mode-remap-alist
      '((python-mode     . python-ts-mode)
        (js-mode         . js-ts-mode)
        (javascript-mode . js-ts-mode)
        (typescript-mode . typescript-ts-mode)
        (json-mode       . json-ts-mode)
        (yaml-mode       . yaml-ts-mode)
        (go-mode         . go-ts-mode)
        (rust-mode       . rust-ts-mode)))

(use-package vertico
  :init (vertico-mode 1))

(use-package orderless
  :init
  (setq completion-styles '(orderless basic)
        completion-category-defaults nil
        completion-category-overrides '((file (styles partial-completion)))))

(use-package marginalia
  :init (marginalia-mode 1))

(use-package consult
  :bind (("C-s" . consult-line)
         ("C-x b" . consult-buffer)
         ("M-y" . consult-yank-pop)
         ("C-c g" . consult-ripgrep)
         ("C-c f" . consult-find)))

(use-package corfu
  :init (global-corfu-mode 1)
  :custom
global  (corfu-auto t)
  (corfu-cycle t))

(use-package cape
  :init
  (add-to-list 'completion-at-point-functions #'cape-file)
  (add-to-list 'completion-at-point-functions #'cape-dabbrev))

(use-package eglot
  :hook ((python-ts-mode     . eglot-ensure)
         (typescript-ts-mode . eglot-ensure)
         (tsx-ts-mode        . eglot-ensure)
         (go-ts-mode         . eglot-ensure)
         (rust-ts-mode       . eglot-ensure))
  :custom
  (eglot-autoshutdown t))

(use-package which-key
  :init (which-key-mode 1))

(use-package avy
  :bind (("M-j" . avy-goto-char-timer)))

(use-package ace-window
  :bind (("M-o" . ace-window)))

(use-package magit
  :bind (("C-x g" . magit-status)))

(use-package general
  :config
  (general-auto-unbind-keys))

(general-create-definer my/leader
  :keymaps '(normal insert visual emacs)
  :prefix "C-c"
  :global-prefix "C-c")

(my/leader
  ;; Files
  "f"   '(:ignore t :which-key "files")
  "f f" '(find-file :which-key "find file")
  "f r" '(consult-recent-file :which-key "recent")
  "f s" '(save-buffer :which-key "save")

  ;; Buffers
  "b"   '(:ignore t :which-key "buffers")
  "b b" '(consult-buffer :which-key "switch")
  "b k" '(kill-current-buffer :which-key "kill")
  "b n" '(next-buffer :which-key "next")
  "b p" '(previous-buffer :which-key "prev")

  ;; Search
  "s"   '(:ignore t :which-key "search")
  "s s" '(consult-line :which-key "line")
  "s g" '(consult-ripgrep :which-key "ripgrep")

  ;; Windows
  "w"   '(:ignore t :which-key "windows")
  "w w" '(ace-window :which-key "switch")
  "w d" '(delete-window :which-key "delete")
  "w s" '(split-window-below :which-key "split below")
  "w v" '(split-window-right :which-key "split right")

  ;; Git
  "g"   '(:ignore t :which-key "git")
  "g g" '(magit-status :which-key "status")

  ;; Project (built-in project.el)
  "p"   '(:ignore t :which-key "project")
  "p f" '(project-find-file :which-key "find file")
  "p s" '(consult-ripgrep :which-key "search")

  ;; LSP / Code
  "c"   '(:ignore t :which-key "code")
  "c a" '(eglot-code-actions :which-key "actions")
  "c r" '(eglot-rename :which-key "rename")
  "c d" '(xref-find-definitions :which-key "definition")
  "c h" '(eldoc :which-key "help")

  ;; Toggles
  "t"   '(:ignore t :which-key "toggles")
  "t l" '(display-line-numbers-mode :which-key "line numbers"))

(defun copy-line (&optional where)
  "Copy the line containing point."
  (interactive "d")
  (save-excursion
    (beginning-of-line)
    (let ((beg (point)))
      (end-of-line)
      (copy-region-as-kill beg (point)))
    (end-of-line))
  (message "copied line"))

(defun copy-to-eol (&optional where)
  "Copy to the end of the line containing point."
  (interactive "d")
  (save-excursion
    (let ((beg (point)))
      (end-of-line)
      (copy-region-as-kill beg (point)))
    (end-of-line))
  (message "copied to eol"))

(global-set-key (kbd "M-k") #'copy-to-eol)
(global-set-key (kbd "M-K") #'copy-line)

;; Jumping
(global-set-key (kbd "M-j") #'avy-goto-char-timer)

;; Completion
(global-set-key (kbd "M-/") #'completion-at-point)

;; Windows
(global-set-key (kbd "M-o") #'ace-window)

;; Enhance existing copy function for AI context (add buffer/file info)
(defun my/copy-region-or-buffer ()
  "Copy region if active, otherwise whole buffer, with optional metadata for AI."
  (interactive)
  (let ((content (if (use-region-p)
                     (buffer-substring-no-properties (region-beginning) (region-end))
                   (buffer-substring-no-properties (point-min) (point-max))))
        (metadata (format ";; From buffer: %s (file: %s)\n" (buffer-name) (or (buffer-file-name) "scratch"))))
    (kill-new (concat metadata content))
    (message "Copied context with metadata for AI")))

(my/leader
  "a"   '(:ignore t :which-key "agent")
  "a c" '(my/copy-region-or-buffer :which-key "copy context")
  "a p" '(my/ai-prompt-with-context :which-key "prompt with context")
  "a s" '(shell :which-key "shell")
  "a e" '(eval-region :which-key "eval region"))

;; AI Integration: gptel for quick AI chats/queries
(use-package gptel
  :ensure t
  :config
  (setq gptel-model "gpt-4o"  ; Default model; change to "grok" if using xAI, or your API
        gptel-api-key (getenv "OPENAI_API_KEY"))  ; Set your API key in env or .authinfo
  ;; Optional: For local Ollama (light/offline alternative)
  ;; (gptel-make-ollama "Ollama" :host "localhost:11434" :stream t :models '("llama3"))
  )

;; New function: Prompt AI with current context
(defun my/ai-prompt-with-context ()
  "Copy context and start gptel session with a pre-filled prompt."
  (interactive)
  (my/copy-region-or-buffer)
  (gptel "AI-Query" nil)  ; Open gptel buffer
  (with-current-buffer "*AI-Query*"
    (insert "Here's some context:\n")
    (yank)  ; Paste the copied context
    (insert "\n\nQuestion: ")  ; Ready for your query
    (evil-insert-state)))  ; Or comment this if not using evil-mode

;; ;; Lightweight AI code completion with Codeium (free, fast alternative to Copilot)
;; ;; Install via MELPA; requires free API key from codeium.com
;; (use-package codeium
;;   :ensure t  ; Ensure it's installed
;;   :init
;;   (add-to-list 'completion-at-point-functions #'codeium-completion-at-point)
;;   :config
;;   (setq codeium-api-enabled t
;;         use-codeium-commit t)  ; Enable commit suggestions
;;   ;; Bind to trigger manually if auto is too intrusive
;;   :bind ("C-c a i" . codeium-completion-at-point))

;; Toggle minimal mode for distraction-free AI work
(defun my/toggle-minimal-mode ()
  "Toggle a minimal UI for focused editing/AI sessions."
  (interactive)
  (if (bound-and-true-p tool-bar-mode) (tool-bar-mode -1) (tool-bar-mode 1))
  (if (bound-and-true-p menu-bar-mode) (menu-bar-mode -1) (menu-bar-mode 1))
  (if (bound-and-true-p scroll-bar-mode) (scroll-bar-mode -1) (scroll-bar-mode 1)))
(my/leader
  "t m" '(my/toggle-minimal-mode :which-key "minimal mode"))

;; Function to query local LLM with current file and user prompt
(defun my/local-llm-query ()
  "Prompt for a query and run 'llm -m grok4fast -f <file> <query>' asynchronously."
  (interactive)
  (let* ((file-path (or (buffer-file-name)
                        (read-file-name "No file associated with buffer. Select file: ")))
         (query (read-string "Enter LLM query: "))
         (command (format "llm -m grok4fast -f %s \"%s\""
                          (shell-quote-argument file-path)
                          (shell-quote-argument query))))
    (if file-path
        (async-shell-command command "*Local LLM Output*" "*Local LLM Errors*")
      (message "No file selected; aborting."))))

;; Additional QoL: Quick shell for external AI tools (e.g., paste into Opencode CLI)
(my/leader
  "a l" '(my/local-llm-query :which-key "call llm with file")
  "a o" '(async-shell-command "opencode" :which-key "opencode")
  "a q" '(gptel :which-key "gptel")  ; Open AI chat buffer
  "a p" '(my/ai-prompt-with-context :which-key "prompt with context"))

