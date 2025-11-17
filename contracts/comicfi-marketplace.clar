;; ComicFi - Digital Comic NFT Marketplace
;; A decentralized platform for minting, buying, and selling digital comic NFTs
;; with built-in royalty support for creators

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-not-found (err u102))
(define-constant err-already-listed (err u103))
(define-constant err-not-listed (err u104))
(define-constant err-invalid-price (err u105))
(define-constant err-insufficient-funds (err u106))
(define-constant err-transfer-failed (err u107))
(define-constant err-invalid-royalty (err u108))
(define-constant err-unauthorized (err u109))
(define-constant err-token-exists (err u110))
(define-constant err-invalid-metadata (err u111))

;; Maximum royalty percentage (25%)
(define-constant max-royalty-percent u25)

;; Data Variables
(define-data-var token-id-nonce uint u0)
(define-data-var platform-fee-percent uint u2)
(define-data-var total-volume uint u0)
(define-data-var total-sales uint u0)

;; Data Maps

;; NFT ownership tracking
(define-map token-owners
  uint
  principal
)

;; Comic metadata storage
(define-map comic-metadata
  uint
  {
    title: (string-ascii 256),
    issue: uint,
    series: (string-ascii 128),
    creator: principal,
    mint-timestamp: uint,
    edition: uint
  }
)

;; Royalty configuration per token
(define-map token-royalties
  uint
  {
    creator: principal,
    royalty-percent: uint
  }
)

;; Marketplace listings
(define-map listings
  uint
  {
    price: uint,
    seller: principal,
    listed-at: uint
  }
)

;; Token URI storage (optional metadata pointer)
(define-map token-uris
  uint
  (string-ascii 256)
)

;; Creator statistics
(define-map creator-stats
  principal
  {
    total-minted: uint,
    total-earned: uint
  }
)

;; Collector statistics
(define-map collector-stats
  principal
  {
    total-purchased: uint,
    total-spent: uint
  }
)

;; Sale history tracking
(define-map sale-history
  uint
  {
    last-sale-price: uint,
    last-sale-timestamp: uint,
    total-sales: uint
  }
)

;; Private Functions

;; Calculate royalty amount
(define-private (calculate-royalty (price uint) (royalty-percent uint))
  (/ (* price royalty-percent) u100)
)

;; Calculate platform fee
(define-private (calculate-platform-fee (price uint))
  (/ (* price (var-get platform-fee-percent)) u100)
)

;; Update creator statistics
(define-private (update-creator-stats (creator principal) (amount uint))
  (let
    (
      (current-stats (default-to
        { total-minted: u0, total-earned: u0 }
        (map-get? creator-stats creator)
      ))
    )
    (map-set creator-stats
      creator
      {
        total-minted: (get total-minted current-stats),
        total-earned: (+ (get total-earned current-stats) amount)
      }
    )
  )
)

;; Update collector statistics
(define-private (update-collector-stats (collector principal) (amount uint))
  (let
    (
      (current-stats (default-to
        { total-purchased: u0, total-spent: u0 }
        (map-get? collector-stats collector)
      ))
    )
    (map-set collector-stats
      collector
      {
        total-purchased: (+ (get total-purchased current-stats) u1),
        total-spent: (+ (get total-spent current-stats) amount)
      }
    )
  )
)

;; Update sale history
(define-private (update-sale-history (token-id uint) (price uint))
  (let
    (
      (current-history (default-to
        { last-sale-price: u0, last-sale-timestamp: u0, total-sales: u0 }
        (map-get? sale-history token-id)
      ))
    )
    (map-set sale-history
      token-id
      {
        last-sale-price: price,
        last-sale-timestamp: burn-block-height,
        total-sales: (+ (get total-sales current-history) u1)
      }
    )
  )
)

;; Read-only Functions

;; Get token owner
(define-read-only (get-owner (token-id uint))
  (ok (map-get? token-owners token-id))
)

