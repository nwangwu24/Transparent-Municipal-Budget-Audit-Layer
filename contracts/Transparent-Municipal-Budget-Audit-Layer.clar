(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-already-verified (err u105))

(define-data-var budget-id-nonce uint u0)
(define-data-var spending-id-nonce uint u0)

(define-map authorized-officials principal bool)
(define-map citizen-verifiers principal uint)

(define-map budget-proposals
    { proposal-id: uint }
    {
        title: (string-ascii 100),
        description: (string-ascii 500),
        amount: uint,
        category: (string-ascii 50),
        official: principal,
        created-at: uint,
        status: (string-ascii 20),
        citizen-votes: uint,
        verification-count: uint
    }
)

(define-map spending-records
    { spending-id: uint }
    {
        proposal-id: uint,
        description: (string-ascii 300),
        amount-spent: uint,
        recipient: (string-ascii 100),
        proof-hash: (string-ascii 64),
        official: principal,
        timestamp: uint,
        verified: bool,
        verification-score: uint
    }
)

(define-map proposal-verifications
    { proposal-id: uint, verifier: principal }
    { vote: bool, timestamp: uint }
)

(define-map spending-verifications
    { spending-id: uint, verifier: principal }
    { verified: bool, timestamp: uint, notes: (string-ascii 200) }
)

(define-public (add-authorized-official (official principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-officials official true))
    )
)

(define-public (register-as-verifier)
    (ok (map-set citizen-verifiers tx-sender u0))
)

(define-public (create-budget-proposal (title (string-ascii 100)) (description (string-ascii 500)) (amount uint) (category (string-ascii 50)))
    (let
        (
            (proposal-id (+ (var-get budget-id-nonce) u1))
            (current-height stacks-block-height)
        )
        (asserts! (default-to false (map-get? authorized-officials tx-sender)) err-unauthorized)
        (asserts! (> amount u0) err-invalid-amount)
        (map-set budget-proposals
            { proposal-id: proposal-id }
            {
                title: title,
                description: description,
                amount: amount,
                category: category,
                official: tx-sender,
                created-at: current-height,
                status: "pending",
                citizen-votes: u0,
                verification-count: u0
            }
        )
        (var-set budget-id-nonce proposal-id)
        (ok proposal-id)
    )
)

(define-public (vote-on-proposal (proposal-id uint) (support bool))
    (let
        (
            (proposal (unwrap! (map-get? budget-proposals { proposal-id: proposal-id }) err-not-found))
            (current-height stacks-block-height)
        )
        (asserts! (is-some (map-get? citizen-verifiers tx-sender)) err-unauthorized)
        (asserts! (is-none (map-get? proposal-verifications { proposal-id: proposal-id, verifier: tx-sender })) err-already-verified)
        (map-set proposal-verifications
            { proposal-id: proposal-id, verifier: tx-sender }
            { vote: support, timestamp: current-height }
        )
        (map-set budget-proposals
            { proposal-id: proposal-id }
            (merge proposal { 
                citizen-votes: (if support (+ (get citizen-votes proposal) u1) (get citizen-votes proposal)),
                verification-count: (+ (get verification-count proposal) u1)
            })
        )
        (ok true)
    )
)

(define-public (record-spending (proposal-id uint) (description (string-ascii 300)) (amount-spent uint) (recipient (string-ascii 100)) (proof-hash (string-ascii 64)))
    (let
        (
            (spending-id (+ (var-get spending-id-nonce) u1))
            (current-height stacks-block-height)
            (proposal (unwrap! (map-get? budget-proposals { proposal-id: proposal-id }) err-not-found))
        )
        (asserts! (default-to false (map-get? authorized-officials tx-sender)) err-unauthorized)
        (asserts! (> amount-spent u0) err-invalid-amount)
        (asserts! (<= amount-spent (get amount proposal)) err-invalid-amount)
        (map-set spending-records
            { spending-id: spending-id }
            {
                proposal-id: proposal-id,
                description: description,
                amount-spent: amount-spent,
                recipient: recipient,
                proof-hash: proof-hash,
                official: tx-sender,
                timestamp: current-height,
                verified: false,
                verification-score: u0
            }
        )
        (var-set spending-id-nonce spending-id)
        (ok spending-id)
    )
)

(define-public (verify-spending (spending-id uint) (verified bool) (notes (string-ascii 200)))
    (let
        (
            (spending (unwrap! (map-get? spending-records { spending-id: spending-id }) err-not-found))
            (current-height stacks-block-height)
        )
        (asserts! (is-some (map-get? citizen-verifiers tx-sender)) err-unauthorized)
        (asserts! (is-none (map-get? spending-verifications { spending-id: spending-id, verifier: tx-sender })) err-already-verified)
        (map-set spending-verifications
            { spending-id: spending-id, verifier: tx-sender }
            { verified: verified, timestamp: current-height, notes: notes }
        )
        (map-set spending-records
            { spending-id: spending-id }
            (merge spending { 
                verification-score: (if verified (+ (get verification-score spending) u1) (get verification-score spending)),
                verified: (>= (if verified (+ (get verification-score spending) u1) (get verification-score spending)) u3)
            })
        )
        (ok true)
    )
)

(define-read-only (get-budget-proposal (proposal-id uint))
    (map-get? budget-proposals { proposal-id: proposal-id })
)

(define-read-only (get-spending-record (spending-id uint))
    (map-get? spending-records { spending-id: spending-id })
)

(define-read-only (get-proposal-verification (proposal-id uint) (verifier principal))
    (map-get? proposal-verifications { proposal-id: proposal-id, verifier: verifier })
)

(define-read-only (get-spending-verification (spending-id uint) (verifier principal))
    (map-get? spending-verifications { spending-id: spending-id, verifier: verifier })
)

(define-read-only (is-authorized-official (official principal))
    (default-to false (map-get? authorized-officials official))
)

(define-read-only (is-registered-verifier (verifier principal))
    (is-some (map-get? citizen-verifiers verifier))
)

(define-read-only (get-contract-info)
    {
        budget-proposals-count: (var-get budget-id-nonce),
        spending-records-count: (var-get spending-id-nonce),
        contract-owner: contract-owner
    }
)
