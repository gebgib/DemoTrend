;; title: DemoTrend
;; version: 1.0.0
;; summary: Consumer behavior oracle for demographic spending pattern derivatives
;; description: Next-generation consumer behavior oracle minting derivatives tied to
;;              emerging demographic spending patterns, digital-native preferences,
;;              and youth market momentum indicators.

;; traits
;;

;; token definitions
(define-fungible-token trend-token)
(define-non-fungible-token trend-derivative uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-indicator (err u102))
(define-constant err-indicator-exists (err u103))
(define-constant err-indicator-not-found (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-derivative-not-found (err u106))
(define-constant err-invalid-amount (err u107))
(define-constant err-oracle-not-set (err u108))
(define-constant err-already-claimed (err u109))

;; Demographic categories
(define-constant demographic-gen-z u1)
(define-constant demographic-millennial u2)
(define-constant demographic-gen-x u3)
(define-constant demographic-digital-native u4)

;; Spending categories
(define-constant category-tech u1)
(define-constant category-fashion u2)
(define-constant category-entertainment u3)
(define-constant category-sustainability u4)
(define-constant category-wellness u5)

;; data vars
(define-data-var derivative-nonce uint u0)
(define-data-var total-indicators uint u0)
(define-data-var oracle-address (optional principal) none)
(define-data-var mint-price uint u1000000) ;; 1 STX in microSTX
(define-data-var protocol-paused bool false)

;; data maps

;; Momentum indicators: track spending patterns by demographic + category
(define-map momentum-indicators
  { indicator-id: uint }
  {
    demographic: uint,
    category: uint,
    momentum-score: int,
    volume: uint,
    last-updated: uint,
    active: bool
  }
)

;; Indicator lookup by demographic and category
(define-map indicator-by-segment
  { demographic: uint, category: uint }
  { indicator-id: uint }
)

;; Derivative tokens: NFTs representing positions on trend indicators
(define-map derivatives
  { derivative-id: uint }
  {
    indicator-id: uint,
    position-type: (string-ascii 5), ;; "long" or "short"
    entry-score: int,
    entry-volume: uint,
    minted-at: uint,
    owner: principal
  }
)

;; User trend token balances tracking for rewards
(define-map user-staked-balance
  { user: principal }
  { amount: uint, staked-at: uint }
)

;; Oracle data submissions
(define-map oracle-submissions
  { indicator-id: uint, block: uint }
  { momentum-score: int, volume: uint, submitted-by: principal }
)

;; Authorized oracle reporters
(define-map authorized-oracles
  { oracle: principal }
  { authorized: bool, added-at: uint }
)

;; public functions

;; Initialize oracle address (owner only, one-time setup)
(define-public (set-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set oracle-address (some oracle))
    (map-set authorized-oracles { oracle: oracle } { authorized: true, added-at: stacks-block-height })
    (ok true)
  )
)

;; Add additional authorized oracle reporter
(define-public (add-oracle-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-oracles { oracle: reporter } { authorized: true, added-at: stacks-block-height })
    (ok true)
  )
)

;; Remove oracle reporter authorization
(define-public (remove-oracle-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-oracles { oracle: reporter } { authorized: false, added-at: u0 })
    (ok true)
  )
)

;; Create a new momentum indicator for a demographic-category pair
(define-public (create-indicator (demographic uint) (category uint))
  (let
    (
      (new-id (+ (var-get total-indicators) u1))
      (existing (map-get? indicator-by-segment { demographic: demographic, category: category }))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none existing) err-indicator-exists)
    (asserts! (and (>= demographic u1) (<= demographic u4)) err-invalid-indicator)
    (asserts! (and (>= category u1) (<= category u5)) err-invalid-indicator)

    (map-set momentum-indicators
      { indicator-id: new-id }
      {
        demographic: demographic,
        category: category,
        momentum-score: 0,
        volume: u0,
        last-updated: stacks-block-height,
        active: true
      }
    )
    (map-set indicator-by-segment
      { demographic: demographic, category: category }
      { indicator-id: new-id }
    )
    (var-set total-indicators new-id)
    (ok new-id)
  )
)

