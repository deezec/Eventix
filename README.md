# Eventix – Blockchain-Based Event Ticketing

## Overview

**Eventix** is a Clarity smart contract that manages the issuance, purchase, transfer, and verification of event tickets on the Stacks blockchain. By leveraging NFTs, Eventix ensures that tickets are secure, verifiable, and transferable without the risk of duplication or fraud.

## Key Features

* **Ticket Issuance** – The contract owner can create and release a specified number of tickets, up to a set maximum limit.
* **NFT-Based Tickets** – Each ticket is represented as a unique non-fungible token, making it tamper-proof and easy to verify.
* **Direct Purchases** – Users can purchase tickets directly by sending STX to the contract, with automatic NFT minting.
* **Ownership Transfers** – Ticket holders can transfer tickets to other users securely through the blockchain.
* **Ownership Tracking** – The contract maintains a record of ticket ownership counts for each principal.
* **Read-Only Queries** – Functions allow anyone to check ticket availability, tickets sold, tickets owned by a user, and the owner of a specific ticket.

## Contract Components

### Constants

* **`CONTRACT_OWNER`** – The principal that deployed the contract, with exclusive rights to issue tickets.
* **`TICKET_PRICE`** – Price of each ticket in microSTX.
* **`MAX_TICKETS`** – Maximum number of tickets that can be issued.

### Data Variables

* **`total-tickets`** – Total number of tickets issued so far.
* **`tickets-sold`** – Number of tickets that have been purchased.
* **`tickets-owned`** – A mapping of each principal to the number of tickets they own.

### NFT Definition

* **`ticket-nft`** – A non-fungible token representing each unique ticket.

### Error Codes

* **`ERR_NOT_OWNER`** – Only the contract owner can perform the requested action.
* **`ERR_SOLD_OUT`** – No tickets are available for issuance or purchase.
* **`ERR_INSUFFICIENT_FUNDS`** – The buyer does not have enough STX to purchase a ticket.
* **`ERR_INVALID_TICKET`** – The ticket does not exist or is not owned by the sender.

## Public Functions

1. **`issue-tickets (amount uint)`** – Issues a new batch of tickets (owner only).
2. **`buy-ticket`** – Purchases one ticket at the set price.
3. **`transfer-ticket (to principal) (ticket-id uint)`** – Transfers a ticket to another principal.

## Read-Only Functions

* **`get-total-tickets`** – Returns the total tickets issued.
* **`get-tickets-sold`** – Returns the total tickets sold.
* **`get-tickets-owned (owner principal)`** – Returns the number of tickets owned by a specific user.
* **`get-ticket-owner (ticket-id uint)`** – Returns the principal that owns the specified ticket.

## Usage Flow

1. **Contract Deployment** – The event organizer deploys Eventix and becomes the contract owner.
2. **Issuing Tickets** – The owner issues tickets up to the set maximum.
3. **Purchasing Tickets** – Attendees buy tickets by sending the required STX, automatically receiving an NFT.
4. **Transferring Tickets** – Owners can transfer tickets to other users if needed.
5. **Verification** – Event staff or systems can verify ticket ownership using the provided read-only functions.

## Security Considerations

* Tickets are unique NFTs, ensuring they cannot be forged.
* STX transfers happen atomically with NFT issuance.
* Only the contract owner can issue tickets to prevent unauthorized sales.