
;; title: MunicipalBallot
;; version: 1.0.0
;; summary: A decentralized voting platform for city council elections and local ordinance decisions
;; description: This contract enables secure, transparent municipal voting with voter registration,
;;              ballot creation, and vote tallying functionality.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_BALLOT_NOT_FOUND (err u101))
(define-constant ERR_VOTING_CLOSED (err u102))
(define-constant ERR_ALREADY_VOTED (err u103))
(define-constant ERR_NOT_REGISTERED (err u104))
(define-constant ERR_INVALID_OPTION (err u105))
(define-constant ERR_BALLOT_ALREADY_EXISTS (err u106))

;; data vars
;;
(define-data-var next-ballot-id uint u1)

;; data maps
;;
;; Voter registration map
(define-map registered-voters principal bool)

;; Ballot information
(define-map ballots
  uint
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    creator: principal,
    start-height: uint,
    end-height: uint,
    options: (list 10 (string-ascii 50)),
    is-active: bool
  }
)

;; Vote tracking - maps (ballot-id, voter) to their vote option index
(define-map votes {ballot-id: uint, voter: principal} uint)

;; Vote counts for each option in each ballot
(define-map vote-counts {ballot-id: uint, option-index: uint} uint)

;; Track if a voter has voted on a specific ballot
(define-map voter-ballot-status {ballot-id: uint, voter: principal} bool)

;; public functions
;;

;; Register a voter (only contract owner can register voters)
(define-public (register-voter (voter principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (ok (map-set registered-voters voter true))
  )
)

;; Unregister a voter (only contract owner)
(define-public (unregister-voter (voter principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (ok (map-delete registered-voters voter))
  )
)

;; Create a new ballot
(define-public (create-ballot
  (title (string-ascii 100))
  (description (string-ascii 500))
  (voting-duration uint)
  (options (list 10 (string-ascii 50)))
)
  (let
    (
      (ballot-id (var-get next-ballot-id))
      (start-height block-height)
      (end-height (+ block-height voting-duration))
    )
    (begin
      (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
      (asserts! (is-none (map-get? ballots ballot-id)) ERR_BALLOT_ALREADY_EXISTS)

      ;; Create the ballot
      (map-set ballots ballot-id
        {
          title: title,
          description: description,
          creator: tx-sender,
          start-height: start-height,
          end-height: end-height,
          options: options,
          is-active: true
        }
      )

      ;; Initialize vote counts for each option
      (initialize-option-counts ballot-id (len options))

      ;; Increment next ballot ID
      (var-set next-ballot-id (+ ballot-id u1))

      (ok ballot-id)
    )
  )
)

;; Vote on a ballot
(define-public (vote (ballot-id uint) (option-index uint))
  (let
    (
      (ballot (unwrap! (map-get? ballots ballot-id) ERR_BALLOT_NOT_FOUND))
      (voter tx-sender)
      (current-height block-height)
    )
    (begin
      ;; Check if voter is registered
      (asserts! (default-to false (map-get? registered-voters voter)) ERR_NOT_REGISTERED)

      ;; Check if ballot is active and within voting period
      (asserts! (get is-active ballot) ERR_VOTING_CLOSED)
      (asserts! (>= current-height (get start-height ballot)) ERR_VOTING_CLOSED)
      (asserts! (<= current-height (get end-height ballot)) ERR_VOTING_CLOSED)

      ;; Check if voter hasn't already voted on this ballot
      (asserts! (is-none (map-get? voter-ballot-status {ballot-id: ballot-id, voter: voter})) ERR_ALREADY_VOTED)

      ;; Check if option index is valid
      (asserts! (< option-index (len (get options ballot))) ERR_INVALID_OPTION)

      ;; Record the vote
      (map-set votes {ballot-id: ballot-id, voter: voter} option-index)
      (map-set voter-ballot-status {ballot-id: ballot-id, voter: voter} true)

      ;; Increment vote count for the chosen option
      (map-set vote-counts
        {ballot-id: ballot-id, option-index: option-index}
        (+ (default-to u0 (map-get? vote-counts {ballot-id: ballot-id, option-index: option-index})) u1)
      )

      (ok true)
    )
  )
)

;; Close a ballot (only contract owner)
(define-public (close-ballot (ballot-id uint))
  (let
    (
      (ballot (unwrap! (map-get? ballots ballot-id) ERR_BALLOT_NOT_FOUND))
    )
    (begin
      (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)

      ;; Update ballot to inactive
      (map-set ballots ballot-id
        (merge ballot {is-active: false})
      )

      (ok true)
    )
  )
)

;; read only functions
;;

;; Check if a voter is registered
(define-read-only (is-voter-registered (voter principal))
  (default-to false (map-get? registered-voters voter))
)

;; Get ballot information
(define-read-only (get-ballot (ballot-id uint))
  (map-get? ballots ballot-id)
)

;; Get vote count for a specific option in a ballot
(define-read-only (get-vote-count (ballot-id uint) (option-index uint))
  (default-to u0 (map-get? vote-counts {ballot-id: ballot-id, option-index: option-index}))
)

;; Check if a voter has voted on a specific ballot
(define-read-only (has-voter-voted (ballot-id uint) (voter principal))
  (default-to false (map-get? voter-ballot-status {ballot-id: ballot-id, voter: voter}))
)

;; Get a voter's choice for a specific ballot (returns none if hasn't voted)
(define-read-only (get-voter-choice (ballot-id uint) (voter principal))
  (map-get? votes {ballot-id: ballot-id, voter: voter})
)

;; Get current ballot ID (next available)
(define-read-only (get-next-ballot-id)
  (var-get next-ballot-id)
)

;; Get all vote counts for a ballot (returns list of vote counts for each option)
(define-read-only (get-ballot-results (ballot-id uint))
  (let
    (
      (ballot (map-get? ballots ballot-id))
    )
    (match ballot
      some-ballot
      (some (list
        (get-vote-count ballot-id u0)
        (get-vote-count ballot-id u1)
        (get-vote-count ballot-id u2)
        (get-vote-count ballot-id u3)
        (get-vote-count ballot-id u4)
        (get-vote-count ballot-id u5)
        (get-vote-count ballot-id u6)
        (get-vote-count ballot-id u7)
        (get-vote-count ballot-id u8)
        (get-vote-count ballot-id u9)
      ))
      none
    )
  )
)

;; private functions
;;

;; Initialize vote counts for all options in a ballot
(define-private (initialize-option-counts (ballot-id uint) (num-options uint))
  (begin
    (and (> num-options u0) (map-set vote-counts {ballot-id: ballot-id, option-index: u0} u0))
    (and (> num-options u1) (map-set vote-counts {ballot-id: ballot-id, option-index: u1} u0))
    (and (> num-options u2) (map-set vote-counts {ballot-id: ballot-id, option-index: u2} u0))
    (and (> num-options u3) (map-set vote-counts {ballot-id: ballot-id, option-index: u3} u0))
    (and (> num-options u4) (map-set vote-counts {ballot-id: ballot-id, option-index: u4} u0))
    (and (> num-options u5) (map-set vote-counts {ballot-id: ballot-id, option-index: u5} u0))
    (and (> num-options u6) (map-set vote-counts {ballot-id: ballot-id, option-index: u6} u0))
    (and (> num-options u7) (map-set vote-counts {ballot-id: ballot-id, option-index: u7} u0))
    (and (> num-options u8) (map-set vote-counts {ballot-id: ballot-id, option-index: u8} u0))
    (and (> num-options u9) (map-set vote-counts {ballot-id: ballot-id, option-index: u9} u0))
    true
  )
)