;; Oracle submits momentum data for an indicator
(define-public (submit-momentum-data (indicator-id uint) (momentum-score int) (volume uint))
  (let
    (
      (oracle-auth (map-get? authorized-oracles { oracle: tx-sender }))
      (indicator (map-get? momentum-indicators { indicator-id: indicator-id }))
    )
    (asserts! (is-some oracle-auth) err-not-authorized)
    (asserts! (get authorized (unwrap-panic oracle-auth)) err-not-authorized)
    (asserts! (is-some indicator) err-indicator-not-found)

    (let ((ind (unwrap-panic indicator)))
      (asserts! (get active ind) err-indicator-not-found)

      ;; Update the indicator with new momentum data
      (map-set momentum-indicators
        { indicator-id: indicator-id }
        {
          demographic: (get demographic ind),
          category: (get category ind),
          momentum-score: momentum-score,
          volume: volume,
          last-updated: stacks-block-height,
          active: true
        }
      )

      ;; Record the oracle submission
      (map-set oracle-submissions
        { indicator-id: indicator-id, block: stacks-block-height }
        { momentum-score: momentum-score, volume: volume, submitted-by: tx-sender }
      )

      (ok true)
    )
  )
)

;; Mint a derivative NFT based on a momentum indicator position
(define-public (mint-derivative (indicator-id uint) (position-type (string-ascii 5)))
  (let
    (
      (indicator (map-get? momentum-indicators { indicator-id: indicator-id }))
      (new-derivative-id (+ (var-get derivative-nonce) u1))
      (price (var-get mint-price))
    )
    (asserts! (not (var-get protocol-paused)) err-not-authorized)
    (asserts! (is-some indicator) err-indicator-not-found)
    (asserts! (or (is-eq position-type "long") (is-eq position-type "short")) err-invalid-indicator)

    (let ((ind (unwrap-panic indicator)))
      (asserts! (get active ind) err-indicator-not-found)

      ;; Transfer STX payment to contract
      (try! (stx-transfer? price tx-sender (as-contract tx-sender)))

      ;; Mint the derivative NFT
      (try! (nft-mint? trend-derivative new-derivative-id tx-sender))

      ;; Store derivative data
      (map-set derivatives
        { derivative-id: new-derivative-id }
        {
          indicator-id: indicator-id,
          position-type: position-type,
          entry-score: (get momentum-score ind),
          entry-volume: (get volume ind),
          minted-at: stacks-block-height,
          owner: tx-sender
        }
      )

      ;; Mint trend tokens as reward (10 tokens per derivative)
      (try! (ft-mint? trend-token u10000000 tx-sender))

      (var-set derivative-nonce new-derivative-id)
      (ok new-derivative-id)
    )
  )
)

;; Transfer a derivative NFT
(define-public (transfer-derivative (derivative-id uint) (recipient principal))
  (let
    (
      (derivative (map-get? derivatives { derivative-id: derivative-id }))
    )
    (asserts! (is-some derivative) err-derivative-not-found)
    (let ((deriv (unwrap-panic derivative)))
      (asserts! (is-eq (get owner deriv) tx-sender) err-not-authorized)

      ;; Transfer the NFT
      (try! (nft-transfer? trend-derivative derivative-id tx-sender recipient))

      ;; Update ownership in derivatives map
      (map-set derivatives
        { derivative-id: derivative-id }
        (merge deriv { owner: recipient })
      )

      (ok true)
    )
  )
)

