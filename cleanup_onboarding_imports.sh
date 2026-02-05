#!/bin/bash
# Limpiar imports duplicados en archivos de onboarding

FILES=(
  "SleepCoach/src/screens/onboarding/OnboardingPhase2Screen.tsx"
  "SleepCoach/src/screens/onboarding/OnboardingPhase3Screen.tsx"
  "SleepCoach/src/screens/onboarding/OnboardingPhase4Screen.tsx"
  "SleepCoach/src/screens/onboarding/OnboardingPhase5Screen.tsx"
)

for file in "${FILES[@]}"; do
  echo "Limpiando: $file"
  
  # 1. Remover imports duplicados de 'react-native'
  sed -i '/import {/,/} from '\''react-native'\'';/ {
    /Animated,/d
    /  Animated,$/d
    /^  Animated,$/d
  }' "$file"
  
  # 2. Remover imports duplicados de 'react-native-safe-area-context'
  sed -i '/import {/,/} from '\''react-native-safe-area-context'\'';/ {
    /Animated,/d
    /  Animated,$/d
    /^  Animated,$/d
  }' "$file"
  
  # 3. Remover imports duplicados de '@react-navigation/native'
  sed -i '/import {/,/} from '\''@react-navigation\/native'\'';/ {
    /Animated,/d
    /  Animated,$/d
    /^  Animated,$/d
  }' "$file"
  
  # 4. Remover imports duplicados de '../../store'
  sed -i '/import {/,/} from '\''..\/..\/store'\'';/ {
    /Animated,/d
    /  Animated,$/d
    /^  Animated,$/d
  }' "$file"
  
  # 5. Remover imports duplicados de '../../theme'
  sed -i '/import {/,/} from '\''..\/..\/theme'\'';/ {
    /Animated,/d
    /  Animated,$/d
    /^  Animated,$/d
  }' "$file"
  
  # 6. Remover imports duplicados de '../../components/onboarding/ProgressIndicator'
  sed -i '/import {/,/} from '\''..\/..\/components\/onboarding\/ProgressIndicator'\'';/ {
    /Animated,/d
    /  Animated,$/d
    /^  Animated,$/d
  }' "$file"
  
  # 7. Remover imports duplicados de '../../components/onboarding/ConversationalQuestion'
  sed -i '/import {/,/} from '\''..\/..\/components\/onboarding\/ConversationalQuestion'\'';/ {
    /Animated,/d
    /  Animated,$/d
    /^  Animated,$/d
  }' "$file"
  
  # 8. Remover líneas vacías duplicadas
  sed -i '/^$/N;/^\n$/D' "$file"
  
  # 9. Agregar Animated al import de react-native si no está
  if ! grep -q "Animated," "$file" && grep -q "import.*from 'react-native'" "$file"; then
    sed -i "/import {/ s/import {/import { Animated,/" "$file"
  fi
  
  # 10. Remover estados de animación duplicados
  sed -i '/\/\/ Animation states/,/const \[showSuccessAnimation, setShowSuccessAnimation\] = useState(false);/ {
    /\/\/ Animation states/,/const \[showSuccessAnimation, setShowSuccessAnimation\] = useState(false);/!d
  }' "$file"
  sed -i '0,/\/\/ Animation states/{//d;}' "$file"  # Remover duplicados después del primero
  
  echo "  ✓ $file limpiado"
done