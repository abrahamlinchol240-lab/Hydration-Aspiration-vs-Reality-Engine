;; Water Bottle Abandonment Logger
;; Documents forgotten water bottles found around the office from 2023
;; Tracks locations, abandonment duration, and repeat offenders

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var next-bottle-id uint u1)
(define-data-var total-bottles-logged uint u0)
(define-data-var most-abandoned-location (string-ascii 50) "")
(define-data-var worst-offender principal tx-sender)

;; Data Maps
(define-map bottles uint {
    location: (string-ascii 50),
    bottle-type: (string-ascii 30),
    abandonment-date: uint,
    finder: principal,
    estimated-days-abandoned: uint,
    owner-guess: (optional principal),
    is-claimed: bool,
    hydration-shame-score: uint
})

(define-map location-stats (string-ascii 50) {
    total-bottles: uint,
    last-discovery: uint,
    reputation-score: uint
})

(define-map user-profiles principal {
    bottles-abandoned: uint,
    bottles-found: uint,
    shame-points: uint,
    redemption-attempts: uint,
    last-abandonment: uint
})

(define-map monthly-stats uint {
    month: uint,
    year: uint,
    bottles-found: uint,
    most-common-location: (string-ascii 50),
    average-abandonment-days: uint
})

;; Private Functions
(define-private (is-valid-location (location (string-ascii 50)))
    (and (> (len location) u0) (<= (len location) u50))
)

(define-private (is-valid-bottle-type (bottle-type (string-ascii 30)))
    (and (> (len bottle-type) u0) (<= (len bottle-type) u30))
)

(define-private (calculate-shame-score (days-abandoned uint))
    (if (<= days-abandoned u1)
        u1
        (if (<= days-abandoned u7)
            u3
            (if (<= days-abandoned u30)
                u7
                u10
            )
        )
    )
)

(define-private (update-location-stats (location (string-ascii 50)) (timestamp uint))
    (let (
        (current-stats (default-to 
            { total-bottles: u0, last-discovery: u0, reputation-score: u100 }
            (map-get? location-stats location)
        ))
    )
        (map-set location-stats location {
            total-bottles: (+ (get total-bottles current-stats) u1),
            last-discovery: timestamp,
            reputation-score: (if (> (get total-bottles current-stats) u5)
                (- (get reputation-score current-stats) u10)
                (get reputation-score current-stats)
            )
        })
    )
)

(define-private (update-user-profile (user principal) (action (string-ascii 10)))
    (let (
        (current-profile (default-to 
            { bottles-abandoned: u0, bottles-found: u0, shame-points: u0, redemption-attempts: u0, last-abandonment: u0 }
            (map-get? user-profiles user)
        ))
    )
        (if (is-eq action "found")
            (map-set user-profiles user (merge current-profile {
                bottles-found: (+ (get bottles-found current-profile) u1)
            }))
            (if (is-eq action "abandoned")
                (map-set user-profiles user (merge current-profile {
                    bottles-abandoned: (+ (get bottles-abandoned current-profile) u1),
                    shame-points: (+ (get shame-points current-profile) u5),
                    last-abandonment: stacks-block-height
                }))
                (map-set user-profiles user current-profile)
            )
        )
    )
)

;; Read-only Functions
(define-read-only (get-bottle-info (bottle-id uint))
    (map-get? bottles bottle-id)
)

(define-read-only (get-location-stats (location (string-ascii 50)))
    (map-get? location-stats location)
)

(define-read-only (get-user-profile (user principal))
    (map-get? user-profiles user)
)

(define-read-only (get-total-bottles)
    (var-get total-bottles-logged)
)

(define-read-only (get-most-abandoned-location)
    (var-get most-abandoned-location)
)

(define-read-only (get-worst-offender)
    (var-get worst-offender)
)

