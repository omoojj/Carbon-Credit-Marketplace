;; EcoRewards - Decentralized Carbon Credit Marketplace

(define-trait green-certificate-trait
  (
    (transfer (uint principal principal) (response bool uint))
    (get-owner (uint) (response (optional principal) uint))
    (get-last-token-id () (response uint uint))
    (get-token-uri (uint) (response (optional (string-utf8 256)) uint))
  )
)

(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-BELOW-THRESHOLD (err u201))
(define-constant ERR-INVALID-ACTION (err u202))
(define-constant ERR-ALREADY-REDEEMED (err u203))
(define-constant ERR-INVALID-RECIPIENT (err u204))
(define-constant ERR-SYSTEM-PAUSED (err u205))
(define-constant ERR-TRANSFER-FAILED (err u206))
(define-constant ERR-INSUFFICIENT-CREDITS (err u207))
(define-constant ERR-INVALID-CERTIFICATE (err u208))
(define-constant ERR-NOT-FOUND (err u209))
(define-constant ERR-ZERO-AMOUNT (err u210))

(define-constant contract-owner tx-sender)
(define-constant certificate-uri "https://ecoRewards.green/certificate")
(define-constant redemption-multiplier u15)
(define-constant bonus-percent u12)
(define-constant blocks-per-week u1008)

(define-data-var min-offset-amount uint u500000)
(define-data-var total-carbon-offset uint u0)
(define-data-var active-offsetters uint u0)
(define-data-var system-paused bool false)
(define-data-var offset-counter uint u0)

(define-map offsetter-stats 
    principal 
    {
        total-offset: uint,
        offset-count: uint,
        last-offset-height: uint,
        bonus-redeemed: bool,
        weekly-streak: uint
    }
)

(define-map offset-ledger 
    uint 
    {
        offsetter: principal,
        amount: uint,
        block: uint,
        cert-id: uint,
        project-type: (optional (string-ascii 64))
    }
)

(define-fungible-token carbon-credit)

(define-private (is-owner)
    (is-eq tx-sender contract-owner)
)

(define-private (fetch-stats (user principal))
    (default-to 
        {
            total-offset: u0,
            offset-count: u0,
            last-offset-height: u0,
            bonus-redeemed: false,
            weekly-streak: u0
        }
        (map-get? offsetter-stats user)
    )
)

(define-private (refresh-stats (user principal) (amount uint))
    (let (
        (current (fetch-stats user))
        (new-count (+ (get offset-count current) u1))
        (new-total (+ (get total-offset current) amount))
        (streak (get weekly-streak current))
        (last-block (get last-offset-height current))
        (new-streak (if (< (- block-height last-block) blocks-per-week)
            (+ streak u1)
            u1))
    )
    (map-set offsetter-stats 
        user
        {
            total-offset: new-total,
            offset-count: new-count,
            last-offset-height: block-height,
            bonus-redeemed: (get bonus-redeemed current),
            weekly-streak: new-streak
        }
    ))
)

(define-public (offset-carbon (amount uint) (project (optional (string-ascii 64))))
    (begin
        (asserts! (not (var-get system-paused)) ERR-SYSTEM-PAUSED)
        (asserts! (> amount u0) ERR-ZERO-AMOUNT)
        (asserts! (>= amount (var-get min-offset-amount)) ERR-BELOW-THRESHOLD)
        
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        
        (var-set total-carbon-offset (+ (var-get total-carbon-offset) amount))
        (refresh-stats tx-sender amount)
        
        (try! (ft-mint? carbon-credit amount tx-sender))
        
        (map-set offset-ledger 
            (var-get offset-counter)
            {
                offsetter: tx-sender,
                amount: amount,
                block: block-height,
                cert-id: (var-get offset-counter),
                project-type: project
            }
        )
        
        (var-set offset-counter (+ (var-get offset-counter) u1))
        
        (if (is-eq (get offset-count (fetch-stats tx-sender)) u1)
            (var-set active-offsetters (+ (var-get active-offsetters) u1))
            true
        )
        
        (ok true)
    )
)

(define-public (claim-eco-bonus)
    (let (
        (stats (fetch-stats tx-sender))
    )
    (begin
        (asserts! (not (var-get system-paused)) ERR-SYSTEM-PAUSED)
        (asserts! (>= (get total-offset stats) 
            (* (var-get min-offset-amount) redemption-multiplier)) 
            ERR-INSUFFICIENT-CREDITS)
        (asserts! (not (get bonus-redeemed stats)) ERR-ALREADY-REDEEMED)
        
        (map-set offsetter-stats 
            tx-sender
            (merge stats { bonus-redeemed: true })
        )
        
        (try! (ft-mint? carbon-credit 
            (/ (get total-offset stats) bonus-percent) 
            tx-sender))
        
        (ok true)
    ))
)

(define-public (set-minimum-offset (new-min uint))
    (begin
        (asserts! (is-owner) ERR-NOT-AUTHORIZED)
        (asserts! (> new-min u0) ERR-ZERO-AMOUNT)
        (var-set min-offset-amount new-min)
        (ok true)
    )
)

(define-public (toggle-system)
    (begin
        (asserts! (is-owner) ERR-NOT-AUTHORIZED)
        (var-set system-paused (not (var-get system-paused)))
        (ok true)
    )
)

(define-public (withdraw-funds (amount uint))
    (begin
        (asserts! (is-owner) ERR-NOT-AUTHORIZED)
        (asserts! (> amount u0) ERR-ZERO-AMOUNT)
        (try! (as-contract (stx-transfer? amount tx-sender contract-owner)))
        (ok true)
    )
)

(define-read-only (get-offsetter-profile (user principal))
    (match (map-get? offsetter-stats user)
        data (ok data)
        ERR-NOT-FOUND
    )
)

(define-read-only (get-offset-record (id uint))
    (match (map-get? offset-ledger id)
        record (ok record)
        ERR-NOT-FOUND
    )
)

(define-read-only (get-platform-stats)
    (ok {
        total-offset: (var-get total-carbon-offset),
        active-users: (var-get active-offsetters),
        min-amount: (var-get min-offset-amount),
        is-paused: (var-get system-paused),
        offset-count: (var-get offset-counter)
    })
)