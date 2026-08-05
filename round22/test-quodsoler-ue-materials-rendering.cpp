// =============================================================================
// Dissolve Effect System — Complete C++ Header + Implementation
// Demonstrates: Dynamic Material Instances, MPC, Index-Based API, Tick Animation
// Target: Unreal Engine 5.3+ (Deferred Rendering, Nanite/Lumen compatible)
// =============================================================================

/*
 * ============================================================================
 * HEADER: DissolveActor.h
 * ============================================================================
 */

#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "Components/StaticMeshComponent.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "Materials/MaterialParameterCollectionInstance.h"
#include "DissolveActor.generated.h"

/**
 * Configurable dissolve speed presets for quick artist-facing tuning.
 */
UENUM(BlueprintType, Category = Dissolve)
enum class EDissolveSpeedPreset : uint8
{
    Slow       UMETA(DisplayName = "Slow (4s)"),
    Medium     UMETA(DisplayName = "Medium (2s)"),
    Fast       UMETA(DisplayName = "Fast (1s)"),
    Explosive  UMETA(DisplayName = "Explosive (0.5s)"),
    Custom     UMETA(DisplayName = "Custom"),
};

/**
 * A-DissolveActor
 *
 * Demonstrates a complete dissolve effect using:
 *   1. Dynamic Material Instances created from a loaded base material.
 *   2. Tick-based animation of dissolve threshold, edge intensity, and glow color.
 *   3. A Material Parameter Collection for global dissolve control shared across
 *      multiple actors in the same world.
 *   4. Index-based parameter API for high-frequency per-frame updates.
 *   5. Proper UObject lifecycle (UPROPERTY + TObjectPtr), null guards, and
 *      soft-load fallback patterns.
 */
UCLASS(Blueprintable, BlueprintType, Category = "Rendering|Dissolve")
class DISSOLVESYSTEM_API ADissolveActor : public AActor
{
    GENERATED_BODY()

public:
    // ------------------------------------------------------------------
    // Construction & Lifecycle
    // ------------------------------------------------------------------

    ADissolveActor(const FObjectInitializer& ObjectInitializer);
    virtual ~ADissolveActor() = default;

    virtual void BeginPlay() override;
    virtual void EndPlay(const EEndPlayReason::Type Reason) override;
    virtual void Tick(float DeltaSeconds) override;

    // ------------------------------------------------------------------
    // Public API — Start / Stop / Reset the dissolve
    // ------------------------------------------------------------------

    /**
     * Trigger the dissolve animation forward (intact -> destroyed).
     * @param InSpeedPreset  Preset speed; use Custom to apply ManualDuration.
     */
    UFUNCTION(BlueprintCallable, Category = "Dissolve")
    void StartDissolve(EDissolveSpeedPreset InSpeedPreset = EDissolveSpeedPreset::Medium);

    /**
     * Reverse the dissolve animation (destroyed -> intact).
     */
    UFUNCTION(BlueprintCallable, Category = "Dissolve")
    void ReverseDissolve();

    /**
     * Instantly reset the dissolve to the intact state (threshold = 0).
     */
    UFUNCTION(BlueprintCallable, Category = "Dissolve")
    void ResetDissolve();

    /** Returns the current 0..1 dissolve progress. */
    UFUNCTION(BlueprintCallable, Category = "Dissolve")
    float GetDissolveProgress() const { return DissolveProgress; }

    /** Returns whether the dissolve animation is currently running. */
    UFUNCTION(BlueprintCallable, Category = "Dissolve")
    bool IsDissolving() const { return bIsDissolving; }

    /**
     * Override the per-actor glow color at runtime.
     * When bUseGlobalGlowColor is true (MPC-driven), this has no effect.
     */
    UFUNCTION(BlueprintCallable, Category = "Dissolve")
    void SetGlowColor(FLinearColor NewColor);

    // ------------------------------------------------------------------
    // Blueprint-Implementable Hooks
    // ------------------------------------------------------------------

    /**
     * Called when the dissolve animation finishes.
     * Override in Blueprints to chain events (destroy actor, trigger VFX, etc.).
     */
    UFUNCTION(BlueprintImplementableEvent, Category = "Dissolve")
    void OnDissolveComplete();