(define-read-only (calculate-user-shame-level (user principal))
    (let (
        (profile (get-user-profile user))
    )
        (match profile
            user-data (let (
                (shame-points (get shame-points user-data))
                (abandoned (get bottles-abandoned user-data))
            )
                (if (>= shame-points u50)
                    "Hydration Criminal"
                    (if (>= shame-points u25)
                        "Serial Abandoner"
                        (if (>= shame-points u10)
                            "Occasional Forgetter"
                            "Hydration Hero"
                        )
                    )
                )
            )
            "Unknown User"
        )
    )
)

;; Public Functions
(define-public (log-abandoned-bottle 
    (location (string-ascii 50))
    (bottle-type (string-ascii 30))
    (estimated-days-abandoned uint)
    (owner-guess (optional principal))
)
    (let (
        (bottle-id (var-get next-bottle-id))
        (shame-score (calculate-shame-score estimated-days-abandoned))
    )
        (asserts! (is-valid-location location) err-invalid-input)
        (asserts! (is-valid-bottle-type bottle-type) err-invalid-input)
        (asserts! (> estimated-days-abandoned u0) err-invalid-input)
        
        ;; Create bottle entry
        (map-set bottles bottle-id {
            location: location,
            bottle-type: bottle-type,
            abandonment-date: (- stacks-block-height (* estimated-days-abandoned u144)), ;; Approximate blocks per day
            finder: tx-sender,
            estimated-days-abandoned: estimated-days-abandoned,
            owner-guess: owner-guess,
            is-claimed: false,
            hydration-shame-score: shame-score
        })
        
        ;; Update stats
        (update-location-stats location stacks-block-height)
        (update-user-profile tx-sender "found")
        
        ;; Update contract variables
        (var-set next-bottle-id (+ bottle-id u1))
        (var-set total-bottles-logged (+ (var-get total-bottles-logged) u1))
        
        ;; Update owner shame if guess provided
        (match owner-guess
            guessed-owner (update-user-profile guessed-owner "abandoned")
            true
        )
        
        (print {
            event: "bottle-logged",
            bottle-id: bottle-id,
            location: location,
            finder: tx-sender,
            shame-score: shame-score
        })
        
        (ok bottle-id)
    )
)

(define-public (claim-abandoned-bottle (bottle-id uint))
    (let (
        (bottle-info (unwrap! (map-get? bottles bottle-id) err-not-found))
    )
        (asserts! (not (get is-claimed bottle-info)) err-already-exists)
        
        ;; Update bottle as claimed
        (map-set bottles bottle-id (merge bottle-info {
            is-claimed: true,
            owner-guess: (some tx-sender)
        }))
        
        ;; Update user profile with redemption attempt
        (let (
            (current-profile (default-to 
                { bottles-abandoned: u0, bottles-found: u0, shame-points: u0, redemption-attempts: u0, last-abandonment: u0 }
                (map-get? user-profiles tx-sender)
            ))
        )
            (map-set user-profiles tx-sender (merge current-profile {
                redemption-attempts: (+ (get redemption-attempts current-profile) u1),
                shame-points: (if (> (get shame-points current-profile) u2)
                    (- (get shame-points current-profile) u2)
                    u0
                )
            }))
        )
        
        (print {
            event: "bottle-claimed",
            bottle-id: bottle-id,
            claimer: tx-sender
        })
        
        (ok true)
    )
)

(define-public (report-repeat-offender (offender principal))
    (let (
        (offender-profile (default-to 
            { bottles-abandoned: u0, bottles-found: u0, shame-points: u0, redemption-attempts: u0, last-abandonment: u0 }
            (map-get? user-profiles offender)
        ))
    )
        (asserts! (> (get bottles-abandoned offender-profile) u3) err-invalid-input)
        
        ;; Update worst offender if applicable
        (let (
            (current-worst (get-user-profile (var-get worst-offender)))
        )
            (match current-worst
                worst-profile (if (> (get bottles-abandoned offender-profile) 
                                   (get bottles-abandoned worst-profile))
                    (var-set worst-offender offender)
                    true
                )
                (var-set worst-offender offender)
            )
        )
        
        (print {
            event: "repeat-offender-reported",
            offender: offender,
            abandoned-count: (get bottles-abandoned offender-profile)
        })
        
        (ok true)
    )
)