;; Get comic metadata
(define-read-only (get-comic-metadata (token-id uint))
  (ok (map-get? comic-metadata token-id))
)

;; Get royalty info
(define-read-only (get-royalty-info (token-id uint))
  (ok (map-get? token-royalties token-id))
)

;; Get listing information
(define-read-only (get-listing (token-id uint))
  (ok (map-get? listings token-id))
)

;; Get token URI
(define-read-only (get-token-uri (token-id uint))
  (ok (map-get? token-uris token-id))
)

;; Get creator statistics
(define-read-only (get-creator-stats (creator principal))
  (ok (map-get? creator-stats creator))
)

;; Get collector statistics
(define-read-only (get-collector-stats (collector principal))
  (ok (map-get? collector-stats collector))
)

;; Get sale history
(define-read-only (get-sale-history (token-id uint))
  (ok (map-get? sale-history token-id))
)

;; Get current token nonce
(define-read-only (get-last-token-id)
  (ok (var-get token-id-nonce))
)

;; Get platform fee percentage
(define-read-only (get-platform-fee)
  (ok (var-get platform-fee-percent))
)

;; Get total marketplace volume
(define-read-only (get-total-volume)
  (ok (var-get total-volume))
)

;; Get total sales count
(define-read-only (get-total-sales)
  (ok (var-get total-sales))
)

;; Check if token is listed
(define-read-only (is-listed (token-id uint))
  (ok (is-some (map-get? listings token-id)))
)

;; Verify token ownership
(define-read-only (verify-owner (token-id uint) (address principal))
  (ok (is-eq (some address) (map-get? token-owners token-id)))
)

;; Public Functions

;; Mint a new comic NFT
(define-public (mint-comic
  (title (string-ascii 256))
  (issue uint)
  (series (string-ascii 128))
  (royalty-percent uint)
  (uri (string-ascii 256))
  )
  (let
    (
      (new-token-id (+ (var-get token-id-nonce) u1))
    )
    ;; Validate inputs
    (asserts! (> (len title) u0) err-invalid-metadata)
    (asserts! (<= royalty-percent max-royalty-percent) err-invalid-royalty)
    
    ;; Create token
    (map-set token-owners new-token-id tx-sender)
    
    ;; Set metadata
    (map-set comic-metadata
      new-token-id
      {
        title: title,
        issue: issue,
        series: series,
        creator: tx-sender,
        mint-timestamp: burn-block-height,
        edition: u1
      }
    )
    
    ;; Set royalty info
    (map-set token-royalties
      new-token-id
      {
        creator: tx-sender,
        royalty-percent: royalty-percent
      }
    )
    
    ;; Set token URI
    (map-set token-uris new-token-id uri)
    
    ;; Update creator stats
    (let
      (
        (current-stats (default-to
          { total-minted: u0, total-earned: u0 }
          (map-get? creator-stats tx-sender)
        ))
      )
      (map-set creator-stats
        tx-sender
        {
          total-minted: (+ (get total-minted current-stats) u1),
          total-earned: (get total-earned current-stats)
        }
      )
    )
    
    ;; Increment nonce
    (var-set token-id-nonce new-token-id)
    
    (ok new-token-id)
  )
)

;; Transfer token ownership
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (let
    (
      (token-owner (unwrap! (map-get? token-owners token-id) err-token-not-found))
    )
    ;; Verify sender is owner
    (asserts! (is-eq tx-sender sender) err-unauthorized)
    (asserts! (is-eq token-owner sender) err-not-token-owner)
    
    ;; Remove listing if exists
    (map-delete listings token-id)
    
    ;; Transfer ownership
    (map-set token-owners token-id recipient)
    
    (ok true)
  )
)

