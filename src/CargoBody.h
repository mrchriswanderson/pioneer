// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

#ifndef _CARGOBODY_H
#define _CARGOBODY_H

#include "DynamicBody.h"
#include "lua/LuaRef.h"

namespace Graphics {
	class Renderer;
}

class CargoBody : public DynamicBody {
public:
	OBJDEF(CargoBody, DynamicBody, CARGOBODY);
	CargoBody() = delete;
	CargoBody(const LuaRef &cargo, float selfdestructTimer = 86400.0f, uint8_t quantity = 1);			   // default to 24 h lifetime, and single quantity
	CargoBody(const char *modelName, const LuaRef &cargo, float selfdestructTimer = 86400.0f, uint8_t quantity = 1); // default to 24 h lifetime, and single quantity
	CargoBody(const Json &jsonObj, Space *space);
	LuaRef GetCargoType() const { return m_cargo; }
	uint8_t GetCargoQuantity() const { return m_quantity; }
	// FORK: cs52 -- CustomCodeDoc/change-sets/cs52-real-rocks.md
	static constexpr double CATCH_SPEED = 20.0; // m/s: a cargo scoop takes what touches the ship more slowly than this. Faster, it is a crash
	static constexpr double BOUNCE_SECONDS = 2.0; // a piece that has hit the hull cannot be caught for so long: it bounces off first
	double lastHit = -1.0;							   // the time of the last hit. Not saved
	bool IsRock() const;
	double GetTons() const; // the real weight, which SetMass gets in kg
	double GetDiameter() const; // meters
	static constexpr int DUST_TONS = 5; // rubbish up to so many tons turns into dust when it is shot. Heavier, it breaks into smaller rocks first
	bool IsRubbish() const;				// a rock that nobody buys
	bool TurnsToDust() const;			// one good shot, and it is gone
	// Something of value inside a rubbish rock. Chosen once, and saved, so that loading a game gives no second try. No script can see it
	void Hide(const LuaRef &cargo, int tons) { m_hidden = cargo, m_hiddenTons = tons; }
	const LuaRef &GetHidden() const { return m_hidden; }
	int GetHiddenTons() const { return m_hiddenTons; }
	void SetLabel(const std::string &label) override;
	void Render(Graphics::Renderer *r, const Camera *camera, const vector3d &viewCoords, const matrix4x4d &viewTransform) override;
	void TimeStepUpdate(const float timeStep) override;
	bool OnCollision(Body *o, Uint32 flags, double relVel) override;
	bool OnDamage(Body *attacker, float kgDamage, const CollisionContact &contactData) override;

	~CargoBody(){};

protected:
	virtual void SaveToJson(Json &jsonObj, Space *space) override;

private:
	void Init();
	void ApplyTons(); // FORK: cs52
	LuaRef m_cargo;
	float m_hitpoints;
	float m_selfdestructTimer;
	uint8_t m_quantity; // how many instaces of the cargo does this contain
	LuaRef m_hidden;	  // FORK: cs52
	int m_hiddenTons = 0; // FORK: cs52
	float m_breakDamage = 0.0f; // FORK: cs52. Above 0, this rock breaks in the next step
};

#endif /* _CARGOBODY_H */

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-30 - cs52: Loose cargo has its real weight, and big rocks break.
// 2026-12-30 - cs52: Small rubbish turns into dust, and a rock can hold something of value.
//------------------------------------------------------------------------------------/
