package com.polinela.inventra.ui.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.*
import androidx.compose.runtime.Composable

private val LightColorScheme = lightColorScheme(
    primary = DeepBlack,
    secondary = LimeGreen,
    tertiary = LimeGreenDark,
    background = BgMain,
    surface = SurfaceWhite,
    onPrimary = SurfaceWhite,
    onSecondary = DeepBlack,
    onBackground = TextBlack,
    onSurface = TextBlack
)

@Composable
fun InventraTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    content: @Composable () -> Unit
) {
    MaterialTheme(
        colorScheme = LightColorScheme,
        typography = Typography(),
        content = content
    )
}