    /**
     * Called when the dissolve reverses and completes (object fully intact).
     */
    UFUNCTION(BlueprintImplementableEvent, Category = "Dissolve")
    void OnDissolveReverseComplete();

private:
    // ------------------------------------------------------------------
    // Initialization Helpers
    // ------------------------------------------------------------------

    /** Load base material, create MID, cache parameter indices. Called in BeginPlay. */
    void InitializeDissolveMaterial();

    /** Register this actor with the global MPC (if assigned). */
    void InitializeMaterialParameterCollection();

    /** Release cached MID and clear indices. */
    void CleanupDissolveMaterial();

    // ------------------------------------------------------------------
    // Tick Sub-Systems
    // ------------------------------------------------------------------

    /** Called every Tick while dissolving is active. */
    void UpdateDissolveAnimation(float DeltaSeconds);

    /** Apply the current frame's parameters to the MID using index-based API. */
    void ApplyDissolveParametersToMID();

    /** Push global values into the MPC instance for world-wide sync. */
    void UpdateMPCParameters();

    /** Build a rainbow-cycling glow color for the edge effect. */
    FLinearColor ComputeRainbowGlowColor(float Phase) const;

    // ------------------------------------------------------------------
    // Cached Base Material Asset (hard reference for demonstration)
    // ------------------------------------------------------------------

    UPROPERTY(EditAnywhere, Category = "Dissolve|Assets",
        Meta = (DisplayName = "Base Dissolve Material"))
    TObjectPtr<UMaterialInterface> BaseDissolveMaterial;

    /**
     * Global Material Parameter Collection asset.
     * All ADissolveActor instances in the world share this collection,
     * so setting values here affects every dissolving actor simultaneously.
     */
    UPROPERTY(EditAnywhere, Category = "Dissolve|Assets",
        Meta = (DisplayName = "Global Dissolve MPC"))
    TObjectPtr<UMaterialParameterCollection> GlobalDissolveCollection;

    // ------------------------------------------------------------------
    // Editor-Tunable Dissolve Settings
    // ------------------------------------------------------------------

    UPROPERTY(EditAnywhere, Category = "Dissolve|Settings",
        meta = (ClampMin = "0.1", ClampMax = "10.0", UIMin = "0.1", UIMax = "10.0"))
    float ManualDissolveDuration = 2.0f;

    UPROPERTY(EditAnywhere, Category = "Dissolve|Settings")
    EDissolveSpeedPreset DefaultSpeedPreset = EDissolveSpeedPreset::Medium;

    UPROPERTY(EditAnywhere, Category = "Dissolve|Settings")
    FLinearColor GlowColorStart = FLinearColor(1.0f, 0.2f, 0.05f, 1.0f);

    UPROPERTY(EditAnywhere, Category = "Dissolve|Settings")
    FLinearColor GlowColorEnd = FLinearColor(0.0f, 0.5f, 1.0f, 1.0f);

    UPROPERTY(EditAnywhere, Category = "Dissolve|Settings",
        meta = (ClampMin = "0.0", ClampMax = "5.0", UIMin = "0", UIMax = "5"))
    float EdgeIntensityMultiplier = 1.5f;

    UPROPERTY(EditAnywhere, Category = "Dissolve|Settings")
    bool bCycleGlowColor = true;

    UPROPERTY(EditAnywhere, Category = "Dissolve|Settings")
    bool bUseGlobalGlowColor = false;

    /** When true, pushing global progress to MPC affects all actors. */
    UPROPERTY(EditAnywhere, Category = "Dissolve|Settings",
        meta = (DisplayName = "Broadcast Progress to Global MPC"))
    bool bBroadcastToMPC = false;

    // ------------------------------------------------------------------
    // Runtime State — Garbage-Collected References
    //
    * CRITICAL: MIDs are UObjects. They MUST be UPROPERTY() to prevent GC
    *   from collecting them on the next GC pass. Raw pointers or local
    *   variables will result in a dangling MID that silently fails.
    * ------------------------------------------------------------------

