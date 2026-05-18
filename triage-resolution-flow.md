---
type: "Work Note"
_organized: true
---

# Triage Resolution — Data Flow Sequence Diagram

**Trigger:** A user updates an order (`PUT /api/v1.0/orders/{orderId}`) where one or more specimens on an already-receipted test have a changed `TriageResolution` value.

```mermaid
sequenceDiagram
    autonumber
    actor Client
    participant OC as OrdersController
    participant FT as FeatureToggleHelper
    participant OS as OrderService
    participant OR as OrderRepository
    participant OSH as OrderServiceHelper
    participant TCH as TestChangeHelper
    participant OPH as OrderPlanningHelper
    participant OEH as OrderUpdateExecutionHelper
    participant OUH as OrderUpdateHelper
    participant SS as SpecimenService
    participant SR as SpecimenRepository
    participant OA as Orders Orch API

    Client->>OC: PUT /api/v1.0/orders/{orderId}
    Note right of OC: Authorize OrderWrite role
    OC->>FT: VerifyOrderFeatureEnabled()
    FT-->>OC: enabled
    OC->>OS: UpdateByOrderId(orderId, updatedOrder)

    OS->>OR: GetById(orderUid)
    OR->>OA: GET v1/orders/{orderUid}
    OA-->>OR: OrderModel
    OR-->>OS: original OrderDisplayModel

    Note right of OS: Build OrderUpdateContext
    OS->>OSH: ValidateUpdateOrderInput(context)
    OSH-->>OS: valid
    OS->>OSH: AddDefaultValuesIfNeeded(updatedOrder)
    OSH-->>OS: defaults added

    OS->>OSH: CompareOrders(originalOrder, updatedOrder)
    OSH->>TCH: Detect specimen resolution changes
    Note right of TCH: Both tests already receipted and TriageResolution changed
    TCH-->>OSH: changed specimens
    OSH-->>OS: OrderChangeTrackerModel

    OS->>OPH: BuildUpdatePlan(changeTracker)
    Note right of OPH: Add ApplySpecimenResolutionUpdates when specimens changed
    OPH-->>OS: update plan

    OS->>OEH: ExecuteUpdatePlan(context, orderUid, plan, changeTracker)
    loop each update action
        alt ApplySpecimenResolutionUpdates
            OEH->>OUH: ApplySpecimenResolutionUpdates(context, changeTracker)
            loop each changed specimen
                OUH->>SS: UpdateResolutionStatusOnSpecimen(specimenBarcodeId, triageResolution, actor)
                SS->>SR: UpdateResolutionOnSpecimen(specimenBarcodeId, triageResolution, actor)
                Note right of SR: Build TriageResolutionModel
                SR->>OA: PUT v1/specimens/{specimenBarcodeId}/triage-resolution
                OA-->>SR: SpecimenModel
                SR-->>SS: SpecimenModel
                SS-->>OUH: SpecimenDisplayModel
            end
            OUH-->>OEH: done
        end
    end
    OEH-->>OS: done

    OS->>OR: GetById(orderUid)
    OR->>OA: GET v1/orders/{orderUid}
    OA-->>OR: OrderModel
    OR-->>OS: final OrderDisplayModel
    OS-->>OC: OrderDisplayModel
    OC-->>Client: 200 OK
```

---

## Key Data Objects

| Object | Where It Lives | Purpose in This Flow |
|---|---|---|
| `OrderDisplayModel` | `Api.Model` | Request body from client; contains specimens with updated `TriageResolution` |
| `SpecimenDisplayModel` | `Api.Model` | Carries `SpecimenBarcodeId` + `TriageResolution` through the BLL pipeline |
| `OrderUpdateContext` | `Model/Orders` | Holds `{OriginalOrder, UpdatedOrder, RevisionNumber, OrderUid}` across all update stages |
| `OrderChangeTrackerModel` | `Model/Orders` | Accumulates detected changes; `SpecimensWithChangedResolutionOnReceiptedTest` drives the resolution path |
| `TriageResolutionModel` | `Model/Orders` | DAL payload sent to Orders Orch API |
| `SpecimenModel` | External / `Orders.Orch.Api.Model` | Raw response from Orders Orch API; mapped back to `SpecimenDisplayModel` |

## Authorization

| Layer | Enforcement |
|---|---|
| Controller | `[AuthorizeRoles(AppRole.OrderWrite, AppRole.OrdersConsumerOrderWrite)]` |
| Feature gate | `FeatureToggleHelper.VerifyOrderFeatureEnabled()` |

## Source Files

| File | Role |
|---|---|
| `Api/Controllers/OrdersController.cs` | Entry point — `UpdateById()` |
| `BLL/OrderService.cs` | Orchestration — `UpdateByOrderId()` |
| `BLL/Helpers/OrderServiceHelper.cs` | Validation, defaults, change comparison |
| `BLL/Helpers/TestChangeHelper.cs` | Specimen-level resolution change detection |
| `BLL/Helpers/OrderPlanningHelper.cs` | Update plan construction |
| `BLL/Helpers/OrderUpdateExecutionHelper.cs` | Plan execution dispatch |
| `BLL/Helpers/OrderUpdateHelper.cs` | `ApplySpecimenResolutionUpdates()` |
| `BLL/SpecimenService.cs` | `UpdateResolutionStatusOnSpecimen()` |
| `DAL/Repositories/SpecimenRepository.cs` | `UpdateResolutionOnSpecimen()` — HTTP PUT to Orders Orch |
| `Model/Orders/TriageResolutionModel.cs` | DAL payload model |
| `Model/Orders/OrderChangeTrackerModel.cs` | Change tracker |
| `Model/Orders/OrderUpdateContext.cs` | Update pipeline context |
