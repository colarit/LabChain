;; LabChain
;; A decentralized science grant platform with phase-based releases and backer quorum

;; Constants (tuned for optimal scientific funding)
(define-constant ADMIN_STEWARD tx-sender)
(define-constant MIN_BACKER_STAKE u30000) ;; 0.03 STX minimum stake
(define-constant REVIEW_WINDOW u960) ;; ~10 days in blocks
(define-constant BACKER_QUORUM u620) ;; 62.0% represented as 620/1000
(define-constant MAX_GRANT_BUDGET u800000000) ;; 8,000 STX maximum
(define-constant MIN_THESIS_LENGTH u12)
(define-constant MIN_METHODS_LENGTH u30)

;; Error codes (scientific platform specific)
(define-constant ERR_ADMIN_ONLY (err u600))
(define-constant ERR_INVALID_GRANT (err u601))
(define-constant ERR_DUPLICATE_VOTE (err u602))
(define-constant ERR_INSUFFICIENT_STAKE (err u603))
(define-constant ERR_REVIEW_PERIOD_CLOSED (err u604))
(define-constant ERR_INVALID_PHASE (err u605))
(define-constant ERR_GRANT_NOT_FUNDED (err u606))
(define-constant ERR_INVALID_BUDGET (err u607))
(define-constant ERR_INVALID_PHASE_COUNT (err u608))
(define-constant ERR_INVALID_THESIS (err u609))
(define-constant ERR_INVALID_METHODS (err u610))

;; Data Maps and Variables
(define-map ResearchGrants
    { grant-id: uint }
    {
        researcher: principal,
        thesis-title: (string-ascii 100),
        methods-outline: (string-ascii 500),
        total-funding: uint,
        phase-count: uint,
        current-phase: uint,
        proposal-block-height: uint,
        review-deadline: uint,
        status: (string-ascii 20),
        total-endorsements: uint,
        total-skepticism: uint,
        total-voting-weight: uint
    }
)

(define-map ExperimentPhases
    { grant-id: uint, phase-id: uint }
    {
        phase-budget: uint,
        experimental-plan: (string-ascii 200),
        status: (string-ascii 20),
        results-link: (optional (string-ascii 200))
    }
)

(define-map BackerVotes
    { grant-id: uint, backer: principal }
    {
        stake-amount: uint,
        endorses-research: bool,
        committed-amount: uint
    }
)

(define-map BackerCommitments
    { backer: principal }
    { total-committed: uint }
)

(define-data-var grant-counter uint u0)

;; Helper function to get current burn block height
(define-private (current-block-height)
    burn-block-height
)

;; Private functions
(define-private (is-admin)
    (is-eq tx-sender ADMIN_STEWARD)
)

(define-private (calculate-voting-weight (stake-amount uint))
    ;; Direct-proportional voting weight (can be enhanced with reputation later)
    stake-amount
)

(define-private (is-valid-grant-id (grant-id uint))
    (and (> grant-id u0) (<= grant-id (var-get grant-counter)))
)

(define-private (is-valid-phase-id (phase-id uint) (phase-count uint))
    (< phase-id phase-count)
)

(define-private (is-valid-budget (amount uint))
    (and (> amount u0) (<= amount MAX_GRANT_BUDGET))
)

(define-private (validate-thesis-title (thesis (string-ascii 100)))
    (>= (len thesis) MIN_THESIS_LENGTH)
)

(define-private (validate-methods-outline (methods (string-ascii 500)))
    (>= (len methods) MIN_METHODS_LENGTH)
)

(define-private (validate-endorsement (endorses bool))
    (if endorses true false)
)

(define-private (update-vote-tallies (endorses bool) (weight uint) (grant-data (tuple (total-endorsements uint) (total-skepticism uint) (total-voting-weight uint))))
    (let (
        (valid-endorsement (validate-endorsement endorses))
        (current-endorsements (get total-endorsements grant-data))
        (current-skepticism (get total-skepticism grant-data))
        (current-weight (get total-voting-weight grant-data))
    )
        {
            total-endorsements: (if valid-endorsement (+ current-endorsements weight) current-endorsements),
            total-skepticism: (if valid-endorsement current-skepticism (+ current-skepticism weight)),
            total-voting-weight: (+ current-weight weight)
        }
    )
)

