(define-constant err-unauthorized (err u300))
(define-constant err-not-found (err u301))
(define-constant err-already-flagged (err u302))
(define-constant err-invalid-target (err u303))
(define-constant err-already-investigated (err u304))

(define-data-var flag-id-nonce uint u0)
(define-data-var critical-threshold uint u5)

(define-map anomaly-flags
    { flag-id: uint }
    {
        target-type: (string-ascii 10),
        target-id: uint,
        severity: (string-ascii 20),
        description: (string-ascii 500),
        evidence-hash: (string-ascii 64),
        flagger: principal,
        created-at: uint,
        investigation-score: uint,
        status: (string-ascii 20)
    }
)

(define-map flag-investigations
    { flag-id: uint, investigator: principal }
    { supports: bool, findings: (string-ascii 300), timestamp: uint }
)

(define-map target-flag-count
    { target-type: (string-ascii 10), target-id: uint }
    { count: uint, critical: bool }
)

(define-public (submit-flag 
    (target-type (string-ascii 10))
    (target-id uint)
    (severity (string-ascii 20))
    (description (string-ascii 500))
    (evidence-hash (string-ascii 64)))
    (let
        (
            (flag-id (+ (var-get flag-id-nonce) u1))
            (current-height stacks-block-height)
        )
        (asserts! 
            (contract-call? .Transparent-Municipal-Budget-Audit-Layer is-registered-verifier tx-sender)
            err-unauthorized)
        (map-set anomaly-flags
            { flag-id: flag-id }
            {
                target-type: target-type,
                target-id: target-id,
                severity: severity,
                description: description,
                evidence-hash: evidence-hash,
                flagger: tx-sender,
                created-at: current-height,
                investigation-score: u0,
                status: "open"
            }
        )
        (let
            (
                (current-count (default-to { count: u0, critical: false } 
                    (map-get? target-flag-count { target-type: target-type, target-id: target-id })))
            )
            (map-set target-flag-count
                { target-type: target-type, target-id: target-id }
                { count: (+ (get count current-count) u1), critical: (get critical current-count) }
            )
        )
        (var-set flag-id-nonce flag-id)
        (ok flag-id)
    )
)

(define-public (investigate-flag (flag-id uint) (supports bool) (findings (string-ascii 300)))
    (let
        (
            (flag (unwrap! (map-get? anomaly-flags { flag-id: flag-id }) err-not-found))
            (current-height stacks-block-height)
        )
        (asserts! 
            (contract-call? .Transparent-Municipal-Budget-Audit-Layer is-registered-verifier tx-sender)
            err-unauthorized)
        (asserts! 
            (is-none (map-get? flag-investigations { flag-id: flag-id, investigator: tx-sender }))
            err-already-investigated)
        (map-set flag-investigations
            { flag-id: flag-id, investigator: tx-sender }
            { supports: supports, findings: findings, timestamp: current-height }
        )
        (let
            (
                (new-score (if supports (+ (get investigation-score flag) u1) (get investigation-score flag)))
                (new-status (if (>= new-score (var-get critical-threshold)) "critical" (get status flag)))
            )
            (map-set anomaly-flags
                { flag-id: flag-id }
                (merge flag { investigation-score: new-score, status: new-status })
            )
            (if (is-eq new-status "critical")
                (map-set target-flag-count
                    { target-type: (get target-type flag), target-id: (get target-id flag) }
                    (merge 
                        (default-to { count: u1, critical: false } 
                            (map-get? target-flag-count { target-type: (get target-type flag), target-id: (get target-id flag) }))
                        { critical: true }
                    )
                )
                true
            )
        )
        (ok true)
    )
)

(define-read-only (get-flag (flag-id uint))
    (map-get? anomaly-flags { flag-id: flag-id })
)

(define-read-only (get-investigation (flag-id uint) (investigator principal))
    (map-get? flag-investigations { flag-id: flag-id, investigator: investigator })
)

(define-read-only (get-target-flags (target-type (string-ascii 10)) (target-id uint))
    (map-get? target-flag-count { target-type: target-type, target-id: target-id })
)

(define-read-only (is-target-flagged (target-type (string-ascii 10)) (target-id uint))
    (match (map-get? target-flag-count { target-type: target-type, target-id: target-id })
        target-info (get critical target-info)
        false
    )
)

(define-read-only (get-flag-stats)
    {
        total-flags: (var-get flag-id-nonce),
        critical-threshold: (var-get critical-threshold)
    }
)
