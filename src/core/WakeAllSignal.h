//====================================================================================\
// Project: Pioneer
//    Repo: pioneer
//    File: src/core/WakeAllSignal.h
// Version: 1.0.0
// Changed: 2026-12-25 06:41:41 PM PST
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// Notes:
//   FORK: cs04 -- CustomCodeDoc/change-sets/cs04-task-graph-waiting.md
//   Lets several threads sleep until something changes. Every sleeping thread wakes and looks
//   again whether it has what it waits for. A Semaphore cannot do that: a thread that has no use
//   for a wake-up can take the one that another thread needed.
//
//   A waiting thread must read the count BEFORE it checks its condition:
//     const uint32_t seen = signal.GetCount();
//     if (!conditionHolds())
//         signal.Wait(seen); // returns at once when NotifyAll was called after GetCount
//   The other side first makes the condition true and then calls NotifyAll.
//------------------------------------------------------------------------------------/

#pragma once

#include <atomic>
#include <condition_variable>
#include <cstdint>
#include <mutex>

class WakeAllSignal {
public:
	uint32_t GetCount() const { return m_count.load(); }

	// Sleeps until NotifyAll has been called since GetCount returned this value.
	void Wait(uint32_t seen)
	{
		std::unique_lock<std::mutex> lock(m_mutex);
		m_numWaiting.fetch_add(1);
		m_condition.wait(lock, [&] { return m_count.load() != seen; });
		m_numWaiting.fetch_sub(1);
	}

	void NotifyAll()
	{
		// The order matters, and so does the default (sequentially consistent) memory order: we
		// change the count and then look for waiters, a waiter does the opposite. So either we see
		// the waiter, or it sees the new count and does not sleep.
		m_count.fetch_add(1);
		if (m_numWaiting.load() == 0)
			return;

		// Taking the lock makes sure that a waiter is asleep by now, not on its way there.
		{
			std::lock_guard<std::mutex> lock(m_mutex);
		}
		m_condition.notify_all();
	}

private:
	std::atomic<uint32_t> m_count = 0;
	std::atomic<uint32_t> m_numWaiting = 0;
	std::mutex m_mutex;
	std::condition_variable m_condition;
};

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-25 - 1.0.0: First version (Chris: fix the hanging unit test).
//------------------------------------------------------------------------------------/
