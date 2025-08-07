module my_new_addr::TokenSnapshot {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;
    use std::table::{Self, Table};

   
    struct TokenAllowance has store, key {
        allowances: Table<address, u64>,  
    }

   
    public fun approve_transfer(
        owner: &signer, 
        spender: address, 
        amount: u64
    ) acquires TokenAllowance {
        let owner_addr = signer::address_of(owner); 
        
       
        if (!exists<TokenAllowance>(owner_addr)) {
            let allowance_table = TokenAllowance {
                allowances: table::new<address, u64>(),
            };
            move_to(owner, allowance_table);
        };

       
        let token_allowance = borrow_global_mut<TokenAllowance>(owner_addr);
        
       
        if (table::contains(&token_allowance.allowances, spender)) {
            let current_allowance = table::borrow_mut(&mut token_allowance.allowances, spender);
            *current_allowance = amount;
        } else {
            table::add(&mut token_allowance.allowances, spender, amount);
        };
    }

    public fun get_allowance(
        owner_addr: address, 
        spender: address
    ): u64 acquires TokenAllowance {
       
        if (!exists<TokenAllowance>(owner_addr)) {
            return 0
        };
        
        let token_allowance = borrow_global<TokenAllowance>(owner_addr);
        
      
        if (table::contains(&token_allowance.allowances, spender)) {
            *table::borrow(&token_allowance.allowances, spender)
        } else {
            0
        }
    }
}
