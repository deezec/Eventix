;; Event Ticketing Smart Contract in Clarity

;; Define constants
(define-constant SYSTEM_ADMIN tx-sender)
(define-constant PASS_COST u100) ;; Price per ticket in microSTX
(define-constant PASS_LIMIT u1000) ;; Maximum number of tickets available

;; Data structures
(define-data-var total-passes uint u0)
(define-data-var passes-sold uint u0)
(define-map passes-held principal uint) ;; Maps principal to number of tickets owned

;; Define NFT trait for tickets
(define-non-fungible-token pass-nft uint)

;; Errors
(define-constant ERR_NOT_ADMIN (err u100))
(define-constant ERR_NO_AVAILABILITY (err u101))
(define-constant ERR_LOW_FUNDS (err u102))
(define-constant ERR_INVALID_PASS (err u103))
(define-constant ERR_TRANSFER_ERROR (err u104))
(define-constant ERR_MINT_ERROR (err u105))

;; Helper function to check if the caller is the contract owner
(define-private (is-owner)
    (is-eq tx-sender SYSTEM_ADMIN)
)

;; Issue new tickets (only contract owner can do this)
(define-public (issue-tickets (quantity uint))
    (begin
        (asserts! (is-owner) ERR_NOT_ADMIN)
        (asserts! (<= (+ (var-get total-passes) quantity) PASS_LIMIT) ERR_NO_AVAILABILITY)
        (var-set total-passes (+ (var-get total-passes) quantity))
        (ok true)
    )
)

;; Buy tickets
(define-public (buy-ticket)
    (let 
        ((current-passes-sold (var-get passes-sold)))
        ;; Check if tickets are available
        (asserts! (< current-passes-sold (var-get total-passes)) ERR_NO_AVAILABILITY)
        ;; Check if the sender has enough funds
        (asserts! (>= (stx-get-balance tx-sender) PASS_COST) ERR_LOW_FUNDS)
        ;; Transfer STX from buyer to contract owner
        (match (stx-transfer? PASS_COST tx-sender SYSTEM_ADMIN)
            success
                (match (nft-mint? pass-nft current-passes-sold tx-sender)
                    mint-success
                        (begin
                            ;; Update tickets sold
                            (var-set passes-sold (+ current-passes-sold u1))
                            ;; Update tickets owned by the buyer
                            (map-set passes-held 
                                tx-sender 
                                (+ (default-to u0 (map-get? passes-held tx-sender)) u1)
                            )
                            (ok true)
                        )
                    mint-error ERR_MINT_ERROR
                )
            error ERR_TRANSFER_ERROR
        )
    )
)

;; Transfer ticket ownership
(define-public (transfer-ticket (recipient principal) (pass-id uint))
    (let 
        ((current-holder tx-sender))
        ;; Check if the sender owns the ticket
        (asserts! (is-eq (nft-get-owner? pass-nft pass-id) (some current-holder)) ERR_INVALID_PASS)
        ;; Transfer the ticket
        (match (nft-transfer? pass-nft pass-id current-holder recipient)
            success
                (begin
                    ;; Update tickets owned by sender and receiver
                    (map-set passes-held 
                        current-holder 
                        (- (default-to u0 (map-get? passes-held current-holder)) u1)
                    )
                    (map-set passes-held 
                        recipient 
                        (+ (default-to u0 (map-get? passes-held recipient)) u1)
                    )
                    (ok true)
                )
            error ERR_TRANSFER_ERROR
        )
    )
)

;; Get total tickets available
(define-read-only (get-total-tickets)
    (ok (var-get total-passes))
)

;; Get tickets sold
(define-read-only (get-tickets-sold)
    (ok (var-get passes-sold))
)

;; Get tickets owned by a specific principal
(define-read-only (get-tickets-owned (holder principal))
    (ok (default-to u0 (map-get? passes-held holder)))
)

;; Get ticket owner
(define-read-only (get-ticket-owner (pass-id uint))
    (ok (nft-get-owner? pass-nft pass-id))
)