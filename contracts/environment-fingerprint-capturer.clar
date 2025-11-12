;; title: environment-fingerprint-capturer
;; version: 1.0.0
;; summary: Captures OS, versions, flags, and cosmic rays at bug time
;; description: This contract captures comprehensive environmental snapshots
;;              at the moment a bug occurs, preserving all critical system
;;              state information on-chain for reproducible bug analysis.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var bug-counter uint u0)
(define-data-var total-environments uint u0)

;; Data Maps

;; Main environment storage
(define-map environments
  { bug-id: uint }
  {
    os-type: (string-ascii 50),
    os-version: (string-ascii 50),
    architecture: (string-ascii 30),
    kernel-version: (string-ascii 50),
    timestamp: uint,
    owner: principal,
    active: bool
  }
)

;; Runtime version information
(define-map runtime-info
  { bug-id: uint }
  {
    language: (string-ascii 30),
    language-version: (string-ascii 30),
    framework: (string-ascii 50),
    framework-version: (string-ascii 30),
    compiler-version: (string-ascii 30)
  }
)

;; Configuration flags and environment variables
(define-map config-flags
  { bug-id: uint }
  {
    env-variables: (string-ascii 500),
    feature-flags: (string-ascii 300),
    build-config: (string-ascii 200),
    debug-mode: bool
  }
)

;; System state information
(define-map system-state
  { bug-id: uint }
  {
    cpu-arch: (string-ascii 30),
    memory-total: uint,
    memory-available: uint,
    timezone: (string-ascii 50),
    locale: (string-ascii 20)
  }
)

;; Cosmic rays and random environmental factors
(define-map cosmic-factors
  { bug-id: uint }
  {
    random-seed: uint,
    environmental-hash: (string-ascii 64),
    external-factors: (string-ascii 200)
  }
)

;; Public Functions

;; Capture complete environment snapshot
(define-public (capture-environment
  (os-type (string-ascii 50))
  (os-version (string-ascii 50))
  (architecture (string-ascii 30))
  (kernel-version (string-ascii 50)))
  (let
    (
      (new-bug-id (+ (var-get bug-counter) u1))
    )
    ;; Validate inputs
    (asserts! (> (len os-type) u0) err-invalid-input)
    (asserts! (> (len os-version) u0) err-invalid-input)
    
    ;; Store environment data
    (map-set environments
      { bug-id: new-bug-id }
      {
        os-type: os-type,
        os-version: os-version,
        architecture: architecture,
        kernel-version: kernel-version,
        timestamp: stacks-block-height,
        owner: tx-sender,
        active: true
      }
    )
    
    ;; Update counters
    (var-set bug-counter new-bug-id)
    (var-set total-environments (+ (var-get total-environments) u1))
    
    (ok new-bug-id)
  )
)

;; Store runtime information
(define-public (store-runtime-info
  (bug-id uint)
  (language (string-ascii 30))
  (lang-version (string-ascii 30))
  (framework (string-ascii 50))
  (framework-version (string-ascii 30))
  (compiler-version (string-ascii 30)))
  (let
    (
      (env-data (unwrap! (map-get? environments { bug-id: bug-id }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq (get owner env-data) tx-sender) err-unauthorized)
    
    ;; Store runtime info
    (map-set runtime-info
      { bug-id: bug-id }
      {
        language: language,
        language-version: lang-version,
        framework: framework,
        framework-version: framework-version,
        compiler-version: compiler-version
      }
    )
    
    (ok true)
  )
)

;; Store configuration flags
(define-public (store-config-flags
  (bug-id uint)
  (env-vars (string-ascii 500))
  (feature-flags (string-ascii 300))
  (build-config (string-ascii 200))
  (debug-mode bool))
  (let
    (
      (env-data (unwrap! (map-get? environments { bug-id: bug-id }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq (get owner env-data) tx-sender) err-unauthorized)
    
    ;; Store config data
    (map-set config-flags
      { bug-id: bug-id }
      {
        env-variables: env-vars,
        feature-flags: feature-flags,
        build-config: build-config,
        debug-mode: debug-mode
      }
    )
    
    (ok true)
  )
)

;; Store system state
(define-public (store-system-state
  (bug-id uint)
  (cpu-arch (string-ascii 30))
  (memory-total uint)
  (memory-available uint)
  (timezone (string-ascii 50))
  (locale (string-ascii 20)))
  (let
    (
      (env-data (unwrap! (map-get? environments { bug-id: bug-id }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq (get owner env-data) tx-sender) err-unauthorized)
    
    ;; Store system state
    (map-set system-state
      { bug-id: bug-id }
      {
        cpu-arch: cpu-arch,
        memory-total: memory-total,
        memory-available: memory-available,
        timezone: timezone,
        locale: locale
      }
    )
    
    (ok true)
  )
)

;; Store cosmic factors
(define-public (store-cosmic-factors
  (bug-id uint)
  (random-seed uint)
  (env-hash (string-ascii 64))
  (external-factors (string-ascii 200)))
  (let
    (
      (env-data (unwrap! (map-get? environments { bug-id: bug-id }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq (get owner env-data) tx-sender) err-unauthorized)
    
    ;; Store cosmic data
    (map-set cosmic-factors
      { bug-id: bug-id }
      {
        random-seed: random-seed,
        environmental-hash: env-hash,
        external-factors: external-factors
      }
    )
    
    (ok true)
  )
)

;; Update OS information for existing environment
(define-public (update-os-info
  (bug-id uint)
  (os-type (string-ascii 50))
  (os-version (string-ascii 50))
  (kernel-version (string-ascii 50)))
  (let
    (
      (env-data (unwrap! (map-get? environments { bug-id: bug-id }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq (get owner env-data) tx-sender) err-unauthorized)
    
    ;; Update environment
    (map-set environments
      { bug-id: bug-id }
      (merge env-data {
        os-type: os-type,
        os-version: os-version,
        kernel-version: kernel-version
      })
    )
    
    (ok true)
  )
)

;; Deactivate environment (soft delete)
(define-public (deactivate-environment (bug-id uint))
  (let
    (
      (env-data (unwrap! (map-get? environments { bug-id: bug-id }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq (get owner env-data) tx-sender) err-unauthorized)
    
    ;; Deactivate
    (map-set environments
      { bug-id: bug-id }
      (merge env-data { active: false })
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get environment data
(define-read-only (get-environment (bug-id uint))
  (map-get? environments { bug-id: bug-id })
)

;; Get runtime info
(define-read-only (get-runtime-info (bug-id uint))
  (map-get? runtime-info { bug-id: bug-id })
)

;; Get config flags
(define-read-only (get-config-flags (bug-id uint))
  (map-get? config-flags { bug-id: bug-id })
)

;; Get system state
(define-read-only (get-system-state (bug-id uint))
  (map-get? system-state { bug-id: bug-id })
)

;; Get cosmic factors
(define-read-only (get-cosmic-factors (bug-id uint))
  (map-get? cosmic-factors { bug-id: bug-id })
)

;; Get current bug counter
(define-read-only (get-bug-count)
  (ok (var-get bug-counter))
)

;; Get total environments captured
(define-read-only (get-total-environments)
  (ok (var-get total-environments))
)

;; Check if environment is active
(define-read-only (is-environment-active (bug-id uint))
  (match (map-get? environments { bug-id: bug-id })
    env-data (ok (get active env-data))
    err-not-found
  )
)

;; Get environment owner
(define-read-only (get-environment-owner (bug-id uint))
  (match (map-get? environments { bug-id: bug-id })
    env-data (ok (get owner env-data))
    err-not-found
  )
)

