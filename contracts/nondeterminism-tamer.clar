;; title: nondeterminism-tamer
;; version: 1.0.0
;; summary: Stabilizes flaky repros with deterministic seeds and mocks
;; description: This contract manages deterministic seeds, mock configurations,
;;              and execution ordering to ensure reproducible bug scenarios
;;              by eliminating sources of non-determinism.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-invalid-state (err u205))

;; Data Variables
(define-data-var seed-counter uint u0)
(define-data-var mock-counter uint u0)
(define-data-var execution-counter uint u0)
(define-data-var total-seeds uint u0)
(define-data-var total-mocks uint u0)

;; Data Maps

;; Random seed storage for deterministic randomness
(define-map random-seeds
  { bug-id: uint }
  {
    seed-value: uint,
    algorithm: (string-ascii 50),
    seed-type: (string-ascii 30),
    timestamp: uint,
    owner: principal,
    active: bool
  }
)

;; Mock configuration storage
(define-map mock-configs
  { bug-id: uint, mock-id: uint }
  {
    service-name: (string-ascii 100),
    endpoint: (string-ascii 200),
    mock-response: (string-ascii 1000),
    response-code: uint,
    enabled: bool,
    owner: principal
  }
)

;; Time control snapshots
(define-map time-snapshots
  { bug-id: uint }
  {
    captured-time: uint,
    timezone-offset: int,
    clock-type: (string-ascii 20),
    owner: principal
  }
)

;; Execution order records
(define-map execution-orders
  { bug-id: uint }
  {
    thread-sequence: (string-ascii 500),
    process-order: (string-ascii 300),
    lock-order: (string-ascii 200),
    owner: principal
  }
)

;; Network state preservation
(define-map network-states
  { bug-id: uint }
  {
    latency-ms: uint,
    bandwidth-kbps: uint,
    packet-loss-pct: uint,
    connection-type: (string-ascii 50),
    dns-config: (string-ascii 200),
    owner: principal
  }
)

;; Mock metadata tracking
(define-map mock-metadata
  { bug-id: uint }
  {
    total-mocks: uint,
    last-updated: uint,
    description: (string-ascii 200)
  }
)

;; Public Functions

;; Store random seed for deterministic reproduction
(define-public (store-seed
  (bug-id uint)
  (seed-value uint)
  (algorithm (string-ascii 50))
  (seed-type (string-ascii 30)))
  (begin
    ;; Validate inputs
    (asserts! (> (len algorithm) u0) err-invalid-input)
    (asserts! (> (len seed-type) u0) err-invalid-input)
    
    ;; Check if seed already exists
    (asserts! (is-none (map-get? random-seeds { bug-id: bug-id })) err-already-exists)
    
    ;; Store seed
    (map-set random-seeds
      { bug-id: bug-id }
      {
        seed-value: seed-value,
        algorithm: algorithm,
        seed-type: seed-type,
        timestamp: stacks-block-height,
        owner: tx-sender,
        active: true
      }
    )
    
    ;; Update counters
    (var-set seed-counter (+ (var-get seed-counter) u1))
    (var-set total-seeds (+ (var-get total-seeds) u1))
    
    (ok true)
  )
)

;; Store mock configuration
(define-public (store-mock
  (bug-id uint)
  (mock-id uint)
  (service-name (string-ascii 100))
  (endpoint (string-ascii 200))
  (mock-response (string-ascii 1000))
  (response-code uint))
  (begin
    ;; Validate inputs
    (asserts! (> (len service-name) u0) err-invalid-input)
    (asserts! (> response-code u0) err-invalid-input)
    (asserts! (< response-code u600) err-invalid-input)
    
    ;; Store mock
    (map-set mock-configs
      { bug-id: bug-id, mock-id: mock-id }
      {
        service-name: service-name,
        endpoint: endpoint,
        mock-response: mock-response,
        response-code: response-code,
        enabled: true,
        owner: tx-sender
      }
    )
    
    ;; Update mock counter
    (var-set mock-counter (+ (var-get mock-counter) u1))
    (var-set total-mocks (+ (var-get total-mocks) u1))
    
    (ok true)
  )
)

;; Capture time snapshot
(define-public (capture-time-snapshot
  (bug-id uint)
  (captured-time uint)
  (timezone-offset int)
  (clock-type (string-ascii 20)))
  (begin
    ;; Validate input
    (asserts! (> (len clock-type) u0) err-invalid-input)
    
    ;; Store time snapshot
    (map-set time-snapshots
      { bug-id: bug-id }
      {
        captured-time: captured-time,
        timezone-offset: timezone-offset,
        clock-type: clock-type,
        owner: tx-sender
      }
    )
    
    (ok true)
  )
)

;; Store execution order
(define-public (store-execution-order
  (bug-id uint)
  (thread-seq (string-ascii 500))
  (process-order (string-ascii 300))
  (lock-order (string-ascii 200)))
  (begin
    ;; Store execution order
    (map-set execution-orders
      { bug-id: bug-id }
      {
        thread-sequence: thread-seq,
        process-order: process-order,
        lock-order: lock-order,
        owner: tx-sender
      }
    )
    
    (var-set execution-counter (+ (var-get execution-counter) u1))
    
    (ok true)
  )
)

