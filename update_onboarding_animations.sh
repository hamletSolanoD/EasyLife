#!/bin/bash
# Script para actualizar todas las pantallas de onboarding con animaciones
# Ticket #005: Animaciones para Setup de 5 Fases

echo "Actualizando pantallas de onboarding con animaciones..."

# Lista de archivos a actualizar
FILES=(
  "SleepCoach/src/screens/onboarding/OnboardingPhase1Screen.tsx"
  "SleepCoach/src/screens/onboarding/OnboardingPhase2Screen.tsx"
  "SleepCoach/src/screens/onboarding/OnboardingPhase3Screen.tsx"
  "SleepCoach/src/screens/onboarding/OnboardingPhase4Screen.tsx"
  "SleepCoach/src/screens/onboarding/OnboardingPhase5Screen.tsx"
)

# Patrones para buscar y reemplazar
for file in "${FILES[@]}"; do
  if [ -f "$file" ]; then
    echo "Procesando: $file"
    
    # Extraer número de fase del nombre del archivo
    phase_num=$(echo "$file" | grep -o 'Phase[0-9]' | grep -o '[0-9]')
    
    # 1. Agregar imports de animaciones
    sed -i "s/import React, { useState, useMemo } from 'react';/import React, { useState, useMemo, useEffect } from 'react';/" "$file"
    sed -i "s/import {/import {\n  Animated,\n  /" "$file"
    
    # Buscar import de componentes y agregar animaciones
    if grep -q "import.*from '../../components/onboarding/ProgressIndicator'" "$file"; then
      sed -i "/import.*from '..\/..\/components\/onboarding\/ProgressIndicator'/a\\
import { \\
  AnimatedOnboardingElement, \\
  AnimatedButton, \\
  LoadingConfirmationAnimation \\
} from '../../components/animations/OnboardingAnimations';" "$file"
    fi
    
    # 2. Agregar estados de animación después de estados existentes
    if grep -q "const \[.*, set.*\] = useState" "$file"; then
      # Agregar después del último useState
      sed -i "/const \[.*, set.*\] = useState.*;/a\\
  // Animation states\\
  const [isSaving, setIsSaving] = useState(false);\\
  const [showSuccessAnimation, setShowSuccessAnimation] = useState(false);" "$file"
    fi
    
    # 3. Actualizar función de navegación para incluir animaciones
    # Buscar patrón de navegación (navigation.navigate)
    if grep -q "navigation.navigate.*Phase$((phase_num + 1))" "$file"; then
      sed -i "/navigation.navigate.*Phase$((phase_num + 1))/i\\
      // Show success animation before navigation\\
      setShowSuccessAnimation(true);\\
      \\
      // Wait for animation to complete\\
      setTimeout(() => {" "$file"
      sed -i "/navigation.navigate.*Phase$((phase_num + 1))/a\\
      }, 1500);" "$file"
      sed -i "s/navigation.navigate/navigation.navigate/" "$file"
    fi
    
    # 4. Agregar setIsSaving(true) al inicio de la función de guardado
    if grep -q "const handleContinue = async () =>" "$file"; then
      sed -i "/const handleContinue = async () => {/,/^  }/ {
        /try {/a\\
      setIsSaving(true);
        /} catch (error: any) {/i\\
      setIsSaving(false);
      }" "$file"
    fi
    
    # 5. Actualizar ProgressIndicator para usar animaciones
    if grep -q "<ProgressIndicator phases={5} current={$phase_num}" "$file"; then
      sed -i "s/<ProgressIndicator phases={5} current={$phase_num} \\/>/<AnimatedOnboardingElement animationType=\"fadeIn\" duration={400}>\\
          <ProgressIndicator phases={5} current={$phase_num} animate={true} \\/>\\
        <\\/AnimatedOnboardingElement>/" "$file"
    fi
    
    # 6. Agregar overlay de animación de éxito
    if grep -q "return (" "$file"; then
      sed -i "/return (/,/<ScrollView/ {
        /<ScrollView/i\\
        {/* Success Animation Overlay */}\\
        {showSuccessAnimation \\&\\& (\\
          <LoadingConfirmationAnimation\\
            type=\"success\"\\
            message=\"¡Fase ${phase_num} completada! Avanzando a la siguiente fase...\"\\
          \\/>\\
        )}
      }" "$file"
    fi
    
    # 7. Actualizar botón de continuar para usar AnimatedButton
    if grep -q "<TouchableOpacity.*onPress={handleContinue}" "$file"; then
      sed -i "/<TouchableOpacity.*onPress={handleContinue}/,/<\/TouchableOpacity>/ {
        s/<TouchableOpacity.*onPress={handleContinue}.*>/<AnimatedOnboardingElement\\
            animationType=\"slideUp\"\\
            delay={800}\\
            duration={600}\\
          >\\
            <AnimatedButton/
        s/style={\[[^}]*\]}//g
        s/disabled={[^}]*}//g
        s/<Text style={[^}]*}>.*<\/Text>/title={isSaving ? 'Guardando...' : 'Continuar →'}/
        s/<\/TouchableOpacity>/\\/>\\
          <\\/AnimatedOnboardingElement>/
      }" "$file"
      
      # Agregar props al AnimatedButton
      sed -i "/<AnimatedButton/ a\\
              onPress={handleContinue}\\
              variant=\"primary\"\\
              disabled={isSaving}\\
              loading={isSaving}" "$file"
    fi
    
    echo "  ✓ $file actualizado"
  else
    echo "  ✗ $file no encontrado"
  fi
done

echo ""
echo "Actualización completada. Revisar manualmente los cambios."