#!/bin/bash
# Corregir imports en todas las fases de onboarding

FILES=(
  "SleepCoach/src/screens/onboarding/OnboardingPhase2Screen.tsx"
  "SleepCoach/src/screens/onboarding/OnboardingPhase3Screen.tsx"
  "SleepCoach/src/screens/onboarding/OnboardingPhase4Screen.tsx"
  "SleepCoach/src/screens/onboarding/OnboardingPhase5Screen.tsx"
)

for file in "${FILES[@]}"; do
  echo "Corrigiendo: $file"
  
  # 1. Agregar useEffect y Animated a los imports
  sed -i "s/import React, { useState } from 'react';/import React, { useState, useEffect } from 'react';/" "$file"
  
  # 2. Agregar Animated al import de react-native si no está
  if ! grep -q "Animated," "$file"; then
    sed -i "/import {/,/} from 'react-native'/ s/import {/import { Animated,/" "$file"
  fi
  
  # 3. Agregar imports de animaciones después del último import de componentes
  if ! grep -q "AnimatedOnboardingElement" "$file"; then
    sed -i "/import.*from '..\/..\/components\/onboarding\/ConversationalQuestion'/a\\
import { \\
  AnimatedOnboardingElement, \\
  AnimatedButton, \\
  LoadingConfirmationAnimation \\
} from '../../components/animations/OnboardingAnimations';" "$file"
  fi
  
  # 4. Limpiar líneas vacías extra
  sed -i '/^[[:space:]]*$/d' "$file"
  sed -i 'G' "$file"  # Agregar una línea vacía entre cada línea
  
  echo "  ✓ $file corregido"
done