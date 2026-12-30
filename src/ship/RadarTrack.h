// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs46 -- CustomCodeDoc/change-sets/cs46-pirate-sensors.md
// What an autopilot knows of its target. A radar looks at it from time to time. Between two looks the autopilot has to assume that
// the target goes on as before, so a target that dodges is not quite where the autopilot aims.

#ifndef _RADARTRACK_H
#define _RADARTRACK_H

#include "vector3.h"

class RadarTrack {
public:
	// Call in every step with where the target really is. It is taken over only when a look is due.
	void Update(const vector3d &pos, const vector3d &vel, double now, double every)
	{
		const double age = now - m_time;
		if (m_known && age >= 0.0 && age < every) return;
		// after a long time without a look, the difference in speed says nothing
		m_accel = m_known && age > 0.0 && age < 2.0 * every + 1.0 ? (vel - m_vel) / age : vector3d(0.0);
		m_pos = pos;
		m_vel = vel;
		m_time = now;
		m_known = true;
	}
	void Forget() { m_known = false; }

	vector3d PosAt(double now) const
	{
		const double t = now - m_time;
		return m_pos + m_vel * t + 0.5 * m_accel * t * t;
	}
	vector3d VelAt(double now) const { return m_vel + m_accel * (now - m_time); }
	const vector3d &Accel() const { return m_accel; }

private:
	vector3d m_pos = vector3d(0.0), m_vel = vector3d(0.0), m_accel = vector3d(0.0);
	double m_time = 0.0;
	bool m_known = false;
};

#endif
