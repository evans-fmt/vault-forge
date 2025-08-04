;; VaultForge Protocol - Advanced DeFi Capital Optimization Platform
;;
;; Summary: 
;; A sophisticated decentralized finance protocol that transforms idle STX holdings
;; into productive capital through secure collateralized lending mechanisms.
;;
;; Description:
;; VaultForge revolutionizes capital efficiency by enabling users to unlock liquidity
;; from their STX assets without selling them. The protocol features dynamic risk
;; management, automated liquidation protection, and transparent fee structures.
;; Built with institutional-grade security and optimized for the Stacks ecosystem,
;; VaultForge empowers both retail and institutional users to maximize their capital
;; potential while maintaining full custody of their underlying assets.
;;
;; Key Features:
;; - Collateralized lending with flexible ratios
;; - Automated liquidation engine for risk mitigation  
;; - Dynamic interest calculation system
;; - Multi-tier governance and administrative controls
;; - Real-time position monitoring and analytics

;; PROTOCOL CONSTANTS

(define-constant CONTRACT-OWNER tx-sender)

;; Error Constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INSUFFICIENT-COLLATERAL (err u101))
(define-constant ERR-INVALID-AMOUNT (err u102))
(define-constant ERR-LOAN-NOT-FOUND (err u103))
(define-constant ERR-LOAN-ACTIVE (err u104))
(define-constant ERR-INSUFFICIENT-BALANCE (err u105))
(define-constant ERR-LIQUIDATION-FAILED (err u106))
(define-constant ERR-INVALID-PARAMETER (err u107))

;; Protocol Limits
(define-constant MAX-COLLATERAL-RATIO u500) ;; Maximum 500% collateralization
(define-constant MIN-COLLATERAL-RATIO u110) ;; Minimum 110% collateralization
(define-constant MAX-PROTOCOL-FEE u10) ;; Maximum 10% protocol fee

;; PROTOCOL VARIABLES

(define-data-var minimum-collateral-ratio uint u150) ;; Default 150% collateralization
(define-data-var liquidation-threshold uint u130) ;; Liquidation trigger at 130%
(define-data-var protocol-fee uint u1) ;; Default 1% protocol fee
(define-data-var total-deposits uint u0) ;; Total STX deposited as collateral
(define-data-var total-borrows uint u0) ;; Total STX borrowed from protocol

;; DATA STRUCTURES

;; Individual Loan Records
(define-map loans
  { loan-id: uint }
  {
    borrower: principal,
    collateral-amount: uint,
    borrowed-amount: uint,
    interest-rate: uint,
    start-height: uint,
    last-interest-update: uint,
    active: bool,
  }
)

;; User Position Aggregation
(define-map user-positions
  { user: principal }
  {
    total-collateral: uint,
    total-borrowed: uint,
    loan-count: uint,
  }
)

;; UTILITY FUNCTIONS

;; Calculate compound interest based on block height progression
(define-private (calculate-interest
    (principal uint)
    (rate uint)
    (blocks uint)
  )
  (let (
      (interest-per-block (/ (* principal rate) u10000))
      (total-interest (* interest-per-block blocks))
    )
    total-interest
  )
)

;; Determine collateralization ratio for risk assessment
(define-private (get-collateral-ratio
    (collateral uint)
    (debt uint)
  )
  (if (is-eq debt u0)
    u0
    (/ (* collateral u100) debt)
  )
)

;; Update user position with delta changes
(define-private (update-user-position
    (user principal)
    (collateral-delta uint)
    (is-collateral-increase bool)
    (borrow-delta uint)
    (is-borrow-increase bool)
  )
  (let (
      (current-position (default-to {
        total-collateral: u0,
        total-borrowed: u0,
        loan-count: u0,
      }
        (map-get? user-positions { user: user })
      ))
      (new-collateral (if is-collateral-increase
        (+ (get total-collateral current-position) collateral-delta)
        (- (get total-collateral current-position) collateral-delta)
      ))
      (new-borrowed (if is-borrow-increase
        (+ (get total-borrowed current-position) borrow-delta)
        (- (get total-borrowed current-position) borrow-delta)
      ))
    )
    (map-set user-positions { user: user } {
      total-collateral: new-collateral,
      total-borrowed: new-borrowed,
      loan-count: (get loan-count current-position),
    })
  )
)

;; CORE FUNCTIONS

;; Deposit STX as collateral to unlock borrowing capacity
(define-public (deposit)
  (let ((amount (stx-get-balance tx-sender)))
    (if (> amount u0)
      (begin
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (var-set total-deposits (+ (var-get total-deposits) amount))
        (update-user-position tx-sender amount true u0 true)
        (ok amount)
      )
      ERR-INVALID-AMOUNT
    )
  )
)

