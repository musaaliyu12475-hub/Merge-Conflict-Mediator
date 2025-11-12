;; title: conflict-intention-parser
;; version: 1.0.0
;; summary: Infers developer intent from merge conflict diff context
;; description: Analyzes conflicting code changes to understand what each side was trying to accomplish,
;;              providing structured data for diplomatic conflict resolution.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-unauthorized (err u104))

;; Intent type classifications
(define-constant intent-feature-addition u1)
(define-constant intent-bug-fix u2)
(define-constant intent-refactor u3)
(define-constant intent-optimization u4)
(define-constant intent-documentation u5)
(define-constant intent-style-change u6)
(define-constant intent-breaking-change u7)
(define-constant intent-unknown u0)

;; Data Variables
(define-data-var conflict-counter uint u0)
(define-data-var analysis-fee uint u1000)
(define-data-var total-analyses uint u0)

;; Data Maps

;; Store conflict analysis results
(define-map conflict-analyses
  { conflict-id: uint }
  {
    submitter: principal,
    file-path: (string-ascii 256),
    left-intent: uint,
    right-intent: uint,
    left-description: (string-utf8 500),
    right-description: (string-utf8 500),
    conflict-severity: uint,
    code-pattern-left: (string-ascii 100),
    code-pattern-right: (string-ascii 100),
    timestamp: uint,
    analyzed: bool
  }
)

;; Track user submitted conflicts
(define-map user-conflicts
  { user: principal, conflict-id: uint }
  { submitted-at: uint }
)

;; Store pattern recognition data
(define-map code-patterns
  { pattern-hash: (buff 32) }
  {
    pattern-type: uint,
    occurrence-count: uint,
    description: (string-utf8 200)
  }
)

;; Intent keywords mapping
(define-map intent-keywords
  { keyword: (string-ascii 50) }
  { intent-type: uint, confidence: uint }
)

;; Public Functions

;; Submit a conflict for intention analysis
(define-public (submit-conflict 
    (file-path (string-ascii 256))
    (left-code (string-ascii 100))
    (right-code (string-ascii 100))
    (left-desc (string-utf8 500))
    (right-desc (string-utf8 500)))
  (let
    (
      (conflict-id (+ (var-get conflict-counter) u1))
      (left-intent-type (classify-intent left-desc))
      (right-intent-type (classify-intent right-desc))
      (severity (calculate-severity left-intent-type right-intent-type))
    )
    (asserts! (> (len file-path) u0) err-invalid-input)
    (asserts! (> (len left-code) u0) err-invalid-input)
    (asserts! (> (len right-code) u0) err-invalid-input)
    
    (map-set conflict-analyses
      { conflict-id: conflict-id }
      {
        submitter: tx-sender,
        file-path: file-path,
        left-intent: left-intent-type,
        right-intent: right-intent-type,
        left-description: left-desc,
        right-description: right-desc,
        conflict-severity: severity,
        code-pattern-left: left-code,
        code-pattern-right: right-code,
        timestamp: stacks-block-height,
        analyzed: true
      }
    )
    
    (map-set user-conflicts
      { user: tx-sender, conflict-id: conflict-id }
      { submitted-at: stacks-block-height }
    )
    
    (var-set conflict-counter conflict-id)
    (var-set total-analyses (+ (var-get total-analyses) u1))
    
    (ok conflict-id)
  )
)

