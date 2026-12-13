#include "area512_hal.h"

#include "py/runtime.h"

static mp_obj_t
is_keyboard_key_pressed(mp_obj_t key_name_object) {
  return mp_obj_new_bool(
    area512_is_keyboard_key_pressed(mp_obj_str_get_str(key_name_object))
  );
}
static MP_DEFINE_CONST_FUN_OBJ_1(
  is_keyboard_key_pressed_callable,
  is_keyboard_key_pressed
);

static const mp_rom_map_elem_t keyboard_locals_table[] = {
  {MP_ROM_QSTR(MP_QSTR_pressed), MP_ROM_PTR(&is_keyboard_key_pressed_callable)},
};
static MP_DEFINE_CONST_DICT(keyboard_locals_dictionary, keyboard_locals_table);

MP_DEFINE_CONST_OBJ_TYPE(
  area512_micropython_keyboard_type,
  MP_QSTR_Keyboard,
  MP_TYPE_FLAG_NONE,
  locals_dict,
  &keyboard_locals_dictionary
);