(define-private (merge-grant-data (grant {
        researcher: principal,
        thesis-title: (string-ascii 100),
        methods-outline: (string-ascii 500),
        total-funding: uint,
        phase-count: uint,
        current-phase: uint,
        proposal-block-height: uint,
        review-deadline: uint,
        status: (string-ascii 20),
        total-endorsements: uint,
        total-skepticism: uint,
        total-voting-weight: uint
    })
    (vote-updates {
        total-endorsements: uint,
        total-skepticism: uint,
        total-voting-weight: uint
    }))
    (merge grant
        {
            total-endorsements: (get total-endorsements vote-updates),
            total-skepticism: (get total-skepticism vote-updates),
            total-voting-weight: (get total-voting-weight vote-updates)
        }
    )
)

;; Public entrypoints

(define-public (propose-research (thesis-title (string-ascii 100))
                                 (methods-outline (string-ascii 500))
                                 (total-funding uint)
                                 (phase-count uint))
    (begin
        (asserts! (validate-thesis-title thesis-title) ERR_INVALID_THESIS)
        (asserts! (validate-methods-outline methods-outline) ERR_INVALID_METHODS)
        (asserts! (is-valid-budget total-funding) ERR_INVALID_BUDGET)
        (asserts! (and (> phase-count u0) (<= phase-count u6)) ERR_INVALID_PHASE_COUNT)

        (let (
              (new-grant-id (+ (var-get grant-counter) u1))
              (current-height (current-block-height))
        )
            (map-set ResearchGrants
                { grant-id: new-grant-id }
                {
                    researcher: tx-sender,
                    thesis-title: thesis-title,
                    methods-outline: methods-outline,
                    total-funding: total-funding,
                    phase-count: phase-count,
                    current-phase: u0,
                    proposal-block-height: current-height,
                    review-deadline: (+ current-height REVIEW_WINDOW),
                    status: "REVIEW_ACTIVE",
                    total-endorsements: u0,
                    total-skepticism: u0,
                    total-voting-weight: u0
                }
            )
            (var-set grant-counter new-grant-id)
            (ok new-grant-id)
        )
    )
)

(define-public (design-experiment-phase (grant-id uint)
                                        (phase-id uint)
                                        (phase-budget uint)
                                        (experimental-plan (string-ascii 200)))
    (begin
        (asserts! (>= (len experimental-plan) MIN_METHODS_LENGTH) ERR_INVALID_METHODS)
        (let ((grant (unwrap! (map-get? ResearchGrants {grant-id: grant-id}) ERR_INVALID_GRANT)))
            (asserts! (is-valid-grant-id grant-id) ERR_INVALID_GRANT)
            (asserts! (is-valid-budget phase-budget) ERR_INVALID_BUDGET)
            (asserts! (is-valid-phase-id phase-id (get phase-count grant)) ERR_INVALID_PHASE)
            (asserts! (is-eq (get researcher grant) tx-sender) ERR_ADMIN_ONLY)

            (map-set ExperimentPhases
                { grant-id: grant-id, phase-id: phase-id }
                {
                    phase-budget: phase-budget,
                    experimental-plan: experimental-plan,
                    status: "PREPARING",
                    results-link: none
                }
            )
            (ok true)
        )
    )
)

(define-public (cast-backer-vote (grant-id uint) (endorse-research bool) (stake-amount uint))
    (let (
        (grant (unwrap! (map-get? ResearchGrants {grant-id: grant-id}) ERR_INVALID_GRANT))
        (current-height (current-block-height))
        (voting-weight (calculate-voting-weight stake-amount))
        (validated-endorsement (validate-endorsement endorse-research))
    )
        (asserts! (is-valid-grant-id grant-id) ERR_INVALID_GRANT)
        (asserts! (>= stake-amount MIN_BACKER_STAKE) ERR_INSUFFICIENT_STAKE)
        (asserts! (<= current-height (get review-deadline grant)) ERR_REVIEW_PERIOD_CLOSED)
        (asserts! (is-none (map-get? BackerVotes {grant-id: grant-id, backer: tx-sender})) ERR_DUPLICATE_VOTE)

        (try! (stx-transfer? stake-amount tx-sender (as-contract tx-sender)))

        (map-set BackerVotes
            {grant-id: grant-id, backer: tx-sender}
            {
                stake-amount: stake-amount,
                endorses-research: validated-endorsement,
                committed-amount: stake-amount
            }
        )

        (let (
            (updated-tallies (update-vote-tallies
                validated-endorsement
                voting-weight
                {
                    total-endorsements: (get total-endorsements grant),
                    total-skepticism: (get total-skepticism grant),
                    total-voting-weight: (get total-voting-weight grant)
                }
            ))
        )
            (map-set ResearchGrants
                {grant-id: grant-id}
                (merge-grant-data grant updated-tallies)
            )
            (ok true)
        )
    )
)