;; List comic for sale
(define-public (list-comic (token-id uint) (price uint))
  (let
    (
      (token-owner (unwrap! (map-get? token-owners token-id) err-token-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    
    ;; Verify not already listed
    (asserts! (is-none (map-get? listings token-id)) err-already-listed)
    
    ;; Verify valid price
    (asserts! (> price u0) err-invalid-price)
    
    ;; Create listing
    (map-set listings
      token-id
      {
        price: price,
        seller: tx-sender,
        listed-at: burn-block-height
      }
    )
    
    (ok true)
  )
)

;; Unlist comic from sale
(define-public (unlist-comic (token-id uint))
  (let
    (
      (listing (unwrap! (map-get? listings token-id) err-not-listed))
      (token-owner (unwrap! (map-get? token-owners token-id) err-token-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (asserts! (is-eq tx-sender (get seller listing)) err-not-token-owner)
    
    ;; Remove listing
    (map-delete listings token-id)
    
    (ok true)
  )
)

;; Purchase a listed comic
(define-public (buy-comic (token-id uint))
  (let
    (
      (listing (unwrap! (map-get? listings token-id) err-not-listed))
      (token-owner (unwrap! (map-get? token-owners token-id) err-token-not-found))
      (royalty-info (unwrap! (map-get? token-royalties token-id) err-token-not-found))
      (price (get price listing))
      (seller (get seller listing))
      (creator (get creator royalty-info))
      (royalty-percent (get royalty-percent royalty-info))
      (royalty-amount (calculate-royalty price royalty-percent))
      (platform-fee (calculate-platform-fee price))
      (seller-amount (- (- price royalty-amount) platform-fee))
    )
    ;; Verify buyer is not seller
    (asserts! (not (is-eq tx-sender seller)) err-unauthorized)
    
    ;; Transfer payment to seller
    (unwrap! (stx-transfer? seller-amount tx-sender seller) err-transfer-failed)
    
    ;; Transfer royalty to creator if not same as seller
    (if (not (is-eq creator seller))
      (unwrap! (stx-transfer? royalty-amount tx-sender creator) err-transfer-failed)
      true
    )
    
    ;; Transfer platform fee to contract owner
    (unwrap! (stx-transfer? platform-fee tx-sender contract-owner) err-transfer-failed)
    
    ;; Transfer token ownership
    (map-set token-owners token-id tx-sender)
    
    ;; Remove listing
    (map-delete listings token-id)
    
    ;; Update statistics
    (update-creator-stats creator royalty-amount)
    (update-collector-stats tx-sender price)
    (update-sale-history token-id price)
    
    ;; Update global stats
    (var-set total-volume (+ (var-get total-volume) price))
    (var-set total-sales (+ (var-get total-sales) u1))
    
    (ok true)
  )
)

;; Update listing price
(define-public (update-price (token-id uint) (new-price uint))
  (let
    (
      (listing (unwrap! (map-get? listings token-id) err-not-listed))
      (token-owner (unwrap! (map-get? token-owners token-id) err-token-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (asserts! (is-eq tx-sender (get seller listing)) err-not-token-owner)
    
    ;; Verify valid price
    (asserts! (> new-price u0) err-invalid-price)
    
    ;; Update listing
    (map-set listings
      token-id
      {
        price: new-price,
        seller: (get seller listing),
        listed-at: (get listed-at listing)
      }
    )
    
    (ok true)
  )
)

;; Burn a token (only owner can burn)
(define-public (burn (token-id uint))
  (let
    (
      (token-owner (unwrap! (map-get? token-owners token-id) err-token-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    
    ;; Remove listing if exists
    (map-delete listings token-id)
    
    ;; Remove ownership
    (map-delete token-owners token-id)
    
    ;; Remove metadata
    (map-delete comic-metadata token-id)
    (map-delete token-royalties token-id)
    (map-delete token-uris token-id)
    
    (ok true)
  )
)

;; Admin Functions

;; Update platform fee (only contract owner)
(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u10) err-invalid-royalty)
    (var-set platform-fee-percent new-fee)
    (ok true)
  )
)

;; title: comicfi-marketplace
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

