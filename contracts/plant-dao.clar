;; PlantDAO - On-Chain Reforestation Grant System
;; A decentralized platform for funding and managing verified conservation projects

;; =============================================================================
;; CONSTANTS
;; =============================================================================

;; Error constants
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_VOTED (err u102))
(define-constant ERR_INSUFFICIENT_STAKE (err u103))
(define-constant ERR_VOTING_PERIOD_ENDED (err u104))
(define-constant ERR_PROPOSAL_NOT_APPROVED (err u105))
(define-constant ERR_MILESTONE_NOT_FOUND (err u106))
(define-constant ERR_ALREADY_VERIFIED (err u107))
(define-constant ERR_INSUFFICIENT_FUNDS (err u108))
(define-constant ERR_INVALID_AMOUNT (err u109))
(define-constant ERR_COOLDOWN_ACTIVE (err u110))
(define-constant ERR_NOT_VERIFIER (err u111))
(define-constant ERR_PROPOSAL_ACTIVE (err u112))
(define-constant ERR_MILESTONE_PENDING (err u113))

;; System constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant VOTING_PERIOD u144) ;; blocks (~24 hours)
(define-constant MIN_PROPOSAL_AMOUNT u1000000000) ;; 1,000 STX in microSTX
(define-constant MAX_GRANT_SIZE u100000000000) ;; 100,000 STX in microSTX
(define-constant MIN_STAKE_AMOUNT u100000000) ;; 100 STX in microSTX
(define-constant UNSTAKE_COOLDOWN u2016) ;; blocks (~14 days)
(define-constant VERIFICATION_TIMEOUT u4320) ;; blocks (~30 days)
(define-constant QUORUM_PERCENTAGE u10) ;; 10% of total staked tokens
(define-constant APPROVAL_THRESHOLD u60) ;; 60% approval required

;; =============================================================================
;; DATA VARIABLES
;; =============================================================================

;; Global state variables
(define-data-var contract-paused bool false)
(define-data-var next-proposal-id uint u1)
(define-data-var next-milestone-id uint u1)
(define-data-var total-staked uint u0)
(define-data-var treasury-balance uint u0)
(define-data-var total-proposals uint u0)
(define-data-var total-funded-amount uint u0)

;; =============================================================================
;; DATA MAPS
;; =============================================================================

;; User stake tracking
(define-map user-stakes
  principal
  {
    amount: uint,
    block-staked: uint,
    unstake-requested: (optional uint),
    voting-power: uint,
    votes-cast: uint
  }
)

;; Grant proposals
(define-map proposals
  uint
  {
    proposer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    requested-amount: uint,
    created-at: uint,
    voting-ends: uint,
    yes-votes: uint,
    no-votes: uint,
    total-voters: uint,
    status: (string-ascii 20),
    milestones-count: uint,
    funds-released: uint,
    location: (string-ascii 100),
    expected-trees: uint
  }
)

;; Voting records
(define-map proposal-votes
  { proposal-id: uint, voter: principal }
  {
    vote: bool,
    voting-power: uint,
    voted-at: uint
  }
)

;; Project milestones
(define-map milestones
  uint
  {
    proposal-id: uint,
    milestone-number: uint,
    description: (string-ascii 300),
    funding-amount: uint,
    submitted-at: (optional uint),
    verified-at: (optional uint),
    verifier: (optional principal),
    evidence-hash: (optional (string-ascii 64)),
    status: (string-ascii 20),
    trees-planted: (optional uint)
  }
)

;; Authorized verifiers
(define-map verifiers
  principal
  {
    authorized: bool,
    reputation-score: uint,
    verifications-count: uint,
    joined-at: uint
  }
)

;; Treasury contributors
(define-map treasury-contributors
  principal
  {
    total-contributed: uint,
    first-contribution: uint,
    last-contribution: uint
  }
)

;; =============================================================================
;; PUBLIC FUNCTIONS - PROPOSAL MANAGEMENT
;; =============================================================================