;; Stake trend tokens
(define-public (stake-tokens (amount uint))
  (let
    (
      (current-stake (default-to { amount: u0, staked-at: u0 }
                       (map-get? user-staked-balance { user: tx-sender })))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-transfer? trend-token amount tx-sender (as-contract tx-sender)))

    (map-set user-staked-balance
      { user: tx-sender }
      {
        amount: (+ (get amount current-stake) amount),
        staked-at: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Unstake trend tokens
(define-public (unstake-tokens (amount uint))
  (let
    (
      (current-stake (map-get? user-staked-balance { user: tx-sender }))
    )
    (asserts! (is-some current-stake) err-insufficient-balance)
    (let ((stake (unwrap-panic current-stake)))
      (asserts! (>= (get amount stake) amount) err-insufficient-balance)

      (try! (as-contract (ft-transfer? trend-token amount tx-sender tx-sender)))

      (map-set user-staked-balance
        { user: tx-sender }
        {
          amount: (- (get amount stake) amount),
          staked-at: (get staked-at stake)
        }
      )
      (ok true)
    )
  )
)

;; Burn a derivative to reclaim value
(define-public (burn-derivative (derivative-id uint))
  (let
    (
      (derivative (map-get? derivatives { derivative-id: derivative-id }))
    )
    (asserts! (is-some derivative) err-derivative-not-found)
    (let
      (
        (deriv (unwrap-panic derivative))
        (indicator (unwrap! (map-get? momentum-indicators { indicator-id: (get indicator-id deriv) }) err-indicator-not-found))
        (score-diff (- (get momentum-score indicator) (get entry-score deriv)))
        (is-profitable (if (is-eq (get position-type deriv) "long")
                         (> score-diff 0)
                         (< score-diff 0)))
      )
      (asserts! (is-eq (get owner deriv) tx-sender) err-not-authorized)

      ;; Burn the NFT
      (try! (nft-burn? trend-derivative derivative-id tx-sender))

      ;; Return base value plus bonus if profitable
      (let ((return-amount (if is-profitable
                             (var-get mint-price)
                             (/ (var-get mint-price) u2))))
        (try! (as-contract (stx-transfer? return-amount tx-sender tx-sender)))
      )

      ;; Remove from derivatives map
      (map-delete derivatives { derivative-id: derivative-id })

      (ok true)
    )
  )
)

;; Admin: Update mint price
(define-public (set-mint-price (new-price uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-price u0) err-invalid-amount)
    (var-set mint-price new-price)
    (ok true)
  )
)

;; Admin: Pause/unpause protocol
(define-public (set-protocol-paused (paused bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set protocol-paused paused)
    (ok true)
  )
)

;; Admin: Deactivate an indicator
(define-public (deactivate-indicator (indicator-id uint))
  (let
    (
      (indicator (map-get? momentum-indicators { indicator-id: indicator-id }))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some indicator) err-indicator-not-found)

    (let ((ind (unwrap-panic indicator)))
      (map-set momentum-indicators
        { indicator-id: indicator-id }
        (merge ind { active: false })
      )
      (ok true)
    )
  )
)

;; read only functions

;; Get indicator data
(define-read-only (get-indicator (indicator-id uint))
  (map-get? momentum-indicators { indicator-id: indicator-id })
)

;; Get indicator by demographic and category
(define-read-only (get-indicator-by-segment (demographic uint) (category uint))
  (match (map-get? indicator-by-segment { demographic: demographic, category: category })
    segment-data (map-get? momentum-indicators { indicator-id: (get indicator-id segment-data) })
    none
  )
)

;; Get derivative data
(define-read-only (get-derivative (derivative-id uint))
  (map-get? derivatives { derivative-id: derivative-id })
)

;; Get user staked balance
(define-read-only (get-staked-balance (user principal))
  (map-get? user-staked-balance { user: user })
)

;; Get total indicators count
(define-read-only (get-total-indicators)
  (var-get total-indicators)
)

;; Get total derivatives minted
(define-read-only (get-total-derivatives)
  (var-get derivative-nonce)
)

;; Get current mint price
(define-read-only (get-mint-price)
  (var-get mint-price)
)

;; Check if protocol is paused
(define-read-only (is-paused)
  (var-get protocol-paused)
)

;; Get oracle submission for a specific block
(define-read-only (get-oracle-submission (indicator-id uint) (block uint))
  (map-get? oracle-submissions { indicator-id: indicator-id, block: block })
)

;; Check if principal is authorized oracle
(define-read-only (is-authorized-oracle (oracle principal))
  (match (map-get? authorized-oracles { oracle: oracle })
    auth-data (get authorized auth-data)
    false
  )
)

;; Get trend token balance
(define-read-only (get-trend-balance (account principal))
  (ft-get-balance trend-token account)
)

;; Get derivative owner
(define-read-only (get-derivative-owner (derivative-id uint))
  (nft-get-owner? trend-derivative derivative-id)
)

;; Calculate derivative current value estimate
(define-read-only (estimate-derivative-value (derivative-id uint))
  (match (map-get? derivatives { derivative-id: derivative-id })
    deriv
      (match (map-get? momentum-indicators { indicator-id: (get indicator-id deriv) })
        indicator
          (let
            (
              (score-diff (- (get momentum-score indicator) (get entry-score deriv)))
              (is-profitable (if (is-eq (get position-type deriv) "long")
                               (> score-diff 0)
                               (< score-diff 0)))
              (base-price (var-get mint-price))
            )
            (ok (if is-profitable base-price (/ base-price u2)))
          )
        (err err-indicator-not-found)
      )
    (err err-derivative-not-found)
  )
)

;; private functions

;; Calculate absolute value of int
(define-private (abs-int (value int))
  (if (< value 0)
    (* value -1)
    value
  )
)