(define-public (publish-phase-results (grant-id uint) (phase-id uint) (results-link (string-ascii 200)))
    (let (
        (grant (unwrap! (map-get? ResearchGrants {grant-id: grant-id}) ERR_INVALID_GRANT))
        (phase (unwrap! (map-get? ExperimentPhases {grant-id: grant-id, phase-id: phase-id}) ERR_INVALID_PHASE))
    )
        (asserts! (is-valid-grant-id grant-id) ERR_INVALID_GRANT)
        (asserts! (is-valid-phase-id phase-id (get phase-count grant)) ERR_INVALID_PHASE)
        (asserts! (is-eq (get researcher grant) tx-sender) ERR_ADMIN_ONLY)
        (asserts! (is-eq phase-id (get current-phase grant)) ERR_INVALID_PHASE)

        (map-set ExperimentPhases
            {grant-id: grant-id, phase-id: phase-id}
            (merge phase
                {
                    status: "PEER_REVIEW",
                    results-link: (some results-link)
                }
            )
        )
        (ok true)
    )
)

(define-public (release-phase-funding (grant-id uint) (phase-id uint))
    (let (
        (grant (unwrap! (map-get? ResearchGrants {grant-id: grant-id}) ERR_INVALID_GRANT))
        (phase (unwrap! (map-get? ExperimentPhases {grant-id: grant-id, phase-id: phase-id}) ERR_INVALID_PHASE))
    )
        (asserts! (is-valid-grant-id grant-id) ERR_INVALID_GRANT)
        (asserts! (is-valid-phase-id phase-id (get phase-count grant)) ERR_INVALID_PHASE)
        (asserts! (is-admin) ERR_ADMIN_ONLY)

        (try! (as-contract (stx-transfer? (get phase-budget phase) tx-sender (get researcher grant))))

        (map-set ExperimentPhases
            {grant-id: grant-id, phase-id: phase-id}
            (merge phase {status: "FUNDED"})
        )

        (map-set ResearchGrants
            {grant-id: grant-id}
            (merge grant
                {
                    current-phase: (+ phase-id u1),
                    status: (if (>= (+ phase-id u1) (get phase-count grant))
                        "COMPLETED"
                        "IN_PROGRESS"
                    )
                }
            )
        )
        (ok true)
    )
)

;; Read-only view functions
(define-read-only (get-research-grant (grant-id uint))
    (map-get? ResearchGrants {grant-id: grant-id})
)

(define-read-only (get-experiment-phase (grant-id uint) (phase-id uint))
    (map-get? ExperimentPhases {grant-id: grant-id, phase-id: phase-id})
)

(define-read-only (get-backer-vote (grant-id uint) (backer principal))
    (map-get? BackerVotes {grant-id: grant-id, backer: backer})
)

(define-read-only (get-funding-decision (grant-id uint))
    (let ((grant (unwrap! (map-get? ResearchGrants {grant-id: grant-id}) ERR_INVALID_GRANT))
          (current-height (current-block-height)))
        (asserts! (is-valid-grant-id grant-id) ERR_INVALID_GRANT)
        (if (>= current-height (get review-deadline grant))
            (let (
                (total-weight (get total-voting-weight grant))
                (endorsements (get total-endorsements grant))
            )
                (if (and
                    (> total-weight u0)
                    (>= (* endorsements u1000) (* total-weight BACKER_QUORUM))
                )
                    (ok "FUNDED")
                    (ok "REJECTED")
                )
            )
            (ok "REVIEW_ACTIVE")
        )
    )
)

(define-read-only (get-total-grants)
    (var-get grant-counter)
)

(define-read-only (get-backer-commitments (backer principal))
    (default-to { total-committed: u0 } (map-get? BackerCommitments { backer: backer }))
)