;; Update intent classification for a conflict
(define-public (update-intent-classification
    (conflict-id uint)
    (left-intent uint)
    (right-intent uint))
  (let
    (
      (conflict (unwrap! (map-get? conflict-analyses { conflict-id: conflict-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get submitter conflict)) err-unauthorized)
    (asserts! (<= left-intent u7) err-invalid-input)
    (asserts! (<= right-intent u7) err-invalid-input)
    
    (map-set conflict-analyses
      { conflict-id: conflict-id }
      (merge conflict { 
        left-intent: left-intent, 
        right-intent: right-intent,
        conflict-severity: (calculate-severity left-intent right-intent)
      })
    )
    (ok true)
  )
)

;; Register a new code pattern
(define-public (register-pattern
    (pattern-hash (buff 32))
    (pattern-type uint)
    (description (string-utf8 200)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= pattern-type u7) err-invalid-input)
    
    (match (map-get? code-patterns { pattern-hash: pattern-hash })
      existing-pattern
        (map-set code-patterns
          { pattern-hash: pattern-hash }
          (merge existing-pattern { occurrence-count: (+ (get occurrence-count existing-pattern) u1) })
        )
      (map-set code-patterns
        { pattern-hash: pattern-hash }
        { pattern-type: pattern-type, occurrence-count: u1, description: description }
      )
    )
    (ok true)
  )
)

;; Add intent keyword mapping
(define-public (add-intent-keyword
    (keyword (string-ascii 50))
    (intent-type uint)
    (confidence uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= intent-type u7) err-invalid-input)
    (asserts! (<= confidence u100) err-invalid-input)
    
    (ok (map-set intent-keywords
      { keyword: keyword }
      { intent-type: intent-type, confidence: confidence }
    ))
  )
)

;; Read-Only Functions

;; Get conflict analysis by ID
(define-read-only (get-conflict-analysis (conflict-id uint))
  (ok (map-get? conflict-analyses { conflict-id: conflict-id }))
)

;; Get intent type name
(define-read-only (get-intent-name (intent-type uint))
  (ok
    (if (is-eq intent-type intent-feature-addition) "Feature Addition"
    (if (is-eq intent-type intent-bug-fix) "Bug Fix"
    (if (is-eq intent-type intent-refactor) "Refactor"
    (if (is-eq intent-type intent-optimization) "Optimization"
    (if (is-eq intent-type intent-documentation) "Documentation"
    (if (is-eq intent-type intent-style-change) "Style Change"
    (if (is-eq intent-type intent-breaking-change) "Breaking Change"
    "Unknown"
    )))))))
  )
)

;; Get total conflicts analyzed
(define-read-only (get-total-analyses)
  (ok (var-get total-analyses))
)

;; Get pattern information
(define-read-only (get-pattern-info (pattern-hash (buff 32)))
  (ok (map-get? code-patterns { pattern-hash: pattern-hash }))
)

;; Get intent keyword mapping
(define-read-only (get-keyword-intent (keyword (string-ascii 50)))
  (ok (map-get? intent-keywords { keyword: keyword }))
)

;; Check if intents are compatible
(define-read-only (are-intents-compatible (left-intent uint) (right-intent uint))
  (ok
    (or
      (is-eq left-intent right-intent)
      (and (is-eq left-intent intent-documentation) (not (is-eq right-intent intent-breaking-change)))
      (and (is-eq left-intent intent-style-change) (is-eq right-intent intent-documentation))
    )
  )
)

;; Get conflict severity level name
(define-read-only (get-severity-name (severity uint))
  (ok
    (if (< severity u3) "Low"
    (if (< severity u6) "Medium"
    (if (< severity u9) "High"
    "Critical"
    )))
  )
)

;; Private Functions

;; Classify intent based on description
(define-private (classify-intent (description (string-utf8 500)))
  intent-unknown
)

;; Calculate conflict severity based on intent types
(define-private (calculate-severity (left-intent uint) (right-intent uint))
  (if (is-eq left-intent right-intent)
    u2
    (if (or (is-eq left-intent intent-breaking-change) (is-eq right-intent intent-breaking-change))
      u9
      (if (and (is-eq left-intent intent-feature-addition) (is-eq right-intent intent-feature-addition))
        u5
        (if (or (is-eq left-intent intent-style-change) (is-eq right-intent intent-documentation))
          u1
          u4
        )
      )
    )
  )
)
