#if defined(PICORB_VM_MRUBYC)

#include "area512_hal.h"
#include <mrubyc.h>

static void
c_keyboard_pressed(
  mrbc_vm *virtual_machine,
  mrbc_value *v,
  int argument_count
) {

  if (argument_count != 1 || v[1].tt != MRBC_TT_STRING) {
    mrbc_raise(virtual_machine, MRBC_CLASS(TypeError), "expected String key");
    return;
  }

  SET_BOOL_RETURN(
    area512_is_keyboard_key_pressed((const char *)v[1].string->data)
  );
}

void
mrbc_area512_keyboard_init(mrbc_vm *virtual_machine) {
  mrbc_class *class_Keyboard =
    mrbc_define_class(virtual_machine, "Keyboard", mrbc_class_object);

  mrbc_define_method(
    virtual_machine,
    class_Keyboard,
    "pressed?",
    c_keyboard_pressed
  );
}

#elif defined(PICORB_VM_MRUBY)

#include <mruby.h>

void
mrb_picoruby_area512_keyboard_gem_init(mrb_state *state) {
  (void)state;
}

void
mrb_picoruby_area512_keyboard_gem_final(mrb_state *state) {
  (void)state;
}

#endif
