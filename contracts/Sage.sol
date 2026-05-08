// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

/// @title Sage — AI Personal Financial Advisor on Mantle
/// @notice Logs AI-generated financial recommendations and user decisions
///         permanently on-chain. Your financial journey, verifiable forever.
/// @dev    The Turing Test Hackathon 2026 — Agentic Economy Track (Personal CFO)

contract Sage {

    // ── Enums ─────────────────────────────────────────────────────────────────

    enum AdviceCategory {
        REBALANCE,      // Portfolio is too concentrated
        YIELD,          // Idle funds earning nothing
        RISK,           // Overexposed to volatility
        DIVERSIFY,      // Too few assets
        TAKE_PROFIT,    // Position significantly up
        CUT_LOSS,       // Position significantly down
        HEALTH_CHECK    // General portfolio review
    }

    enum DecisionStatus {
        PENDING,    // Advice given, awaiting user action
        FOLLOWED,   // User acted on advice
        IGNORED,    // User dismissed advice
        SNOOZED     // User deferred advice
    }

    // ── Structs ───────────────────────────────────────────────────────────────

    struct Advice {
        uint256 id;
        address wallet;
        AdviceCategory category;
        DecisionStatus status;
        string  headline;       // One-line summary e.g. "Your portfolio is 90% MNT"
        string  explanation;    // Plain English AI explanation
        string  action;         // Specific suggested action
        uint8   urgency;        // 1 (low) to 5 (urgent)
        uint8   healthScore;    // Overall portfolio health 0–100
        uint256 createdAt;
        uint256 resolvedAt;
        bytes32 executionRef;   // Byreal tx ref if followed
    }

    struct WalletStats {
        address wallet;
        uint256 adviceCount;
        uint256 followedCount;
        uint256 ignoredCount;
        uint8   currentHealthScore;
        uint256 lastChecked;
        uint256 firstSeen;
    }

    // ── Storage ───────────────────────────────────────────────────────────────

    mapping(uint256 => Advice)        public advice;
    mapping(address => WalletStats)   public walletStats;
    mapping(address => uint256[])     public walletAdviceIds;

    uint256 public totalAdvice;
    uint256 public totalFollowed;
    address public owner;

    // ── Events ────────────────────────────────────────────────────────────────

    event AdviceCreated(
        uint256 indexed id,
        address indexed wallet,
        AdviceCategory category,
        uint8   urgency,
        uint8   healthScore,
        uint256 timestamp
    );

    event AdviceResolved(
        uint256 indexed id,
        address indexed wallet,
        DecisionStatus decision,
        bytes32 executionRef,
        uint256 timestamp
    );

    event HealthScoreUpdated(address indexed wallet, uint8 oldScore, uint8 newScore);

    // ── Constructor ───────────────────────────────────────────────────────────

    constructor() {
        owner = msg.sender;
    }

    // ── Core: Log AI Advice ───────────────────────────────────────────────────

    /// @notice Log AI-generated financial advice for a wallet on-chain
    /// @param wallet       The wallet being advised
    /// @param category     Type of advice
    /// @param headline     Short one-line summary
    /// @param explanation  Plain English explanation from Claude
    /// @param action       Specific recommended action
    /// @param urgency      1–5 urgency scale
    /// @param healthScore  Overall portfolio health 0–100
    /// @return id          The advice record ID
    function logAdvice(
        address wallet,
        AdviceCategory category,
        string  calldata headline,
        string  calldata explanation,
        string  calldata action,
        uint8   urgency,
        uint8   healthScore
    ) external returns (uint256 id) {
        require(wallet != address(0),            "Sage: zero address");
        require(bytes(headline).length > 0,      "Sage: empty headline");
        require(urgency >= 1 && urgency <= 5,    "Sage: invalid urgency");
        require(healthScore <= 100,              "Sage: invalid health score");

        id = totalAdvice++;

        advice[id] = Advice({
            id:           id,
            wallet:       wallet,
            category:     category,
            status:       DecisionStatus.PENDING,
            headline:     headline,
            explanation:  explanation,
            action:       action,
            urgency:      urgency,
            healthScore:  healthScore,
            createdAt:    block.timestamp,
            resolvedAt:   0,
            executionRef: bytes32(0)
        });

        walletAdviceIds[wallet].push(id);

        // Update wallet stats
        WalletStats storage stats = walletStats[wallet];
        if (stats.firstSeen == 0) {
            stats.wallet    = wallet;
            stats.firstSeen = block.timestamp;
        }

        uint8 oldScore = stats.currentHealthScore;
        stats.currentHealthScore = healthScore;
        stats.adviceCount++;
        stats.lastChecked = block.timestamp;

        if (oldScore != healthScore) {
            emit HealthScoreUpdated(wallet, oldScore, healthScore);
        }

        emit AdviceCreated(id, wallet, category, urgency, healthScore, block.timestamp);
        return id;
    }

    // ── Core: Record User Decision ────────────────────────────────────────────

    /// @notice Record what the user decided to do with the advice
    /// @param adviceId      The advice ID
    /// @param decision      FOLLOWED | IGNORED | SNOOZED
    /// @param executionRef  Byreal execution tx reference (if followed)
    function recordDecision(
        uint256 adviceId,
        DecisionStatus decision,
        bytes32 executionRef
    ) external {
        require(adviceId < totalAdvice,                          "Sage: not found");
        require(advice[adviceId].wallet == msg.sender,          "Sage: not your advice");
        require(advice[adviceId].status == DecisionStatus.PENDING, "Sage: already resolved");

        advice[adviceId].status       = decision;
        advice[adviceId].resolvedAt   = block.timestamp;
        advice[adviceId].executionRef = executionRef;

        WalletStats storage stats = walletStats[msg.sender];
        if (decision == DecisionStatus.FOLLOWED) {
            stats.followedCount++;
            totalFollowed++;
        } else if (decision == DecisionStatus.IGNORED) {
            stats.ignoredCount++;
        }

        emit AdviceResolved(adviceId, msg.sender, decision, executionRef, block.timestamp);
    }

    // ── Views ─────────────────────────────────────────────────────────────────

    function getAdvice(uint256 id) external view returns (Advice memory) {
        require(id < totalAdvice, "Sage: not found");
        return advice[id];
    }

    function getWalletAdviceIds(address wallet)
        external view returns (uint256[] memory)
    {
        return walletAdviceIds[wallet];
    }

    function getLatestAdvice(address wallet)
        external view returns (Advice memory, bool exists)
    {
        uint256[] memory ids = walletAdviceIds[wallet];
        if (ids.length == 0) return (advice[0], false);
        return (advice[ids[ids.length - 1]], true);
    }

    function getWalletHistory(address wallet, uint256 limit)
        external view returns (Advice[] memory)
    {
        uint256[] memory ids = walletAdviceIds[wallet];
        uint256 len = limit > ids.length ? ids.length : limit;
        Advice[] memory result = new Advice[](len);
        for (uint256 i = 0; i < len; i++) {
            result[i] = advice[ids[ids.length - 1 - i]];
        }
        return result;
    }

    function getGlobalStats() external view returns (
        uint256 _totalAdvice,
        uint256 _totalFollowed,
        uint256 _followRate
    ) {
        _totalAdvice  = totalAdvice;
        _totalFollowed = totalFollowed;
        _followRate   = totalAdvice > 0 ? (totalFollowed * 100) / totalAdvice : 0;
    }
}