;; Store network state
(define-public (store-network-state
  (bug-id uint)
  (latency uint)
  (bandwidth uint)
  (packet-loss uint)
  (connection-type (string-ascii 50))
  (dns-config (string-ascii 200)))
  (begin
    ;; Validate inputs
    (asserts! (<= packet-loss u100) err-invalid-input)
    (asserts! (> (len connection-type) u0) err-invalid-input)
    
    ;; Store network state
    (map-set network-states
      { bug-id: bug-id }
      {
        latency-ms: latency,
        bandwidth-kbps: bandwidth,
        packet-loss-pct: packet-loss,
        connection-type: connection-type,
        dns-config: dns-config,
        owner: tx-sender
      }
    )
    
    (ok true)
  )
)

;; Update seed value
(define-public (update-seed
  (bug-id uint)
  (new-seed-value uint))
  (let
    (
      (seed-data (unwrap! (map-get? random-seeds { bug-id: bug-id }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq (get owner seed-data) tx-sender) err-unauthorized)
    
    ;; Update seed
    (map-set random-seeds
      { bug-id: bug-id }
      (merge seed-data { seed-value: new-seed-value })
    )
    
    (ok true)
  )
)

;; Toggle mock enabled status
(define-public (toggle-mock
  (bug-id uint)
  (mock-id uint))
  (let
    (
      (mock-data (unwrap! (map-get? mock-configs { bug-id: bug-id, mock-id: mock-id }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq (get owner mock-data) tx-sender) err-unauthorized)
    
    ;; Toggle enabled status
    (map-set mock-configs
      { bug-id: bug-id, mock-id: mock-id }
      (merge mock-data { enabled: (not (get enabled mock-data)) })
    )
    
    (ok true)
  )
)

;; Update mock response
(define-public (update-mock-response
  (bug-id uint)
  (mock-id uint)
  (new-response (string-ascii 1000)))
  (let
    (
      (mock-data (unwrap! (map-get? mock-configs { bug-id: bug-id, mock-id: mock-id }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq (get owner mock-data) tx-sender) err-unauthorized)
    
    ;; Update response
    (map-set mock-configs
      { bug-id: bug-id, mock-id: mock-id }
      (merge mock-data { mock-response: new-response })
    )
    
    (ok true)
  )
)

;; Deactivate seed
(define-public (deactivate-seed (bug-id uint))
  (let
    (
      (seed-data (unwrap! (map-get? random-seeds { bug-id: bug-id }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq (get owner seed-data) tx-sender) err-unauthorized)
    
    ;; Deactivate
    (map-set random-seeds
      { bug-id: bug-id }
      (merge seed-data { active: false })
    )
    
    (ok true)
  )
)

;; Store mock metadata
(define-public (store-mock-metadata
  (bug-id uint)
  (total uint)
  (description (string-ascii 200)))
  (begin
    ;; Store metadata
    (map-set mock-metadata
      { bug-id: bug-id }
      {
        total-mocks: total,
        last-updated: stacks-block-height,
        description: description
      }
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get random seed
(define-read-only (get-seed (bug-id uint))
  (map-get? random-seeds { bug-id: bug-id })
)

;; Get mock configuration
(define-read-only (get-mock (bug-id uint) (mock-id uint))
  (map-get? mock-configs { bug-id: bug-id, mock-id: mock-id })
)

;; Get time snapshot
(define-read-only (get-time-snapshot (bug-id uint))
  (map-get? time-snapshots { bug-id: bug-id })
)

;; Get execution order
(define-read-only (get-execution-order (bug-id uint))
  (map-get? execution-orders { bug-id: bug-id })
)

;; Get network state
(define-read-only (get-network-state (bug-id uint))
  (map-get? network-states { bug-id: bug-id })
)

;; Get mock metadata
(define-read-only (get-mock-metadata (bug-id uint))
  (map-get? mock-metadata { bug-id: bug-id })
)

;; Get total seeds
(define-read-only (get-total-seeds)
  (ok (var-get total-seeds))
)

;; Get total mocks
(define-read-only (get-total-mocks)
  (ok (var-get total-mocks))
)

;; Check if seed is active
(define-read-only (is-seed-active (bug-id uint))
  (match (map-get? random-seeds { bug-id: bug-id })
    seed-data (ok (get active seed-data))
    err-not-found
  )
)

;; Check if mock is enabled
(define-read-only (is-mock-enabled (bug-id uint) (mock-id uint))
  (match (map-get? mock-configs { bug-id: bug-id, mock-id: mock-id })
    mock-data (ok (get enabled mock-data))
    err-not-found
  )
)

;; Get seed owner
(define-read-only (get-seed-owner (bug-id uint))
  (match (map-get? random-seeds { bug-id: bug-id })
    seed-data (ok (get owner seed-data))
    err-not-found
  )
)

;; Get mock owner
(define-read-only (get-mock-owner (bug-id uint) (mock-id uint))
  (match (map-get? mock-configs { bug-id: bug-id, mock-id: mock-id })
    mock-data (ok (get owner mock-data))
    err-not-found
  )
)

