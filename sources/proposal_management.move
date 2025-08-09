module santhu_address::ProposalManagement {
    use aptos_framework::signer;
    use aptos_framework::timestamp;
    

    struct Proposal has store, key {
        title: vector<u8>,       
        description: vector<u8>,  
        votes_for: u64,          
        votes_against: u64,      
        created_at: u64,         
        voting_deadline: u64,    
        is_active: bool,        
        creator: address,        
    }
    
    struct VoteRecord has store, key {
        has_voted: bool,        
        vote_choice: bool,      
    }
 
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
    
    public fun vote_on_proposal(
        voter: &signer, 
        proposal_owner: address, 
        vote_for: bool
    ) acquires Proposal {
        let voter_addr = signer::address_of(voter);
        let proposal = borrow_global_mut<Proposal>(proposal_owner);
        
        assert!(proposal.is_active, 1);
        assert!(timestamp::now_seconds() <= proposal.voting_deadline, 2);
       
        if (vote_for) {
            proposal.votes_for = proposal.votes_for + 1;
        } else {
            proposal.votes_against = proposal.votes_against + 1;
        };
        
        let vote_record = VoteRecord {
            has_voted: true,
            vote_choice: vote_for,
        };
        
        move_to(voter, vote_record);
    }

}
