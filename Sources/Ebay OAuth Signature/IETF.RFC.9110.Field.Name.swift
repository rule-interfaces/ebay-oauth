#if Signature
    import IETF_RFC_9110

    extension IETF.RFC.`9110`.Field.Name {
        static var signatureKey: Self { Self(unchecked: "x-ebay-signature-key") }
    }
#endif
