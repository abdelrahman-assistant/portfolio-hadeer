export function fitElement(el: HTMLElement | null, max = 17, min = 12) {
  if (!el) return
  let size = max
  el.style.fontSize = `${size}px`
  while (size > min && el.scrollHeight > el.clientHeight + 1) {
    size -= 0.5
    el.style.fontSize = `${size}px`
  }
}

export function fitAll(root: ParentNode = document) {
  root.querySelectorAll<HTMLElement>('.fit').forEach((el) => {
    if (!el.getClientRects().length) return
    const max = Number(el.dataset.max) || 17
    const min = Number(el.dataset.min) || 12
    fitElement(el, max, min)
  })
}
