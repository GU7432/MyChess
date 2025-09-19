import SwiftUI
import Combine
import UIKit
import AudioToolbox

// MARK: - Sound Effects

struct SoundFX {
    // 這些是系統音效 ID（非公開 API 文件，但在實機上可用）
    // 若未來版本變動，可調整為你自己的音檔 + AVAudioPlayer
    private static let moveID: SystemSoundID = 1104   // Tock
    private static let captureID: SystemSoundID = 1057 // Tweet
    private static let checkID: SystemSoundID = 1005   // NewMail
    private static let winID: SystemSoundID = 1001     // ReceivedMessage
    private static let tapID: SystemSoundID = 1106     // Tock2

    static func playMove() { AudioServicesPlaySystemSound(moveID) }
    static func playCapture() { AudioServicesPlaySystemSound(captureID) }
    static func playCheck() { AudioServicesPlaySystemSound(checkID) }
    static func playWin() { AudioServicesPlaySystemSound(winID) }
    static func playTap() { AudioServicesPlaySystemSound(tapID) }
}

// MARK: - UI Theme Helpers

struct ThemePalette: Equatable {
    let name: String
    // Board squares
    let lightTop: Color
    let lightBottom: Color
    let darkTop: Color
    let darkBottom: Color

    // Accents
    let accent: Color
    let accentSoft: Color

    // Background
    let backgroundTop: Color
    let backgroundBottom: Color

    // Card
    let cardBackground: Color
}

enum BoardTheme: String, CaseIterable, Identifiable {
    case classic = "經典"
    case ocean = "海洋"
    case sunset = "夕陽"
    case mint = "薄荷"

    var id: String { rawValue }
}

