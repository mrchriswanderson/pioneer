//====================================================================================\
// Project: Pioneer
//    Repo: pioneer
//    File: src/test/TestRendererGL.cpp
// Version: 1.0.0
// Changed: 2026-12-25 06:45:11 PM PST
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// Notes:
//   FORK: cs05 -- CustomCodeDoc/change-sets/cs05-test-suite.md
//   Draws with the real graphics driver, in a window that is never shown, and reads the picture
//   back. It guards what cs02 changed: vertex buffers, shaders and the depth of far objects.
//
//   A plain build/unittest skips it, because it needs a graphics driver, the data folder and a
//   user folder to write in. CustomCodeBuildScripts/test-mac.sh runs it, with --no-skip.
//------------------------------------------------------------------------------------/

#include "FileSystem.h"
#include "core/OS.h"
#include "graphics/Graphics.h"
#include "graphics/Material.h"
#include "graphics/RenderState.h"
#include "graphics/RenderTarget.h"
#include "graphics/Renderer.h"
#include "graphics/VertexArray.h"
#include "graphics/VertexBuffer.h"
#include "graphics/opengl/OpenGLLibs.h"
#include "graphics/opengl/RendererGL.h"

#include "doctest.h"

#include <SDL.h>
#include <memory>

namespace {
	constexpr int SIZE = 64;

	// Adds a square that fills the view at this distance.
	void AddSquare(Graphics::VertexArray &vertices, float distance, const Color &color)
	{
		const float half = distance * 2.f;
		const vector3f corners[4] = {
			{ -half, -half, -distance }, { half, -half, -distance }, { half, half, -distance }, { -half, half, -distance }
		};
		for (int corner : { 0, 1, 2, 0, 2, 3 })
			vertices.Add(corners[corner], color);
	}

	Color ReadCenterPixel()
	{
		Color pixel(0, 0, 0, 0);
		glReadPixels(SIZE / 2, SIZE / 2, 1, 1, GL_RGBA, GL_UNSIGNED_BYTE, &pixel);
		return pixel;
	}
} // namespace

TEST_CASE("Renderer: near objects cover far objects" * doctest::skip())
{
	FileSystem::Init();
	FileSystem::userFiles.MakeDirectory("");
	REQUIRE(SDL_Init(SDL_INIT_VIDEO) == 0);

	Graphics::RendererOGL::RegisterRenderer();
	Graphics::Settings settings = {};
	settings.rendererType = Graphics::RENDERER_OPENGL_3x;
	settings.hidden = true;
	settings.gl3ForwardCompatible = true;
	settings.width = SIZE;
	settings.height = SIZE;
	settings.iconFile = OS::GetIconFilename();
	settings.title = "Pioneer test";
	std::unique_ptr<Graphics::Renderer> renderer(Graphics::Init(settings));
	REQUIRE(renderer);

	{
		std::unique_ptr<Graphics::RenderTarget> target(renderer->CreateRenderTarget(
			{ SIZE, SIZE, Graphics::TEXTURE_RGBA_8888, Graphics::TEXTURE_DEPTH, true }));

		const Color nearColor(255, 0, 0, 255);
		const Color farColor(0, 0, 255, 255);

		Graphics::VertexArray format(Graphics::ATTRIB_POSITION | Graphics::ATTRIB_DIFFUSE);
		Graphics::RenderStateDesc state;
		state.cullMode = Graphics::CULL_NONE;
		std::unique_ptr<Graphics::Material> material(renderer->CreateMaterial("vtxColor", Graphics::MaterialDescriptor(),
			state, Graphics::VertexFormatDesc::FromAttribSet(format.GetAttributeSet())));
		REQUIRE(material->IsProgramLoaded());

		// From a cockpit to a planet. The two squares are 0.1% apart. With a depth that is not
		// precise far away, the second square that is drawn wins from some distance on.
		for (float distance : { 1.f, 1.e3f, 1.e5f, 1.e7f }) {
			for (bool nearFirst : { true, false }) {
				CAPTURE(distance);
				CAPTURE(nearFirst);

				renderer->BeginFrame();
				renderer->SetRenderTarget(target.get());
				renderer->SetViewport({ 0, 0, SIZE, SIZE });
				renderer->ClearScreen(Color(0, 255, 0, 255));
				float zNear, zFar;
				renderer->GetNearFarRange(zNear, zFar);
				renderer->SetPerspectiveProjection(60.f, 1.f, zNear, zFar);
				renderer->SetTransform(matrix4x4f::Identity);

				Graphics::VertexArray nearSquare(format.GetAttributeSet());
				Graphics::VertexArray farSquare(format.GetAttributeSet());
				AddSquare(nearSquare, distance, nearColor);
				AddSquare(farSquare, distance * 1.001f, farColor);
				renderer->DrawBuffer(nearFirst ? &nearSquare : &farSquare, material.get());
				renderer->FlushCommandBuffers();
				CHECK(ReadCenterPixel() == (nearFirst ? nearColor : farColor));

				renderer->DrawBuffer(nearFirst ? &farSquare : &nearSquare, material.get());
				renderer->FlushCommandBuffers();
				CHECK(ReadCenterPixel() == nearColor);

				renderer->EndFrame();
				renderer->SetRenderTarget(nullptr);
			}
		}

		CHECK(glGetError() == GL_NO_ERROR);
	}

	renderer.reset();
	SDL_Quit();
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-25 - 1.0.0: First version (Chris: a test suite to run on the Mac).
//------------------------------------------------------------------------------------/