;; Submit a new conservation grant proposal
(define-public (submit-proposal
    (title (string-ascii 100))
    (description (string-ascii 500))
    (requested-amount uint)
    (location (string-ascii 100))
    (expected-trees uint)
    (milestones-count uint))
  (let (
    (proposal-id (var-get next-proposal-id))
    (current-block burn-block-height)
    )
    (asserts! (not (var-get contract-paused)) ERR_NOT_AUTHORIZED)
    (asserts! (and (>= requested-amount MIN_PROPOSAL_AMOUNT)
                   (<= requested-amount MAX_GRANT_SIZE)) ERR_INVALID_AMOUNT)
    (asserts! (> milestones-count u0) ERR_INVALID_AMOUNT)
    
    ;; Store the proposal
    (map-set proposals proposal-id {
      proposer: tx-sender,
      title: title,
      description: description,
      requested-amount: requested-amount,
      created-at: current-block,
      voting-ends: (+ current-block VOTING_PERIOD),
      yes-votes: u0,
      no-votes: u0,
      total-voters: u0,
      status: "voting",
      milestones-count: milestones-count,
      funds-released: u0,
      location: location,
      expected-trees: expected-trees
    })
    
    ;; Update counters
    (var-set next-proposal-id (+ proposal-id u1))
    (var-set total-proposals (+ (var-get total-proposals) u1))
    
    (ok proposal-id)
  )
)

