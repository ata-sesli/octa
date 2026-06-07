.section ".text.exceptions"
.align 11
.global exception_vectors

.extern exception_sync_current
.extern exception_irq_current
.extern exception_fiq_current
.extern exception_serror_current
.extern exception_sync_lower
.extern exception_irq_lower
.extern exception_fiq_lower
.extern exception_serror_lower

exception_vectors:
    // Current EL using SP0
    b vector_sync_current_sp0
    .align 7
    b vector_irq_current_sp0
    .align 7
    b vector_fiq_current_sp0
    .align 7
    b vector_serror_current_sp0
    .align 7

    // Current EL using SPx
    b vector_sync_current_spx
    .align 7
    b vector_irq_current_spx
    .align 7
    b vector_fiq_current_spx
    .align 7
    b vector_serror_current_spx
    .align 7

    // Lower EL using AArch64
    b vector_sync_lower_aarch64
    .align 7
    b vector_irq_lower_aarch64
    .align 7
    b vector_fiq_lower_aarch64
    .align 7
    b vector_serror_lower_aarch64
    .align 7

    // Lower EL using AArch32
    b vector_sync_lower_aarch32
    .align 7
    b vector_irq_lower_aarch32
    .align 7
    b vector_fiq_lower_aarch32
    .align 7
    b vector_serror_lower_aarch32
    .align 7

vector_sync_current_sp0:
    bl exception_sync_current
    b .

vector_irq_current_sp0:
    bl exception_irq_current
    b .

vector_fiq_current_sp0:
    bl exception_fiq_current
    b .

vector_serror_current_sp0:
    bl exception_serror_current
    b .

vector_sync_current_spx:
    bl exception_sync_current
    b .

vector_irq_current_spx:
    bl exception_irq_current
    b .

vector_fiq_current_spx:
    bl exception_fiq_current
    b .

vector_serror_current_spx:
    bl exception_serror_current
    b .

vector_sync_lower_aarch64:
    bl exception_sync_lower
    b .

vector_irq_lower_aarch64:
    bl exception_irq_lower
    b .

vector_fiq_lower_aarch64:
    bl exception_fiq_lower
    b .

vector_serror_lower_aarch64:
    bl exception_serror_lower
    b .

vector_sync_lower_aarch32:
    bl exception_sync_lower
    b .

vector_irq_lower_aarch32:
    bl exception_irq_lower
    b .

vector_fiq_lower_aarch32:
    bl exception_fiq_lower
    b .

vector_serror_lower_aarch32:
    bl exception_serror_lower
    b .