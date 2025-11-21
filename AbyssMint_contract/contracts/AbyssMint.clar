;; title: AbyssMint
;; version: 1.0.0
;; summary: Deep ocean exploration protocol providing synthetic exposure to marine research technology
;; description: A comprehensive smart contract for managing marine research tokens, ocean exploration NFTs,
;;              and subsea infrastructure development with staking and governance features

;; traits
;; Define SIP-010 trait locally for development
(define-trait sip-010-trait
    (
        (transfer (uint principal principal (optional (buff 34))) (response bool uint))
        (get-name () (response (string-ascii 32) uint))
        (get-symbol () (response (string-ascii 32) uint))
        (get-decimals () (response uint uint))
        (get-balance (principal) (response uint uint))
        (get-total-supply () (response uint uint))
        (get-token-uri () (response (optional (string-utf8 256)) uint))
    )
)

;; token definitions
(define-fungible-token abyss-token)
(define-non-fungible-token ocean-asset uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-already-staked (err u103))
(define-constant err-not-staked (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-nft-not-found (err u106))
(define-constant err-unauthorized (err u107))
(define-constant err-already-exists (err u108))
(define-constant err-invalid-parameters (err u109))

;; Token constants
(define-constant token-name "AbyssMint Token")
(define-constant token-symbol "ABYSS")
(define-constant token-decimals u6)
(define-constant token-uri u"https://abyssmint.ocean/token-metadata.json")

;; Initial supply: 1 billion tokens
(define-constant initial-supply u1000000000000000)

;; Staking reward rate (10% APY, calculated per block)
(define-constant reward-rate u10)
(define-constant blocks-per-year u52560) ;; Approximate blocks per year on Stacks

;; data vars
(define-data-var token-supply uint initial-supply)
(define-data-var last-nft-id uint u0)
(define-data-var protocol-active bool true)
(define-data-var min-stake-amount uint u1000000) ;; 1 token minimum
(define-data-var total-staked uint u0)

;; data maps
(define-map stakes
    principal
    {
        amount: uint,
        stake-block: uint,
        last-claim-block: uint
    }
)

(define-map ocean-assets
    uint
    {
        owner: principal,
        asset-type: (string-ascii 50),
        depth-meters: uint,
        location: (string-ascii 100),
        discovery-date: uint,
        research-value: uint
    }
)

(define-map research-contributions
    principal
    {
        total-contribution: uint,
        missions-completed: uint,
        reputation-score: uint
    }
)

(define-map governance-votes
    {proposal-id: uint, voter: principal}
    {vote: bool, voting-power: uint}
)

(define-map proposals
    uint
    {
        proposer: principal,
        description: (string-utf8 500),
        votes-for: uint,
        votes-against: uint,
        expiry-block: uint,
        executed: bool
    }
)

(define-data-var proposal-count uint u0)

;; SIP-010 Standard Functions

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (or (is-eq tx-sender sender) (is-eq contract-caller sender)) err-unauthorized)
        (try! (ft-transfer? abyss-token amount sender recipient))
        (match memo to-print (print to-print) 0x)
        (ok true)
    )
)

(define-read-only (get-name)
    (ok token-name)
)

(define-read-only (get-symbol)
    (ok token-symbol)
)

(define-read-only (get-decimals)
    (ok token-decimals)
)

(define-read-only (get-balance (who principal))
    (ok (ft-get-balance abyss-token who))
)

(define-read-only (get-total-supply)
    (ok (var-get token-supply))
)

(define-read-only (get-token-uri)
    (ok (some token-uri))
)

;; Core Protocol Functions

;; Initialize the contract and mint initial supply
(define-private (initialize)
    (begin
        (try! (ft-mint? abyss-token initial-supply contract-owner))
        (ok true)
    )
)

;; Stake tokens for rewards
(define-public (stake-tokens (amount uint))
    (let
        (
            (staker tx-sender)
            (current-block stacks-block-height)
        )
        (asserts! (>= amount (var-get min-stake-amount)) err-invalid-amount)
        (asserts! (is-none (map-get? stakes staker)) err-already-staked)

        ;; Transfer tokens to contract
        (try! (ft-transfer? abyss-token amount staker (as-contract tx-sender)))

        ;; Record stake
        (map-set stakes staker {
            amount: amount,
            stake-block: current-block,
            last-claim-block: current-block
        })

        ;; Update total staked
        (var-set total-staked (+ (var-get total-staked) amount))

        (ok true)
    )
)

;; Unstake tokens and claim rewards
(define-public (unstake-tokens)
    (let
        (
            (staker tx-sender)
            (stake-info (unwrap! (map-get? stakes staker) err-not-staked))
            (staked-amount (get amount stake-info))
            (rewards (unwrap-panic (calculate-rewards staker)))
        )
        ;; Transfer staked tokens back
        (try! (as-contract (ft-transfer? abyss-token staked-amount tx-sender staker)))

        ;; Mint and transfer rewards
        (if (> rewards u0)
            (try! (ft-mint? abyss-token rewards staker))
            true
        )

        ;; Remove stake record
        (map-delete stakes staker)

        ;; Update total staked
        (var-set total-staked (- (var-get total-staked) staked-amount))

        (ok {unstaked: staked-amount, rewards: rewards})
    )
)

;; Claim staking rewards without unstaking
(define-public (claim-rewards)
    (let
        (
            (staker tx-sender)
            (stake-info (unwrap! (map-get? stakes staker) err-not-staked))
            (rewards (unwrap-panic (calculate-rewards staker)))
        )
        (asserts! (> rewards u0) err-invalid-amount)

        ;; Mint rewards
        (try! (ft-mint? abyss-token rewards staker))

        ;; Update last claim block
        (map-set stakes staker (merge stake-info {last-claim-block: stacks-block-height}))

        (ok rewards)
    )
)

