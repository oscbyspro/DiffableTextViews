//=----------------------------------------------------------------------------=
// This source file is part of the DiffableTextViews open source project.
//
// Copyright (c) 2022 Oscar Byström Ericsson
// Licensed under Apache License, Version 2.0
//
// See http://www.apache.org/licenses/LICENSE-2.0 for license information.
//=----------------------------------------------------------------------------=

#if DEBUG

@testable import DiffableTextKit
@testable import DiffableTextKitXPattern

import XCTest

//*============================================================================*
// MARK: * Style x Tests x Ignoring
//*============================================================================*

final class StyleTestsOnIgnoring: XCTestCase, StyleTests {
    
    //=------------------------------------------------------------------------=
    // MARK: State
    //=------------------------------------------------------------------------=
    
    let style = PatternTextStyle<String>
        .pattern("+## (###) ###-##-##")
        .placeholders("#") { $0.isASCII && $0.isNumber }
        .ignoring { $0 == " " || $0 == "-" }
    
    //=------------------------------------------------------------------------=
    // MARK: Tests
    //=------------------------------------------------------------------------=
    
    func testNone() {
        OKFormat___(" - ", format: "+## (###) ###-##-##")
        OKInterpret(" - ", format: "+## (###) ###-##-##", value: "")
    }
    
    func testSome() {
        OKFormat___(" 12 000-345 ", format: "+12 (000) 345-##-##")
        OKInterpret(" 12 000-345 ", format: "+12 (000) 345-##-##", value: "12000345")
    }
    
    func testFull() {
        OKFormat___("1 2 0 0 0 3 4 5 6 7 8 9 ", format: "+12 (000) 345-67-89")
        OKInterpret("1 2 0 0 0 3 4 5 6 7 8 9 ", format: "+12 (000) 345-67-89", value: "120003456789")
    }
    
    func testMore() {
        OKFormat___("12 000 345 67 89 000", format: "+12 (000) 345-67-89|000")
        OKInterpret("12 000 345 67 89 000", format: "+12 (000) 345-67-89", value: "120003456789")
    }
    
    func testNoneMismatch() {
        OKFormat___(" ABC", format: "+## (###) ###-##-##|ABC")
        OKInterpret(" ABC", format: "+## (###) ###-##-##", value: "")
    }
    
    func testSomeMismatch() {
        OKFormat___("12 000 345 ABC", format: "+12 (000) 345-##-##|ABC")
        OKInterpret("12 000 345 ABC", format: "+12 (000) 345-##-##", value: "12000345")
    }
    
    //=------------------------------------------------------------------------=
    // MARK: Tests x Resolve
    //=------------------------------------------------------------------------=
    
    func testResolveSkipsIgnoredCharacters() throws {
        let proposal = Proposal("", with: "12 000 345-67-89 ", in: Offset<Character>(0) ..< 0)
        let resolved = try style.resolve(proposal)
        
        XCTAssertEqual(resolved.value, "120003456789")
        XCTAssertEqual(resolved.snapshot.characters, "+12 (000) 345-67-89")
    }
    
    func testResolveThrowsOnOtherMismatches() {
        XCTAssertThrowsError(try style.resolve(Proposal("", with: "12 A", in: Offset<Character>(0) ..< 0)))
    }
    
    //=------------------------------------------------------------------------=
    // MARK: Tests x Comparisons
    //=------------------------------------------------------------------------=
    
    func testEquation() {
        let base = PatternTextStyle<String>("##")
        XCTAssertEqual(   base.ignoring { $0 == " " }, base.ignoring { $0 == " " })
        XCTAssertNotEqual(base.ignoring { $0 == " " }, base)
    }
}

#endif
