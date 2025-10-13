(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-already-signed (err u203))
(define-constant err-invalid-params (err u204))
(define-constant err-not-enough-signatures (err u205))

(define-data-var amendment-id-nonce uint u0)
(define-data-var signature-threshold uint u2)

(define-map budget-amendments
    { amendment-id: uint }
    {
        proposal-id: uint,
        amendment-type: (string-ascii 20),
        new-amount: (optional uint),
        new-category: (optional (string-ascii 50)),
        justification: (string-ascii 300),
        proposer: principal,
        created-at: uint,
        executed: bool,
        signature-count: uint
    }
)

(define-map amendment-signatures
    { amendment-id: uint, official: principal }
    { signed-at: uint, approved: bool }
)

(define-public (propose-amendment 
    (proposal-id uint) 
    (amendment-type (string-ascii 20))
    (new-amount (optional uint))
    (new-category (optional (string-ascii 50)))
    (justification (string-ascii 300)))
    (let
        (
            (amendment-id (+ (var-get amendment-id-nonce) u1))
            (current-height stacks-block-height)
        )
        (asserts! 
            (contract-call? .Transparent-Municipal-Budget-Audit-Layer is-authorized-official tx-sender) 
            err-unauthorized)
        (map-set budget-amendments
            { amendment-id: amendment-id }
            {
                proposal-id: proposal-id,
                amendment-type: amendment-type,
                new-amount: new-amount,
                new-category: new-category,
                justification: justification,
                proposer: tx-sender,
                created-at: current-height,
                executed: false,
                signature-count: u0
            }
        )
        (var-set amendment-id-nonce amendment-id)
        (ok amendment-id)
    )
)

(define-public (sign-amendment (amendment-id uint) (approved bool))
    (let
        (
            (amendment (unwrap! (map-get? budget-amendments { amendment-id: amendment-id }) err-not-found))
            (current-height stacks-block-height)
        )
        (asserts! 
            (contract-call? .Transparent-Municipal-Budget-Audit-Layer is-authorized-official tx-sender) 
            err-unauthorized)
        (asserts! 
            (is-none (map-get? amendment-signatures { amendment-id: amendment-id, official: tx-sender })) 
            err-already-signed)
        (map-set amendment-signatures
            { amendment-id: amendment-id, official: tx-sender }
            { signed-at: current-height, approved: approved }
        )
        (map-set budget-amendments
            { amendment-id: amendment-id }
            (merge amendment { 
                signature-count: (if approved (+ (get signature-count amendment) u1) (get signature-count amendment))
            })
        )
        (ok true)
    )
)

(define-read-only (get-amendment (amendment-id uint))
    (map-get? budget-amendments { amendment-id: amendment-id })
)

(define-read-only (get-signature (amendment-id uint) (official principal))
    (map-get? amendment-signatures { amendment-id: amendment-id, official: official })
)

(define-read-only (can-execute-amendment (amendment-id uint))
    (match (map-get? budget-amendments { amendment-id: amendment-id })
        amendment (and 
            (>= (get signature-count amendment) (var-get signature-threshold))
            (not (get executed amendment)))
        false
    )
)