;; Calculate pending rewards for a staker
(define-read-only (calculate-rewards (staker principal))
    (match (map-get? stakes staker)
        stake-info
        (let
            (
                (amount (get amount stake-info))
                (blocks-staked (- stacks-block-height (get last-claim-block stake-info)))
                (reward-amount (/ (* (* amount blocks-staked) reward-rate) (* u100 blocks-per-year)))
            )
            (ok reward-amount)
        )
        (ok u0)
    )
)

;; NFT Functions - Ocean Assets

;; Mint a new ocean exploration asset NFT
(define-public (mint-ocean-asset
    (asset-type (string-ascii 50))
    (depth-meters uint)
    (location (string-ascii 100))
    (research-value uint))
    (let
        (
            (new-id (+ (var-get last-nft-id) u1))
            (minter tx-sender)
        )
        (asserts! (var-get protocol-active) err-unauthorized)

        ;; Mint NFT
        (try! (nft-mint? ocean-asset new-id minter))

        ;; Store asset metadata
        (map-set ocean-assets new-id {
            owner: minter,
            asset-type: asset-type,
            depth-meters: depth-meters,
            location: location,
            discovery-date: stacks-block-height,
            research-value: research-value
        })

        ;; Update counter
        (var-set last-nft-id new-id)

        ;; Update research contributions
        (update-research-contribution minter research-value)

        (ok new-id)
    )
)

;; Transfer ocean asset NFT
(define-public (transfer-ocean-asset (asset-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (try! (nft-transfer? ocean-asset asset-id sender recipient))

        ;; Update asset owner in metadata
        (match (map-get? ocean-assets asset-id)
            asset-data (map-set ocean-assets asset-id (merge asset-data {owner: recipient}))
            false
        )

        (ok true)
    )
)

;; Get ocean asset details
(define-read-only (get-ocean-asset (asset-id uint))
    (ok (map-get? ocean-assets asset-id))
)

;; Get asset owner
(define-read-only (get-asset-owner (asset-id uint))
    (ok (nft-get-owner? ocean-asset asset-id))
)

;; Research Contribution Functions

(define-private (update-research-contribution (researcher principal) (value uint))
    (match (map-get? research-contributions researcher)
        existing
        (map-set research-contributions researcher {
            total-contribution: (+ (get total-contribution existing) value),
            missions-completed: (+ (get missions-completed existing) u1),
            reputation-score: (+ (get reputation-score existing) (/ value u100))
        })
        (map-set research-contributions researcher {
            total-contribution: value,
            missions-completed: u1,
            reputation-score: (/ value u100)
        })
    )
)

(define-read-only (get-research-profile (researcher principal))
    (ok (map-get? research-contributions researcher))
)

;; Governance Functions

;; Create a governance proposal
(define-public (create-proposal (description (string-utf8 500)) (duration-blocks uint))
    (let
        (
            (proposal-id (+ (var-get proposal-count) u1))
            (proposer tx-sender)
        )
        ;; Require minimum stake or research reputation
        (asserts!
            (or
                (is-some (map-get? stakes proposer))
                (match (map-get? research-contributions proposer)
                    profile (>= (get reputation-score profile) u100)
                    false
                )
            )
            err-unauthorized
        )

        (map-set proposals proposal-id {
            proposer: proposer,
            description: description,
            votes-for: u0,
            votes-against: u0,
            expiry-block: (+ stacks-block-height duration-blocks),
            executed: false
        })

        (var-set proposal-count proposal-id)
        (ok proposal-id)
    )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
    (let
        (
            (voter tx-sender)
            (proposal (unwrap! (map-get? proposals proposal-id) err-invalid-parameters))
            (voting-power (calculate-voting-power voter))
        )
        (asserts! (< stacks-block-height (get expiry-block proposal)) err-invalid-parameters)
        (asserts! (> voting-power u0) err-unauthorized)
        (asserts! (is-none (map-get? governance-votes {proposal-id: proposal-id, voter: voter})) err-already-exists)

        ;; Record vote
        (map-set governance-votes {proposal-id: proposal-id, voter: voter} {
            vote: vote-for,
            voting-power: voting-power
        })

        ;; Update proposal vote counts
        (if vote-for
            (map-set proposals proposal-id (merge proposal {
                votes-for: (+ (get votes-for proposal) voting-power)
            }))
            (map-set proposals proposal-id (merge proposal {
                votes-against: (+ (get votes-against proposal) voting-power)
            }))
        )

        (ok true)
    )
)

;; Calculate voting power based on staked tokens and reputation
(define-read-only (calculate-voting-power (user principal))
    (let
        (
            (staked-power (match (map-get? stakes user)
                stake-info (get amount stake-info)
                u0
            ))
            (reputation-power (match (map-get? research-contributions user)
                profile (* (get reputation-score profile) u1000)
                u0
            ))
        )
        (+ staked-power reputation-power)
    )
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (ok (map-get? proposals proposal-id))
)

;; Administrative Functions

(define-public (set-protocol-status (active bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set protocol-active active)
        (ok true)
    )
)

(define-public (set-min-stake-amount (amount uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set min-stake-amount amount)
        (ok true)
    )
)

;; Read-only utility functions

(define-read-only (get-stake-info (staker principal))
    (ok (map-get? stakes staker))
)

(define-read-only (get-total-staked)
    (ok (var-get total-staked))
)

(define-read-only (get-protocol-status)
    (ok (var-get protocol-active))
)

(define-read-only (get-total-ocean-assets)
    (ok (var-get last-nft-id))
)

(define-read-only (get-min-stake-amount)
    (ok (var-get min-stake-amount))
)

;; Initialize contract on deployment
(initialize)
