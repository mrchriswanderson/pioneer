//====================================================================================\
// Project: Pioneer
//    Repo: pioneer
//    File: src/test/TestTaskGraphWaiting.cpp
// Version: 1.0.0
// Changed: 2026-12-25 06:39:38 PM PST
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// Notes:
//   FORK: cs04 -- CustomCodeDoc/change-sets/cs04-task-graph-waiting.md
//   Several threads wait in TaskGraph::WaitForTaskSet at the same time. Before cs04 a wake-up
//   could reach the wrong thread, and the right one then slept forever.
//   The first test shows that with a message. The second repeats the situation of the test
//   "Wait on Other Threads" and hangs when it goes wrong, so run it with a time limit:
//   CustomCodeBuildScripts/test-mac.sh does.
//------------------------------------------------------------------------------------/

#include "core/TaskGraph.h"
#include "doctest/doctest.h"

#include <atomic>
#include <chrono>
#include <thread>
#include <vector>

namespace {
	using Clock = std::chrono::steady_clock;
	using std::chrono::microseconds;
	using std::chrono::milliseconds;

	// Waits until the flag is set. Returns false when that takes too long.
	bool WaitForFlag(const std::atomic<bool> &flag, milliseconds limit = milliseconds(2000))
	{
		const auto end = Clock::now() + limit;
		while (!flag.load()) {
			if (Clock::now() > end)
				return false;
			std::this_thread::sleep_for(milliseconds(1));
		}
		return true;
	}

	// One task that runs until it is released, and one thread that waits for it.
	struct HeldTask {
		std::atomic<bool> started = false;
		std::atomic<bool> released = false;
		std::atomic<bool> waiterStarted = false;
		std::atomic<bool> waiterReturned = false;
	};
} // namespace

TEST_CASE("Task Graph: a finished task wakes the thread that waits for it")
{
	// Declared before the graph, because its threads use them until it is gone.
	HeldTask held[2];

	TaskGraph graph;
	graph.SetWorkerThreads(4);

	// Two of the four threads are now busy, so the waiting threads cannot take these tasks.
	std::vector<TaskSet::Handle> handles;
	for (uint32_t idx = 0; idx < 2; idx++) {
		TaskSet *set = new TaskSet();
		set->AddTaskLambda({}, [task = &held[idx]](TaskRange) {
			task->started = true;
			while (!task->released)
				std::this_thread::sleep_for(microseconds(100));
		});
		handles.push_back(graph.QueueTaskSet(set));
		REQUIRE(WaitForFlag(held[idx].started));
	}

	// The other two threads each wait for one of the tasks. The delay lets them fall asleep.
	for (uint32_t idx = 0; idx < 2; idx++) {
		auto wait = [&graph, task = &held[idx], handle = &handles[idx]](TaskRange) {
			task->waiterStarted = true;
			graph.WaitForTaskSet(*handle);
			task->waiterReturned = true;
		};
		graph.QueueTask(new LambdaTask<decltype(wait)>({}, std::move(wait)));
		REQUIRE(WaitForFlag(held[idx].waiterStarted));
		std::this_thread::sleep_for(milliseconds(50));
	}

	// The thread that fell asleep last is the one whose task finishes first.
	held[1].released = true;
	CHECK_MESSAGE(WaitForFlag(held[1].waiterReturned), "the thread was not woken when its task finished");
	CHECK_FALSE(held[0].waiterReturned);

	held[0].released = true;
	CHECK_MESSAGE(WaitForFlag(held[0].waiterReturned), "the other thread was not woken when its task finished");
}

TEST_CASE("Task Graph: many threads wait at the same time")
{
	static constexpr uint32_t NUM_ROUNDS = 200;
	static constexpr uint32_t NUM_WAITERS = 4;
	static constexpr uint32_t NUM_TASKS = 32;

	std::atomic<uint32_t> numExecuted = 0;

	TaskGraph graph;
	graph.SetWorkerThreads(3);

	for (uint32_t round = 0; round < NUM_ROUNDS; round++) {
		TaskSet *waiters = new TaskSet();
		for (uint32_t waiter = 0; waiter < NUM_WAITERS; waiter++) {
			waiters->AddTaskLambda({}, [&](TaskRange) {
				TaskSet *tasks = new TaskSet();
				for (uint32_t idx = 0; idx < NUM_TASKS; idx++) {
					tasks->AddTaskLambda({}, [&](TaskRange) {
						const auto end = Clock::now() + microseconds(50);
						while (Clock::now() < end) {}
						numExecuted.fetch_add(1);
					});
				}

				TaskSet::Handle handle = graph.QueueTaskSet(tasks);
				graph.WaitForTaskSet(handle);
			});
		}

		TaskSet::Handle handle = graph.QueueTaskSet(waiters);
		graph.WaitForTaskSet(handle);
	}

	CHECK(numExecuted.load() == NUM_ROUNDS * NUM_WAITERS * NUM_TASKS);
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-25 - 1.0.0: First version (Chris: fix the hanging unit test, and have a test suite to run).
//------------------------------------------------------------------------------------/