;; Vote on a grant proposal
(define-public (vote-on-proposal (proposal-id uint) (vote bool))
  (let (
    (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
    (user-stake (unwrap! (map-get? user-stakes tx-sender) ERR_INSUFFICIENT_STAKE))
    (voting-power (get voting-power user-stake))
    )
    (asserts! (not (var-get contract-paused)) ERR_NOT_AUTHORIZED)
    (asserts! (> voting-power u0) ERR_INSUFFICIENT_STAKE)
    (asserts! (<= burn-block-height (get voting-ends proposal)) ERR_VOTING_PERIOD_ENDED)
    (asserts! (is-eq (get status proposal) "voting") ERR_VOTING_PERIOD_ENDED)
    (asserts! (is-none (map-get? proposal-votes { proposal-id: proposal-id, voter: tx-sender }))
              ERR_ALREADY_VOTED)
    
    ;; Record the vote
    (map-set proposal-votes
      { proposal-id: proposal-id, voter: tx-sender }
      {
        vote: vote,
        voting-power: voting-power,
        voted-at: burn-block-height
      }
    )
    
    ;; Update proposal vote counts
    (map-set proposals proposal-id
      (merge proposal {
        yes-votes: (if vote
                     (+ (get yes-votes proposal) voting-power)
                     (get yes-votes proposal)),
        no-votes: (if vote
                    (get no-votes proposal)
                    (+ (get no-votes proposal) voting-power)),
        total-voters: (+ (get total-voters proposal) u1)
      })
    )
    
    ;; Update user voting stats
    (map-set user-stakes tx-sender
      (merge user-stake {
        votes-cast: (+ (get votes-cast user-stake) u1)
      })
    )
    
    (ok true)
  )
)

;; Finalize voting and approve/reject proposal
(define-public (finalize-proposal (proposal-id uint))
  (let (
    (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
    (total-votes (+ (get yes-votes proposal) (get no-votes proposal)))
    (total-staked-tokens (var-get total-staked))
    (quorum-required (/ (* total-staked-tokens QUORUM_PERCENTAGE) u100))
    (approval-votes-required (/ (* total-votes APPROVAL_THRESHOLD) u100))
    (approved (and (>= total-votes quorum-required)
                   (>= (get yes-votes proposal) approval-votes-required)))
    )
    (asserts! (not (var-get contract-paused)) ERR_NOT_AUTHORIZED)
    (asserts! (> burn-block-height (get voting-ends proposal)) ERR_PROPOSAL_ACTIVE)
    (asserts! (is-eq (get status proposal) "voting") ERR_PROPOSAL_ACTIVE)
    
    ;; Update proposal status
    (map-set proposals proposal-id
      (merge proposal {
        status: (if approved "approved" "rejected")
      })
    )
    
    ;; If approved, reserve funds from treasury
    (if approved
      (begin
        (asserts! (>= (var-get treasury-balance) (get requested-amount proposal))
                  ERR_INSUFFICIENT_FUNDS)
        (var-set treasury-balance
          (- (var-get treasury-balance) (get requested-amount proposal)))
        (ok "approved")
      )
      (ok "rejected")
    )
  )
)

;; =============================================================================
;; PUBLIC FUNCTIONS - MILESTONE MANAGEMENT
;; =============================================================================

;; Submit milestone completion evidence
(define-public (submit-milestone
    (proposal-id uint)
    (milestone-number uint)
    (description (string-ascii 300))
    (evidence-hash (string-ascii 64))
    (trees-planted uint))
  (let (
    (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
    (milestone-id (var-get next-milestone-id))
    (funding-amount (/ (get requested-amount proposal) (get milestones-count proposal)))
    )
    (asserts! (not (var-get contract-paused)) ERR_NOT_AUTHORIZED)
    (asserts! (is-eq tx-sender (get proposer proposal)) ERR_NOT_AUTHORIZED)
    (asserts! (is-eq (get status proposal) "approved") ERR_PROPOSAL_NOT_APPROVED)
    (asserts! (<= milestone-number (get milestones-count proposal)) ERR_INVALID_AMOUNT)
    
    ;; Create milestone record
    (map-set milestones milestone-id {
      proposal-id: proposal-id,
      milestone-number: milestone-number,
      description: description,
      funding-amount: funding-amount,
      submitted-at: (some burn-block-height),
      verified-at: none,
      verifier: none,
      evidence-hash: (some evidence-hash),
      status: "pending-verification",
      trees-planted: (some trees-planted)
    })
    
    (var-set next-milestone-id (+ milestone-id u1))
    (ok milestone-id)
  )
)

;; Verify milestone completion
(define-public (verify-milestone (milestone-id uint) (approved bool))
  (let (
    (milestone (unwrap! (map-get? milestones milestone-id) ERR_MILESTONE_NOT_FOUND))
    (verifier-info (unwrap! (map-get? verifiers tx-sender) ERR_NOT_VERIFIER))
    (proposal-id (get proposal-id milestone))
    (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
    )
    (asserts! (not (var-get contract-paused)) ERR_NOT_AUTHORIZED)
    (asserts! (get authorized verifier-info) ERR_NOT_VERIFIER)
    (asserts! (is-eq (get status milestone) "pending-verification") ERR_ALREADY_VERIFIED)
    (asserts! (is-some (get submitted-at milestone)) ERR_MILESTONE_NOT_FOUND)
    
    ;; Update milestone status
    (map-set milestones milestone-id
      (merge milestone {
        verified-at: (some burn-block-height),
        verifier: (some tx-sender),
        status: (if approved "verified" "rejected")
      })
    )
    
    ;; Update verifier stats
    (map-set verifiers tx-sender
      (merge verifier-info {
        verifications-count: (+ (get verifications-count verifier-info) u1),
        reputation-score: (+ (get reputation-score verifier-info) u1)
      })
    )
    
    ;; If approved, release funds to proposer
    (if approved
      (begin
        (try! (as-contract (stx-transfer? (get funding-amount milestone)
                                         (as-contract tx-sender)
                                         (get proposer proposal))))
        (map-set proposals proposal-id
          (merge proposal {
            funds-released: (+ (get funds-released proposal)
                              (get funding-amount milestone))
          })
        )
        (var-set total-funded-amount
          (+ (var-get total-funded-amount) (get funding-amount milestone)))
        (ok "verified-and-funded")
      )
      (ok "rejected")
    )
  )
)

;; =============================================================================
;; PUBLIC FUNCTIONS - STAKING & GOVERNANCE
;; =============================================================================

;; Stake STX tokens to participate in governance
(define-public (stake-tokens (amount uint))
  (let (
    (current-stake (default-to
      { amount: u0, block-staked: u0, unstake-requested: none, voting-power: u0, votes-cast: u0 }
      (map-get? user-stakes tx-sender)
    ))
    )
    (asserts! (not (var-get contract-paused)) ERR_NOT_AUTHORIZED)
    (asserts! (>= amount MIN_STAKE_AMOUNT) ERR_INVALID_AMOUNT)
    
    ;; Transfer STX to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    ;; Update user stake
    (map-set user-stakes tx-sender {
      amount: (+ (get amount current-stake) amount),
      block-staked: burn-block-height,
      unstake-requested: none,
      voting-power: (+ (get voting-power current-stake) amount),
      votes-cast: (get votes-cast current-stake)
    })
    
    ;; Update total staked
    (var-set total-staked (+ (var-get total-staked) amount))
    
    (ok amount)
  )
)

;; Request to unstake tokens (starts cooldown period)
(define-public (request-unstake (amount uint))
  (let (
    (user-stake (unwrap! (map-get? user-stakes tx-sender) ERR_INSUFFICIENT_STAKE))
    )
    (asserts! (not (var-get contract-paused)) ERR_NOT_AUTHORIZED)
    (asserts! (>= (get amount user-stake) amount) ERR_INSUFFICIENT_STAKE)
    (asserts! (is-none (get unstake-requested user-stake)) ERR_COOLDOWN_ACTIVE)
    
    ;; Mark unstake request
    (map-set user-stakes tx-sender
      (merge user-stake {
        unstake-requested: (some burn-block-height),
        voting-power: (- (get voting-power user-stake) amount)
      })
    )
    
    (ok burn-block-height)
  )
)

;; Complete unstaking after cooldown period
(define-public (complete-unstake (amount uint))
  (let (
    (user-stake (unwrap! (map-get? user-stakes tx-sender) ERR_INSUFFICIENT_STAKE))
    (unstake-block (unwrap! (get unstake-requested user-stake) ERR_COOLDOWN_ACTIVE))
    )
    (asserts! (not (var-get contract-paused)) ERR_NOT_AUTHORIZED)
    (asserts! (>= burn-block-height (+ unstake-block UNSTAKE_COOLDOWN)) ERR_COOLDOWN_ACTIVE)
    (asserts! (>= (get amount user-stake) amount) ERR_INSUFFICIENT_STAKE)
    
    ;; Transfer STX back to user
    (try! (as-contract (stx-transfer? amount (as-contract tx-sender) tx-sender)))
    
    ;; Update user stake
    (map-set user-stakes tx-sender
      (merge user-stake {
        amount: (- (get amount user-stake) amount),
        unstake-requested: none
      })
    )
    
    ;; Update total staked
    (var-set total-staked (- (var-get total-staked) amount))
    
    (ok amount)
  )
)

;; =============================================================================
;; PUBLIC FUNCTIONS - TREASURY MANAGEMENT
;; =============================================================================

;; Contribute funds to the treasury
(define-public (contribute-to-treasury (amount uint))
  (let (
    (contributor-info (default-to
      { total-contributed: u0, first-contribution: u0, last-contribution: u0 }
      (map-get? treasury-contributors tx-sender)
    ))
    )
    (asserts! (not (var-get contract-paused)) ERR_NOT_AUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    
    ;; Transfer STX to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    ;; Update treasury balance
    (var-set treasury-balance (+ (var-get treasury-balance) amount))
    
    ;; Update contributor record
    (map-set treasury-contributors tx-sender {
      total-contributed: (+ (get total-contributed contributor-info) amount),
      first-contribution: (if (is-eq (get first-contribution contributor-info) u0)
                           burn-block-height
                           (get first-contribution contributor-info)),
      last-contribution: burn-block-height
    })
    
    (ok amount)
  )
)

;; =============================================================================
;; PUBLIC FUNCTIONS - ADMIN & VERIFIER MANAGEMENT
;; =============================================================================

;; Add or remove verifier (admin only)
(define-public (set-verifier (verifier principal) (authorized bool))
  (let (
    (verifier-info (default-to
      { authorized: false, reputation-score: u0, verifications-count: u0, joined-at: u0 }
      (map-get? verifiers verifier)
    ))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    
    (map-set verifiers verifier
      (merge verifier-info {
        authorized: authorized,
        joined-at: (if (and authorized (is-eq (get joined-at verifier-info) u0))
                     burn-block-height
                     (get joined-at verifier-info))
      })
    )
    
    (ok authorized)
  )
)

;; Emergency pause/unpause contract (admin only)
(define-public (set-contract-pause (paused bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (var-set contract-paused paused)
    (ok paused)
  )
)

;; =============================================================================
;; READ-ONLY FUNCTIONS
;; =============================================================================

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id)
)

;; Get user stake information
(define-read-only (get-user-stake (user principal))
  (map-get? user-stakes user)
)

;; Get milestone details
(define-read-only (get-milestone (milestone-id uint))
  (map-get? milestones milestone-id)
)

;; Get verifier information
(define-read-only (get-verifier (verifier principal))
  (map-get? verifiers verifier)
)

;; Get vote information
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? proposal-votes { proposal-id: proposal-id, voter: voter })
)

;; Get treasury contributor information
(define-read-only (get-contributor (contributor principal))
  (map-get? treasury-contributors contributor)
)

;; Get system statistics
(define-read-only (get-system-stats)
  (ok {
    total-staked: (var-get total-staked),
    treasury-balance: (var-get treasury-balance),
    total-proposals: (var-get total-proposals),
    total-funded-amount: (var-get total-funded-amount),
    next-proposal-id: (var-get next-proposal-id),
    next-milestone-id: (var-get next-milestone-id),
    contract-paused: (var-get contract-paused)
  })
)

;; Check if user has voted on proposal
(define-read-only (has-voted (proposal-id uint) (voter principal))
  (is-some (map-get? proposal-votes { proposal-id: proposal-id, voter: voter }))
)

;; Calculate voting power based on stake
(define-read-only (calculate-voting-power (user principal))
  (match (map-get? user-stakes user)
    user-stake (ok (get voting-power user-stake))
    ERR_INSUFFICIENT_STAKE
  )
)
