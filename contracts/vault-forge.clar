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