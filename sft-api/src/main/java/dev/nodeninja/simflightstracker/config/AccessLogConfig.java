package dev.nodeninja.simflightstracker.config;

import org.apache.catalina.valves.AbstractAccessLogValve;
import org.springframework.boot.web.embedded.tomcat.TomcatServletWebServerFactory;
import org.springframework.boot.web.server.WebServerFactoryCustomizer;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.io.CharArrayWriter;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Writes one nginx-style line per request to stdout:
 * client - - [time] "request" status bytes "referer" "user-agent" "x-forwarded-for" duration
 * This runs in Tomcat rather than as a servlet filter so that bytes is what was actually sent, after compression.
 */
@Configuration
public class AccessLogConfig {
    private static final String LOG_PATTERN = "%{CF-Connecting-IP}i|%a - - %t \"%r\" %s %B \"%{Referer}i\" \"%{User-Agent}i\" \"%{X-Forwarded-For}i\" %{ms}Tms";

    // client is CF-Connecting-IP behind Cloudflare, otherwise the connection address
    private static final Pattern CLIENT = Pattern.compile("^-\\|(\\S+)|^(.*?)\\|\\S+");

    // authId works as a login, and the OAuth code and state are secrets too
    private static final Pattern AUTH_ID = Pattern.compile("(/user/(?:details|logout)/)[^\\s?\"/]+");
    private static final Pattern SECRET_PARAM = Pattern.compile("([?&](?:code|state)=)[^\\s&\"]*");

    @Bean
    public WebServerFactoryCustomizer<TomcatServletWebServerFactory> accessLogCustomizer() {
        return factory -> {
            var valve = new StdoutAccessLogValve();
            valve.setPattern(LOG_PATTERN);
            factory.addEngineValves(valve);
        };
    }

    static String format(String line) {
        var client = CLIENT.matcher(line).replaceFirst(result -> {
            var value = result.group(1) != null ? result.group(1) : result.group(2);
            return Matcher.quoteReplacement(value);
        });
        var withoutAuthId = AUTH_ID.matcher(client).replaceAll("$1***");
        return SECRET_PARAM.matcher(withoutAuthId).replaceAll("$1***");
    }

    private static class StdoutAccessLogValve extends AbstractAccessLogValve {
        @Override
        protected void log(CharArrayWriter message) {
            System.out.println(format(message.toString()));
        }
    }
}
