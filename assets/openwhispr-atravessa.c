// Deixa os cliques atravessarem a bolinha do OpenWhispr (a janela dela é maior que o desenho e cobre o que está embaixo) e a impede de pegar o teclado
#include <X11/Xatom.h>
#include <X11/Xlib.h>
#include <X11/Xutil.h>
#include <X11/extensions/shape.h>
#include <string.h>

// tamanho da janela só com a bolinha (PILL_WINDOW_SIZE no app); maior que isso é menu ou aviso, que precisa de cliques
enum { LARGURA = 208, ALTURA = 120 };

static int ignora(Display *d, XErrorEvent *e) { // a janela pode fechar no meio
  (void)d, (void)e;
  return 0;
}

static int indicador(Display *d, Window w) {
  XClassHint c = {0};
  XTextProperty t = {0}; // o título é UTF8_STRING, que o XFetchName não lê
  int classe = XGetClassHint(d, w, &c) && ((c.res_name && !strcmp(c.res_name, "open-whispr")) ||
                                           (c.res_class && !strcmp(c.res_class, "open-whispr")));
  int titulo = XGetWMName(d, w, &t) && t.value &&
               (!strcmp((char *)t.value, "Voice Recorder") || !strcmp((char *)t.value, "Gravador de voz"));
  if (c.res_name) XFree(c.res_name);
  if (c.res_class) XFree(c.res_class);
  if (t.value) XFree(t.value);
  return classe && titulo;
}

// o umbriel dá o teclado a uma janela solta do tipo TOOLBAR (o do app) quando ela aparece, e nunca a uma notificação
static void semFoco(Display *d, Window w) {
  Atom tipo = XInternAtom(d, "_NET_WM_WINDOW_TYPE", False), real;
  Atom aviso = XInternAtom(d, "_NET_WM_WINDOW_TYPE_NOTIFICATION", False);
  int formato;
  unsigned long n = 0, resto;
  unsigned char *v = NULL;
  XGetWindowProperty(d, w, tipo, 0, 1, False, XA_ATOM, &real, &formato, &n, &resto, &v);
  int pronto = v && n == 1 && *(Atom *)v == aviso;
  if (v) XFree(v);
  if (!pronto)
    XChangeProperty(d, w, tipo, XA_ATOM, 32, PropModeReplace, (unsigned char *)&aviso, 1);
}

static void ajusta(Display *d, Window w) {
  XWindowAttributes a;
  if (!indicador(d, w) || !XGetWindowAttributes(d, w, &a)) return;
  XShapeSelectInput(d, w, ShapeNotifyMask); // o app volta a janela inteira de tempos em tempos
  XSelectInput(d, w, PropertyChangeMask); // e pode refazer o tipo
  semFoco(d, w);
  int n = -1, ordem;
  XRectangle *r = XShapeGetRectangles(d, w, ShapeInput, &n, &ordem);
  int vazia = r == NULL || n == 0;
  if (r) XFree(r);
  int pequena = a.width <= LARGURA && a.height <= ALTURA;
  if (pequena && !vazia)
    XShapeCombineRectangles(d, w, ShapeInput, 0, 0, NULL, 0, ShapeSet, Unsorted);
  else if (!pequena && vazia)
    XShapeCombineMask(d, w, ShapeInput, 0, 0, None, ShapeSet);
}

int main(void) {
  Display *d = XOpenDisplay(NULL);
  int base, erro;
  if (!d || !XShapeQueryExtension(d, &base, &erro)) return 1;
  XSetErrorHandler(ignora);
  Window raiz = DefaultRootWindow(d), pai, *filhas = NULL;
  unsigned n = 0;
  XSelectInput(d, raiz, SubstructureNotifyMask);
  if (XQueryTree(d, raiz, &raiz, &pai, &filhas, &n))
    for (unsigned i = 0; i < n; i++) ajusta(d, filhas[i]);
  if (filhas) XFree(filhas);
  for (XEvent e;;) {
    XNextEvent(d, &e);
    if (e.type == MapNotify) ajusta(d, e.xmap.window);
    else if (e.type == ConfigureNotify) ajusta(d, e.xconfigure.window);
    else if (e.type == PropertyNotify) ajusta(d, e.xproperty.window);
    else if (e.type == base + ShapeNotify && ((XShapeEvent *)&e)->kind == ShapeInput)
      ajusta(d, ((XShapeEvent *)&e)->window);
  }
}
