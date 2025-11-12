;; title: resolution-confidence-scorer
;; version: 1.0.0
;; summary: Rates auto-merge safety and flags when human judgment is required
;; description: Evaluates potential merge conflict resolutions, assigns confidence scores,
;;              and determines whether automated merging is safe or human review is needed.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-input (err u202))
(define-constant err-invalid-score (err u203))
(define-constant err-unauthorized (err u204))

;; Confidence thresholds
(define-constant confidence-very-high u90)
(define-constant confidence-high u75)
(define-constant confidence-medium u50)
(define-constant confidence-low u25)
(define-constant confidence-very-low u10)

;; Risk levels
(define-constant risk-minimal u0)
(define-constant risk-low u1)
(define-constant risk-moderate u2)
(define-constant risk-high u3)
(define-constant risk-critical u4)

;; Resolution strategies
(define-constant strategy-auto-merge u1)
(define-constant strategy-suggest-left u2)
(define-constant strategy-suggest-right u3)
(define-constant strategy-manual-review u4)
(define-constant strategy-combine-both u5)

;; Data Variables
(define-data-var resolution-counter uint u0)
(define-data-var total-resolutions uint u0)
(define-data-var successful-auto-merges uint u0)
(define-data-var human-reviews-required uint u0)
(define-data-var min-auto-merge-confidence uint u80)

;; Data Maps

;; Store resolution evaluations
(define-map resolution-scores
  { resolution-id: uint }
  {
    conflict-id: uint,
    evaluator: principal,
    confidence-score: uint,
    risk-level: uint,
    recommended-strategy: uint,
    requires-human: bool,
    code-complexity: uint,
    similarity-score: uint,
    timestamp: uint,
    approved-for-auto-merge: bool
  }
)

;; Track resolution outcomes
(define-map resolution-outcomes
  { resolution-id: uint }
  {
    was-successful: bool,
    actual-strategy-used: uint,
    feedback-score: uint,
    resolved-at: uint
  }
)

;; Store historical success rates by strategy
(define-map strategy-stats
  { strategy: uint }
  {
    total-attempts: uint,
    successful-attempts: uint,
    average-confidence: uint
  }
)

;; Track conflict resolution patterns
(define-map resolution-patterns
  { pattern-id: uint }
  {
    code-similarity: uint,
    intent-alignment: uint,
    success-rate: uint,
    sample-count: uint
  }
)

;; User resolution history
(define-map user-resolution-stats
  { user: principal }
  {
    total-submissions: uint,
    successful-resolutions: uint,
    average-confidence: uint
  }
)

;; Public Functions

;; Evaluate a conflict resolution and assign confidence score
(define-public (evaluate-resolution
    (conflict-id uint)
    (code-complexity uint)
    (similarity-score uint)
    (intent-compatibility bool))
  (let
    (
      (resolution-id (+ (var-get resolution-counter) u1))
      (confidence (calculate-confidence-score code-complexity similarity-score intent-compatibility))
      (risk (assess-risk-level confidence code-complexity))
      (strategy (recommend-strategy confidence risk))
      (requires-human (< confidence (var-get min-auto-merge-confidence)))
    )
    (asserts! (and (>= code-complexity u0) (<= code-complexity u100)) err-invalid-input)
    (asserts! (and (>= similarity-score u0) (<= similarity-score u100)) err-invalid-input)
    
    (map-set resolution-scores
      { resolution-id: resolution-id }
      {
        conflict-id: conflict-id,
        evaluator: tx-sender,
        confidence-score: confidence,
        risk-level: risk,
        recommended-strategy: strategy,
        requires-human: requires-human,
        code-complexity: code-complexity,
        similarity-score: similarity-score,
        timestamp: stacks-block-height,
        approved-for-auto-merge: (not requires-human)
      }
    )
    
    (var-set resolution-counter resolution-id)
    (var-set total-resolutions (+ (var-get total-resolutions) u1))
    
    (if requires-human
      (var-set human-reviews-required (+ (var-get human-reviews-required) u1))
      (var-set successful-auto-merges (+ (var-get successful-auto-merges) u1))
    )
    
    (update-strategy-stats strategy confidence)
    (update-user-stats tx-sender)
    
    (ok resolution-id)
  )
)

;; Record the outcome of a resolution
(define-public (record-resolution-outcome
    (resolution-id uint)
    (was-successful bool)
    (actual-strategy uint)
    (feedback-score uint))
  (let
    (
      (resolution (unwrap! (map-get? resolution-scores { resolution-id: resolution-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get evaluator resolution)) err-unauthorized)
    (asserts! (<= feedback-score u100) err-invalid-score)
    
    (ok (map-set resolution-outcomes
      { resolution-id: resolution-id }
      {
        was-successful: was-successful,
        actual-strategy-used: actual-strategy,
        feedback-score: feedback-score,
        resolved-at: stacks-block-height
      }
    ))
  )
)

;; Update confidence threshold for auto-merge
(define-public (update-auto-merge-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (>= new-threshold u50) (<= new-threshold u100)) err-invalid-input)
    (ok (var-set min-auto-merge-confidence new-threshold))
  )
)

