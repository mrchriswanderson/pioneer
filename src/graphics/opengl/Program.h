// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

#pragma once

#include "OpenGLLibs.h"

#include <string>
#include <vector>

namespace Graphics {

	namespace OGL {

		struct ShaderCompileException {};
		struct ProgramException {};

		struct ProgramDef;
		class Shader;

		/*
		* A Program is a specific, immutable variant of a shader that maps closely to
		* the underlying API's terminology (Program, GraphicsPipeline, etc.)
		*/
		class Program {
		public:
			Program(Shader *shader, const ProgramDef &def);
			~Program();

			// FORK: cs02 -- CustomCodeDoc/change-sets/cs02-mac-opengl41.md
			// For drivers without clip control: every fragment shader writes its depth. Set it before the first shader is loaded.
			static void SetFragmentDepth(bool enabled);

			void Reload(Shader *shader, const ProgramDef &def);
			bool Loaded() const { return success; }

			GLuint GetConstantLocation(uint32_t index) const { return m_constants[index]; }
			GLuint GetProgramID() const { return m_program; }

			const Shader *GetShader() const { return m_shader; }

		protected:
			GLuint LoadShaders(const ProgramDef &def);
			void InitUniforms(Shader *shader);

			const Shader *m_shader;
			GLuint m_program;
			bool success;

			// map of push constant bindings to glUniform locations
			std::vector<GLuint> m_constants;
		};

	} // namespace OGL

} // namespace Graphics

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-25 - cs02: SetFragmentDepth, for drivers without clip control.
//------------------------------------------------------------------------------------/
