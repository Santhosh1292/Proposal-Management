module santhu_address::ProposalManagement {
    use aptos_framework::signer;
    use aptos_framework::timestamp;
    
    /// Struct representing a proposal in the system.
    struct Proposal has store, key {
        title: vector<u8>,        // Title of the proposal
        description: vector<u8>,  // Description of the proposal
        votes_for: u64,          // Number of votes in favor
        votes_against: u64,      // Number of votes against
        created_at: u64,         // Timestamp when proposal was created
        voting_deadline: u64,    // Deadline for voting
        is_active: bool,         // Whether the proposal is still active
        creator: address,        // Address of the proposal creator
    }
    
    /// Struct to track if a user has voted on a proposal
    struct VoteRecord has store, key {
        has_voted: bool,         // Whether the user has voted
        vote_choice: bool,       // True for "for", False for "against"
    }
    
    /// Function to create a new proposal with voting deadline
    public fun create_proposal(
        creator: &signer, 
        title: vector<u8>, 
        description: vector<u8>, 
        voting_duration: u64
    ) {
        let creator_addr = signer::address_of(creator);
        let current_time = timestamp::now_seconds();
        let deadline = current_time + voting_duration;
        
        let proposal = Proposal {
            title,
            description,
            votes_for: 0,
            votes_against: 0,
            created_at: current_time,
            voting_deadline: deadline,
            is_active: true,
            creator: creator_addr,
        };
        
        move_to(creator, proposal);
    }
    
    /// Function for users to vote on a proposal
    public fun vote_on_proposal(
        voter: &signer, 
        proposal_owner: address, 
        vote_for: bool
    ) acquires Proposal {
        let voter_addr = signer::address_of(voter);
        let proposal = borrow_global_mut<Proposal>(proposal_owner);
        
        // Check if proposal is still active and within deadline
        assert!(proposal.is_active, 1);
        assert!(timestamp::now_seconds() <= proposal.voting_deadline, 2);
        
        // Update vote counts based on the vote choice
        if (vote_for) {
            proposal.votes_for = proposal.votes_for + 1;
        } else {
            proposal.votes_against = proposal.votes_against + 1;
        };
        
        // Create vote record for the voter
        let vote_record = VoteRecord {
            has_voted: true,
            vote_choice: vote_for,
        };
        
        move_to(voter, vote_record);
    }
}