    UPROPERTY()
    TObjectPtr<UMaterialInstanceDynamic> DissolveMID;

    UPROPERTY()
    TObjectPtr<UMaterialParameterCollectionInstance> MPCInstance;

    // ------------------------------------------------------------------
    // Runtime State — Non-UObject
    // ------------------------------------------------------------------

    /** Pointer to our mesh component (not owned, referenced). */
    TObjectPtr<UStaticMeshComponent> MeshComponent;

    /** Current 0..1 dissolve progress (0 = intact, 1 = fully dissolved). */
    float DissolveProgress = 0.0f;

    /** Duration in seconds for the full dissolve animation. */
    float DissolveDuration = 2.0f;

    /** Positive = dissolving, Negative = reversing. */
    float DissolveVelocity = 0.0f;

    bool bIsDissolving = false;

    // ------------------------------------------------------------------
    // Index-Based API Cache — populated once, used every frame
    //
    * These indices are ONLY valid for DissolveMID. They become invalid
    *   if the parent material changes. Never share indices across MIDs.
    * ------------------------------------------------------------------

    int32 Index_DissolveThreshold = -1;
    int32 Index_EdgeIntensity     = -1;
    int32 Index_EdgeColor         = -1;
    int32 Index_DissolveNoise     = -1;
};


/*
 * ============================================================================
 * IMPLEMENTATION: DissolveActor.cpp
 * ============================================================================
 */

#include "DissolveActor.h"

// -- Constructor --------------------------------------------------------

ADissolveActor::ADissolveActor(const FObjectInitializer& ObjectInitializer)
    : Super(ObjectInitializer)
    , DissolveProgress(0.0f)
    , DissolveDuration(2.0f)
    , DissolveVelocity(0.0f)
    , bIsDissolving(false)
    , Index_DissolveThreshold(-1)
    , Index_EdgeIntensity(-1)
    , Index_EdgeColor(-1)
    , Index_DissolveNoise(-1)
{
    // Root mesh component
    MeshComponent = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("DissolveMesh"));
    MeshComponent->SetEnableGravity(false);
    SetRootComponent(MeshComponent);

    // Enable custom depth so the dissolve mesh can be picked by
    // post-process outlines / x-ray effects (see skill: Custom Depth/Stencil)
    MeshComponent->SetRenderCustomDepth(true);
    MeshComponent->SetCustomDepthStencilValue(42);

    // Actor lifetime
    PrimaryActorTick.bCanEverTick = true;
    PrimaryActorTick.bStartWithTickEnabled = true;
}

// -- BeginPlay ----------------------------------------------------------

void ADissolveActor::BeginPlay()
{
    Super::BeginPlay();

    InitializeDissolveMaterial();
    InitializeMaterialParameterCollection();
}

// -- EndPlay ------------------------------------------------------------

void ADissolveActor::EndPlay(const EEndPlayReason::Type Reason)
{
    CleanupDissolveMaterial();
    Super::EndPlay(Reason);
}

// -- Tick ---------------------------------------------------------------

void ADissolveActor::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);

    if (bIsDissolving)
    {
        UpdateDissolveAnimation(DeltaSeconds);
    }
}

// ======================================================================
// Public API
// ======================================================================

void ADissolveActor::StartDissolve(EDissolveSpeedPreset InSpeedPreset)
{
    // Resolve preset to actual duration
    switch (InSpeedPreset)
    {
        case EDissolveSpeedPreset::Slow:      DissolveDuration = 4.0f; break;
        case EDissolveSpeedPreset::Medium:    DissolveDuration = 2.0f; break;
        case EDissolveSpeedPreset::Fast:      DissolveDuration = 1.0f; break;
        case EDissolveSpeedPreset::Explosive: DissolveDuration = 0.5f; break;
        case EDissolveSpeedPreset::Custom:
        default:
            DissolveDuration = ManualDissolveDuration;
            break;
    }

    // Guard: already dissolved? Reset first
    if (DissolveProgress >= 1.0f)
    {
        DissolveProgress = 0.0f;
    }

    DissolveVelocity = 1.0f / FMath::Max(DissolveDuration, 0.1f);
    bIsDissolving = true;
}