;; Register a resolution pattern
(define-public (register-resolution-pattern
    (pattern-id uint)
    (code-similarity uint)
    (intent-alignment uint)
    (success-rate uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= code-similarity u100) err-invalid-input)
    (asserts! (<= intent-alignment u100) err-invalid-input)
    (asserts! (<= success-rate u100) err-invalid-input)
    
    (match (map-get? resolution-patterns { pattern-id: pattern-id })
      existing
        (ok (map-set resolution-patterns
          { pattern-id: pattern-id }
          (merge existing { 
            success-rate: success-rate,
            sample-count: (+ (get sample-count existing) u1)
          })
        ))
      (ok (map-set resolution-patterns
        { pattern-id: pattern-id }
        {
          code-similarity: code-similarity,
          intent-alignment: intent-alignment,
          success-rate: success-rate,
          sample-count: u1
        }
      ))
    )
  )
)

;; Read-Only Functions

;; Get resolution score details
(define-read-only (get-resolution-score (resolution-id uint))
  (ok (map-get? resolution-scores { resolution-id: resolution-id }))
)

;; Get resolution outcome
(define-read-only (get-resolution-outcome (resolution-id uint))
  (ok (map-get? resolution-outcomes { resolution-id: resolution-id }))
)

;; Get strategy statistics
(define-read-only (get-strategy-stats (strategy uint))
  (ok (map-get? strategy-stats { strategy: strategy }))
)

;; Get total statistics
(define-read-only (get-total-stats)
  (ok {
    total-resolutions: (var-get total-resolutions),
    successful-auto-merges: (var-get successful-auto-merges),
    human-reviews-required: (var-get human-reviews-required),
    auto-merge-threshold: (var-get min-auto-merge-confidence)
  })
)

;; Get user resolution statistics
(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-resolution-stats { user: user }))
)

;; Get risk level name
(define-read-only (get-risk-level-name (risk-level uint))
  (ok
    (if (is-eq risk-level risk-minimal) "Minimal"
    (if (is-eq risk-level risk-low) "Low"
    (if (is-eq risk-level risk-moderate) "Moderate"
    (if (is-eq risk-level risk-high) "High"
    "Critical"
    ))))
  )
)

;; Get strategy name
(define-read-only (get-strategy-name (strategy uint))
  (ok
    (if (is-eq strategy strategy-auto-merge) "Auto Merge"
    (if (is-eq strategy strategy-suggest-left) "Suggest Left"
    (if (is-eq strategy strategy-suggest-right) "Suggest Right"
    (if (is-eq strategy strategy-manual-review) "Manual Review"
    "Combine Both"
    ))))
  )
)

;; Check if resolution can be auto-merged
(define-read-only (can-auto-merge (resolution-id uint))
  (match (map-get? resolution-scores { resolution-id: resolution-id })
    resolution (ok (get approved-for-auto-merge resolution))
    err-not-found
  )
)

;; Get pattern information
(define-read-only (get-pattern-info (pattern-id uint))
  (ok (map-get? resolution-patterns { pattern-id: pattern-id }))
)

;; Private Functions

;; Calculate confidence score based on multiple factors
(define-private (calculate-confidence-score
    (complexity uint)
    (similarity uint)
    (intent-compatible bool))
  (let
    (
      (complexity-factor (- u100 complexity))
      (base-score (/ (+ complexity-factor similarity) u2))
      (intent-bonus (if intent-compatible u15 u0))
    )
    (if (> (+ base-score intent-bonus) u100)
      u100
      (+ base-score intent-bonus)
    )
  )
)

;; Assess risk level based on confidence and complexity
(define-private (assess-risk-level (confidence uint) (complexity uint))
  (if (>= confidence confidence-very-high)
    risk-minimal
    (if (>= confidence confidence-high)
      risk-low
      (if (>= confidence confidence-medium)
        (if (> complexity u70) risk-high risk-moderate)
        (if (> complexity u60)
          risk-critical
          risk-high
        )
      )
    )
  )
)

;; Recommend resolution strategy
(define-private (recommend-strategy (confidence uint) (risk uint))
  (if (and (>= confidence confidence-very-high) (is-eq risk risk-minimal))
    strategy-auto-merge
    (if (>= confidence confidence-high)
      strategy-combine-both
      (if (>= risk risk-high)
        strategy-manual-review
        strategy-suggest-left
      )
    )
  )
)

;; Update strategy statistics
(define-private (update-strategy-stats (strategy uint) (confidence uint))
  (match (map-get? strategy-stats { strategy: strategy })
    existing
      (let
        (
          (new-total (+ (get total-attempts existing) u1))
          (new-avg (/ (+ (* (get average-confidence existing) (get total-attempts existing)) confidence) new-total))
        )
        (map-set strategy-stats
          { strategy: strategy }
          (merge existing {
            total-attempts: new-total,
            average-confidence: new-avg
          })
        )
      )
    (map-set strategy-stats
      { strategy: strategy }
      {
        total-attempts: u1,
        successful-attempts: u0,
        average-confidence: confidence
      }
    )
  )
)

;; Update user statistics
(define-private (update-user-stats (user principal))
  (match (map-get? user-resolution-stats { user: user })
    existing
      (map-set user-resolution-stats
        { user: user }
        (merge existing {
          total-submissions: (+ (get total-submissions existing) u1)
        })
      )
    (map-set user-resolution-stats
      { user: user }
      {
        total-submissions: u1,
        successful-resolutions: u0,
        average-confidence: u0
      }
    )
  )
)
