module fungible_token::plsh {
    use std::ascii;
    use std::string::{Self, String};
    use sui::balance::Supply;
    use sui::coin::{Self, Coin, TreasuryCap, CoinMetadata};
    use sui::event;

    public struct PLSH has drop{}

    public struct Capability has key, store {
        id: UID,
        capability: Option<TreasuryCap<PLSH>>,
    }

    public struct MintCap has key, store {
        id: UID,
    }

    public struct BurnCap has key, store {
        id: UID,
    }

    public struct MetadataCap has key, store {
        id: UID,
    }

    public struct GeneralCap has key, store {
        id: UID,
    }

    public struct EventMint has copy, drop {
        amount: u64,
        operator: address,
    }

    public struct EventBurn has copy, drop {
        amount: u64,
        operator: address,
    }

    public struct EventUpdateMetadata has copy, drop {
        key: String,
        value: String,
        operator: address,
    }

    public struct EventBurnCap has copy, drop {
        id: ID,
        cap: String,
        operator: address,
    }

    #[lint_allow(share_owned)]
    fun init(witness: PLSH, ctx: &mut TxContext) {
        let (treasury, metadata) = coin::create_currency(witness, 9, b"PLSH", b"Plash", b"Plash", option::none(), ctx);
        let cap = Capability {
            id: object::new(ctx),
            capability: option::some<TreasuryCap<PLSH>>(treasury),
        };
        transfer::public_share_object(metadata);
        transfer::public_share_object(cap);
        transfer::public_transfer(MintCap { id: object::new(ctx) }, tx_context::sender(ctx));
        transfer::public_transfer(BurnCap { id: object::new(ctx) }, tx_context::sender(ctx));
        transfer::public_transfer(MetadataCap { id: object::new(ctx) }, tx_context::sender(ctx));
        transfer::public_transfer(GeneralCap { id: object::new(ctx) }, tx_context::sender(ctx));
    }

    public fun mint(cap: &mut Capability, _mint: &MintCap, amount: u64, ctx: &mut TxContext): Coin<PLSH> {
        event::emit(EventMint {
            amount,
            operator: tx_context::sender(ctx),
        });
        cap.capability.borrow_mut<TreasuryCap<PLSH>>().mint<PLSH>(amount, ctx)
    }

    public entry fun mint_and_transfer(cap: &mut Capability, _mint: &MintCap, amount: u64, recipient: address, ctx: &mut TxContext) {
        cap.capability.borrow_mut<TreasuryCap<PLSH>>().mint_and_transfer<PLSH>(amount, recipient, ctx);
        event::emit(EventMint {
            amount,
            operator: tx_context::sender(ctx),
        });
    }

    public entry fun burn(cap: &mut Capability, _burn: &BurnCap, coin: Coin<PLSH>, ctx: &TxContext) {
        event::emit(EventBurn {
            amount: coin.value(),
            operator: tx_context::sender(ctx),
        });
        cap.capability.borrow_mut<TreasuryCap<PLSH>>().burn<PLSH>(coin);
    }

    public entry fun update_name(cap: &Capability, _meta: &MetadataCap, metadata: &mut CoinMetadata<PLSH>, name: String, ctx: &TxContext) {
        cap.capability.borrow<TreasuryCap<PLSH>>().update_name<PLSH>(metadata, name);
        event::emit(EventUpdateMetadata {
            key: string::utf8(b"name"),
            value: name,
            operator: tx_context::sender(ctx),
        });
    }

    public entry fun update_symbol(cap: &Capability, _meta: &MetadataCap, metadata: &mut CoinMetadata<PLSH>, symbol: ascii::String, ctx: &TxContext) {
        cap.capability.borrow<TreasuryCap<PLSH>>().update_symbol<PLSH>(metadata, symbol);
        event::emit(EventUpdateMetadata {
            key: string::utf8(b"symbol"),
            value: string::from_ascii(symbol),
            operator: tx_context::sender(ctx),
        });
    }

    public entry fun update_description(cap: &Capability, _meta: &MetadataCap, metadata: &mut CoinMetadata<PLSH>, description: String, ctx: &TxContext) {
        cap.capability.borrow<TreasuryCap<PLSH>>().update_description<PLSH>(metadata, description);
        event::emit(EventUpdateMetadata {
            key: string::utf8(b"description"),
            value: description,
            operator: tx_context::sender(ctx),
        });
    }

    public entry fun update_icon_url(cap: &Capability, _meta: &MetadataCap, metadata: &mut CoinMetadata<PLSH>, url: ascii::String, ctx: &TxContext) {
        cap.capability.borrow<TreasuryCap<PLSH>>().update_icon_url<PLSH>(metadata, url);
        event::emit(EventUpdateMetadata {
            key: string::utf8(b"icon_url"),
            value: string::from_ascii(url),
            operator: tx_context::sender(ctx),
        });
    }

    public fun total_supply(cap: &Capability, _cap: &GeneralCap): u64 {
        cap.capability.borrow<TreasuryCap<PLSH>>().total_supply<PLSH>()
    }

    public fun treasury_into_supply(cap: &mut Capability, _cap: &GeneralCap): Supply<PLSH> {
        cap.capability.extract<TreasuryCap<PLSH>>().treasury_into_supply<PLSH>()
    }

    public fun supply_immut(cap: &Capability, _cap: &GeneralCap): &Supply<PLSH> {
        cap.capability.borrow<TreasuryCap<PLSH>>().supply_immut<PLSH>()
    }

    public fun supply_mut(cap: &mut Capability, _cap: &GeneralCap): &mut Supply<PLSH> {
        cap.capability.borrow_mut<TreasuryCap<PLSH>>().supply_mut<PLSH>()
    }

    public fun delete_mint_cap(cap: MintCap, ctx: &TxContext) {
        let MintCap {id} = cap;
        event::emit(EventBurnCap {
            cap: string::utf8(b"MintCap"),
            id: id.uid_to_inner(),
            operator: tx_context::sender(ctx),
        });
        id.delete();
    }

    public fun delete_burn_cap(cap: BurnCap, ctx: &TxContext) {
        let BurnCap {id} = cap;
        event::emit(EventBurnCap {
            cap: string::utf8(b"BurnCap"),
            id: id.uid_to_inner(),
            operator: tx_context::sender(ctx),
        });
        id.delete();
    }

    public fun delete_metadata_cap(cap: MetadataCap, ctx: &TxContext) {
        let MetadataCap {id} = cap;
        event::emit(EventBurnCap {
            cap: string::utf8(b"MetadataCap"),
            id: id.uid_to_inner(),
            operator: tx_context::sender(ctx),
        });
        id.delete();
    }

    public fun delete_general_cap(cap: GeneralCap, ctx: &TxContext) {
        let GeneralCap {id} = cap;
        event::emit(EventBurnCap {
            cap: string::utf8(b"GeneralCap"),
            id: id.uid_to_inner(),
            operator: tx_context::sender(ctx),
        });
        id.delete();
    }

    #[test_only]
    public fun test_init(ctx: &mut TxContext) {
        init(PLSH{}, ctx)
    }
}