struct ThemeLibrary {
    static let classic = ThemePalette(
        name: "經典",
        lightTop: Color(#colorLiteral(red: 0.95, green: 0.97, blue: 0.99, alpha: 1)),
        lightBottom: Color(#colorLiteral(red: 0.88, green: 0.92, blue: 0.97, alpha: 1)),
        darkTop: Color(#colorLiteral(red: 0.54, green: 0.67, blue: 0.58, alpha: 1)),
        darkBottom: Color(#colorLiteral(red: 0.43, green: 0.56, blue: 0.49, alpha: 1)),
        accent: Color(#colorLiteral(red: 0.99, green: 0.77, blue: 0.18, alpha: 1)),
        accentSoft: Color(#colorLiteral(red: 1.00, green: 0.88, blue: 0.45, alpha: 1)).opacity(0.25),
        backgroundTop: Color(#colorLiteral(red: 0.96, green: 0.97, blue: 1.00, alpha: 1)),
        backgroundBottom: Color(#colorLiteral(red: 0.90, green: 0.93, blue: 1.00, alpha: 1)),
        cardBackground: Color(.systemBackground)
    )

    static let ocean = ThemePalette(
        name: "海洋",
        lightTop: Color(#colorLiteral(red: 0.84, green: 0.94, blue: 0.98, alpha: 1)),
        lightBottom: Color(#colorLiteral(red: 0.74, green: 0.88, blue: 0.97, alpha: 1)),
        darkTop: Color(#colorLiteral(red: 0.13, green: 0.44, blue: 0.63, alpha: 1)),
        darkBottom: Color(#colorLiteral(red: 0.10, green: 0.35, blue: 0.54, alpha: 1)),
        accent: Color(#colorLiteral(red: 0.00, green: 0.67, blue: 0.83, alpha: 1)),
        accentSoft: Color(#colorLiteral(red: 0.00, green: 0.67, blue: 0.83, alpha: 1)).opacity(0.22),
        backgroundTop: Color(#colorLiteral(red: 0.86, green: 0.95, blue: 0.98, alpha: 1)),
        backgroundBottom: Color(#colorLiteral(red: 0.70, green: 0.87, blue: 0.98, alpha: 1)),
        cardBackground: Color.white.opacity(0.9)
    )

    static let sunset = ThemePalette(
        name: "夕陽",
        lightTop: Color(#colorLiteral(red: 1.00, green: 0.93, blue: 0.87, alpha: 1)),
        lightBottom: Color(#colorLiteral(red: 1.00, green: 0.85, blue: 0.75, alpha: 1)),
        darkTop: Color(#colorLiteral(red: 0.93, green: 0.52, blue: 0.38, alpha: 1)),
        darkBottom: Color(#colorLiteral(red: 0.80, green: 0.36, blue: 0.28, alpha: 1)),
        accent: Color(#colorLiteral(red: 0.98, green: 0.50, blue: 0.45, alpha: 1)),
        accentSoft: Color(#colorLiteral(red: 0.98, green: 0.50, blue: 0.45, alpha: 1)).opacity(0.22),
        backgroundTop: Color(#colorLiteral(red: 1.00, green: 0.93, blue: 0.88, alpha: 1)),
        backgroundBottom: Color(#colorLiteral(red: 1.00, green: 0.78, blue: 0.67, alpha: 1)),
        cardBackground: Color.white.opacity(0.92)
    )

    static let mint = ThemePalette(
        name: "薄荷",
        lightTop: Color(#colorLiteral(red: 0.91, green: 0.98, blue: 0.94, alpha: 1)),
        lightBottom: Color(#colorLiteral(red: 0.82, green: 0.96, blue: 0.89, alpha: 1)),
        darkTop: Color(#colorLiteral(red: 0.20, green: 0.67, blue: 0.49, alpha: 1)),
        darkBottom: Color(#colorLiteral(red: 0.15, green: 0.55, blue: 0.40, alpha: 1)),
        accent: Color(#colorLiteral(red: 0.11, green: 0.78, blue: 0.55, alpha: 1)),
        accentSoft: Color(#colorLiteral(red: 0.11, green: 0.78, blue: 0.55, alpha: 1)).opacity(0.2),
        backgroundTop: Color(#colorLiteral(red: 0.90, green: 0.98, blue: 0.95, alpha: 1)),
        backgroundBottom: Color(#colorLiteral(red: 0.78, green: 0.95, blue: 0.89, alpha: 1)),
        cardBackground: Color.white.opacity(0.92)
    )

    static func palette(for theme: BoardTheme) -> ThemePalette {
        switch theme {
        case .classic: return classic
        case .ocean: return ocean
        case .sunset: return sunset
        case .mint: return mint
        }
    }
}

// MARK: - Chess Types

enum PieceType: String, CaseIterable, Codable { case king, queen, rook, bishop, knight, pawn }
enum PieceColor: String, Codable { case white, black }

struct Piece: Hashable, Codable {
    let type: PieceType
    let color: PieceColor
}

struct Move: Hashable {
    let from: Int
    let to: Int
    var promotion: PieceType? = nil
}

// MARK: - Game State

final class GameState: ObservableObject {
    @Published var board: [Piece?] = Array(repeating: nil, count: 64)
    @Published var turn: PieceColor = .white
    @Published var selected: Int? = nil
    @Published var legalDestinations: Set<Int> = []
    @Published var statusText: String = "白方行棋"
    @Published var history: [([Piece?], PieceColor)] = []

    // Castling rights
    @Published var canCastleWhiteKingSide = true
    @Published var canCastleWhiteQueenSide = true
    @Published var canCastleBlackKingSide = true
    @Published var canCastleBlackQueenSide = true

    // Resign state
    @Published var resignWinner: PieceColor? = nil

    init() {
        reset()
    }

    func reset() {
        // Setup initial pieces
        board = Array(repeating: nil, count: 64)
        let whiteBack: [PieceType] = [.rook, .knight, .bishop, .queen, .king, .bishop, .knight, .rook]
        let blackBack = whiteBack
        for file in 0..<8 {
            board[index(file, 0)] = Piece(type: whiteBack[file], color: .white)
            board[index(file, 1)] = Piece(type: .pawn, color: .white)
            board[index(file, 6)] = Piece(type: .pawn, color: .black)
            board[index(file, 7)] = Piece(type: blackBack[file], color: .black)
        }
        turn = .white
        selected = nil
        legalDestinations = []
        statusText = "白方行棋"
        history.removeAll()
        // reset castling rights
        canCastleWhiteKingSide = true
        canCastleWhiteQueenSide = true
        canCastleBlackKingSide = true
        canCastleBlackQueenSide = true
        // reset resign state
        resignWinner = nil
    }

    func index(_ file: Int, _ rank: Int) -> Int { rank * 8 + file }
    func file(_ idx: Int) -> Int { idx % 8 }
    func rank(_ idx: Int) -> Int { idx / 8 }
    func inBounds(_ file: Int, _ rank: Int) -> Bool { (0..<8).contains(file) && (0..<8).contains(rank) }

    func piece(at idx: Int) -> Piece? { board[idx] }

    func selectSquare(_ idx: Int) {
        withAnimation(.easeInOut(duration: 0.18)) {
            if let sel = selected, legalDestinations.contains(idx) {
                movePiece(from: sel, to: idx)
                selected = nil
                legalDestinations.removeAll()
                return
            }
            if let p = piece(at: idx), p.color == turn {
                selected = idx
                legalDestinations = Set(generateLegalMoves(from: idx).map { $0.to })
            }
            else {
                selected = nil
                legalDestinations.removeAll()
            }
        }
    }

    func movePiece(from: Int, to: Int) {
        // Save history for undo
        history.append((board, turn))

        guard var moving = board[from] else { return }
        let fromFile = file(from), fromRank = rank(from)
        let toFile = file(to), toRank = rank(to)

        // Pawn promotion (auto-queen)
        let destRank = toRank
        if moving.type == .pawn {
            if moving.color == .white && destRank == 7 { moving = Piece(type: .queen, color: .white) }
            if moving.color == .black && destRank == 0 { moving = Piece(type: .queen, color: .black) }
        }

        // Handle castling
        let isCastling = (moving.type == .king && abs(toFile - fromFile) == 2)
        if isCastling {
            if toFile == 6 {
                let rookFrom = index(7, fromRank)
                let rookTo = index(5, fromRank)
                board[rookTo] = board[rookFrom]
                board[rookFrom] = nil
            }
            if toFile == 2 {
                let rookFrom = index(0, fromRank)
                let rookTo = index(3, fromRank)
                board[rookTo] = board[rookFrom]
                board[rookFrom] = nil
            }
        }

        // Determine capture (based on previous board before moving)
        var didCapture = false
        if let (prevBoard, _) = history.last {
            if let captured = prevBoard[to] {
                didCapture = true
                // Captured rook rights
                if captured.type == .rook {
                    if toFile == 0 && toRank == 0 { canCastleWhiteQueenSide = false }
                    if toFile == 7 && toRank == 0 { canCastleWhiteKingSide = false }
                    if toFile == 0 && toRank == 7 { canCastleBlackQueenSide = false }
                    if toFile == 7 && toRank == 7 { canCastleBlackKingSide = false }
                }
            }
        }

        // Move the piece
        board[to] = moving
        board[from] = nil

        // Update castling rights
        if moving.type == .king {
            if moving.color == .white { canCastleWhiteKingSide = false; canCastleWhiteQueenSide = false }
            else { canCastleBlackKingSide = false; canCastleBlackQueenSide = false }
        }
        if moving.type == .rook {
            if fromFile == 0 && fromRank == 0 { canCastleWhiteQueenSide = false }
            if fromFile == 7 && fromRank == 0 { canCastleWhiteKingSide = false }
            if fromFile == 0 && fromRank == 7 { canCastleBlackQueenSide = false }
            if fromFile == 7 && fromRank == 7 { canCastleBlackKingSide = false }
        }

        // Play move sound
        if didCapture {
            SoundFX.playCapture()
        } else {
            SoundFX.playMove()
        }

        turn = (turn == .white) ? .black : .white
        updateStatus()
    }

    func undo() {
        guard let last = history.popLast() else { return }
        withAnimation(.easeInOut(duration: 0.18)) {
            self.board = last.0
            self.turn = last.1
            self.selected = nil
            self.legalDestinations.removeAll()
            updateStatus(force: true)
        }
    }

    func resign(by color: PieceColor) {
        let winner = opposite(of: color)
        resignWinner = winner
        statusText = (color == .white ? "白方" : "黑方") + "投降，" + (winner == .white ? "白方" : "黑方") + "獲勝！"
    }

    // MARK: - Status / Check / Mate

    func updateStatus(force: Bool = false) {
        let current = turn
        let opp: PieceColor = (turn == .white) ? .black : .white
        let inCheck = isKingInCheck(color: current)
        let hasMove = allLegalMoves(for: current).isEmpty == false
        if !hasMove {
            if inCheck {
                statusText = (current == .white ? "白方" : "黑方") + "被將死。" + (opp == .white ? "白方" : "黑方") + "獲勝！"
            } else {
                statusText = "逼和。和局。"
            }
        } else {
            if inCheck {
                statusText = (current == .white ? "白方" : "黑方") + "行棋 – 將軍！"
            } else if !force {
                statusText = (current == .white ? "白方" : "黑方") + "行棋"
            }
        }
    }

    func isKingInCheck(color: PieceColor) -> Bool {
        guard let kingIndex = board.firstIndex(where: { $0?.type == .king && $0?.color == color }) else { return false }
        return isSquareAttacked(index: kingIndex, by: opposite(of: color))
    }

    func opposite(of c: PieceColor) -> PieceColor { c == .white ? .black : .white }

    func isSquareAttacked(index target: Int, by attacker: PieceColor) -> Bool {
        // Knights
        let knightOffsets = [(1,2),(2,1),(-1,2),(-2,1),(1,-2),(2,-1),(-1,-2),(-2,-1)]
        for (dx, dy) in knightOffsets {
            let f = file(target) + dx, r = rank(target) + dy
            if inBounds(f,r) { if let p = board[index(f,r)], p.color == attacker && p.type == .knight { return true } }
        }
        // Kings (adjacent)
        for dr in -1...1 { for df in -1...1 where !(dr == 0 && df == 0) {
            let f = file(target)+df, r = rank(target)+dr
            if inBounds(f,r) { if let p = board[index(f,r)], p.color == attacker && p.type == .king { return true } }
        }}
        // Sliding pieces
        let rookDirs = [(1,0),(-1,0),(0,1),(0,-1)]
        let bishopDirs = [(1,1),(1,-1),(-1,1),(-1,-1)]
        for (dx,dy) in rookDirs {
            var f = file(target)+dx, r = rank(target)+dy
            while inBounds(f,r) {
                let i = index(f,r)
                if let p = board[i] {
                    if p.color == attacker && (p.type == .rook || p.type == .queen) { return true }
                    break
                }
                f += dx; r += dy
            }
        }
        for (dx,dy) in bishopDirs {
            var f = file(target)+dx, r = rank(target)+dy
            while inBounds(f,r) {
                let i = index(f,r)
                if let p = board[i] {
                    if p.color == attacker && (p.type == .bishop || p.type == .queen) { return true }
                    break
                }
                f += dx; r += dy
            }
        }
        // Pawns
        if attacker == .white {
            for (dx,dy) in [(1,-1),(-1,-1)] {
                let f = file(target)+dx, r = rank(target)+dy
                if inBounds(f,r) { if let p = board[index(f,r)], p.color == .white && p.type == .pawn { return true } }
            }
        } else {
            for (dx,dy) in [(1,1),(-1,1)] {
                let f = file(target)+dx, r = rank(target)+dy
                if inBounds(f,r) { if let p = board[index(f,r)], p.color == .black && p.type == .pawn { return true } }
            }
        }
        return false
    }

    // MARK: - Move Generation

    enum CastleSide { case king, queen }

    func canCastleAllowed(color: PieceColor, side: CastleSide, kingFrom: Int) -> Bool {
        if isKingInCheck(color: color) { return false }
        let r = (color == .white) ? 0 : 7
        if side == .king {
            let between = [index(5, r), index(6, r)]
            guard between.allSatisfy({ board[$0] == nil }) else { return false }
            for sq in between {
                let old = board
                if let k = old[kingFrom] { board[kingFrom] = nil; board[sq] = k }
                let attacked = isSquareAttacked(index: sq, by: opposite(of: color))
                board = old
                if attacked { return false }
            }
            guard let rook = board[index(7, r)], rook.type == .rook && rook.color == color else { return false }
            return true
        } else {
            let between = [index(3, r), index(2, r), index(1, r)]
            guard between.allSatisfy({ board[$0] == nil }) else { return false }
            for sq in [index(3, r), index(2, r)] {
                let old = board
                if let k = old[kingFrom] { board[kingFrom] = nil; board[sq] = k }
                let attacked = isSquareAttacked(index: sq, by: opposite(of: color))
                board = old
                if attacked { return false }
            }
            guard let rook = board[index(0, r)], rook.type == .rook && rook.color == color else { return false }
            return true
        }
    }

    func generatePseudoMoves(from idx: Int) -> [Move] {
        guard let piece = board[idx] else { return [] }
        var moves: [Move] = []
        let f0 = file(idx), r0 = rank(idx)
        switch piece.type {
        case .pawn:
            let dir = (piece.color == .white) ? 1 : -1
            let startRank = (piece.color == .white) ? 1 : 6
            let oneR = r0 + dir
            if inBounds(f0, oneR) && board[index(f0, oneR)] == nil {
                let to1 = index(f0, oneR)
                var m = Move(from: idx, to: to1)
                if (piece.color == .white && oneR == 7) || (piece.color == .black && oneR == 0) { m.promotion = .queen }
                moves.append(m)
                let twoR = r0 + dir*2
                if r0 == startRank && inBounds(f0, twoR) && board[index(f0, twoR)] == nil {
                    moves.append(Move(from: idx, to: index(f0, twoR)))
                }
            }
            for df in [-1, 1] {
                let cf = f0 + df, cr = r0 + dir
                if inBounds(cf, cr) {
                    let dest = index(cf, cr)
                    if let target = board[dest], target.color != piece.color {
                        var m = Move(from: idx, to: dest)
                        if (piece.color == .white && cr == 7) || (piece.color == .black && cr == 0) { m.promotion = .queen }
                        moves.append(m)
                    }
                }
            }
        case .knight:
            let offsets = [(1,2),(2,1),(-1,2),(-2,1),(1,-2),(2,-1),(-1,-2),(-2,-1)]
            for (dx,dy) in offsets {
                let f = f0+dx, r = r0+dy
                if inBounds(f,r) {
                    let dest = index(f,r)
                    if board[dest]?.color != piece.color { moves.append(Move(from: idx, to: dest)) }
                }
            }
        case .bishop:
            moves += slide(from: idx, directions: [(1,1),(1,-1),(-1,1),(-1,-1)])
        case .rook:
            moves += slide(from: idx, directions: [(1,0),(-1,0),(0,1),(0,-1)])
        case .queen:
            moves += slide(from: idx, directions: [(1,0),(-1,0),(0,1),(0,-1),(1,1),(1,-1),(-1,1),(-1,-1)])
        case .king:
            for dr in -1...1 { for df in -1...1 where !(dr == 0 && df == 0) {
                let f = f0+df, r = r0+dr
                if inBounds(f,r) {
                    let dest = index(f,r)
                    if board[dest]?.color != piece.color { moves.append(Move(from: idx, to: dest)) }
                }
            }}
            if piece.color == .white {
                if canCastleWhiteKingSide && canCastleAllowed(color: .white, side: .king, kingFrom: idx) {
                    moves.append(Move(from: idx, to: index(6, 0)))
                }
                if canCastleWhiteQueenSide && canCastleAllowed(color: .white, side: .queen, kingFrom: idx) {
                    moves.append(Move(from: idx, to: index(2, 0)))
                }
            } else {
                if canCastleBlackKingSide && canCastleAllowed(color: .black, side: .king, kingFrom: idx) {
                    moves.append(Move(from: idx, to: index(6, 7)))
                }
                if canCastleBlackQueenSide && canCastleAllowed(color: .black, side: .queen, kingFrom: idx) {
                    moves.append(Move(from: idx, to: index(2, 7)))
                }
            }
        }
        return moves
    }

    func slide(from idx: Int, directions: [(Int,Int)]) -> [Move] {
        var res: [Move] = []
        guard let piece = board[idx] else { return res }
        for (dx,dy) in directions {
            var f = file(idx) + dx
            var r = rank(idx) + dy
            while inBounds(f,r) {
                let j = index(f,r)
                if let q = board[j] {
                    if q.color != piece.color { res.append(Move(from: idx, to: j)) }
                    break
                } else {
                    res.append(Move(from: idx, to: j))
                }
                f += dx; r += dy
            }
        }
        return res
    }

    func generateLegalMoves(from idx: Int) -> [Move] {
        guard let piece = board[idx], piece.color == turn else { return [] }
        let pseudo = generatePseudoMoves(from: idx)
        return pseudo.filter { isMoveLegal($0) }
    }

    func isMoveLegal(_ m: Move) -> Bool {
        var copy = board
        var moving = copy[m.from]!
        if let promo = m.promotion, moving.type == .pawn { moving = Piece(type: promo, color: moving.color) }
        copy[m.to] = moving
        copy[m.from] = nil
        let color = moving.color
        let kingIndex: Int? = {
            if moving.type == .king { return m.to }
            return copy.firstIndex(where: { $0?.type == .king && $0?.color == color })
        }()
        guard let k = kingIndex else { return false }
        let old = board
        board = copy
        let attacked = isSquareAttacked(index: k, by: opposite(of: color))
        board = old
        return !attacked
    }

    func allLegalMoves(for color: PieceColor) -> [Move] {
        var all: [Move] = []
        for i in 0..<64 { if let p = board[i], p.color == color { all += generateLegalMoves(from: i) } }
        return all
    }

    func glyph(for piece: Piece) -> String {
        switch (piece.type, piece.color) {
        case (.king, .white): return "♔"
        case (.queen, .white): return "♕"
        case (.rook, .white): return "♖"
        case (.bishop, .white): return "♗"
        case (.knight, .white): return "♘"
        case (.pawn, .white): return "♙"
        case (.king, .black): return "♚"
        case (.queen, .black): return "♛"
        case (.rook, .black): return "♜"
        case (.bishop, .black): return "♝"
        case (.knight, .black): return "♞"
        case (.pawn, .black): return "♟︎"
        }
    }
}

// MARK: - Clock

final class ChessClock: ObservableObject {
    @Published var totalSeconds: TimeInterval
    @Published var remainingWhite: TimeInterval
    @Published var remainingBlack: TimeInterval
    @Published var runningColor: PieceColor? = nil
    @Published var flagWinner: PieceColor? = nil

    private var lastTick: Date?

    init(minutes: Int = 5) {
        let total = TimeInterval(minutes * 60)
        self.totalSeconds = total
        self.remainingWhite = total
        self.remainingBlack = total
    }

    func setTotal(minutes: Int) {
        let total = TimeInterval(max(0, minutes) * 60)
        totalSeconds = total
        reset()
    }

    func reset() {
        remainingWhite = totalSeconds
        remainingBlack = totalSeconds
        runningColor = nil
        flagWinner = nil
        lastTick = nil
    }

    func start(for color: PieceColor) {
        guard flagWinner == nil else { return }
        runningColor = color
        lastTick = Date()
    }

    func pause() {
        tick()
        runningColor = nil
        lastTick = nil
    }

    func switchTurn(to color: PieceColor) {
        guard flagWinner == nil else { return }
        tick()
        runningColor = color
        lastTick = Date()
    }

    func tick(now: Date = Date()) {
        guard let running = runningColor, let last = lastTick, flagWinner == nil else { return }
        let delta = now.timeIntervalSince(last)
        guard delta > 0 else { return }
        lastTick = now

        if running == .white {
            remainingWhite = max(0, remainingWhite - delta)
            if remainingWhite <= 0 {
                runningColor = nil
                flagWinner = .black
            }
        } else {
            remainingBlack = max(0, remainingBlack - delta)
            if remainingBlack <= 0 {
                runningColor = nil
                flagWinner = .white
            }
        }
    }

    func formatted(_ t: TimeInterval) -> String {
        let s = max(0, Int(t.rounded()))
        let m = s / 60
        let r = s % 60
        return String(format: "%02d:%02d", m, r)
    }
}

// MARK: - UI helpers

private struct SecondaryButtonStyle: ButtonStyle {
    var tint: Color = .blue
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.callout.weight(.semibold))
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(tint.opacity(configuration.isPressed ? 0.20 : 0.12))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(tint.opacity(0.35), lineWidth: 1)
            )
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

private struct PillModifier: ViewModifier {
    let fill: Color
    func body(content: Content) -> some View {
        content
            .padding(.vertical, 6)
            .padding(.horizontal, 10)
            .background(
                Capsule(style: .continuous)
                    .fill(fill.opacity(0.16))
            )
    }
}

private struct SoftCardModifier: ViewModifier {
    let background: Color
    func body(content: Content) -> some View {
        content
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(background)
                    .shadow(color: .black.opacity(0.10), radius: 12, x: 0, y: 8)
                    .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
            )
    }
}

private extension View {
    func pill(fill: Color) -> some View { modifier(PillModifier(fill: fill)) }
    func softCard(background: Color) -> some View { modifier(SoftCardModifier(background: background)) }
}

// MARK: - Confetti Effect

private struct ConfettiView: UIViewRepresentable {
    let duration: TimeInterval
    let colors: [UIColor]

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false

        let emitter = CAEmitterLayer()
        emitter.emitterPosition = CGPoint(x: UIScreen.main.bounds.midX, y: -10)
        emitter.emitterShape = .line
        emitter.emitterSize = CGSize(width: UIScreen.main.bounds.width, height: 2)

        let template = CAEmitterCell()
        template.birthRate = 0
        template.lifetime = 4.5
        template.velocity = 220
        template.velocityRange = 60
        template.emissionLongitude = .pi
        template.emissionRange = .pi / 8
        template.spin = 3.5
        template.spinRange = 2.0
        template.scale = 0.6
        template.scaleRange = 0.3
        template.alphaRange = 0.2
        template.alphaSpeed = -0.25

        var cells: [CAEmitterCell] = []
        for color in colors {
            let rect = template.copy() as! CAEmitterCell
            rect.contents = UIImage(systemName: "rectangle.fill")?.withTintColor(color, renderingMode: .alwaysOriginal).cgImage
            rect.color = color.cgColor
            rect.birthRate = 40
            cells.append(rect)

            let circle = template.copy() as! CAEmitterCell
            circle.contents = UIImage(systemName: "circle.fill")?.withTintColor(color, renderingMode: .alwaysOriginal).cgImage
            circle.color = color.cgColor
            circle.birthRate = 30
            cells.append(circle)

            let triangle = template.copy() as! CAEmitterCell
            triangle.contents = UIImage(systemName: "triangle.fill")?.withTintColor(color, renderingMode: .alwaysOriginal).cgImage
            triangle.color = color.cgColor
            triangle.birthRate = 30
            cells.append(triangle)
        }

        emitter.emitterCells = cells
        view.layer.addSublayer(emitter)

        DispatchQueue.main.async {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            emitter.beginTime = CACurrentMediaTime()
            CATransaction.commit()
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            emitter.birthRate = 0
            emitter.emitterCells?.forEach { $0.birthRate = 0 }
            CATransaction.commit()
        }

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}

// MARK: - UI

struct ChessView: View {
    @StateObject private var game = GameState()
    @StateObject private var clock = ChessClock(minutes: 5)

    @State private var selectedTheme: BoardTheme = .classic
    @State private var showClockSheet = false
    @State private var inputMinutes: Int = 5
    @State private var isFlipped: Bool = false
    @State private var showCheckBanner: Bool = false
    @State private var showWinBanner: Bool = false
    @State private var winBannerMessage: String = ""
    @State private var showConfetti: Bool = false
    @State private var lastShownWinFor: PieceColor? = nil
    @State private var showThemePicker: Bool = false

    // AI 對戰
    @State private var aiEnabled: Bool = false
    @State private var aiColor: PieceColor = .black

    var palette: ThemePalette { ThemeLibrary.palette(for: selectedTheme) }

    // 動態背景（依行棋方白/黑做柔和光暈疊加）
    @ViewBuilder
    var dynamicBackground: some View {
        ZStack {
            // 主題底色
            LinearGradient(colors: [palette.backgroundTop, palette.backgroundBottom],
                           startPoint: .topLeading, endPoint: .bottomTrailing)

            // 中央光暈（白/黑）
            let isWhiteTurn = game.turn == .white
            // 白方：用 screen 疊加讓畫面變亮；黑方：用 multiply 疊加讓畫面變暗
            RadialGradient(
                colors: isWhiteTurn
                    ? [Color.white.opacity(0.85), Color.white.opacity(0.0)]
                    : [Color.black.opacity(0.80), Color.black.opacity(0.0)],
                center: .center,
                startRadius: 0,
                endRadius: 900
            )
            .blendMode(isWhiteTurn ? .screen : .multiply)

            // 邊緣暈影，讓視覺更聚焦
            LinearGradient(
                colors: [
                    Color.black.opacity(0.18),
                    Color.clear,
                    Color.clear,
                    Color.black.opacity(0.18)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .blendMode(.multiply)
        }
        .ignoresSafeArea()
        // 回合切換時平滑動畫
        .animation(.easeInOut(duration: 0.4), value: game.turn)
    }

    var body: some View {
        ZStack {
            dynamicBackground

            VStack(spacing: 16) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(game.statusText)
                        .font(.callout.weight(.medium))
                        .pill(fill: palette.accent)
                    Spacer()

                    // 電腦對戰設定
                    Menu {
                        Button("玩家執白") {
                            aiEnabled = true
                            aiColor = .black
                            impact(); SoundFX.playTap()
                            maybeTriggerAIMoveIfNeeded()
                        }
                        Button("玩家執黑") {
                            aiEnabled = true
                            aiColor = .white
                            impact(); SoundFX.playTap()
                            maybeTriggerAIMoveIfNeeded()
                        }
                        Divider()
                        Button("關閉電腦", role: .destructive) {
                            aiEnabled = false
                            impact(); SoundFX.playTap()
                        }
                    } label: {
                        Label(aiEnabled ? (aiColor == .white ? "電腦: 白方" : "電腦: 黑方") : "電腦", systemImage: "cpu")
                            .labelStyle(.titleAndIcon)
                    }
                    .buttonStyle(SecondaryButtonStyle(tint: palette.accent))
                }
                .padding(.horizontal)

                HStack(spacing: 10) {
                    Button {
                        showThemePicker = true
                        impact(); SoundFX.playTap()
                    } label: {
                        Image(systemName: "paintpalette.fill")
                            .foregroundStyle(palette.accent)
                            .font(.title3)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(palette.accent.opacity(0.12))
                            )
                    }
                    .popover(isPresented: $showThemePicker) {
                        VStack(spacing: 16) {
                            Text("主題")
                                .font(.headline)
                            Picker("主題", selection: $selectedTheme) {
                                ForEach(BoardTheme.allCases) { t in
                                    Text(t.rawValue).tag(t)
                                }
                            }
                            .pickerStyle(.segmented)
                            .padding(.horizontal)

                            Button("關閉") {
                                showThemePicker = false
                                SoundFX.playTap()
                            }
                            .buttonStyle(SecondaryButtonStyle(tint: palette.accent))
                        }
                        .padding()
                        .presentationDetents([.height(180)])
                    }

                    Spacer(minLength: 8)

                    Button {
                        inputMinutes = max(1, Int(clock.totalSeconds / 60))
                        showClockSheet = true
                        impact(); SoundFX.playTap()
                    } label: {
                        Label("計時", systemImage: "timer")
                    }
                    .buttonStyle(SecondaryButtonStyle(tint: palette.accent))
                }
                .padding(.horizontal)

                HStack {
                    timeView(title: "白方", time: clock.formatted(clock.remainingWhite), active: clock.runningColor == .white, color: .white)
                    Spacer()
                    timeView(title: "黑方", time: clock.formatted(clock.remainingBlack), active: clock.runningColor == .black, color: .black)
                }
                .padding(.horizontal)

                Spacer(minLength: 0)

                boardView
                    .rotationEffect(.degrees(isFlipped ? 180 : 0))
                    .animation(.easeInOut(duration: 0.25), value: isFlipped)
                    .softCard(background: palette.cardBackground)
                    .padding(.horizontal)
                    .overlay(resultOverlay)
                    // 電腦回合時阻擋使用者操作
                    .allowsHitTesting(!(aiEnabled && game.turn == aiColor))

                Spacer(minLength: 0)

                HStack(spacing: 12) {
                    Button("重置") {
                        newGame()
                        impact(); SoundFX.playTap()
                        maybeTriggerAIMoveIfNeeded()
                    }
                    .buttonStyle(SecondaryButtonStyle(tint: palette.accent))

                    Button(clock.runningColor == nil ? "開始" : "暫停") {
                        if clock.runningColor == nil {
                            clock.start(for: game.turn)
                            maybeTriggerAIMoveIfNeeded()
                        } else {
                            clock.pause()
                        }
                        impact(); SoundFX.playTap()
                    }
                    .buttonStyle(SecondaryButtonStyle(tint: palette.accent))

                    Button("悔棋") {
                        game.undo()
                        impact(); SoundFX.playTap()
                    }
                    .buttonStyle(SecondaryButtonStyle(tint: palette.accent))

                    Button("翻轉") {
                        isFlipped.toggle()
                        impact(); SoundFX.playTap()
                    }
                    .buttonStyle(SecondaryButtonStyle(tint: palette.accent))

                    Button("投降") {
                        guard clock.flagWinner == nil, game.resignWinner == nil else { return }
                        game.resign(by: game.turn)
                        clock.pause()
                        // 直接觸發勝利特效（不要只依賴 statusText）
                        triggerWinEffectsIfNeeded()
                        impact(); SoundFX.playTap()
                    }
                    .buttonStyle(SecondaryButtonStyle(tint: .red))

                    Spacer()
                }
                .padding(.horizontal)
            }
            .padding(.vertical, 10)

            if showCheckBanner {
                Text("將軍！")
                    .font(.system(size: 48, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.black.opacity(0.72))
                            .shadow(color: .black.opacity(0.25), radius: 20, x: 0, y: 10)
                    )
                    .transition(.asymmetric(insertion: .scale.combined(with: .opacity),
                                            removal: .opacity))
                    .allowsHitTesting(false)
            }

            if showWinBanner {
                Text(winBannerMessage)
                    .font(.system(size: 48, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.black.opacity(0.78))
                            .shadow(color: .black.opacity(0.28), radius: 22, x: 0, y: 12)
                    )
                    .transition(.asymmetric(insertion: .scale.combined(with: .opacity),
                                            removal: .opacity))
                    .allowsHitTesting(false)
            }

            if showConfetti {
                ConfettiView(
                    duration: 1.5,
                    colors: [
                        UIColor.systemYellow,
                        UIColor.systemPink,
                        UIColor.systemGreen,
                        UIColor.systemBlue,
                        UIColor.systemOrange,
                        UIColor.systemPurple
                    ]
                )
                .ignoresSafeArea()
                .transition(.opacity)
                .allowsHitTesting(false)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: selectedTheme)
        .onReceive(Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()) { _ in
            clock.tick()
        }
        .onChange(of: game.turn) { _, newTurn in
            if clock.runningColor != nil {
                clock.switchTurn(to: newTurn)
            }
            if game.allLegalMoves(for: newTurn).isEmpty {
                clock.pause()
            }
            // 回合切換時判斷是否已經結束（將死），若是則觸發勝利特效
            triggerWinEffectsIfNeeded()
            // 輪到電腦就思考
            maybeTriggerAIMoveIfNeeded()
        }
        .onChange(of: clock.flagWinner) { _, winner in
            guard let w = winner else { return }
            let loser: PieceColor = (w == .white) ? .black : .white
            game.statusText = "時間到！" + (loser == .white ? "白方" : "黑方") + "判負，" + (w == .white ? "白方" : "黑方") + "獲勝！"
            // 旗落當下也直接觸發勝利特效
            triggerWinEffectsIfNeeded()
        }
        .onChange(of: game.statusText) { _, newText in
            // 只處理「將軍」提示
            let isCheck = newText.contains("將軍")
            let isGameOver = clock.flagWinner != nil || game.resignWinner != nil || isCheckmateNow()
            if isCheck && !isGameOver {
                showCheckBanner = true
                SoundFX.playCheck()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                    withAnimation(.easeOut(duration: 0.5)) {
                        showCheckBanner = false
                    }
                }
            }
            // 若文字包含「獲勝」，補一次觸發勝利特效，避免漏掉 Confetti
            if newText.contains("獲勝") {
                triggerWinEffectsIfNeeded()
            }
        }
        .onAppear {
            maybeTriggerAIMoveIfNeeded()
        }
        .sheet(isPresented: $showClockSheet) {
            clockSheet
        }
    }

    // 獨立觸發勝利特效，避免依賴 statusText 的變化時機
    func triggerWinEffectsIfNeeded() {
        guard let winner = currentWinner(), lastShownWinFor != winner else { return }
        winBannerMessage = (winner == .white) ? "白方獲勝" : "黑方獲勝"
        lastShownWinFor = winner
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        SoundFX.playWin()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
            showWinBanner = true
            showConfetti = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.easeOut(duration: 0.5)) {
                showWinBanner = false
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeOut(duration: 0.4)) {
                showConfetti = false
            }
        }
    }

    // Determine winner precisely
    func currentWinner() -> PieceColor? {
        if let w = clock.flagWinner { return w }
        if let w = game.resignWinner { return w }
        let noMoves = game.allLegalMoves(for: game.turn).isEmpty
        let inCheck = game.isKingInCheck(color: game.turn)
        if noMoves && inCheck {
            return game.opposite(of: game.turn)
        }
        return nil
    }

    func isCheckmateNow() -> Bool {
        let noMoves = game.allLegalMoves(for: game.turn).isEmpty
        let inCheck = game.isKingInCheck(color: game.turn)
        return noMoves && inCheck
    }

    func impact() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }

    func newGame() {
        game.reset()
        clock.reset()
        lastShownWinFor = nil
        showWinBanner = false
        showConfetti = false
        showCheckBanner = false
    }

    var resultOverlay: some View {
        Group {
            if let winner = clock.flagWinner {
                overlayView(title: "時間到", winner: winner)
            } else if let winner = game.resignWinner {
                overlayView(title: "投降", winner: winner)
            }
        }
    }

    func overlayView(title: String, winner: PieceColor) -> some View {
        ZStack {
            Color.black.opacity(0.25).ignoresSafeArea()
            VStack(spacing: 8) {
                Text(title)
                    .font(.title3.bold())
                Text((winner == .white ? "白方" : "黑方") + "獲勝")
                    .font(.headline)
                Button("新局") {
                    newGame()
                    impact(); SoundFX.playTap()
                    maybeTriggerAIMoveIfNeeded()
                }
                .buttonStyle(SecondaryButtonStyle(tint: palette.accent))
                .padding(.top, 6)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color(.systemBackground))
            )
        }
    }

    func timeView(title: String, time: String, active: Bool, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "circle.fill").foregroundStyle(color)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.caption).foregroundStyle(.secondary)
                Text(time)
                    .font(.system(.title3, design: .monospaced).weight(active ? .bold : .regular))
                    .foregroundStyle(active ? palette.accent : .primary)
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
        .background(
            Capsule(style: .continuous)
                .fill(active ? palette.accent.opacity(0.12) : Color.gray.opacity(0.12))
        )
    }

    // MARK: - Board

    func isLightSquare(file: Int, rank: Int) -> Bool { (file + rank) % 2 == 0 }

    func piecePlateColor(isLight: Bool) -> Color {
        return isLight ? Color.black.opacity(0.10) : Color.white.opacity(0.18)
    }

    func legalMarkerStrokePair() -> (Color, Color) {
        return (.white.opacity(0.95), .black.opacity(0.9))
    }

    var boardView: some View {
        GeometryReader { geom in
            let square = geom.size.width / 8
            VStack(spacing: 0) {
                ForEach((0...7).reversed(), id: \.self) { rank in
                    HStack(spacing: 0) {
                        ForEach(0..<8) { file in
                            let idx = game.index(file, rank)
                            let isLight = isLightSquare(file: file, rank: rank)
                            let hasPiece = game.piece(at: idx) != nil
                            let isLegal = game.legalDestinations.contains(idx)
                            let isCapture: Bool = {
                                guard isLegal, let sel = game.selected, let moving = game.piece(at: sel) else { return false }
                                if let target = game.piece(at: idx) { return target.color != moving.color }
                                return false
                            }()

                            ZStack {
                                squareGradient(file: file, rank: rank)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .strokeBorder(Color.black.opacity(0.06), lineWidth: 0.5)

                                if isLegal {
                                    let (wStroke, bStroke) = legalMarkerStrokePair()
                                    if isCapture {
                                        Circle()
                                            .stroke(palette.accent.opacity(0.85), lineWidth: 6)
                                            .padding(square * 0.16)
                                            .shadow(color: palette.accent.opacity(0.35), radius: 6, x: 0, y: 1)
                                            .overlay(
                                                Circle().stroke(wStroke, lineWidth: 1.5).padding(square * 0.16)
                                            )
                                            .overlay(
                                                Circle().stroke(bStroke.opacity(0.8), lineWidth: 0.8).padding(square * 0.16)
                                            )
                                            .transition(.scale.combined(with: .opacity))
                                    } else {
                                        Circle()
                                            .fill(palette.accent.opacity(0.65))
                                            .frame(width: square * 0.22, height: square * 0.22)
                                            .shadow(color: palette.accent.opacity(0.35), radius: 4, x: 0, y: 1)
                                            .overlay(
                                                Circle().stroke(wStroke, lineWidth: 1.0)
                                            )
                                            .overlay(
                                                Circle().stroke(bStroke.opacity(0.8), lineWidth: 0.6)
                                            )
                                            .transition(.scale.combined(with: .opacity))
                                    }
                                }

                                if game.selected == idx {
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(palette.accent, lineWidth: 3)
                                        .shadow(color: palette.accent.opacity(0.6), radius: 8)
                                        .transition(.opacity)
                                }

                                if hasPiece {
                                    Circle()
                                        .fill(piecePlateColor(isLight: isLight))
                                        .padding(square * 0.18)
                                        .transition(.opacity)
                                }

                                if let p = game.piece(at: idx) {
                                    Text(game.glyph(for: p))
                                        .font(.system(size: square*0.72))
                                        .shadow(color: .black.opacity(0.28), radius: 2.2, x: 0, y: 1.2)
                                        .shadow(color: .white.opacity(0.70), radius: 0.6, x: 0, y: 0)
                                        .rotationEffect(.degrees(isFlipped ? 180 : 0))
                                        .transition(.scale.combined(with: .opacity))
                                }

                                VStack {
                                    HStack {
                                        if file == 0 {
                                            Text("\(rank+1)")
                                                .font(.system(size: 10))
                                                .foregroundColor(.secondary)
                                                .padding(4)
                                        }
                                        Spacer()
                                    }
                                    Spacer()
                                    HStack {
                                        Spacer()
                                        if rank == 0 {
                                            Text(fileLetter(file))
                                                .font(.system(size: 10))
                                                .foregroundColor(.secondary)
                                                .padding(4)
                                        }
                                    }
                                }
                                .rotationEffect(.degrees(isFlipped ? 180 : 0))
                            }
                            .frame(width: square, height: square)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                // 電腦回合阻擋點擊（額外保險）
                                if aiEnabled && game.turn == aiColor { return }
                                guard clock.flagWinner == nil, game.resignWinner == nil else { return }
                                game.selectSquare(idx)
                                impact(); SoundFX.playTap()
                            }
                        }
                    }
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(palette.accent.opacity(0.25), lineWidth: 1)
                )
        )
    }

    func fileLetter(_ f: Int) -> String { String(UnicodeScalar(97+f)!) }

    func squareGradient(file: Int, rank: Int) -> some View {
        let isLight = (file + rank) % 2 == 0
        return LinearGradient(colors: isLight
                              ? [palette.lightTop, palette.lightBottom]
                              : [palette.darkTop, palette.darkBottom],
                              startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    var clockSheet: some View {
        NavigationStack {
            Form {
                Section("總時間（每方）") {
                    Stepper(value: $inputMinutes, in: 1...180) {
                        HStack {
                            Text("分鐘")
                            Spacer()
                            Text("\(inputMinutes) 分")
                                .font(.system(.body, design: .monospaced))
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section {
                    Button("套用並重置") {
                        clock.setTotal(minutes: inputMinutes)
                        game.reset()
                        showClockSheet = false
                        impact(); SoundFX.playTap()
                        maybeTriggerAIMoveIfNeeded()
                    }
                    Button(clock.runningColor == nil ? "開始" : "暫停") {
                        if clock.runningColor == nil {
                            clock.start(for: game.turn)
                            maybeTriggerAIMoveIfNeeded()
                        } else {
                            clock.pause()
                        }
                        showClockSheet = false
                        impact(); SoundFX.playTap()
                    }
                }
            }
            .navigationTitle("計時設定")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("關閉") { showClockSheet = false; SoundFX.playTap() }
                }
            }
        }
    }

    // MARK: - AI

    func maybeTriggerAIMoveIfNeeded() {
        guard aiEnabled,
              clock.flagWinner == nil,
              game.resignWinner == nil,
              game.allLegalMoves(for: game.turn).isEmpty == false,
              game.turn == aiColor
        else { return }

        // 模擬思考延遲
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            performAIMove()
        }
    }

    func performAIMove() {
        guard aiEnabled,
              clock.flagWinner == nil,
              game.resignWinner == nil,
              game.turn == aiColor
        else { return }

        let moves = game.allLegalMoves(for: aiColor)
        guard !moves.isEmpty else { return }

        // 簡單啟發：優先吃子（按子力估值），否則隨機
        func pieceValue(_ type: PieceType) -> Int {
            switch type {
            case .pawn: return 100
            case .knight, .bishop: return 300
            case .rook: return 500
            case .queen: return 900
            case .king: return 10000
            }
        }

        var bestMoves: [(Move, Int)] = []
        var bestScore = Int.min

        for m in moves {
            var score = 0
            if let captured = game.board[m.to] {
                score += pieceValue(captured.type)
            }
            // 輕微偏好中心控制
            let toFile = m.to % 8
            let toRank = m.to / 8
            let centerBonus = (3...4).contains(toFile) && (3...4).contains(toRank) ? 5 : 0
            score += centerBonus

            if score > bestScore {
                bestScore = score
                bestMoves = [(m, score)]
            } else if score == bestScore {
                bestMoves.append((m, score))
            }
        }

        let chosen: Move
        if let pick = bestMoves.randomElement()?.0 {
            chosen = pick
        } else {
            chosen = moves.randomElement()!
        }

        game.movePiece(from: chosen.from, to: chosen.to)
        impact()
        // movePiece 已經會播放 move/capture 音效

        // AI 完成一步後，直接補觸發一次勝利特效，避免 onChange 時機漏掉 Confetti
        triggerWinEffectsIfNeeded()
    }
}

// MARK: - App Entry

@main
struct ChessMiniGameApp: App {
    var body: some Scene {
        WindowGroup { ChessView() }
    }
}

#Preview {
    ChessView()
}
