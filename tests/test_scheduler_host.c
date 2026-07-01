#include <stdio.h>

#include "mcsos/thread.h"

static void noop(void *arg)
{
    (void)arg;
}

#define REQUIRE(expr)                  \
    do {                               \
        if (!(expr)) {                 \
            fprintf(stderr,            \
                    "FAIL: %s\n",      \
                    #expr);            \
            return 1;                  \
        }                              \
    } while (0)

int main(void)
{
    mcsos_scheduler_t sched;
    mcsos_thread_t    boot;
    mcsos_thread_t    a;
    mcsos_thread_t    b;

    unsigned char stack_a[8192];
    unsigned char stack_b[8192];

    REQUIRE(
        mcsos_scheduler_init(&sched, &boot)
        == MCSOS_SCHED_OK
    );

    REQUIRE(
        mcsos_thread_prepare(
            &a,
            "thread-a",
            noop,
            NULL,
            stack_a,
            sizeof(stack_a),
            sched.next_id++
        ) == MCSOS_SCHED_OK
    );

    REQUIRE(
        mcsos_thread_prepare(
            &b,
            "thread-b",
            noop,
            NULL,
            stack_b,
            sizeof(stack_b),
            sched.next_id++
        ) == MCSOS_SCHED_OK
    );

    REQUIRE(
        mcsos_sched_enqueue(&sched, &a)
        == MCSOS_SCHED_OK
    );

    REQUIRE(
        mcsos_sched_enqueue(&sched, &b)
        == MCSOS_SCHED_OK
    );

    REQUIRE(sched.runnable_count == 2);

    REQUIRE(
        mcsos_sched_yield(&sched)
        == MCSOS_SCHED_OK
    );

    REQUIRE(sched.current == &a);

    REQUIRE(
        mcsos_sched_yield(&sched)
        == MCSOS_SCHED_OK
    );

    REQUIRE(sched.current == &b);

    REQUIRE(
        mcsos_sched_tick(&sched)
        == MCSOS_SCHED_OK
    );

    REQUIRE(sched.current->ticks == 1);

    printf("M9 scheduler host unit test PASS\n");

    return 0;
}
