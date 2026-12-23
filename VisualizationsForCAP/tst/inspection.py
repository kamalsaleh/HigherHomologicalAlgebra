# SPDX-License-Identifier: GPL-2.0-or-later
"""Browser regression for the exported examples."""
import os
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright


def scene(page):
    return page.evaluate("""() => ({
        pos, camera: camera(), step: frames[pos], vertices: current.vs,
        edges: Object.keys(current.es), policy: $('policy').value,
        view: $('view').value, mode: $('mode').value
    })""")


def check_example(page, filename):
    print(filename, flush=True)
    page.goto(Path(filename).resolve().as_uri())
    page.uncheck("#motion")
    assert page.evaluate("""() => {
        for(const [i,id] of frames.entries()){
            go(i);
            if(document.querySelectorAll('#world .diagramLabel math').length !==
               Object.keys(current.vs).length + Object.keys(current.es).length)return false;
            if(tikzSource().split('\\\\arrow[').length-1!==Object.keys(current.es).length)return false;
            if(id>0 && !$('formula').querySelector('math'))return false;
        }
        for(const n of nodes){
            inspectCell(n.id);
            if(!$('inspect').querySelector('.valueMath math'))return false;
        }
        closeInspector();
        return true;
    }""")
    panel = page.locator("#inspect")
    for space in (True, False):
        page.set_checked("#space", space)
        before = scene(page)
        if page.evaluate("!!graph.triangles"):
            octahedral = page.evaluate("!!graph.octahedron")
            assert len(before["edges"]) == (12 if octahedral else 3)
            if not octahedral:
                assert r"-\Sigma f" in page.evaluate("tikzSource()")
            cone = page.evaluate("cell(graph.triangles[0].arrows[1]).target")
            page.locator(f'#world [data-id="{cone}"] .diagramLabel').click()
            assert scene(page) == before
            panel.get_by_text("Expand construction", exact=True).click()
            page.evaluate("go(frames.length-1)")
            assert page.evaluate("nodes.some(n => n.op === 'Differential')")
            page.click("#back")
            assert scene(page) == before
            page.keyboard.press("Escape")
            continue
        arrows = page.evaluate("""() => graph.chain ?
            [graph.chain[0], graph.homArrows[0], graph.roots.at(-1)] :
            graph.roots.filter(id => cell(id).source && cell(id).child)""")
        assert arrows
        for arrow in arrows:
            page.locator(f'#world [data-id="{arrow}"] .diagramLabel').click()
            assert panel.locator(":scope > pre").count() > 0
            preview = page.evaluate("cell(inspected).child.preview")
            if preview:
                assert "CAP result" in panel.inner_text()
            assert scene(page) == before
            panel.get_by_text("Open matrices", exact=True).click()
            page.click("#back")
            assert scene(page) == before
            assert page.evaluate("inspected") == arrow
            page.keyboard.press("Escape")
        vertex = page.evaluate("""graph.ext?.cycles || graph.homObjects?.[0] ||
            graph.roots.find(id => !cell(id).source) || cell(graph.roots.at(-1)).source""")
        page.locator(f'#world [data-id="{vertex}"] .diagramLabel').click()
        panel.get_by_text("Enlarge value", exact=True).click()
        assert page.locator("#valueDialog math").is_visible()
        page.keyboard.press("Escape")
        assert page.evaluate("inspected") == vertex
        detail = page.evaluate("cell(inspected).detail")
        assert detail and detail in panel.inner_text()
        page.click("#tikz")
        code = page.input_value("#tikzCode")
        assert "Inspected value" in code
        assert code.count(r"\arrow[") == len(before["edges"])
        if space:
            with page.expect_download() as save:
                page.click("#downloadTex")
            assert save.value.path().read_text() == code
        page.keyboard.press("Escape")
        page.uncheck("#mathLabels")
        assert page.locator("#world text.diagramLabel").count() > 0
        page.check("#mathLabels")
        assert page.evaluate("inspected") == vertex
        if page.evaluate("cell(inspected).op === 'CokernelObject'"):
            assert "CAP quotient projection" in panel.inner_text()
        assert scene(page) == before
        page.keyboard.press("Escape")


with sync_playwright() as playwright:
    browser = playwright.chromium.launch(executable_path=os.getenv("CHROMIUM"))
    page = browser.new_page(viewport={"width": 1280, "height": 960})
    page.context.set_offline(True)
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    for filename in sys.argv[1:]:
        check_example(page, filename)
        assert not errors, errors
    browser.close()
