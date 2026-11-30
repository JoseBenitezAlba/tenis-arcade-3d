Pipeline del modelo Real_1.glb (MakeHuman/MPFB2, activos CC0).
1. mk.py (Blender --background): exporta el humano con piel, ropa, zapatos y pelo.
2. retarget.py: pasa los pesos nativos a los huesos del rig Casual_2 y reubica sus articulaciones.
3. patch.py: restaura las rotaciones de reposo de Casual_2 (IBM en T, reposo con brazos abajo).
Estado: rama aislada, no publicada. Pruebas de alcance/agarre aun fallan (ver informe).
