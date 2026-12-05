package HeyArtcraftWeb;

import HeyArtcraftWeb.Service.CustomOAuth2UserService;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
public class SecurityConfig {

    private static final String[] PUBLIC_URLS = {
        "/",
        "/index",
        "/catalogo/**",
        "/css/**",
        "/js/**",
        "/img/**",
        "/webjars/**",
        "/login",
        "/oauth2/**",
        "/login/oauth2/**",
        "/registro",
        "/contacto",
        "/acceso_denegado",
        "/error",
        "/favicon.ico"
    };

    private static final String[] CARRITO_PUBLIC_URLS = {
        "/carrito",
        "/carrito/agregar",
        "/carrito/eliminar/**"
    };

    private static final String[] CLIENTE_URLS = {
        "/perfil/**",
        "/carrito/confirmar"
    };

    private static final String[] ADMIN_URLS = {
        "/producto/guardar",
        "/producto/eliminar",
        "/producto/modificar/**",
        "/categoria/guardar",
        "/categoria/eliminar",
        "/categoria/modificar/**",
        "/admin/**",
        "/pedidos/admin/**"
    };

    private final ObjectProvider<CustomOAuth2UserService> customOAuth2UserService;
    private final boolean googleActivo;

    public SecurityConfig(
            ObjectProvider<CustomOAuth2UserService> customOAuth2UserService,
            @Value("${app.oauth.google.enabled:false}") boolean googleActivo) {

        this.customOAuth2UserService = customOAuth2UserService;
        this.googleActivo = googleActivo;
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http)
            throws Exception {

        http
                .authorizeHttpRequests(auth -> auth
                .requestMatchers(PUBLIC_URLS).permitAll()
                .requestMatchers(CARRITO_PUBLIC_URLS).permitAll()
                .requestMatchers(ADMIN_URLS).hasRole("ADMIN")
                .requestMatchers(CLIENTE_URLS)
                .hasAnyRole("CLIENTE", "ADMIN")
                .anyRequest().authenticated()
                )
                .formLogin(form -> form
                .loginPage("/login")
                .loginProcessingUrl("/login")
                .usernameParameter("correo")
                .defaultSuccessUrl("/", true)
                .failureUrl("/login?error=true")
                .permitAll()
                )
                .logout(logout -> logout
                .logoutUrl("/logout")
                .logoutSuccessUrl("/login?logout=true")
                .invalidateHttpSession(true)
                .deleteCookies("JSESSIONID")
                .permitAll()
                )
                .exceptionHandling(exception -> exception
                .accessDeniedPage("/acceso_denegado")
                );

        if (googleActivo) {
            http.oauth2Login(oauth2 -> oauth2
                    .loginPage("/login")
                    .userInfoEndpoint(userInfo -> userInfo
                    .oidcUserService(customOAuth2UserService.getObject())
                    )
                    .defaultSuccessUrl("/", true)
            );
        }

        return http.build();
    }
}