void ADissolveActor::ReverseDissolve()
{
    if (DissolveProgress <= 0.0f)
    {
        return;
    }

    // Reverse over the same duration
    DissolveVelocity = -1.0f / FMath::Max(DissolveDuration, 0.1f);
    bIsDissolving = true;
}

void ADissolveActor::ResetDissolve()
{
    DissolveProgress = 0.0f;
    DissolveVelocity = 0.0f;
    bIsDissolving = false;

    ApplyDissolveParametersToMID();
    UpdateMPCParameters();
}

void ADissolveActor::SetGlowColor(FLinearColor NewColor)
{
    GlowColorStart = NewColor;
}

// ======================================================================
// Initialization
// ======================================================================

void ADissolveActor::InitializeDissolveMaterial()
{
    // --- Guard 1: Mesh component must exist ---
    if (!MeshComponent)
    {
        UE_LOG(LogTemp, Warning,
            TEXT("[%s] MeshComponent is null. Cannot create dissolve material."),
            *GetName());
        return;
    }

    // --- Guard 2: Base material (allow falling back to slot's existing material) ---
    UMaterialInterface* ResolvedBase = BaseDissolveMaterial;

    if (!ResolvedBase)
    {
        // Fallback: use whatever material is already assigned to slot 0
        ResolvedBase = MeshComponent->GetMaterial(0);

        if (!ResolvedBase)
        {
            UE_LOG(LogTemp, Warning,
                TEXT("[%s] No base dissolve material assigned AND slot 0 is empty. "
                     TEXT("Dissolve effect will not work. Assign a material in the Details panel."),
                *GetName());
            return;
        }

        UE_LOG(LogTemp, Log,
            TEXT("[%s] Using existing slot-0 material '%s' as fallback base."),
            *GetName(), *ResolvedBase->GetName());
    }

    // --- Create Dynamic Material Instance ---
    //
    // CRITICAL PATTERN: CreateDynamicMaterialInstance on the component
    // automatically assigns the MID to the correct element/slot. This is
    // the preferred pattern over standalone UMaterialInstanceDynamic::Create().
    //
    // We pass nullptr as SourceMaterial to keep the slot's current parent,
    // OR pass ResolvedBase to force our chosen material.
    DissolveMID = MeshComponent->CreateDynamicMaterialInstance(
        0,                          // Element index 0 (first material slot)
        ResolvedBase,               // Parent material (nullptr = keep current)
        FName(TEXT("DissolveMID"))  // Debug name visible in Stat Units
    );

    // --- Guard 3: MID creation succeeded ---
    if (!DissolveMID)
    {
        UE_LOG(LogTemp, Error,
            TEXT("[%s] CreateDynamicMaterialInstance returned null! "
                 TEXT("The mesh may have no material slots."),
            *GetName());
        return;
    }

    // --- Cache Parameter Indices (index-based API for high-frequency updates) ---
    //
    // PATTERN: InitializeScalarParameterAndGetIndex / InitializeVectorParameterAndGetIndex
    // are called ONCE here. The returned indices are used every frame in Tick
    // to skip the FName hash lookup — important when updating multiple params
    // at 60+ Hz.
    //
    // These calls are also safe: if the parameter doesn't exist in the material,
    // the index stays negative and we skip the update silently.

    DissolveMID->InitializeScalarParameterAndGetIndex(
        TEXT("DissolveThreshold"), 0.0f, Index_DissolveThreshold);

    DissolveMID->InitializeScalarParameterAndGetIndex(
        TEXT("EdgeIntensity"), 1.0f, Index_EdgeIntensity);

    DissolveMID->InitializeScalarParameterAndGetIndex(
        TEXT("DissolveNoiseStrength"), 0.5f, Index_DissolveNoise);

    DissolveMID->InitializeVectorParameterAndGetIndex(
        TEXT("EdgeColor"), GlowColorStart, Index_EdgeColor);

    // Log which parameters were found vs not found
    TArray<FName> CheckedParams{
        TEXT("DissolveThreshold"), TEXT("EdgeIntensity"),
        TEXT("DissolveNoiseStrength"), TEXT("EdgeColor")
    };
    TArray<int32> FoundIndices{
        Index_DissolveThreshold, Index_EdgeIntensity,
        Index_DissolveNoise, Index_EdgeColor
    };

    for (int32 I = 0; I < CheckedParams.Num(); ++I)
    {
        if (FoundIndices[I] < 0)
        {
            UE_LOG(LogTemp, Warning,
                TEXT("[%s] Material parameter '%s' not found on '%s'. "
                     TEXT("Parameter updates for this will be skipped. "
                     TEXT("Verify exact name in Material Editor (case-sensitive)."),
                *GetName(), *CheckedParams[I].ToString(),
                *ResolvedBase->GetName());
        }
    }

    // Apply initial state
    ApplyDissolveParametersToMID();

    UE_LOG(LogTemp, Log,
        TEXT("[%s] Dissolve MID initialized on '%s' from base material '%s'."),
        *GetName(), *MeshComponent->GetName(), *ResolvedBase->GetName());
}

void ADissolveActor::InitializeMaterialParameterCollection()
{
    if (!GlobalDissolveCollection || !GetWorld())
    {
        return;
    }

    // Get the per-world instance of the MPC
    //
    // PATTERN: GetParameterCollectionInstance creates the instance lazily
    // on first access. It is owned by the world and lives for the world's
    // lifetime — no manual cleanup needed.
    MPCInstance = GetWorld()->GetParameterCollectionInstance(GlobalDissolveCollection);

    if (MPCInstance)
    {
        UE_LOG(LogTemp, Log,
            TEXT("[%s] MPC instance acquired for collection '%s'."),
            *GetName(), *GlobalDissolveCollection->GetName());
    }
    else
    {
        UE_LOG(LogTemp, Warning,
            TEXT("[%s] Failed to get MPC instance for '%s'. "
                 TEXT("Global dissolve broadcast will not work."),
            *GetName(), *GlobalDissolveCollection->GetName());
    }
}

void ADissolveActor::CleanupDissolveMaterial()
{
    // Clear parameter overrides before releasing the MID
    if (DissolveMID)
    {
        DissolveMID->ClearParameterValues();
        DissolveMID = nullptr;
    }

    // Invalidate indices
    Index_DissolveThreshold = -1;
    Index_EdgeIntensity     = -1;
    Index_EdgeColor         = -1;
    Index_DissolveNoise     = -1;

    MPCInstance = nullptr;
    bIsDissolving = false;
}

// ======================================================================
// Tick Sub-Systems
// ======================================================================

void ADissolveActor::UpdateDissolveAnimation(float DeltaSeconds)
{
    // Clamp DeltaSeconds to prevent huge jumps after pause/editor breakpoint
    const float SafeDelta = FMath::Min(DeltaSeconds, 0.1f);

    DissolveProgress += DissolveVelocity * SafeDelta;

    const float PreviousProgress = DissolveProgress - DissolveVelocity * SafeDelta;

    // Check if we've crossed the completion boundary
    const bool bCompletedForward  = (DissolveVelocity > 0) && (DissolveProgress >= 1.0f);
    const bool bCompletedReverse  = (DissolveVelocity < 0) && (DissolveProgress <= 0.0f);

    if (bCompletedForward || bCompletedReverse)
    {
        // Snap to boundary
        DissolveProgress = FMath::Clamp(DissolveProgress, 0.0f, 1.0f);
        bIsDissolving = false;
        DissolveVelocity = 0.0f;

        // Apply final parameters one last time
        ApplyDissolveParametersToMID();
        UpdateMPCParameters();

        // Fire Blueprint hooks
        if (bCompletedForward)
        {
            OnDissolveComplete();
        }
        else
        {
            OnDissolveReverseComplete();
        }
        return;
    }

    // Clamp progress (safety net for float drift)
    DissolveProgress = FMath::Clamp(DissolveProgress, 0.0f, 1.0f);

    // Apply this frame's parameters
    ApplyDissolveParametersToMID();
    UpdateMPCParameters();
}

void ADissolveActor::ApplyDissolveParametersToMID()
{
    if (!DissolveMID)
    {
        return;
    }

    // --- Dissolve Threshold (0 = intact, 1 = fully destroyed) ---
    if (Index_DissolveThreshold >= 0)
    {
        DissolveMID->SetScalarParameterByIndex(Index_DissolveThreshold, DissolveProgress);
    }

    // --- Edge Intensity — ramps up as dissolve progresses, then tapers ---
    //    Shape: peaks around 60% progress, dies at 100% (nothing left to glow)
    if (Index_EdgeIntensity >= 0)
    {
        const float EdgeCurve = FMath::Sin(DissolveProgress * PI * 0.5f);
        const float EdgeValue = EdgeCurve * EdgeIntensityMultiplier;
        DissolveMID->SetScalarParameterByIndex(Index_EdgeIntensity, EdgeValue);
    }

    // --- Dissolve Noise — constant subtle noise for organic dissolving look ---
    if (Index_DissolveNoise >= 0)
    {
        // Slight time-based variation using world time
        const float TimeMod = FMath::Abs(FMath::Sin(GetWorld()->TimeSeconds * 1.5f));
        DissolveMID->SetScalarParameterByIndex(Index_DissolveNoise, 0.3f + TimeMod * 0.2f);
    }

    // --- Edge Color ---
    if (Index_EdgeColor >= 0)
    {
        FLinearColor CurrentGlow;

        if (bUseGlobalGlowColor && MPCInstance)
        {
            // Read the global glow color from the MPC
            MPCInstance->GetVectorParameterValue(TEXT("GlobalDissolveGlowColor"), CurrentGlow);
        }
        else if (bCycleGlowColor)
        {
            CurrentGlow = ComputeRainbowGlowColor(GetWorld()->TimeSeconds);
        }
        else
        {
            // Simple lerp between start and end colors based on progress
            CurrentGlow = FMath::Lerp(GlowColorStart, GlowColorEnd, DissolveProgress);
        }

        DissolveMID->SetVectorParameterByIndex(Index_EdgeColor, CurrentGlow);
    }

    // --- Fallback: also set via named API for params that failed index init ---
    // This ensures the effect still works partially even if some params
    // weren't found in the material (e.g., artist renamed "EdgeIntensity" to "GlowPower")
    if (Index_DissolveThreshold < 0)
    {
        DissolveMID->SetScalarParameterValue(TEXT("DissolveThreshold"), DissolveProgress);
    }
    if (Index_EdgeIntensity < 0)
    {
        const float EdgeCurve = FMath::Sin(DissolveProgress * PI * 0.5f);
        DissolveMID->SetScalarParameterValue(TEXT("EdgeIntensity"), EdgeCurve * EdgeIntensityMultiplier);
    }
    if (Index_EdgeColor < 0)
    {
        FLinearColor FallbackColor = bCycleGlowColor
            ? ComputeRainbowGlowColor(GetWorld()->TimeSeconds)
            : FMath::Lerp(GlowColorStart, GlowColorEnd, DissolveProgress);
        DissolveMID->SetVectorParameterValue(TEXT("EdgeColor"), FallbackColor);
    }
}

void ADissolveActor::UpdateMPCParameters()
{
    if (!MPCInstance || !bBroadcastToMPC)
    {
        return;
    }

    //
    // PATTERN: MPC parameters are world-global. Setting them here affects
    // ALL materials referencing this collection — not just this actor.
    // Use bBroadcastToMPC to control whether this actor "drives" the global state.
    //
    // Both setters return false if the parameter name is not found.
    // Names are case-sensitive.

    MPCInstance->SetScalarParameterValue(TEXT("GlobalDissolveProgress"), DissolveProgress);

    if (!bUseGlobalGlowColor)
    {
        // Push this actor's glow color as the global glow so other actors can read it
        FLinearColor CurrentGlow = bCycleGlowColor
            ? ComputeRainbowGlowColor(GetWorld()->TimeSeconds)
            : FMath::Lerp(GlowColorStart, GlowColorEnd, DissolveProgress);
        MPCInstance->SetVectorParameterValue(TEXT("GlobalDissolveGlowColor"), CurrentGlow);
    }

    // Edge intensity as global (all dissolving actors use the same intensity curve)
    const float EdgeCurve = FMath::Sin(DissolveProgress * PI * 0.5f);
    MPCInstance->SetScalarParameterValue(TEXT("GlobalDissolveEdgeIntensity"),
        EdgeCurve * EdgeIntensityMultiplier);
}

// ======================================================================
// Utility
// ======================================================================

FLinearColor ADissolveActor::ComputeRainbowGlowColor(float Phase) const
{
    // Generate a smooth HSV-style rainbow cycle using sine waves
    const float Speed = 0.8f;
    const float R = 0.5f + 0.5f * FMath::Sin(Phase * Speed);
    const float G = 0.5f + 0.5f * FMath::Sin(Phase * Speed + 2.094f); // + 120 deg
    const float B = 0.5f + 0.5f * FMath::Sin(Phase * Speed + 4.189f); // + 240 deg

    return FLinearColor(R, G, B, 1.0f);
}


/*
 * ============================================================================
 * BUILD.CS — Module Dependencies
 * ============================================================================
 *
 *   PublicDependencyModuleNames.AddRange(new string[]
 *   {
 *       "Engine",       // UMaterialInstanceDynamic, MPC, StaticMeshComponent
 *       "RenderCore",   // Low-level render utilities (optional)
 *       "RHI",          // EPixelFormat and RHI types (optional)
 *   });
 *
 * NOTE: UKismetRenderingLibrary is available via "Engine" — no extra module.
 */


/*
 * ============================================================================
 * DESIGN NOTES — Patterns Demonstrated
 * ============================================================================
 *
 * 1. DYNAMIC MATERIAL INSTANCE LIFECYCLE
 *    - Created ONCE in BeginPlay via CreateDynamicMaterialInstance (slot method).
 *    - Cached as UPROPERTY() TObjectPtr to prevent GC collection.
 *    - Cleared in EndPlay with ClearParameterValues() for clean teardown.
 *    - Never created in Tick (anti-pattern: allocates GPU resources every frame).
 *
 * 2. INDEX-BASED PARAMETER API (HIGH-FREQUENCY UPDATES)
 *    - InitializeScalarParameterAndGetIndex called once during init.
 *    - SetScalarParameterByIndex used in Tick (skips FName hash lookup).
 *    - Indices are -1 if param not found; checked before every use.
 *    - Fallback named API ensures partial functionality even if indices fail.
 *
 * 3. MATERIAL PARAMETER COLLECTION (GLOBAL STATE)
 *    - MPC instance obtained via GetWorld()->GetParameterCollectionInstance().
 *    - One GPU buffer update propagates to ALL materials using the collection.
 *    - bBroadcastToMPC controls whether this actor drives global state.
 *    - bUseGlobalGlowColor reads global glow back from MPC for sync.
 *
 * 4. EDGE CASE HANDLING
 *    - Null MeshComponent → warning, graceful skip.
 *    - No base material → fallback to slot 0's existing material.
 *    - Empty slot 0 → warning, no MID created.
 *    - MID creation fails → error log, safe state.
 *    - Missing parameters → index stays -1, updates skipped, warning logged.
 *    - Delta clamp in Tick prevents large jumps after editor pause.
 *    - Progress clamped to [0, 1] prevents over-shooting.
 *
 * 5. BLUEPRINT INTEGRATION
 *    - Blueprints can override OnDissolveComplete() and OnDissolveReverseComplete().
 *    - All settings are EditAnywhere for live tuning.
 *    - Speed presets as UENUM for artist-friendly dropdowns.
 *
 * 6. UE5 BEST PRACTICES
 *    - TObjectPtr everywhere (UE5 modernized pointer type).
 *    - Custom depth/stencil enabled for post-process outline compatibility.
 *    - FLinearColor used explicitly for vector params (no FVector coercion).
 *    - PI constant from Math.h (FMath::Pi available in engine).
 *    - Stat-friendly MID naming for profiling.
 */