;; Borrow STX against deposited collateral
(define-public (borrow (amount uint))
  (let (
      (user-pos (default-to {
        total-collateral: u0,
        total-borrowed: u0,
        loan-count: u0,
      }
        (map-get? user-positions { user: tx-sender })
      ))
      (collateral (get total-collateral user-pos))
      (current-borrowed (get total-borrowed user-pos))
    )
    (if (and
        (> amount u0)
        (>= (get-collateral-ratio collateral (+ current-borrowed amount))
          (var-get minimum-collateral-ratio)
        )
      )
      (begin
        (try! (as-contract (stx-transfer? amount (as-contract tx-sender) tx-sender)))
        (var-set total-borrows (+ (var-get total-borrows) amount))
        (update-user-position tx-sender u0 true amount true)
        (ok amount)
      )
      ERR-INSUFFICIENT-COLLATERAL
    )
  )
)

;; Repay borrowed STX to reduce debt obligation
(define-public (repay (amount uint))
  (let (
      (user-pos (default-to {
        total-collateral: u0,
        total-borrowed: u0,
        loan-count: u0,
      }
        (map-get? user-positions { user: tx-sender })
      ))
      (current-borrowed (get total-borrowed user-pos))
    )
    (if (<= amount current-borrowed)
      (begin
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (var-set total-borrows (- (var-get total-borrows) amount))
        (update-user-position tx-sender u0 true amount false)
        (ok amount)
      )
      ERR-INVALID-AMOUNT
    )
  )
)

;; Withdraw collateral while maintaining healthy collateralization
(define-public (withdraw (amount uint))
  (let (
      (user-pos (default-to {
        total-collateral: u0,
        total-borrowed: u0,
        loan-count: u0,
      }
        (map-get? user-positions { user: tx-sender })
      ))
      (collateral (get total-collateral user-pos))
      (borrowed (get total-borrowed user-pos))
    )
    (if (and
        (<= amount collateral)
        (>= (get-collateral-ratio (- collateral amount) borrowed)
          (var-get minimum-collateral-ratio)
        )
      )
      (begin
        (try! (as-contract (stx-transfer? amount (as-contract tx-sender) tx-sender)))
        (var-set total-deposits (- (var-get total-deposits) amount))
        (update-user-position tx-sender amount false u0 true)
        (ok amount)
      )
      ERR-INSUFFICIENT-COLLATERAL
    )
  )
)

;; LIQUIDATION ENGINE

;; Liquidate under-collateralized positions to protect protocol solvency
(define-public (liquidate (user principal))
  (let (
      (user-pos (unwrap! (map-get? user-positions { user: user }) ERR-LOAN-NOT-FOUND))
      (collateral (get total-collateral user-pos))
      (borrowed (get total-borrowed user-pos))
      (ratio (get-collateral-ratio collateral borrowed))
    )
    (asserts! (not (is-eq user tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (> borrowed u0) ERR-INVALID-AMOUNT)
    (if (< ratio (var-get liquidation-threshold))
      (begin
        ;; Transfer collateral to liquidator
        (try! (as-contract (stx-transfer? collateral (as-contract tx-sender) tx-sender)))
        ;; Clear liquidated position
        (map-delete user-positions { user: user })
        (var-set total-deposits (- (var-get total-deposits) collateral))
        (var-set total-borrows (- (var-get total-borrows) borrowed))
        (ok true)
      )
      ERR-LIQUIDATION-FAILED
    )
  )
)

;; ANALYTICS & QUERIES

;; Retrieve comprehensive user position data
(define-read-only (get-user-position (user principal))
  (default-to {
    total-collateral: u0,
    total-borrowed: u0,
    loan-count: u0,
  }
    (map-get? user-positions { user: user })
  )
)

;; Get real-time protocol statistics and parameters
(define-read-only (get-protocol-stats)
  {
    total-deposits: (var-get total-deposits),
    total-borrows: (var-get total-borrows),
    minimum-collateral-ratio: (var-get minimum-collateral-ratio),
    liquidation-threshold: (var-get liquidation-threshold),
    protocol-fee: (var-get protocol-fee),
  }
)

;; GOVERNANCE FUNCTIONS

;; Adjust minimum collateralization requirements
(define-public (set-minimum-collateral-ratio (new-ratio uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts!
      (and
        (>= new-ratio MIN-COLLATERAL-RATIO)
        (<= new-ratio MAX-COLLATERAL-RATIO)
      )
      ERR-INVALID-PARAMETER
    )
    (var-set minimum-collateral-ratio new-ratio)
    (ok true)
  )
)

;; Configure liquidation trigger threshold
(define-public (set-liquidation-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts!
      (and
        (>= new-threshold MIN-COLLATERAL-RATIO)
        (<= new-threshold (var-get minimum-collateral-ratio))
      )
      ERR-INVALID-PARAMETER
    )
    (var-set liquidation-threshold new-threshold)
    (ok true)
  )
)

;; Update protocol fee structure
(define-public (set-protocol-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (<= new-fee MAX-PROTOCOL-FEE) ERR-INVALID-PARAMETER)
    (var-set protocol-fee new-fee)
    (ok true)
  )
)
