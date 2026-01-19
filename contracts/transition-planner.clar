
;; title: transition-planner
;; version: 1.0
;; summary: Farm Transition Planning Platform
;; description: Manages succession planning, asset transfers, and knowledge transition for farms

;; constants
(define-constant ERR-NOT-AUTHORIZED u100)
(define-constant ERR-NOT-FOUND u101)
(define-constant ERR-INVALID-STATUS u102)

;; data vars
(define-data-var plan-counter uint u0)
(define-data-var total-farms-planning uint u0)

;; data maps
(define-map transition-plans
  { plan-id: uint }
  { farm-owner: principal,
    successor: principal,
    plan-status: (string-ascii 20),
    created-date: uint,
    target-completion: uint
  }
)

(define-map asset-transfers
  { transfer-id: uint }
  { plan-id: uint,
    asset-type: (string-ascii 50),
    asset-value: uint,
    transfer-status: (string-ascii 20)
  }
)

(define-map knowledge-milestones
  { milestone-id: uint }
  { plan-id: uint,
    topic: (string-ascii 100),
    completion-date: uint,
    certified: bool
  }
)

;; public functions
(define-public (create-transition-plan (successor principal) (target-weeks uint))
  (let ((plan-id (var-get plan-counter)))
    (begin
      (map-set transition-plans
        { plan-id: plan-id }
        { farm-owner: tx-sender,
          successor: successor,
          plan-status: "active",
          created-date: u0,
          target-completion: target-weeks
        }
      )
      (var-set plan-counter (+ plan-id u1))
      (var-set total-farms-planning (+ (var-get total-farms-planning) u1))
      (ok plan-id)
    )
  )
)

(define-public (register-asset-transfer (plan-id uint) (asset-type (string-ascii 50)) (value uint))
  (let ((plan (map-get? transition-plans { plan-id: plan-id }))
        (transfer-id (var-get plan-counter)))
    (if (is-some plan)
      (begin
        (map-set asset-transfers
          { transfer-id: transfer-id }
          { plan-id: plan-id,
            asset-type: asset-type,
            asset-value: value,
            transfer-status: "pending"
          }
        )
        (ok transfer-id)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (complete-knowledge-milestone (plan-id uint) (topic (string-ascii 100)))
  (let ((plan (map-get? transition-plans { plan-id: plan-id }))
        (milestone-id (var-get plan-counter)))
    (if (is-some plan)
      (begin
        (map-set knowledge-milestones
          { milestone-id: milestone-id }
          { plan-id: plan-id,
            topic: topic,
            completion-date: u0,
            certified: true
          }
        )
        (ok milestone-id)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (update-plan-status (plan-id uint) (new-status (string-ascii 20)))
  (let ((plan (map-get? transition-plans { plan-id: plan-id })))
    (if (is-some plan)
      (let ((current (unwrap-panic plan)))
        (begin
          (map-set transition-plans
            { plan-id: plan-id }
            (merge current { plan-status: new-status })
          )
          (ok true)
        )
      )
      (err ERR-NOT-FOUND)
    )
  )
)

;; read only functions
(define-read-only (get-transition-plan (plan-id uint))
  (map-get? transition-plans { plan-id: plan-id })
)

(define-read-only (get-asset-transfer (transfer-id uint))
  (map-get? asset-transfers { transfer-id: transfer-id })
)

(define-read-only (get-milestone (milestone-id uint))
  (map-get? knowledge-milestones { milestone-id: milestone-id })
)

(define-read-only (get-total-plans-active)
  (var-get total-farms-planning)
)

