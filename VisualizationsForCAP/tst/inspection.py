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
        arrows = page.evaluate("""() => graph.chain ?
            [graph.chain[0], graph.homArrows[0], graph.roots.at(-1)] :
            graph.roots.filter(id => cell(id).source && cell(id).child)""")
        assert arrows
        for arrow in arrows:
            page.locator(f'#world [data-id="{arrow}"] text').click()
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
        page.locator(f'#world [data-id="{vertex}"] text').click()
        panel.get_by_text("Enlarge value", exact=True).click()
        assert page.locator("#valueDialog math").is_visible()
        page.keyboard.press("Escape")
        assert page.evaluate("inspected") == vertex
        detail = page.evaluate("cell(inspected).detail")
        assert detail and detail in panel.inner_text()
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
