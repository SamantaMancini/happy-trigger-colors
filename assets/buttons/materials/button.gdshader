shader_type canvas_item;

// Colore da rimuovere (default: Verde puro)
uniform vec4 color_key : source_color = vec4(0.0, 1.0, 0.0, 1.0);
// Tolleranza: quanto il colore può variare dal key (0.0 a 1.0)
uniform float tolerance : hint_range(0.0, 1.0, 0.01) = 0.1;
// Sfumatura bordi: ammorbidisce la transizione per evitare bordi seghettati
uniform float smoothness : hint_range(0.0, 1.0, 0.01) = 0.05;

void fragment() {
    vec4 tex_color = texture(TEXTURE, UV);
    
    // Calcola la distanza tra il colore del pixel e il colore chiave
    float diff = distance(tex_color.rgb, color_key.rgb);
    
    // Calcola l'alpha finale con sfumatura
    float alpha = smoothstep(tolerance - smoothness, tolerance + smoothness, diff);
    
    // Applica il colore originale con il nuovo alpha
    COLOR = vec4(tex_color.rgb, tex_color.a * alpha);
}  

